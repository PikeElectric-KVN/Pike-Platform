"""The unit reader: deployment units (ADR-0007) as the repo holds them.

Reads unit.json, the literal tags in main.bicep and the string params in
main.bicepparam, without Bicep or Azure.
Adopted units reproduce live tags exactly (ADR-0007 §8), so the tags here are
what Azure has, as of the unit's last codify. A resource group's own tags sit
in its subscription's unit (subscription-vending/subscriptions/<sub>/main.bicep),
not in the resource group's unit.

  read(root)                 every unit under the unit roots, sorted by path
  resources(text)            a Bicep file's top-level resources and their tags
  module_names(path, env)    the resource names a module unit's calls compute
  resource_group_tags(units) (subscriptionId, resource group) -> its tags
"""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from functools import cached_property
from pathlib import Path

# The same roots validate-units.sh discovers units under.
UNIT_ROOTS = ("landing-zone", "subscription-vending/subscriptions", "connectivity", "workloads")

_RESOURCE = re.compile(r"^resource (\w+) '([^'@]+)@[^']*'( existing)? = \{\s*$")
_NAME = re.compile(r"^  name: '((?:[^'\\]|\\.)*)'\s*$")
_TAGS_OPEN = re.compile(r"^  tags: \{\s*$")
_TAGS_INLINE = re.compile(r"^  tags: (.+?)\s*$")
_TAG = re.compile(r"^\s+('(?:[^'\\]|\\.)*'|[A-Za-z_][A-Za-z0-9_]*): (.+?)\s*$")
_PARAM = re.compile(r"^param (\w+) = ('(?:[^'\\]|\\.)*')\s*(?://.*)?$")
_ESCAPES = {"\\": "\\", "'": "'", "n": "\n", "r": "\r", "t": "\t", "$": "$"}


@dataclass(frozen=True)
class Resource:
    symbol: str
    type: str
    name: str | None
    # None when the tags aren't a literal object (a variable or expression).
    tags: dict[str, str] | None


@dataclass
class UnitFile:
    """One unit folder: its repo-relative path and unit.json."""

    root: Path
    path: str
    unit: dict

    @property
    def folder(self) -> Path:
        return self.root / self.path

    @cached_property
    def bicep(self) -> str | None:
        main = self.folder / "main.bicep"
        return main.read_text(errors="replace") if main.is_file() else None

    @cached_property
    def generated(self) -> bool:
        """Written by the request engine (the marker on main.bicepparam's first line)."""
        from . import MARKER

        param = self.folder / "main.bicepparam"
        try:
            with param.open() as f:
                return MARKER in f.readline()
        except OSError:
            return False

    @cached_property
    def params(self) -> dict[str, str]:
        """main.bicepparam's string-literal params (a managed unit's module gets its tags from these)."""
        param = self.folder / "main.bicepparam"
        text = param.read_text(errors="replace") if param.is_file() else ""
        return {m.group(1): _string(m.group(2)) for m in map(_PARAM.match, text.splitlines()) if m}

    @cached_property
    def resources(self) -> list[Resource]:
        return resources(self.bicep or "")

    @cached_property
    def module_names(self) -> set[str]:
        """The resource names main.bicep's module calls compute from
        main.bicepparam's literal params (module_names())."""
        main = self.folder / "main.bicep"
        return module_names(main, self.params) if main.is_file() else set()


def read(root: Path | str) -> list[UnitFile]:
    """Every unit.json under the unit roots. An unreadable unit.json is skipped
    here; validate-units.sh is what reports it."""
    root = Path(root)
    units = []
    for r in UNIT_ROOTS:
        for uj in (root / r).rglob("unit.json") if (root / r).is_dir() else ():
            try:
                unit = json.loads(uj.read_text())
            except (OSError, ValueError):
                continue
            if isinstance(unit, dict):
                units.append(UnitFile(root, uj.parent.relative_to(root).as_posix(), unit))
    return sorted(units, key=lambda u: u.path)


def _string(literal: str) -> str | None:
    """A Bicep single-quoted string's value, or None if it isn't one."""
    if len(literal) < 2 or literal[0] != "'" or literal[-1] != "'":
        return None
    body, out, i = literal[1:-1], [], 0
    while i < len(body):
        if body[i] == "\\" and i + 1 < len(body):
            out.append(_ESCAPES.get(body[i + 1], body[i + 1]))
            i += 2
        else:
            out.append(body[i])
            i += 1
    return "".join(out)


def resources(text: str) -> list[Resource]:
    """Top-level, non-existing resources with their name and literal tags.

    Reads the layout scaffold-adoption.sh writes (two-space indent, one tag
    per line). Anything else (conditional or looped resources, tags from a
    variable) still counts as a resource, with tags None when they're there
    but not literal."""
    found = []
    lines = text.splitlines()
    i = 0
    while i < len(lines):
        m = _RESOURCE.match(lines[i])
        i += 1
        if not m:
            continue
        symbol, rtype, existing = m.groups()
        name, tags, has_tags = None, {}, False
        while i < len(lines) and lines[i] != "}":
            line = lines[i]
            i += 1
            if (n := _NAME.match(line)) and name is None:
                name = _string(f"'{n.group(1)}'")
            elif _TAGS_OPEN.match(line):
                has_tags = True
                while i < len(lines) and not lines[i].startswith("  }"):
                    if t := _TAG.match(lines[i]):
                        key = _string(t.group(1)) if t.group(1).startswith("'") else t.group(1)
                        value = _string(t.group(2))
                        tags[key] = value if value is not None else t.group(2)
                    i += 1
            elif t := _TAGS_INLINE.match(line):
                has_tags = True
                if t.group(1) != "{}":
                    tags = None
        if not existing:
            found.append(Resource(symbol, rtype, name, tags if has_tags else {}))
    return found


# ------------------------------------------------- names a module unit computes
#
# A module unit (MDM's, a rendered one) names its resources inside module
# calls: an AVM call's `name` argument, or a local module's var built from the
# call's arguments (modules/network's vnet-${workloadName}-...). module_names()
# reads those without Bicep: a template's literal params and single-line vars,
# each module call's params block (the layout every module here uses: four
# spaces, one argument per line), and a small subset of Bicep expressions
# (strings with interpolation, names, numbers, empty/toLower/toUpper/take/
# replace and `?:`). Anything else is unknown, never guessed, so a name that
# can't be worked out is simply not found.

_PARAM_DEFAULT = re.compile(r"^param (\w+) [\w.?\[\]]+ = (.+?)\s*$")
_VAR = re.compile(r"^var (\w+) = (.+?)\s*$")
# A conditional call (= if (...) {) counts: the unit declares what it names
# whenever the condition holds (modules/domain-platform's optional pieces).
_MODULE = re.compile(r"^module \w+ '([^']+)' = (\[for [^\]]*?: )?(if \(.*\) )?\{\s*$")
_ARGUMENT = re.compile(r"^    (\w+): (.+?)\s*$")
_TOKEN = re.compile(r"\s*(?:(\d+)|([A-Za-z_]\w*)|(\S))")
_FUNCTIONS = {
    "empty": lambda s: s == "",
    "toLower": lambda s: s.lower(),
    "toUpper": lambda s: s.upper(),
    "take": lambda s, n: s[:n],
    "replace": lambda s, old, new: s.replace(old, new),
}


class _Unknown(Exception):
    """An expression the subset can't evaluate."""


class _Expression:
    """One Bicep expression, evaluated against names -> value (None: unknown)."""

    def __init__(self, text: str, lookup):
        self.text, self.i, self.lookup = text, 0, lookup

    def value(self):
        v = self._ternary()
        if self.text[self.i:].strip():
            raise _Unknown(self.text)
        return v

    def _peek(self) -> str:
        rest = self.text[self.i:].lstrip()
        return rest[:1]

    def _eat(self, ch: str) -> None:
        if self._peek() != ch:
            raise _Unknown(self.text)
        self.i = self.text.index(ch, self.i) + 1

    def _ternary(self):
        cond = self._unary()
        if self._peek() != "?":
            return cond
        self._eat("?")
        a = self._ternary()
        self._eat(":")
        b = self._ternary()
        if not isinstance(cond, bool):
            raise _Unknown(self.text)
        return a if cond else b

    def _unary(self):
        if self._peek() == "!":
            self._eat("!")
            v = self._unary()
            if not isinstance(v, bool):
                raise _Unknown(self.text)
            return not v
        return self._primary()

    def _primary(self):
        if self._peek() == "'":
            self.i = self.text.index("'", self.i)
            return self._string()
        m = _TOKEN.match(self.text, self.i)
        if not m or m.group(3):
            raise _Unknown(self.text)
        self.i = m.end()
        if m.group(1):
            return int(m.group(1))
        name = m.group(2)
        if self._peek() != "(":
            v = self.lookup(name)
            if v is None:
                raise _Unknown(name)
            return v
        self._eat("(")
        args = []
        while self._peek() != ")":
            args.append(self._ternary())
            if self._peek() == ",":
                self._eat(",")
        self._eat(")")
        fn = _FUNCTIONS.get(name)
        try:
            return fn(*args) if fn else _raise(name)
        except (TypeError, AttributeError):
            raise _Unknown(name) from None

    def _string(self) -> str:
        """A quoted string from self.i, with ${...} interpolation."""
        out, i, text = [], self.i + 1, self.text
        while i < len(text):
            ch = text[i]
            if ch == "\\" and i + 1 < len(text):
                out.append(_ESCAPES.get(text[i + 1], text[i + 1]))
                i += 2
            elif ch == "'":
                self.i = i + 1
                return "".join(out)
            elif text.startswith("${", i):
                inner = _Expression(text, self.lookup)
                inner.i = i + 2
                v = inner._ternary()
                inner._eat("}")
                if isinstance(v, bool):
                    v = str(v).lower()
                out.append(str(v))
                i = inner.i
            else:
                out.append(ch)
                i += 1
        raise _Unknown(text)


def _raise(name):
    raise _Unknown(name)


def evaluate(expression: str, values: dict):
    """A Bicep expression's value from values (name -> value), or None if it
    uses anything outside the subset or a name values doesn't know."""
    try:
        return _Expression(expression, values.get).value()
    except (_Unknown, ValueError):
        return None


def _scope(text: str, given: dict) -> dict:
    """A template's names: the values it's given, then its param defaults,
    then its vars, each evaluated once its own names are known."""
    values = {k: v for k, v in given.items() if v is not None}
    pending = {}
    for line in text.splitlines():
        if (m := _PARAM_DEFAULT.match(line)) and m.group(1) not in given:
            pending[m.group(1)] = m.group(2)
        elif m := _VAR.match(line):
            pending[m.group(1)] = m.group(2)
    while pending:
        done = {k: v for k, e in pending.items() if (v := evaluate(e, values)) is not None}
        if not done:
            break
        values |= done
        pending = {k: e for k, e in pending.items() if k not in done}
    return values


def _calls(text: str):
    """Each top-level module call: its path and its params block's one-line
    arguments, as expressions."""
    lines = text.splitlines()
    i = 0
    while i < len(lines):
        m = _MODULE.match(lines[i])
        i += 1
        if not m:
            continue
        args, in_params = {}, False
        while i < len(lines) and not lines[i].startswith("}"):
            line = lines[i]
            i += 1
            if line == "  params: {":
                in_params = True
            elif in_params and line.startswith("  }"):
                in_params = False
            elif in_params and (a := _ARGUMENT.match(line)):
                args[a.group(1)] = a.group(2)
        yield m.group(1), args


def module_names(template: Path, given: dict, depth: int = 2) -> set[str]:
    """The resource names a template's module calls compute from given (its
    params' values): each call's `name` argument, and, for a local module,
    the names that module's own calls compute from the call's arguments, up
    to depth local modules deep. Names only, not types. Two deep since
    rg-mdm-shared's VNet moved into modules/domain-network, which calls
    modules/network (#408): unit -> domain-network -> network."""
    text = template.read_text(errors="replace")
    values = _scope(text, given)
    names = set()
    for path, args in _calls(text):
        passed = {k: evaluate(e, values) for k, e in args.items()}
        if isinstance(passed.get("name"), str):
            names.add(passed["name"])
        local = template.parent / path
        if depth > 0 and not path.startswith("br") and local.is_file():
            names |= module_names(local, passed, depth - 1)
    return names


def resource_group_tags(units: list[UnitFile]) -> dict[tuple[str, str], dict[str, str] | None]:
    """Each resource group's own tags, from the subscription units that declare
    it, keyed by (subscription ID, resource group name), both lowercased."""
    index = {}
    for u in units:
        if u.unit.get("scope") != "subscription" or not u.unit.get("subscriptionId"):
            continue
        sub = u.unit["subscriptionId"].lower()
        for r in u.resources:
            if r.type.lower() == "microsoft.resources/resourcegroups" and r.name:
                index[(sub, r.name.lower())] = r.tags
    return index
