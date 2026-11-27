"""Tier policy (implementation plan G4, M8, A0). Accepted 2026-11-05: the
engine refuses and explains, it never raises; the same guard runs on
catalog edits.

Every capability profile states its resilience and the RTO/RPO it delivers
(capabilities/capability.schema.json). Two rules, both refusals with the
reason and the escalation route:

- A prod request may not need more than a shared instance it uses delivers
  (its domain tier's Service Bus namespace, for messaging). Raising the
  shared instance would change it for every workload on it, so the request
  is refused instead.
- The creation-only guard: a resolved change to a creation-only setting of
  something that already exists is refused, whether a request, a catalog
  edit or a domain file caused it. Re-creating is a cloud-team runbook,
  never a side effect.

  request_findings(caps, req, domain, dom)  a request's tier findings, as (kind, field, message)
  request_profile(cat, stage, req, section) the profile a request's own resource gets
  snapshot(root, ref=None)                  catalogs, domains and requests, from disk or a git ref
  resolved(snap)                            every resolved profile, by what it builds
  guard(before, after)                      the creation-only refusals between two snapshots
"""

from __future__ import annotations

import json
import subprocess
from dataclasses import dataclass, field, replace
from pathlib import Path

ESCALATION = "docs/capability-intake.md"
RANK = {"none": 0, "zonal": 1, "regional-dr": 2, "active-active": 3}
# What prod gets when a request states nothing (§2.5).
DEFAULT = "zonal"
# D-REGION (2026-11-05): profiles above zonal stay off until the secondary
# region (centralus, plan A0b) exists.
AVAILABLE = ("zonal",)
TRACKED = ("capabilities", "domains", "workload-requests")


def requirement(req: dict) -> dict:
    """What a prod request needs: its prod.resilience, else the default."""
    stated = (req.get("prod") or {}).get("resilience") if isinstance(req.get("prod"), dict) else None
    return stated if isinstance(stated, dict) and stated.get("profile") in RANK else {"profile": DEFAULT}


def shared_profile(cat: dict, tier: dict, key: str) -> tuple[str, dict | None] | None:
    """(name, profile) of the shared instance a domain tier names under key:
    its own "profile", else the catalog's default for the tier's stage. None
    when the tier has no instance; profile None when the name isn't one of
    that stage's profiles."""
    inst = tier.get(key)
    if not isinstance(inst, dict) or tier.get("stage") not in ("nonprod", "prod"):
        return None
    name = inst.get("profile") or cat[tier["stage"]]["default"]
    spec = cat["profiles"].get(name)
    return name, spec if spec and spec.get("stage") == tier["stage"] else None


def own_profile(cat: dict, stage: str, need: dict) -> str:
    """The profile a request's own resource gets: the stage's default, or in
    prod the lowest profile that meets the request's resilience when the
    default doesn't."""
    default = cat[stage]["default"]
    if stage != "prod" or RANK[cat["profiles"][default]["resilience"]] >= RANK[need["profile"]]:
        return default
    fits = [(RANK[s["resilience"]], n) for n, s in cat["profiles"].items() if s["stage"] == "prod" and RANK[s["resilience"]] >= RANK[need["profile"]]]
    return min(fits)[1] if fits else default


def request_profile(cat: dict, stage: str, req: dict, section: str) -> str:
    """The profile a request's own resource gets in a stage: the section's
    "profile" when the stage offers it (its default or a fallback), else
    own_profile. An offered choice is what the guard below compares, so
    switching a built server to a profile with another creation-only value is
    refused, not applied."""
    sec = req.get(section)
    chosen = sec.get("profile") if isinstance(sec, dict) else None
    if chosen in offered_profiles(cat, stage):
        return chosen
    return own_profile(cat, stage, requirement(req))


def offered_profiles(cat: dict, stage: str) -> list[str]:
    """The profiles a request may choose in a stage: its default, then its fallbacks."""
    return [cat[stage]["default"], *cat[stage].get("fallbacks", [])]


def _minutes(value) -> str:
    return "no committed time" if value is None else f"{value} minutes"


def _shortfalls(spec: dict, need: dict) -> list[str]:
    out = []
    if RANK[spec["resilience"]] < RANK[need["profile"]]:
        out.append(f'its resilience is {spec["resilience"]}, below {need["profile"]}')
    for key, what in (("rtoMinutes", "RTO"), ("rpoMinutes", "RPO")):
        wanted, has = need.get(key), spec[key]
        if wanted is not None and (has is None or has > wanted):
            out.append(f"its {what} after a regional outage is {_minutes(has)}, and this needs {wanted} minutes")
    return out


def request_findings(caps: dict[str, dict], req: dict, domain: str, dom: dict) -> list[tuple[str, str, str]]:
    """The tier rules for one request. kind "refused" is out of scope: the
    request needs something the platform won't change for it."""
    found = []
    envs = req.get("environments") if isinstance(req.get("environments"), list) else []
    tiers = dom.get("tiers") if isinstance(dom.get("tiers"), dict) else {}
    if "prod" in req and "prod" not in envs:
        found.append((
            "problem", "request.prod",
            "request: prod states resilience, but prod isn't one of the environments. Non-prod is fixed low-cost and states none.",
        ))
    if "prod" not in envs:
        return found
    need = requirement(req)
    if need["profile"] not in AVAILABLE:
        found.append((
            "refused", "request.prod.resilience.profile",
            f'request: resilience "{need["profile"]}" isn\'t available yet. Profiles above zonal need the secondary region '
            f"(centralus, plan A0b) and stay off until it exists (D-REGION). Refused, not lowered: ask for zonal, or ask "
            f"the cloud team ({ESCALATION}).",
        ))
    if RANK[need["profile"]] > RANK[DEFAULT] and not need.get("justification"):
        found.append(("required", "request.prod.resilience.justification", "request.prod.resilience: missing required property 'justification'"))
    tier = tiers.get("prod")
    if not isinstance(tier, dict):
        return found
    for name, cat in caps.items():
        key, section = cat.get("sharedIn"), cat.get("requestSection")
        if not key or not section or section not in req:
            continue
        shared = shared_profile(cat, tier, key)
        if shared is None:
            continue  # no instance in prod: the section's own rules block it
        pname, spec = shared
        if spec is None:
            found.append((
                "topology", f"request.{section}",
                f'domains/{domain}.json: tiers.prod.{key} names profile "{pname}", which isn\'t a prod profile of '
                f"capabilities/{name} (cloud-team setup)",
            ))
            continue
        short = _shortfalls(spec, need)
        if short:
            inst = tier[key]
            label = inst.get("namespaceName") or inst.get("name") or key
            stated = need["profile"] + "".join(f", {k[:3].upper()} {need[k]} minutes" for k in ("rtoMinutes", "rpoMinutes") if need.get(k) is not None)
            found.append((
                "refused", f"request.{section}",
                f"request: {section} in prod uses {domain}'s shared {label} (capabilities/{name} profile \"{pname}\"), "
                f"which can't serve this request's resilience ({stated}): {'; '.join(short)}. The engine refuses rather "
                f"than raise a shared resource, because raising it changes it for every workload on it"
                + (" and some of its settings are fixed at creation" if cat.get("creationOnly") else "")
                + f". Lower the request's resilience, or ask the cloud team for a {need['profile']} {label} ({ESCALATION}).",
            ))
    return found


# ------------------------------------------------------ creation-only guard


@dataclass
class Snapshot:
    """The data profiles resolve from, keyed by repo-relative path's name."""

    capabilities: dict[str, dict] = field(default_factory=dict)
    domains: dict[str, dict] = field(default_factory=dict)
    requests: dict[str, dict] = field(default_factory=dict)

    def with_request(self, rel: str, req: dict) -> "Snapshot":
        return replace(self, requests={**self.requests, rel: req})


class SnapshotUnavailable(Exception):
    pass


def _git(root: Path, *args: str) -> str:
    try:
        r = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True, timeout=60)
    except (OSError, subprocess.TimeoutExpired) as e:
        raise SnapshotUnavailable(f"git {' '.join(args)} failed: {e}") from e
    if r.returncode:
        raise SnapshotUnavailable(f"git {' '.join(args)} failed: {r.stderr.strip()}")
    return r.stdout


def snapshot(root: Path, ref: str | None = None) -> Snapshot:
    """Every capability catalog, domain file and workload request, as on disk
    or at a git ref. Files that aren't JSON objects are left out."""
    root = Path(root)
    if ref is None:
        paths = [p.relative_to(root).as_posix() for d in TRACKED if (root / d).is_dir() for p in (root / d).rglob("*.json")]
        read = lambda rel: (root / rel).read_text()
    else:
        paths = _git(root, "ls-tree", "-r", "--name-only", ref, "--", *TRACKED).splitlines()
        read = lambda rel: _git(root, "show", f"{ref}:{rel}")
    snap = Snapshot()
    for rel in sorted(paths):
        parts = rel.split("/")
        if parts[0] == "capabilities" and len(parts) == 3 and parts[2] == "catalog.json":
            bucket, key = snap.capabilities, parts[1]
        elif parts[0] == "domains" and len(parts) == 2 and rel.endswith(".json") and not rel.endswith(".schema.json"):
            bucket, key = snap.domains, parts[1].removesuffix(".json")
        elif parts[0] == "workload-requests" and len(parts) == 3 and rel.endswith(".json"):
            bucket, key = snap.requests, rel
        else:
            continue
        try:
            value = json.loads(read(rel))
        except ValueError:
            continue
        if isinstance(value, dict):
            bucket[key] = value
    return snap


def resolved(snap: Snapshot) -> dict[str, tuple[str, str, dict]]:
    """What each thing is built with, as {what: (capability, profile, settings)}:
    every catalog profile (anything built from it outside this repo, such as
    database-request callers, has its settings), every domain tier's shared
    instance, and every request's own resources per environment."""
    out = {}
    for name, cat in snap.capabilities.items():
        try:
            for pname, spec in cat["profiles"].items():
                out[f'capabilities/{name} profile "{pname}"'] = (name, pname, spec["settings"])
            key, section = cat.get("sharedIn"), cat.get("requestSection")
            for dname, dom in snap.domains.items():
                for env, tier in (dom.get("tiers") or {}).items():
                    shared = shared_profile(cat, tier, key) if key else None
                    if shared and shared[1]:
                        out[f"domains/{dname}.json tiers.{env}.{key}"] = (name, shared[0], shared[1]["settings"])
            if not section or key:
                continue
            for rel, req in snap.requests.items():
                tiers = (snap.domains.get(rel.split("/")[1]) or {}).get("tiers") or {}
                if section not in req:
                    continue
                for env in req.get("environments") or []:
                    if isinstance(tiers.get(env), dict):
                        pname = request_profile(cat, tiers[env]["stage"], req, section)
                        out[f"{rel} {env} {section}"] = (name, pname, cat["profiles"][pname]["settings"])
        except (KeyError, TypeError, AttributeError):
            continue  # a malformed catalog is the contract test's to report
    return out


def _value(v) -> str:
    return "unset (the module's default)" if v is None else json.dumps(v)


def guard(before: Snapshot, after: Snapshot) -> list[str]:
    """A refusal for each creation-only setting whose resolved value changes
    on something that already exists. The markers are both sides' together,
    so dropping a marker in the same change doesn't get past it."""
    was, now = resolved(before), resolved(after)
    out = []
    for what in sorted(was.keys() & now.keys()):
        cap, p0, s0 = was[what]
        _, p1, s1 = now[what]
        marks = {**(before.capabilities.get(cap) or {}).get("creationOnly", {}), **(after.capabilities.get(cap) or {}).get("creationOnly", {})}
        for setting in sorted(marks):
            if s0.get(setting) != s1.get(setting):
                moved = f' (profile "{p0}" to "{p1}")' if p0 != p1 else ""
                out.append(
                    f"{what}: {setting} would change from {_value(s0.get(setting))} to {_value(s1.get(setting))}{moved}. "
                    f"It's creation-only: {marks[setting]} Applying it means re-creating what was built with it, so it's "
                    f"refused, not applied. Keep the value and add a new profile for new resources, or ask the cloud team "
                    f"to plan a re-create ({ESCALATION})."
                )
    return out
