"""The service registry as a projection (implementation plan R1 and R2, M11).

Computed on demand from the repo; nothing it produces is committed. The
registry is filled only through the golden path (D-REG, 2026-11-05): what a
workload request says at merge, and later what a deploy records. There's no
runtime SDK and no base-image agent.

Two sources of entries:
  - request (R1): each workload-requests/<domain>/<workload>.json gives its
    components, what it provides, what it consumes and its resources (the
    units the engine renders for it).
  - adopted (R2): each unit under workloads/ that no request generated, seeded
    from its live tags through the unit reader. Tags are codified as live and
    not remediated yet, so missing, misspelt or conflicting tags are reported
    as flags, never as errors.

Jobs (ADR-0013) are listed per entry and once more at the top level
(`jobs`), each with its trigger, timeout, `after` and the units that own
it. A request's come from its jobs section; an adopted unit's from the
jobs.json the engine rendered into it from its domain's jobs-only file
(workload-requests/<domain>/jobs.json, MDM's hand-written units). The jobs
section isn't a provides or a consumes: a job is the workload's own.

`consumes` is derived from the request's capability sections (a capability
folder's requestSection), never written by hand. In a section:
  - an object with a `name` is something the workload owns: it provides it;
  - an object naming another's thing (topic, queue, api, container, database)
    without a name is something it uses;
  - an object with an `access` (or a `components` list of {name, access}) is a
    grant: the workload, or the components named, consume that thing at that
    access, with the role the capability's catalog gives the access.
So a consumer gets access by declaring it, and the registry's consumes and the
grants can't disagree: they're the same field.

The interface:
  project(engine)                     the whole registry, as a dict
  request_entry(engine, path, ...)    one request's entry
  adopted_entries(engine)             the brownfield seed
  find_existing(engine, ...)          entries a new request or a name may duplicate (R7)
  registered_jobs(entries)            every entry's jobs, flattened (ADR-0013)

CLI:  python -m pike_request_engine.registry [--root <repo>] [--workload <name>]
          [--source request|adopted] [--summary]
Stdout: JSON. Exit: 0 projected, 1 usage error or no such workload.
"""

from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path

from . import JOBS, Engine, NotRenderable, _dumps, components
from . import jobs as _jobs
from . import units as _units

# Keys an entry uses to name something another workload owns.
REF_KEYS = ("topic", "queue", "api", "container", "database")

# Tag keys as they appear live (GAPS.md #22), compared lowercased with
# separators removed. The first of each is AGENTS.md §3's spelling.
TAG_ALIASES = {
    "owner": ("Owner", "owner", "creator", "createdby", "usedby"),
    "costCenter": ("CostCenter", "costcenter", "costcentre"),
    "application": ("Application", "application", "app", "applicationname", "workload", "workloadname", "project"),
    "environment": ("Environment", "environment", "env"),
}
# The module params a managed unit passes its tags through (modules/app-platform-stack and kin).
TAG_PARAMS = {
    "owner": ("owner",),
    "costCenter": ("costCenter",),
    "application": ("applicationName", "application"),
    "environment": ("environment", "tier"),
}
# What an entry needs to say who owns it and who pays.
REQUIRED = ("owner", "costCenter", "application")


def _norm_key(key: str) -> str:
    return re.sub(r"[^a-z0-9]", "", key.lower())


# ------------------------------------------------------------ requests (R1)


def _sections(engine: Engine) -> dict[str, list[str]]:
    """Request property -> the capabilities that supply it."""
    out: dict[str, list[str]] = {}
    for name, cat in engine.capabilities.items():
        if cat.get("requestSection"):
            out.setdefault(cat["requestSection"], []).append(name)
    return out


def _entries(value, kind: str):
    """(kind, object) for every object in a section, depth first."""
    if isinstance(value, list):
        for item in value:
            yield from _entries(item, kind)
    elif isinstance(value, dict):
        yield kind, value
        for k, v in value.items():
            if isinstance(v, (list, dict)) and k not in ("components", "filter"):
                yield from _entries(v, k[:-1] if k.endswith("s") else k)


def _grants(obj: dict, all_components: list[str]) -> list[tuple[str | None, list[str]]]:
    """(access, components) pairs an entry grants."""
    listed = obj.get("components", obj.get("component"))
    if isinstance(listed, list) and listed and all(isinstance(c, dict) for c in listed):
        return [(c.get("access"), [c.get("name")]) for c in listed]
    if isinstance(listed, str):
        listed = [listed]
    return [(obj.get("access"), listed if isinstance(listed, list) and listed else all_components)]


def section_projection(engine: Engine, req: dict) -> tuple[list[dict], list[dict], list[str]]:
    """(provides, consumes, problems) from the request's capability sections."""
    provides, consumes, problems = [], [], []
    comp_names = [c["name"] for c in components(req)]
    for section, caps in sorted(_sections(engine).items()):
        if section not in req or section == JOBS:
            continue
        for kind, obj in _entries(req[section], section):
            ref = next((k for k in REF_KEYS if isinstance(obj.get(k), str)), None)
            name = obj.get("name") if isinstance(obj.get("name"), str) else None
            if name is None and ref is None:
                continue
            cap = obj.get("engine") if obj.get("engine") in caps else caps[0] if len(caps) == 1 else section
            access_levels = engine.capabilities.get(cap, {}).get("access") or {}
            if name is not None:
                provides.append({"capability": cap, "kind": kind, "name": name})
                target_kind, target = kind, name
            else:
                target_kind, target = ref, obj[ref]
            is_grant = "access" in obj or isinstance(obj.get("components"), list)
            if name is not None and not is_grant:
                continue
            for access, comps in _grants(obj, comp_names):
                unknown = [c for c in comps if c not in comp_names]
                if unknown:
                    problems.append(f"{section}: {target_kind} '{target}' grants to unknown component(s): {', '.join(map(str, unknown))}")
                if access is not None and access_levels and access not in access_levels:
                    problems.append(f"{section}: {target_kind} '{target}' asks for access '{access}', which {cap} doesn't offer ({', '.join(access_levels)})")
                consumes.append({
                    "capability": cap,
                    "kind": target_kind,
                    "name": target,
                    "access": access,
                    "role": access_levels.get(access, {}).get("role") if access else None,
                    "components": [c for c in comps if c in comp_names],
                    "provider": "self" if name is not None else None,
                })
    return provides, consumes, problems


def _resources(engine: Engine, path: Path, req: dict, domain: str) -> list[dict]:
    """The units the request expands to, and whether each is committed."""
    dom = engine.domain(domain) or {}
    tiers = dom.get("tiers") if isinstance(dom.get("tiers"), dict) else {}
    out = []
    for env in req.get("environments") or []:
        tier = tiers.get(env)
        if not isinstance(tier, dict) or "stage" not in tier:
            out.append({"environment": env, "unit": None, "note": f"no {env} tier in domains/{domain}.json"})
            continue
        unit = f"workloads/{domain}/{tier['stage']}/rg-{req.get('workload')}-{env}"
        out.append({
            "environment": env,
            "unit": unit,
            "resourceGroup": f"rg-{req.get('workload')}-{env}",
            "subscriptionId": tier.get("subscriptionId"),
            "stage": tier["stage"],
            "committed": (engine.root / unit / "unit.json").is_file(),
        })
    return out


def _job(j: dict, registered_in: str, units: list[dict]) -> dict:
    """One registered job, from a request's jobs section."""
    out = {"name": j.get("name"), "component": j.get("component", j.get("name")), "trigger": j.get("trigger")}
    if "cron" in j:
        out["cron"] = j["cron"]
        out["timeZone"] = "UTC"
    out |= {"timeoutSeconds": j.get("timeoutSeconds"), "after": list(j.get("after") or []), "registeredIn": registered_in, "units": units}
    # Who starts it: Azure's own trigger, or the band's Airflow (ADR-0013 Phase 3).
    out["orchestrator"] = j.get("orchestrator", "azure")
    return out


def _rendered_jobs(engine: Engine, unit_path: str) -> list[dict]:
    """A unit's jobs.json (as rendered) back in request terms, or [] without one."""
    path = engine.root / unit_path / _jobs.FILE
    try:
        doc = json.loads(path.read_text())
    except (OSError, ValueError):
        return []
    trigger = {v: k for k, v in _jobs.TRIGGER_TYPES.items()}
    out = []
    for j in doc.get("jobs") or []:
        req = {"name": j.get("name"), "component": j.get("component"), "trigger": trigger.get(j.get("triggerType")),
               "timeoutSeconds": j.get("replicaTimeout"), "after": j.get("after") or []}
        if "cronExpression" in j:
            req["cron"] = j["cronExpression"]
        if j.get("orchestrator") == "airflow":
            # Manual in Azure because Airflow starts it; in request terms a
            # first job is still schedule, with its cron (dagCron).
            req["orchestrator"] = "airflow"
            if "dagCron" in j:
                req["trigger"], req["cron"] = "schedule", j["dagCron"]
        out.append((req, doc.get("source")))
    return out


def request_entry(engine: Engine, path: Path | str) -> dict:
    """One workload request projected into a registry entry."""
    path = Path(path)
    domain, rel = engine._names(path)
    try:
        req = json.loads(path.read_text())
    except (OSError, ValueError) as e:
        return {"name": path.stem, "source": "request", "domain": domain, "request": rel,
                "problems": [f"request: can't be read as JSON ({e})"]}
    problems = engine.validate(path)
    provides, consumes, section_problems = section_projection(engine, req)
    comps = []
    for c in components(req):
        comps.append({
            "name": c["name"],
            "archetype": c["archetype"],
            "secrets": c["secrets"],
            "consumes": [{k: v for k, v in x.items() if k != "components"} for x in consumes if c["name"] in x["components"]],
        })
    entry = {
        "name": req.get("workload", path.stem),
        "source": "request",
        "domain": domain,
        "request": rel,
        "applicationName": req.get("applicationName"),
        "owner": req.get("owner"),
        "costCenter": req.get("costCenter"),
        "environments": req.get("environments"),
        "githubRepo": req.get("githubRepo"),
        "components": comps,
        "provides": provides,
        "consumes": consumes,
        "resources": _resources(engine, path, req, domain),
        "problems": problems + section_problems,
    }
    job_units = [{k: r[k] for k in ("environment", "unit", "resourceGroup")} for r in entry["resources"] if r.get("unit")]
    entry["jobs"] = [_job(j, rel, job_units) for j in req.get(JOBS) or [] if isinstance(j, dict)]
    if not problems:
        try:
            engine.render(path)
        except NotRenderable as e:
            entry["notRenderable"] = str(e)
    return entry


def _link_providers(entries: list[dict]) -> None:
    """Fills in each consumed thing's provider from the other entries' provides."""
    owners: dict[tuple[str, str], list[str]] = {}
    for e in entries:
        for p in e.get("provides", []):
            owners.setdefault((p["kind"], p["name"]), []).append(e["name"])
    for e in entries:
        for c in e.get("consumes", []):
            if c["provider"] is None:
                found = owners.get((c["kind"], c["name"]), [])
                c["provider"] = found[0] if len(found) == 1 else None
                if len(found) > 1:
                    c["providers"] = found


# ------------------------------------------------------- adopted seed (R2)


def _find_tag(tags: dict[str, str], field: str) -> tuple[str, str] | None:
    """(key, value) for a field, by alias precedence; empty values don't count."""
    by_norm = {}
    for k, v in tags.items():
        if isinstance(v, str) and v.strip():
            by_norm.setdefault(_norm_key(k), (k, v.strip()))
    for alias in TAG_ALIASES[field]:
        if _norm_key(alias) in by_norm:
            return by_norm[_norm_key(alias)]
    return None


def _flag(code: str, detail: str) -> dict:
    return {"code": code, "detail": detail}


def _seed_tags(rg_tags: dict | None, rg_known: bool, unit: _units.UnitFile) -> tuple[dict, dict, list[dict]]:
    """(values, sources, flags) for the tag fields of one adopted unit.

    A managed unit's module params come first (its module turns them into
    tags), then the resource group's own tags. A field neither has is taken
    from its resources' tags when they agree, and from the most common value
    (flagged) when they don't."""
    values, sources, flags = {}, {}, []
    if unit.unit.get("mode") != "adoption":
        for field, names in TAG_PARAMS.items():
            name = next((n for n in names if unit.params.get(n)), None)
            if name:
                values[field], sources[field] = unit.params[name], {"from": "params", "key": name}
    elif not rg_known:
        flags.append(_flag("rg-tags-not-codified", "The resource group isn't declared in a subscription unit, so its own tags aren't in the repo."))
    elif rg_tags is None:
        flags.append(_flag("rg-tags-not-literal", "The resource group's tags in its subscription unit aren't a literal object."))
    literal = [r for r in unit.resources if r.tags is not None]
    if any(r.tags is None for r in unit.resources):
        flags.append(_flag("resource-tags-not-literal", "Some resources' tags in main.bicep aren't literal objects; they weren't read."))
    for field in TAG_ALIASES:
        if field in values:
            continue
        hit = _find_tag(rg_tags or {}, field)
        if hit:
            values[field], sources[field] = hit[1], {"from": "resourceGroup", "key": hit[0]}
        else:
            seen = Counter()
            keys = {}
            for r in literal:
                if h := _find_tag(r.tags, field):
                    seen[h[1]] += 1
                    keys.setdefault(h[1], h[0])
            if seen:
                value = sorted(seen.items(), key=lambda kv: (-kv[1], kv[0]))[0][0]
                values[field] = value
                sources[field] = {"from": "resources", "key": keys[value], "resources": seen[value]}
                if len(seen) > 1:
                    flags.append(_flag(f"{field}-conflicting", f"Resources disagree on {field}: {', '.join(sorted(seen))}. Took '{value}', the most common."))
        if field in sources and sources[field]["from"] != "params" and sources[field]["key"] != TAG_ALIASES[field][0]:
            flags.append(_flag(f"{field}-nonstandard-key", f"{field} read from tag '{sources[field]['key']}', not '{TAG_ALIASES[field][0]}' (AGENTS.md §3)."))
    for field in REQUIRED:
        if field not in values:
            flags.append(_flag(f"{field}-unknown", f"No {field} tag on the resource group or its resources."))
    return values, sources, flags


def adopted_entries(engine: Engine, all_units: list[_units.UnitFile] | None = None) -> list[dict]:
    """One entry per resource-group unit under workloads/ that no request generated."""
    all_units = engine.units() if all_units is None else all_units
    rg_index = _units.resource_group_tags(all_units)
    out = []
    for u in all_units:
        if not u.path.startswith("workloads/") or u.unit.get("scope") != "resourceGroup" or u.generated:
            continue
        rg = u.unit.get("resourceGroup") or u.path.rsplit("/", 1)[-1]
        key = ((u.unit.get("subscriptionId") or "").lower(), rg.lower())
        values, sources, flags = _seed_tags(rg_index.get(key), key in rg_index, u)
        known = [f for f in REQUIRED if f in values]
        stage = u.unit.get("stage")
        jobs = [_job(j, src, [{"unit": u.path, "resourceGroup": rg, "stage": stage}]) for j, src in _rendered_jobs(engine, u.path)]
        out.append({
            "name": u.unit.get("name", u.path),
            "source": "adopted",
            "domain": u.path.split("/")[1],
            "lifecycle": "production",
            "goldenPath": False,
            "owner": values.get("owner"),
            "costCenter": values.get("costCenter"),
            "application": values.get("application"),
            "environment": values.get("environment"),
            "tagStatus": "complete" if len(known) == len(REQUIRED) else "partial" if known else "missing",
            "tagSources": sources,
            "flags": flags,
            "components": [],
            "provides": [],
            "consumes": [],
            "resources": [{
                "unit": u.path,
                "resourceGroup": rg,
                "subscriptionId": u.unit.get("subscriptionId"),
                "stage": u.unit.get("stage"),
                "mode": u.unit.get("mode"),
                "status": u.unit.get("status", "active"),
                "resourceCount": len(u.resources),
            }],
            "jobs": jobs,
        })
    return out


def registered_jobs(entries: list[dict]) -> list[dict]:
    """Every registered job, with the entry and domain it belongs to."""
    return [{**j, "domain": e.get("domain"), "entry": e.get("name")} for e in entries for j in e.get("jobs") or []]


# ------------------------------------------------------- find_existing (R7)

# Tier suffixes stripped when comparing names; stg is still in older units.
_TIERS = ("dev", "qa", "uat", "prod", "stg", "test", "sbx")
_APP_TYPES = ("microsoft.app/containerapps", "microsoft.app/jobs")
_APP_NAME = re.compile(r"appName: '([^']+)'")
# Shorter stems match too much to be worth a warning.
MIN_STEM = 4


def stem(name) -> str:
    """A name with its rg-/ca-/job- prefix and tier suffix gone, alphanumerics
    only: rg-pdf-extractor-dev, ca-pdf-extractor-dev and PDF Extractor all
    stem to pdfextractor."""
    if not isinstance(name, str):
        return ""
    s = name.strip().lower()
    s = re.sub(r"^(rg|ca|job)[-_]", "", s)
    s = re.sub(r"[-_](" + "|".join(_TIERS) + r")$", "", s)
    return re.sub(r"[^a-z0-9]", "", s)


def _names_of(entry: dict, units: dict) -> dict[str, list[str]]:
    """stem -> what in the entry has that name."""
    out: dict[str, list[str]] = {}

    def add(value, what):
        st = stem(value)
        if len(st) >= MIN_STEM:
            out.setdefault(st, []).append(what)

    if entry["source"] == "request":
        add(entry["name"], f"workload '{entry['name']}'")
        add(entry.get("applicationName"), f"applicationName '{entry.get('applicationName')}'")
        for c in entry.get("components", []):
            add(c["name"], f"component '{c['name']}'")
    else:
        add(entry.get("application"), f"Application tag '{entry.get('application')}'")
    for r in entry.get("resources", []):
        if r.get("resourceGroup"):
            add(r["resourceGroup"], f"resource group '{r['resourceGroup']}'")
        unit = units.get(r.get("unit"))
        if unit is None or entry["source"] == "request":
            continue
        for res in unit.resources:
            if res.type.lower() in _APP_TYPES and res.name:
                add(res.name, f"Container App '{res.name}'")
        if unit.unit.get("mode") == "managed":
            param = unit.folder / "main.bicepparam"
            text = (unit.bicep or "") + (param.read_text(errors="replace") if param.is_file() else "")
            for name in sorted({unit.params.get("appName"), *_APP_NAME.findall(text)} - {None}):
                add(name, f"app '{name}'")
    return out


def _where(entry: dict) -> str:
    return entry.get("request") or ", ".join(r["unit"] for r in entry.get("resources", []) if r.get("unit"))


def find_existing(engine: Engine, request: dict | None = None, name: str | None = None,
                  domain: str | None = None, registry: dict | None = None) -> list[dict]:
    """Registry entries a request (or a bare name) may duplicate. Advice only
    (D-DUP: warn, never refuse): names are compared by stem(), so a match is
    a question for a person, not proof.

    For a request: its workload, applicationName, components and the resource
    groups it would create, against every entry's names (workload,
    applicationName, components, Application tag, resource groups, Container
    Apps and managed units' appNames); the resource groups it would create;
    its githubRepo against other requests'; what it provides against what
    others provide. One reason per name asked, per entry. The request's own file, at
    workload-requests/<domain>/<workload>.json, isn't a duplicate of itself."""
    registry = project(engine) if registry is None else registry
    units = {u.path: u for u in engine.units()}
    asked: list[tuple[str, str]] = []
    repo, provides, own, rgs = None, set(), None, set()
    if isinstance(request, dict):
        workload = request.get("workload") if isinstance(request.get("workload"), str) else None
        if workload:
            asked.append((workload, f"workload '{workload}'"))
            envs = request.get("environments") if isinstance(request.get("environments"), list) else []
            rgs = {f"rg-{workload}-{e}".lower() for e in envs if isinstance(e, str)}
            if domain:
                own = f"workload-requests/{domain}/{workload}.json"
        if isinstance(request.get("applicationName"), str):
            asked.append((request["applicationName"], f"applicationName '{request['applicationName']}'"))
        comps = request.get("components") if isinstance(request.get("components"), list) else []
        asked += [(c["name"], f"component '{c['name']}'") for c in comps if isinstance(c, dict) and isinstance(c.get("name"), str)]
        repo = request.get("githubRepo") if isinstance(request.get("githubRepo"), str) else None
        if workload and all(isinstance(c, dict) and "name" in c for c in comps):
            provides = {(p["kind"], p["name"]) for p in section_projection(engine, request)[0]}
    if name:
        asked.append((name, f"'{name}'"))

    found = []
    for e in registry["entries"]:
        if own and e.get("request") == own:
            continue
        reasons = [f"would create resource group '{r['resourceGroup']}', which this already has"
                   for r in e.get("resources", []) if (r.get("resourceGroup") or "").lower() in rgs]
        theirs = _names_of(e, units)
        for value, what in asked:
            st = stem(value)
            if len(st) >= MIN_STEM and st in theirs:
                reasons.append(f"{what} looks like its {theirs[st][0]}")
        if repo and e["source"] == "request" and isinstance(e.get("githubRepo"), str) and e["githubRepo"].lower() == repo.lower():
            reasons.append(f"same githubRepo '{repo}'")
        for p in e.get("provides", []):
            if (p["kind"], p["name"]) in provides:
                reasons.append(f"also provides {p['kind']} '{p['name']}'")
        if reasons:
            found.append({
                "name": e["name"],
                "source": e["source"],
                "domain": e["domain"],
                "owner": e.get("owner"),
                "where": _where(e),
                "matches": reasons,
            })
    return found


# ------------------------------------------------------------- projection


def project(engine: Engine) -> dict:
    """The whole registry: request entries, then the adopted seed, with a summary."""
    requests = [request_entry(engine, p) for p in engine.requests()]
    adopted = adopted_entries(engine)
    entries = requests + adopted
    _link_providers(entries)
    flags = Counter(f["code"] for e in adopted for f in e["flags"])
    jobs = registered_jobs(entries)
    return {
        "summary": {
            "requests": len(requests),
            "adopted": len(adopted),
            "jobs": len(jobs),
            "jobTriggers": dict(sorted(Counter(j["trigger"] for j in jobs).items())),
            "adoptedTagStatus": dict(sorted(Counter(e["tagStatus"] for e in adopted).items())),
            "adoptedFlagged": sum(1 for e in adopted if e["flags"]),
            "flags": dict(sorted(flags.items())),
        },
        "entries": entries,
        "jobs": jobs,
    }


def main(argv: list[str]) -> int:
    root, workload, source, summary = None, None, None, False
    args = iter(argv)
    for a in args:
        if a == "--root":
            root = next(args, "")
        elif a == "--workload":
            workload = next(args, "")
        elif a == "--source":
            source = next(args, "")
            if source not in ("request", "adopted"):
                print("::error::--source is request or adopted.", file=sys.stderr)
                return 1
        elif a == "--summary":
            summary = True
        else:
            print(f"::error::Unknown argument: {a}", file=sys.stderr)
            return 1
    engine = Engine(root or Path(__file__).resolve().parents[2])
    registry = project(engine)
    entries = registry["entries"]
    if source:
        entries = [e for e in entries if e["source"] == source]
    if workload:
        entries = [e for e in entries if e["name"] == workload]
        if not entries:
            print(f"::error::No registry entry named '{workload}'.", file=sys.stderr)
            return 1
    sys.stdout.write(_dumps({"summary": registry["summary"]} if summary else {**registry, "entries": entries}))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
