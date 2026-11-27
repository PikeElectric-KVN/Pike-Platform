"""The old check_request shape, accepted for one release (implementation plan F6).

Before F6, check_request took {domain, workloadName, environments,
applicationName, owner, costCenter, githubRepo, resources: [{type, ...}]}.
ops-request-assistant's live form still sends it. adapt() maps it onto the
request-file shape, check() runs the engine on that and reports fields under
their old names, marked deprecated. Removed in REMOVED_IN.

Databases have no section in the request file yet, so old-shape database
resources are still checked here, against the capability folders' catalogs.
"""

from __future__ import annotations

from dataclasses import dataclass, field

from pike_request_engine.check import NEXT_STEP, RULES_VERSION, status_of
from pike_request_engine.check import check as engine_check

REMOVED_IN = "0.2.0"
# Keys only the old shape has. A request with "workload" is the new shape.
LEGACY_KEYS = {"domain", "workloadName", "environment", "resources"}
# Sections a database-only request still has to get right.
COMMON_SECTIONS = ["workload", "applicationName", "owner", "costCenter", "environments"]
GITHUB_ORG = "PikeElectric/"

ENGINE_ALIASES = {
    "sql": "sql-database",
    "azure-sql": "sql-database",
    "sql-database": "sql-database",
    "sqlserver": "sql-database",
    "postgres": "postgresql-flexible-server",
    "postgresql": "postgresql-flexible-server",
    "pg": "postgresql-flexible-server",
    "postgresql-flexible-server": "postgresql-flexible-server",
}


def is_legacy(request) -> bool:
    return isinstance(request, dict) and "workload" not in request and bool(LEGACY_KEYS & request.keys())


@dataclass
class Adapted:
    domain: str | None
    request: dict
    apps: list[tuple[int, str, dict]] = field(default_factory=list)
    databases: list[tuple[int, str, dict]] = field(default_factory=list)
    others: list[tuple[str, str, str]] = field(default_factory=list)
    # new field name -> old field name, for the answers
    fields: dict[str, str] = field(default_factory=dict)


def adapt(request: dict, classify, norm, archetypes: list[str]) -> Adapted:
    """The old shape mapped onto the request-file shape. classify(type) is
    rules._classify; norm is rules._norm."""
    req: dict = {}
    fields = {"workload": "workloadName"}
    if request.get("workloadName"):
        req["workload"] = request["workloadName"]
    for key in ("applicationName", "owner", "costCenter"):
        if request.get(key):
            req[key] = request[key]
    envs = request.get("environments") or ([request["environment"]] if request.get("environment") else [])
    if envs:
        req["environments"] = [norm(e) for e in envs]
    out = Adapted(domain=request.get("domain"), request=req, fields=fields)

    for i, res in enumerate(request.get("resources") or []):
        if isinstance(res, str):
            res = {"type": res}
        rtype = res.get("type", "")
        kind, canonical = classify(rtype)
        if kind != "supported":
            out.others.append((rtype, kind, canonical))
        elif canonical == "database":
            out.databases.append((i, rtype, res))
        elif canonical == "container-app":
            out.apps.append((i, rtype, res))

    if out.apps:
        repo = request.get("githubRepo")
        if repo:
            req["githubRepo"] = repo[len(GITHUB_ORG):] if repo.lower().startswith(GITHUB_ORG.lower()) else repo
        comps, officers = [], []
        for n, (i, rtype, res) in enumerate(out.apps):
            label = f"resources[{i}] ({rtype})"
            archetype = res.get("archetype")
            if archetype is None and norm(rtype) in archetypes:
                archetype = norm(rtype)
            comp = {}
            if req.get("workload"):
                comp["name"] = req["workload"] if len(out.apps) == 1 else f"{req['workload']}-{n + 1}"
            if archetype:
                comp["archetype"] = archetype
            comps.append(comp)
            fields[f"components[{n}].name"] = "workloadName"
            fields[f"components[{n}].archetype"] = f"{label}.archetype"
            fields[f"components[{n}]"] = label
            group = res.get("secretsOfficerGroup")
            if group and group not in [o["name"] for o in officers]:
                officers.append({"name": group})
            fields.setdefault("secretsOfficers", f"{label}.secretsOfficerGroup")
        req["components"] = comps
        if officers:
            req["secretsOfficers"] = officers
        fields["components"] = "resources"
    return out


def _old_field(fields: dict[str, str], new: str) -> str:
    """The old name of a new field, by its longest known prefix."""
    for key in sorted(fields, key=len, reverse=True):
        if new == key or new.startswith(key + ".") or new.startswith(key + "["):
            return fields[key] + new[len(key):]
    return new


def check(request: dict, edit, *, engine, caps: dict, catalog: dict, classify, norm, describe_domain, domain_has) -> dict:
    """check_request for the old shape: the engine on the mapped request, plus
    the database resources, with fields under their old names."""
    a = adapt(request, classify, norm, caps["supported"]["container-app"]["archetypes"])
    escalation = caps["escalation"]
    if a.apps:
        result = engine_check(engine, a.request, a.domain, escalation=escalation)
    else:
        # No app stack asked for, so no request file: only the shared sections.
        result = engine_check(engine, a.request, a.domain, only=COMMON_SECTIONS, escalation=escalation)
    for m in result["missing"]:
        m["field"] = _old_field(a.fields, m["field"])
    for p in result["problems"]:
        p["field"] = _old_field(a.fields, p["field"])
    if edit is not None:
        result["problems"].append({"field": "edit", "problem": "Edits need the request-file shape (a request with 'workload')."})
    if not request.get("resources"):
        result["missing"].append({"field": "resources", "question": "What do you need? Supported today: a database (SQL or PostgreSQL) and a container app."})

    for rtype, kind, canonical in a.others:
        if kind == "unsupported":
            reason = caps["unsupported"][canonical]["reason"]
        elif kind == "platform_only":
            reason = caps["platform_only"]["reason"]
        elif kind == "request_section":
            reason = (f"{canonical} is self-service, but only in the request-file shape: add a '{canonical}' "
                      "section to the workload request (workload-requests/<domain>/<workload>.json). The old shape can't express it.")
        else:
            reason = "This isn't in the platform catalog, so it isn't self-service."
        result["out_of_scope"].append({"item": rtype, "reason": reason, "escalation": escalation})

    if a.databases:
        topology = describe_domain(a.domain) if a.domain else None
        topology = topology if topology and topology["exists"] else None
        envs = a.request.get("environments", [])
        for i, rtype, res in a.databases:
            _database(result, f"resources[{i}] ({rtype})", rtype, res, envs, topology, catalog, norm, escalation, domain_has)

    result["status"] = status_of(result)
    if result["status"] != "ready":
        for key in ("file", "units", "unitsNote"):
            result.pop(key, None)
    result["next_step"] = NEXT_STEP[result["status"]]
    result["rulesVersion"] = RULES_VERSION
    result["deprecated"] = {
        "shape": "legacy",
        "removedIn": REMOVED_IN,
        "message": (
            "This request uses check_request's old field names (domain, workloadName, githubRepo with the org, "
            "resources[]). They're mapped onto the request-file shape for one release and stop working in "
            f"rules version {REMOVED_IN}. Send the request file's JSON as 'request' and the domain as 'domain'; "
            "'request' here shows the mapped form."
        ),
    }
    return result


def _database(result, label, rtype, res, envs, topology, catalog, norm, escalation, domain_has) -> None:
    """One old-shape database resource against the database capability folders."""
    ask = lambda f, q: result["missing"].append({"field": f, "question": q})
    problem = lambda f, p: result["problems"].append({"field": f, "problem": p})
    engine_in = res.get("engine") or (norm(rtype) if norm(rtype) in ENGINE_ALIASES else None)
    engine = ENGINE_ALIASES.get(norm(engine_in)) if engine_in else None
    if not engine_in:
        ask(f"{label}.engine", "Which database engine: Azure SQL Database or PostgreSQL Flexible Server?")
    elif not engine:
        result["out_of_scope"].append({"item": f"database engine '{engine_in}'", "reason": "Only sql-database and postgresql-flexible-server are in the approved catalog.", "escalation": escalation})
        return
    tier = res.get("tier")
    if engine and not tier:
        ask(f"{label}.tier", f"Which size? Options for {engine}: " + "; ".join(f"{k} ({v.get('description', '')})" for k, v in catalog[engine]["tiers"].items()))
    elif engine and tier not in catalog[engine]["tiers"]:
        problem(f"{label}.tier", f"'{tier}' isn't an approved tier for {engine}. Choose one of: {', '.join(catalog[engine]['tiers'])}.")
        tier = None
    if engine and tier:
        if tier.startswith("dev") and "prod" in envs:
            problem(f"{label}.tier", f"{tier} is dev/staging only ({catalog[engine]['tiers'][tier].get('description', '')}). Use a prod tier for prod.")
        if tier.startswith("prod") and any(e != "prod" for e in envs):
            result["warnings"].append(f"{engine}/{tier} in non-prod costs more than dev-small. Allowed, but check it's intended.")
    if not res.get("adminGroup"):
        ask(f"{label}.adminGroup", "Which Entra security group should administer the database? It must be a group, not a person (Entra-only auth, no SQL logins).")
    if res.get("nativeCredentialException"):
        result["out_of_scope"].append({"item": "nativeCredentialException", "reason": "Database passwords are an exception path (E17) that this assistant can't set up; the cloud team handles it.", "escalation": escalation})
    for e in envs:
        platform = {}
        if topology:
            platform = {
                "logAnalyticsWorkspace": domain_has(topology, e, "logAnalyticsWorkspace"),
                "virtualNetwork": domain_has(topology, e, "virtualNetwork"),
            }
            if not platform["virtualNetwork"]:
                band = "prod" if e == "prod" else "nonprod"
                result["blocked"].append({"item": f"database in {e}", "reason": f"{topology['domain']} has no virtual network for {e} (bands.{band}.virtualNetworks in domains/{topology['domain']}.json); the database needs private networking. The cloud team has to set it up first."})
        result["plan"].append({"environment": e, "resource": "database", "engine": engine, "tier": tier, "module": f"modules/{engine}" if engine else None, "platformSupplies": platform})
