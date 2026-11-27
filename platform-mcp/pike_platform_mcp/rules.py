"""Platform rules for the pike-platform MCP server.

Functions over a pike-platform checkout. No MCP: server.py is a thin
wrapper around this module, and the tests drive it directly. The only Azure
call is the optional, read-only live view (_graph), which tests replace.

Three questions:
  capabilities()            what can be requested, and what can't
  describe_domain(domain)   what already exists for a domain, per tier:
                            its resource groups (the repo's units) and its
                            platform pieces (domains/<domain>.json and
                            platform/<band>.json, plan F5), plus (live=True)
                            what Azure has that the repo doesn't
  check_request(request)    is a request ready, missing information,
                            blocked on the platform, or out of scope: the
                            request engine's check, plus the old shape for
                            one release (legacy.py)
"""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
from functools import lru_cache
from pathlib import Path

from pike_request_engine import Engine
from pike_request_engine import live as _live
from pike_request_engine import topology as _topology
from pike_request_engine.check import check, sections

from . import azure as _azure
from . import legacy

HERE = Path(__file__).resolve().parent
CAPABILITIES_FILE = HERE / "capabilities.json"

MODULE_RE = re.compile(r"(?:using|module\s+\w+)\s+'[^']*modules/([a-z0-9-]+)/main\.bicep'")

def platform_repo() -> Path:
    root = Path(os.environ.get("PIKE_PLATFORM_REPO", HERE.parent.parent)).expanduser()
    if not (root / "workloads").is_dir():
        raise FileNotFoundError(
            f"PIKE_PLATFORM_REPO={root} is not a pike-platform checkout (no workloads/ folder)."
        )
    return root


def _engine() -> Engine:
    return Engine(platform_repo())


@lru_cache(maxsize=1)
def _caps() -> dict:
    """capabilities.json plus what the capability folders say (F4): a folder
    that isn't supported yet is an unsupported entry, with its own reason."""
    caps = json.loads(CAPABILITIES_FILE.read_text())
    caps["unsupported"].update(_engine().offer()["not_supported"])
    return caps


def _db_catalog() -> dict:
    """The database engines and tiers, from capabilities/<engine>/catalog.json."""
    return _engine().database_catalog_v1()


def _norm(s: str) -> str:
    return re.sub(r"[\s_]+", "-", str(s).strip().lower())


# ---------------------------------------------------------------- capabilities


def capabilities() -> dict:
    caps = _caps()
    offer = _engine().offer()
    supported = {k: {kk: vv for kk, vv in v.items() if kk != "aliases"} for k, v in caps["supported"].items()}
    supported.update(offer["supported"])
    supported["database"]["engines"] = offer["families"].get("database", {})
    return {
        "supported": supported,
        "not_supported": {k: v["reason"] for k, v in caps["unsupported"].items()},
        "cloud_team_only": {
            "areas": sorted(k for k in caps["platform_only"]["aliases"]),
            "reason": caps["platform_only"]["reason"],
        },
        "environments": caps["environments"],
        "domains": list_domains(),
        "request_fields": request_fields(),
        "escalation": caps["escalation"],
    }


def request_fields() -> dict:
    """check_request's arguments: the domain, and the request file's sections
    as the request schema describes them."""
    engine = _engine()
    props = engine.request_schema()["properties"]
    return {
        "domain": "check_request's domain argument: an existing domain folder (see domains). Not part of the request file.",
        **{name: props[name].get("description", "") for name in sections(engine)},
    }


# -------------------------------------------------------------------- topology


def list_domains() -> list[str]:
    root = platform_repo() / "workloads"
    return sorted(p.name for p in root.iterdir() if p.is_dir() and not p.name.startswith("."))


def _resolve_domain(domain: str) -> str | None:
    wanted = _norm(domain)
    for d in list_domains():
        if wanted in (d, d.replace("-", "")) or wanted.replace("-", "") == d.replace("-", ""):
            return d
    return None


def _tier_of(rg: str) -> str:
    tokens = rg.lower().split("-")
    if "sandbox" in tokens:
        return "other"
    if "shared" in tokens:
        return "shared-prod" if "prod" in tokens else "shared"
    for t in ("dev", "qa", "uat", "prod"):
        if t in tokens:
            return t
    return "other"


def _modules(unit_dir: Path) -> list[str]:
    modules: set[str] = set()
    for f in sorted(unit_dir.glob("main.bicep*")):
        modules.update(MODULE_RE.findall(f.read_text(errors="replace")))
    return sorted(modules)


def _at(name: str, rg: str) -> list[str]:
    return [f"{name} ({rg})"]


def _workspace(resource_id: str) -> list[str]:
    ref = _topology.resource_id("", resource_id)
    return _at(ref.name, ref.resource_group) if ref.resource_group else [resource_id]


def _band_pieces(band: dict, shared: dict) -> dict:
    """One band's pieces: the domain's (domains/<domain>.json bands) and the
    ones every domain shares (platform/<band>.json)."""
    out: dict = {}
    if band.get("subscriptionId"):
        out["subscriptionId"] = band["subscriptionId"]
    if band.get("resourceGroupName"):
        out["resourceGroup"] = band["resourceGroupName"]
    if band.get("logAnalyticsWorkspaceId"):
        out["logAnalyticsWorkspace"] = _workspace(band["logAnalyticsWorkspaceId"])
    if band.get("virtualNetworks"):
        out["virtualNetwork"] = [x for v in band["virtualNetworks"] for x in _at(v["name"], v["resourceGroupName"])]
    if shared.get("hubVirtualNetwork"):
        hub = shared["hubVirtualNetwork"]
        out["hubVirtualNetwork"] = _at(hub["name"], hub["resourceGroupName"])
    if shared.get("privateDnsZones"):
        out["privateDnsZones"] = shared["privateDnsZones"]["resourceGroupName"]
    return out


def _tier_pieces(t: dict) -> dict:
    out = {
        "containerAppsEnvironment": _at(t["containerAppsEnvironmentName"], t["containerAppsEnvironmentResourceGroupName"]),
        "containerRegistry": _at(t["sharedAcrName"], t["sharedAcrResourceGroupName"]),
        "logAnalyticsWorkspace": _workspace(t["logAnalyticsWorkspaceId"]),
    }
    if t.get("serviceBus"):
        out["serviceBusNamespace"] = _at(t["serviceBus"]["namespaceName"], t["serviceBus"]["resourceGroupName"])
    return out


def describe_domain(domain: str, live: bool = False) -> dict:
    resolved = _resolve_domain(domain)
    if not resolved:
        return {
            "domain": domain,
            "exists": False,
            "message": "No such domain in pike-platform. Setting up a new domain is cloud-team work.",
            "known_domains": list_domains(),
        }
    root = platform_repo()
    tiers: dict[str, dict] = {}
    for unit_json in sorted((root / "workloads" / resolved).glob("*/*/unit.json")):
        unit = json.loads(unit_json.read_text())
        if unit.get("scope") != "resourceGroup":
            continue
        rg = unit.get("resourceGroup", unit_json.parent.name)
        entry = tiers.setdefault(_tier_of(rg), {"resourceGroups": []})
        entry["resourceGroups"].append(
            {
                "name": rg,
                "stage": unit.get("stage"),
                "mode": unit.get("mode"),
                "path": str(unit_json.parent.relative_to(root)),
                "modules": _modules(unit_json.parent),
            }
        )
    result = {"domain": resolved, "exists": True, "tiers": tiers}
    dom = _topology.domains(root).get(resolved)
    if dom is None:
        result["topology"] = None
        result["message"] = (
            f"No domains/{resolved}.json, so this domain's platform pieces aren't recorded and it can't take "
            "workload requests yet. Setting that up is cloud-team work."
        )
    else:
        shared = _topology.bands(root)
        result["topology"] = f"domains/{resolved}.json"
        result["requestableTiers"] = sorted(dom.get("tiers", {}))
        result["bands"] = {b: _band_pieces(v, shared.get(b, {})) for b, v in sorted(dom.get("bands", {}).items())}
        for name, t in dom.get("tiers", {}).items():
            tiers.setdefault(name, {"resourceGroups": []})["platform"] = {
                "subscriptionId": t["subscriptionId"],
                **_tier_pieces(t),
                **{k: v for k, v in result["bands"].get(t["stage"], {}).items() if k != "subscriptionId"},
            }
    if live:
        result["live"] = live_view(resolved)
    return result


# ------------------------------------------------------------ live tenant view

# Per resource group, at most this many drifted resources are listed by name;
# the count is always exact.
DRIFT_LIST_LIMIT = 25


def _graph(query: str, subscriptions: list[str]) -> list[dict]:
    """Run one read-only Azure Resource Graph query: as the caller's az login
    locally, as the platform's read-only identity when hosted (azure.py).

    The only Azure call this server makes. Tests replace it with a fake.
    """
    hosted = _azure.reader()
    return hosted(query, subscriptions) if hosted else _live.graph(query, subscriptions)


def _readable(subs: list[str]) -> tuple[list[str], list[str], str | None]:
    """Hosted: (readable, unreadable, reason if none is readable). The hosted
    identity reads only some subscriptions (D3); without this, everything in
    the rest would look missing. Locally every subscription counts as readable,
    as before."""
    hosted = _azure.reader()
    if not hosted:
        return subs, [], None
    try:
        ok = hosted.readable(subs)
    except RuntimeError as e:
        return [], subs, f"Resource Graph query failed: {e}"
    readable = [s for s in subs if s.lower() in ok]
    unreadable = [s for s in subs if s.lower() not in ok]
    return readable, unreadable, None if readable else _azure.UNREADABLE.format(what="these subscriptions")


def _who() -> str:
    return ("as the platform's read-only identity, which reads the Field Services and MDM subscriptions only"
            if _azure.reader() else "as your own Azure login, so it shows only what you can read")


def _live_unavailable() -> str | None:
    if _azure.reader():
        return None
    if not shutil.which("az"):
        return "The Azure CLI (az) isn't installed, so this shows the repo's view only."
    who = subprocess.run(["az", "account", "show", "-o", "none"], capture_output=True, text=True, timeout=30)
    if who.returncode != 0:
        return "You're not signed in to Azure (run `az login`), so this shows the repo's view only."
    return None


def _domain_units(domain: str) -> list[tuple[dict, Path]]:
    base = platform_repo() / "workloads" / domain
    return [(json.loads(p.read_text()), p.parent) for p in sorted(base.glob("*/*/unit.json"))]


def _managed_by(resource: dict) -> str | None:
    tags = {k.lower(): v for k, v in (resource.get("tags") or {}).items()}
    return tags.get("managedby")


def live_view(domain: str, graph=None) -> dict:
    """Compare what Azure has for a domain against the repo's units.

    Read-only, as the developer's own az login, so it only sees what they can
    read. Drift is reported so nobody builds on it; fixing it is cloud-team
    work (codify it in the unit, or remove it).
    """
    unreadable: list[str] = []
    if graph is None:
        reason = _live_unavailable()
        if reason:
            return {"available": False, "reason": reason}
        graph = _graph
        units = [(u, d) for u, d in _domain_units(domain) if u.get("subscriptionId")]
        readable, unreadable, reason = _readable(sorted({u["subscriptionId"] for u, _ in units}))
        if reason:
            return {"available": False, "reason": reason, "unreadableSubscriptions": unreadable}
        units = [(u, d) for u, d in units if u["subscriptionId"] in readable]
    else:
        units = [(u, d) for u, d in _domain_units(domain) if u.get("subscriptionId")]
    subs = sorted({u["subscriptionId"] for u, _ in units})
    if not subs:
        return {"available": False, "reason": "No unit in this domain names a subscription."}
    sub_list = ", ".join(f"'{s}'" for s in subs)
    try:
        rgs = graph(
            "resourcecontainers | where type =~ 'microsoft.resources/subscriptions/resourcegroups'"
            f" and subscriptionId in~ ({sub_list}) | project name, subscriptionId, managedBy",
            subs,
        )
        resources = graph(
            f"resources | where subscriptionId in~ ({sub_list}) | project name, type, resourceGroup, subscriptionId, tags",
            subs,
        )
    except (RuntimeError, subprocess.TimeoutExpired, json.JSONDecodeError) as e:
        return {"available": False, "reason": f"Resource Graph query failed: {e}"}

    unit_by_rg = {(u["subscriptionId"], u["resourceGroup"].lower()): d for u, d in units if u.get("resourceGroup")}
    # Resource groups Azure creates and owns (managedBy set), e.g. a Container
    # Apps environment's infrastructure RG, are nobody's drift.
    in_azure = {(r["subscriptionId"], r["name"].lower()) for r in rgs if not r.get("managedBy")}

    by_rg: dict[tuple[str, str], list[dict]] = {}
    for r in resources:
        by_rg.setdefault((r["subscriptionId"], r["resourceGroup"].lower()), []).append(r)

    groups: dict[str, dict] = {}
    for key, unit_dir in sorted(unit_by_rg.items(), key=lambda kv: kv[0][1]):
        if key not in in_azure:
            continue
        text = "\n".join(f.read_text(errors="replace") for f in unit_dir.glob("main.bicep*")).lower()
        found = by_rg.get(key, [])
        unnamed = [r for r in found if r["name"].lower().rsplit("/", 1)[-1] not in text]
        # Module-based units compute names, and apps deploy their own container
        # apps through build-deploy; both tag what they create with ManagedBy.
        tagged = [r for r in unnamed if _managed_by(r)]
        drift = [r for r in unnamed if not _managed_by(r)]
        entry = {"inAzure": len(found), "taggedAsIaC": len(tagged), "notInRepoCount": len(drift)}
        if drift:
            entry["notInRepo"] = [{"name": r["name"], "type": r["type"]} for r in drift[:DRIFT_LIST_LIMIT]]
        groups[key[1]] = entry

    slug = domain.replace("-", "")
    unmanaged = sorted(
        name for sub, name in in_azure if (sub, name) not in unit_by_rg and slug in name.replace("-", "")
    )
    missing = sorted(rg for (sub, rg) in unit_by_rg if (sub, rg) not in in_azure)
    drifted = sum(1 for g in groups.values() if g["notInRepoCount"])
    result = {
        "available": True,
        "subscriptions": subs,
        "resourceGroups": groups,
        "resourceGroupsWithoutUnit": unmanaged,
        "unitsNotFoundInAzure": missing,
        "summary": (
            f"{len(groups)} resource groups checked; {drifted} have resources that aren't in the repo or tagged as IaC-managed; "
            f"{len(unmanaged)} domain resource groups have no unit; {len(missing)} units weren't found in Azure."
        ),
        "note": (
            f"Read-only, {_who()}. "
            "taggedAsIaC counts resources not named in the unit but tagged ManagedBy (module-generated names, "
            "or an app's own build-deploy pipeline). "
            "Anything not in the repo is drift: don't build on it or copy it. Fixing drift is cloud-team work."
        ),
    }
    if unreadable:
        result["unreadableSubscriptions"] = unreadable
        result["note"] += " " + _azure.UNREADABLE.format(what=f"{len(unreadable)} of this domain's subscriptions")
    return result


def _domain_has(topology: dict, tier: str, key: str) -> list[str]:
    """Platform pieces for one tier, from the domain file (describe_domain's
    topology): the tier's own, else its band's, so a band with no requestable
    tier (prod, today) still answers."""
    own = topology["tiers"].get(tier, {}).get("platform", {}).get(key)
    if own:
        return own
    return topology.get("bands", {}).get("prod" if tier == "prod" else "nonprod", {}).get(key, [])


# ---------------------------------------------------------------- the checker


def _classify(rtype: str) -> tuple[str, str]:
    """Return (kind, canonical) where kind is supported|unsupported|platform_only|unknown."""
    caps = _caps()
    t = _norm(rtype)
    for name, spec in caps["supported"].items():
        if t == name or t in spec["aliases"]:
            return "supported", name
    for name, spec in caps["unsupported"].items():
        if t == name or t in spec["aliases"]:
            return "unsupported", name
    for area, aliases in caps["platform_only"]["aliases"].items():
        if t in aliases:
            return "platform_only", area
    # A supported capability folder with its own request section (messaging,
    # storage): self-service, but only in the request-file shape.
    for name, cap in _engine().capabilities.items():
        if cap.get("status") == "supported" and (t == name or t in (cap.get("aliases") or [])):
            return "request_section", name
    return "unknown", t


def check_request(request: dict, domain: str | None = None, edit: dict | None = None) -> dict:
    """The request engine's check (pike_request_engine.check) on a request in
    the request-file shape. The old shape still works for one release, marked
    deprecated (legacy.py)."""
    caps = _caps()
    if legacy.is_legacy(request):
        if request.get("domain"):
            request = {**request, "domain": _resolve_domain(request["domain"]) or request["domain"]}
        return legacy.check(
            request,
            edit,
            engine=_engine(),
            caps=caps,
            catalog=_db_catalog(),
            classify=_classify,
            norm=_norm,
            describe_domain=describe_domain,
            domain_has=_domain_has,
        )
    if domain:
        domain = _resolve_domain(domain) or domain
    return check(_engine(), request, domain, edit=edit, escalation=caps["escalation"])


def whats_running(domain: str | None = None, graph=None) -> dict:
    """What's running and who owns it: live Container Apps and jobs joined to
    the registry (pike_request_engine.live), as the caller's own az login
    (or, hosted, the platform's read-only identity: azure.py).

    Covers the subscriptions the repo's units name (one domain's, if given),
    so a live app is only reported as undeclared there; the nightly
    deploy-facts workflow covers everything the plan identity can read."""
    engine = _engine()
    if domain and not (engine.root / "workloads" / domain).is_dir():
        return {"available": False, "reason": f"No domain '{domain}' under workloads/."}
    subs = _live.subscriptions(engine, domain)
    unreadable: list[str] = []
    if graph is None:
        reason = _live_unavailable()
        if reason:
            return {"available": False, "reason": reason}
        graph = _graph
        subs, unreadable, reason = _readable(subs)
        if reason:
            return {"available": False, "reason": reason, "unreadableSubscriptions": unreadable}
    try:
        rows = graph(_live.QUERY, subs)
    except (RuntimeError, subprocess.TimeoutExpired, json.JSONDecodeError) as e:
        return {"available": False, "reason": f"Resource Graph query failed: {e}"}
    view = _live.view(engine, rows, domain)
    if unreadable:
        # Apps in subscriptions the identity can't read aren't missing, just unseen.
        hidden = {s.lower() for s in unreadable}
        view["declaredNotLive"] = [x for x in view["declaredNotLive"] if (x["subscriptionId"] or "").lower() not in hidden]
        view["summary"]["declaredNotLive"] = len(view["declaredNotLive"])
        view["unreadableSubscriptions"] = unreadable
        view["note"] = _azure.UNREADABLE.format(what=f"{len(unreadable)} of the subscriptions the repo names")
    return {"available": True, "subscriptions": subs, **view}
