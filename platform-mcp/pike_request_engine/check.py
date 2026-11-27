"""check_request on the request engine (implementation plan F6, M12).

Checks a workload request in the request-file shape, the same JSON as
workload-requests/<domain>/<workload>.json, with the engine's own schema and
rules, so the MCP server and CI can't disagree. A ready result carries the
request file and the units it renders. No MCP here: pike_platform_mcp wraps it.
The tier policy (G4, tiers.py) answers out_of_scope: a prod request needing
more than a shared resource delivers, and a creation-only setting that would
change against the committed request.

  check(engine, request, domain, edit=None, only=None, escalation=...)

Rules are pinned with this package (RULES_VERSION, on every result). Data,
the request schema, domains/ and capabilities/, is read from the engine's
checkout, which should be main; data_source() says whether it is.
"""

from __future__ import annotations

import copy
import json
import subprocess
from importlib import metadata

from jsonschema import Draft202012Validator

from . import (
    DATABASE, NotRenderable, _dumps, _schema_findings, components, messaging_access, messaging_entities, messaging_grants,
    archive_container, storage_access, storage_containers, storage_grants,
)
from . import registry as _registry
from . import tiers as _tiers

PACKAGE = "pike-platform-mcp"
REQUEST_SCHEMA_REF = "../request.schema.json"
# The data files the rules read. data_source() compares them with main.
DATA_PATHS = ("domains", "capabilities", "workload-requests/request.schema.json")
ESCALATION = "docs/capability-intake.md"
# Non-prod units the deploy identity may deploy (ADR-0008 §6).
GRANTED = "ci/units/granted-nonprod-units.txt"
GRANTED_PROD = "ci/units/granted-prod-units.txt"
# Joel, 2026-11-06: dropping messaging detaches (every unit is detachAll);
# real removal waits for the gate to see stack deletes (GAPS).
DETACH = (
    "messaging: removing a queue, topic, subscription or a component's send or listen from this request later "
    "only stops managing it. It stays in Azure, with its messages and its access, until the cloud team removes it."
)

# Plan S-3: the same rule for storage. Every unit is detachAll, so a dropped
# container keeps its blobs and its role assignments.
STORAGE_DETACH = (
    "storage: removing a container or a component's read or readwrite from this request later only stops "
    "managing it. It stays in Azure, with its blobs and its access, until the cloud team removes it."
)

# Plan C2: an archive container is detached the same way; its blobs still
# go when the account's lifecycle deletes them.
ARCHIVE_DETACH = (
    "archive: the container is named after the workload and every component reads and writes it. Payloads are "
    "tiered to cool and cold and deleted by age by the archive account's lifecycle, not by the app. Removing "
    "archive from this request later only stops managing the container: it stays in Azure, and its blobs until "
    "the lifecycle deletes them."
)

# Plan P3 (D1, 2026-11-10): who administers a request's database, and that
# removing it detaches the server like everything else in a detachAll unit.
DATABASE_ADMIN = (
    "database: each environment's server gets an Entra admin of its own, id-migrate-<component>-<env>, which "
    "trusts only the app repo's `migrate` GitHub environment. Schema changes and database roles run from there; "
    "the app's deploy and runtime identities never hold server admin, and no person does. Removing the database "
    "from this request later only stops managing the server: it stays in Azure, with its data, until the cloud "
    "team removes it."
)


def _rules_version() -> str:
    try:
        return metadata.version(PACKAGE)
    except metadata.PackageNotFoundError:
        return "unknown"


RULES_VERSION = _rules_version()

# Questions for the request's required sections. Anything else asks with the
# schema's own description.
QUESTIONS = {
    "workload": "What short name should this workload use in resource names (lowercase, e.g. 'crewboard')?",
    "applicationName": "What is the application's display name (used for the Application tag)?",
    "owner": "Which team owns this? Give a team name, not a person (e.g. 'field-services-team').",
    "costCenter": "Which cost center should this be charged to (e.g. CC-FIELDSERVICES)?",
    "environments": "Which environments do you need: dev, qa, uat, prod (one or more)?",
    "githubRepo": "Which GitHub repo holds the app's code (the repo name in PikeElectric)? Its deploy identity trusts that repo only.",
    "secretsOfficers": "Which Entra group may manage this app's Key Vault secrets? A group, not a person.",
    "name": "What short name should this component use (lowercase, unique in the request)?",
    "archetype": "What kind of app is it: api-service, worker, container-apps-job or static-frontend?",
    "justification": (
        "Why does this workload need more than zonal resilience in prod? It goes in the PR as the record of the "
        "cost decision, which the cloud team approves (D-RTO)."
    ),
}

NEXT_STEP = {
    "ready": (
        "Everything needed is here. 'file' is the request to commit at its path. Then fill in the IDs with "
        "`bash ci/units/generate-from-request.sh --resolve <path>`, generate with `--all` (the units, and for "
        "non-prod their grant instances and granted-list lines), and open a PR with all of it; CI's checks decide "
        "whether it merges."
    ),
    "needs_info": (
        "Ask the requester the questions in 'missing' and fix 'problems', then check again with the same "
        "'request' (or replace one section with 'edit'). Don't guess values."
    ),
    "blocked": (
        "The request is valid, but the domain lacks platform pieces it depends on. That's cloud-team setup; "
        "tell the requester and point them at the escalation route."
    ),
    "out_of_scope": (
        "Part of this isn't self-service. Say so plainly, explain each 'out_of_scope' reason, and give the "
        "escalation route. The supported parts can still go ahead as a separate request."
    ),
}


def sections(engine) -> list[str]:
    """The request's top-level sections, the unit an edit replaces."""
    return [k for k in engine.request_schema()["properties"] if k != "$schema"]


def apply_edit(engine, request: dict, edit) -> tuple[dict, list[dict]]:
    """request with one section replaced wholesale (never merged). A value of
    None removes the section."""
    names = sections(engine)
    if not isinstance(edit, dict) or "section" not in edit or "value" not in edit:
        return request, [{"field": "edit", "problem": "An edit is {\"section\": <name>, \"value\": <the whole new section>}."}]
    if edit["section"] not in names:
        return request, [{"field": "edit.section", "problem": f"'{edit['section']}' isn't a request section. Sections: {', '.join(names)}."}]
    edited = {k: v for k, v in request.items() if k != edit["section"]}
    if edit["value"] is not None:
        edited[edit["section"]] = copy.deepcopy(edit["value"])
    return edited, []


def _field(path: str) -> str:
    """request.components[0].archetype -> components[0].archetype"""
    return path.removeprefix("request").lstrip(".")


def _question(engine, field: str) -> str:
    leaf = field.rsplit(".", 1)[-1]
    if leaf in QUESTIONS:
        return QUESTIONS[leaf]
    prop = engine.request_schema()["properties"].get(leaf, {})
    return prop.get("description", f"What should {field} be?")


def data_source(root) -> dict:
    """Which commit the data came from and whether it's main's data."""

    def git(*args: str) -> subprocess.CompletedProcess:
        return subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True, timeout=30)

    try:
        head = git("rev-parse", "HEAD")
        main = git("rev-parse", "origin/main")
        if head.returncode or main.returncode:
            return {"available": False, "reason": "Not a git checkout with origin/main; data is read from the files as they are."}
        same = git("diff", "--quiet", "origin/main", "--", *DATA_PATHS).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return {"available": False, "reason": "git isn't available; data is read from the files as they are."}
    return {"available": True, "commit": head.stdout.strip(), "main": main.stdout.strip(), "matchesMain": same}


def _granted(engine, path: str = GRANTED) -> set[str]:
    try:
        lines = (engine.root / path).read_text().splitlines()
    except OSError:
        return set()
    return {l.strip() for l in lines if l.strip() and not l.startswith("#")}


def _plan(engine, req: dict, domain: str) -> list[dict]:
    dom = engine.domain(domain)
    comps = components(req)
    granted = _granted(engine)
    granted_prod = _granted(engine, GRANTED_PROD)
    plan = []
    for env in req["environments"]:
        t = dom["tiers"][env]
        entry = {
            "environment": env,
            "resource": "container-app",
            "unit": engine.unit_path(req, domain, env),
            "resourceGroup": f"rg-{req['workload']}-{env}",
            "module": "modules/app-platform-stack (Key Vault + OIDC deploy identity) and golden-paths/build-deploy",
            "components": comps,
            "platformSupplies": {
                "containerAppsEnvironment": [f"{t['containerAppsEnvironmentName']} ({t['containerAppsEnvironmentResourceGroupName']})"],
                "containerRegistry": [f"{t['sharedAcrName']} ({t['sharedAcrResourceGroupName']})"],
                "logAnalyticsWorkspace": [t["logAnalyticsWorkspaceId"]],
            },
        }
        if t["stage"] == "nonprod":
            entry["granted"] = f"{domain}-nonprod-rg-{req['workload']}-{env}" in granted
            if not entry["granted"]:
                # The engine renders the grant instance into the PR when the
                # domain and tier have an onboarding block (O1); otherwise the
                # cloud team still onboards the unit by hand.
                entry["onboarding"] = "in-request" if dom.get("onboarding") and t.get("onboarding") else "cloud-team"
        elif t["stage"] == "prod":
            # deploy-prod.yml deploys only units on granted-prod-units.txt. The
            # engine renders the grant into the PR when the tier has a
            # prodGrant block; either way a cloud team lead applies it by hand.
            entry["granted"] = engine.unit_name(req, domain, env) in granted_prod
            if not entry["granted"]:
                entry["onboarding"] = "prod-grant-by-hand" if dom.get("onboarding") and t.get("prodGrant") else "cloud-team"
            kv = t.get("keyVault")
            if kv:
                entry["platformSupplies"]["keyVaultPrivateEndpoint"] = [kv["privateEndpointSubnetId"], kv["privateDnsZoneId"]]
            if t.get("secretsOfficers"):
                entry["platformSupplies"]["secretsOfficers"] = [o["name"] for o in t["secretsOfficers"]]
        msg = req.get("messaging")
        if msg:
            sb = t["serviceBus"]
            entry["platformSupplies"]["serviceBusNamespace"] = [f"{sb['namespaceName']} ({sb['resourceGroupName']})"]
            entry["messaging"] = {
                "entities": [{"name": n, "type": k} for n, k in messaging_entities(msg)],
                "grants": {c["name"]: messaging_grants(msg, c["name"]) for c in comps},
            }
        st = engine.storage_settings(req, dom, env)
        if st:
            profile, settings = st
            account = t["storage"]
            entry["platformSupplies"]["storageAccount"] = [f"{account['accountName']} ({account['resourceGroupName']})"]
            entry["platformSupplies"]["storageProfile"] = [f"{profile} ({', '.join(f'{k} {v}' for k, v in settings.items())})"]
            entry["storage"] = {
                "account": account["accountName"],
                "profile": profile,
                "containers": storage_containers(req["storage"]),
                "grants": {c["name"]: storage_grants(req["storage"], c["name"]) for c in comps},
            }
        ar = engine.archive_settings(req, dom, env)
        if ar:
            profile, retention = ar
            account = t["archive"]
            entry["platformSupplies"]["archiveAccount"] = [f"{account['accountName']} ({account['resourceGroupName']})"]
            entry["archive"] = {
                "account": account["accountName"],
                "profile": profile,
                "retention": retention,
                "container": archive_container(req),
                "grants": {c["name"]: [{"container": archive_container(req), "access": "readwrite"}] for c in comps},
            }
        db = engine.database_settings(req, dom, env)
        if db:
            profile, settings = db
            pg, comp = t["postgres"], comps[0]["name"]
            entry["platformSupplies"]["postgresSubnet"] = [pg["delegatedSubnetId"]]
            entry["platformSupplies"]["privateDnsZone"] = [pg["privateDnsZoneId"]]
            entry["platformSupplies"]["databaseProfile"] = [f"{profile} ({', '.join(f'{k} {v}' for k, v in settings.items())})"]
            entry["database"] = {
                "engine": DATABASE,
                "profile": profile,
                "server": f"psql-{comp}-{env}-eastus2-001",
                "database": f"{comp}-db",
                "admin": f"id-migrate-{comp}-{env}",
                "migrateEnvironment": None if t["stage"] == "prod" else "migrate",
            }
        plan.append(entry)
    return plan


def _committed(engine, req: dict, domain: str) -> dict | None:
    """The committed request this one would replace, if there is one."""
    path = engine.root / "workload-requests" / domain / f"{req.get('workload')}.json"
    try:
        committed = json.loads(path.read_text())
    except (OSError, ValueError):
        return None
    return committed if isinstance(committed, dict) else None


def _dropped_storage(engine, req: dict, domain: str) -> list[str]:
    """Storage the committed request has and this one doesn't: each will be
    detached, not deleted."""
    committed = _committed(engine, req, domain) or {}
    before = committed.get("storage")
    if not isinstance(before, dict):
        return []
    after = req.get("storage") if isinstance(req.get("storage"), dict) else {}
    gone = [f'container "{n}"' for n in storage_containers(before) if n not in set(storage_containers(after))]
    gone += [f'{w}: "{c}"' for w, c in storage_access(before) if (w, c) not in set(storage_access(after))]
    return gone


def _dropped(engine, req: dict, domain: str) -> list[str]:
    """Messaging the committed request has and this one doesn't: each will be
    detached, not deleted."""
    committed = _committed(engine, req, domain)
    before = committed.get("messaging") if committed else None
    if not isinstance(before, dict):
        return []
    after = req.get("messaging") if isinstance(req.get("messaging"), dict) else {}

    def subs(msg):
        return {f'{t.get("name")}/{x.get("name")}' for t in msg.get("topics") or [] for x in t.get("subscriptions") or []}

    gone = [f'{k} "{n}"' for n, k in messaging_entities(before) if (n, k) not in set(messaging_entities(after))]
    gone += [f'subscription "{x}"' for x in sorted(subs(before) - subs(after))]
    gone += [f'{w}: "{c}"' for w, c in messaging_access(before) if (w, c) not in set(messaging_access(after))]
    return gone


def _creation_only(engine, req: dict, domain: str) -> list[str]:
    """The creation-only guard (G4) on this request against the committed one."""
    rel = f"workload-requests/{domain}/{req['workload']}.json"
    before = _tiers.snapshot(engine.root)
    return _tiers.guard(before, before.with_request(rel, req))


def status_of(result: dict) -> str:
    if result["out_of_scope"]:
        return "out_of_scope"
    if result["blocked"]:
        return "blocked"
    if result["missing"] or result["problems"]:
        return "needs_info"
    return "ready"


def check(engine, request, domain: str | None, edit=None, only: list[str] | None = None, escalation: str = ESCALATION) -> dict:
    """Is a request-file-shaped request ready, missing information, blocked on
    the platform, or out of scope?

    domain is the request's folder (workload-requests/<domain>/); it isn't in
    the file. edit replaces one section of request first. only limits the
    check to those sections, for a caller asking about part of a request:
    then there's no topology check, plan or file. escalation is where
    out-of-scope answers send people."""
    result = {
        "rulesVersion": RULES_VERSION,
        "status": "",
        "missing": [],
        "problems": [],
        "out_of_scope": [],
        "blocked": [],
        "warnings": [],
        "plan": [],
    }
    if not isinstance(request, dict):
        result["problems"].append({"field": "request", "problem": "The request must be a JSON object in the request-file shape."})
        request = {}
    if edit is not None:
        request, edit_problems = apply_edit(engine, request, edit)
        result["problems"] += edit_problems
    result["request"] = request

    known = sorted(p.name for p in (engine.root / "workloads").iterdir() if p.is_dir() and not p.name.startswith("."))
    if not domain:
        result["missing"].append({"field": "domain", "question": f"Which domain does this belong to? Existing domains: {', '.join(known)}."})
    elif domain not in known:
        result["out_of_scope"].append({
            "item": f"domain '{domain}'",
            "reason": "This domain doesn't exist in pike-platform. Setting up a new domain (its subscription, network, registry and Container Apps environments) is cloud-team work.",
            "escalation": escalation,
        })
        domain = None

    if only is not None:
        schema = engine.request_schema()
        sub = {
            **schema,
            "properties": {k: schema["properties"][k] for k in only},
            "required": [r for r in schema["required"] if r in only],
        }
        found = _schema_findings(Draft202012Validator(sub), {k: v for k, v in request.items() if k in only}, "request")
    elif domain:
        found = engine.findings(request, domain)
    else:
        # No domain to check topology against: the schema alone.
        found = _schema_findings(engine.request_validator, request, "request")

    unresolved = False
    seen = set()
    for kind, path, message in found:
        field = _field(path)
        if kind == "required":
            if field not in seen:
                seen.add(field)
                result["missing"].append({"field": field, "question": _question(engine, field)})
        elif kind == "unresolved":
            unresolved = True
        elif kind == "topology":
            result["blocked"].append({"item": field or "domain", "reason": message})
        elif kind == "refused":
            result["out_of_scope"].append({"item": field, "reason": message, "escalation": escalation})
        else:
            leaf = field.rsplit(".", 1)[-1]
            hint = engine.request_schema()["properties"].get(leaf, {}).get("description") if kind == "schema" else None
            result["problems"].append({"field": field or "request", "problem": f"{message}. {hint}" if hint else message})

    envs = request.get("environments") if isinstance(request.get("environments"), list) else []
    if "prod" in envs and isinstance(request.get("developers"), dict):
        result["warnings"].append(
            "developers: the group gets standing read in dev, qa and uat only. Prod has no standing access for "
            "app teams; nothing is granted there."
        )
    if "prod" in envs:
        result["warnings"].append(
            "prod: the request's PR needs cloud-team review (G2 is non-prod only). After it merges, a cloud team "
            "lead applies the prod unit's rendered grant by hand, the app repo gets a `prod` GitHub environment, "
            "and deploy-prod.yml deploys the unit from a prod/ tag after the `prod` environment's approval "
            "(docs/runbooks/deploy-to-prod.md). Nothing in prod is deployed by hand."
        )
        if "prod" not in request:
            result["warnings"].append(
                f"prod: no resilience stated, so it gets {_tiers.DEFAULT}, the prod default. Ask the requester whether "
                "that's enough: its domain's business owner states the RTO and RPO it needs after a regional outage (D-RTO)."
            )
    if domain and only is None and isinstance(request.get("workload"), str):
        for refusal in _creation_only(engine, request, domain):
            result["out_of_scope"].append({"item": "creation-only setting", "reason": refusal, "escalation": escalation})

    # D-DUP: something like this may already exist. Warn, never refuse.
    existing = _registry.find_existing(engine, request, domain=domain)
    if existing:
        result["existing"] = existing
        named = "; ".join(f"{x['name']} ({x['where']}, owner {x['owner'] or 'unknown'})" for x in existing[:5])
        more = f" and {len(existing) - 5} more" if len(existing) > 5 else ""
        result["warnings"].append(
            f"Possible duplicate of what's already registered: {named}{more}. 'existing' says why. Ask the "
            "requester whether it's the same thing; if it is, change or reuse that one instead. This doesn't "
            "block the request."
        )
    if isinstance(request.get("messaging"), dict):
        result["warnings"].append(DETACH)
    if isinstance(request.get("storage"), dict):
        result["warnings"].append(STORAGE_DETACH)
    if isinstance(request.get("archive"), dict):
        result["warnings"].append(ARCHIVE_DETACH)
    if isinstance(request.get("database"), dict):
        result["warnings"].append(DATABASE_ADMIN)
    if domain and isinstance(request, dict):
        gone = _dropped(engine, request, domain)
        if gone:
            result["warnings"].append(
                "messaging: compared with the committed request, this drops "
                + "; ".join(gone)
                + ". Each is detached, not deleted: it stays in Azure with its access. Ask the cloud team to remove it."
            )
        gone = _dropped_storage(engine, request, domain)
        if gone:
            result["warnings"].append(
                "storage: compared with the committed request, this drops "
                + "; ".join(gone)
                + ". Each is detached, not deleted: it stays in Azure with its blobs and access. Ask the cloud team to remove it."
            )

    result["status"] = status_of(result)
    if only is None and domain and result["status"] == "ready":
        _ready(engine, request, domain, unresolved, result)
    result["next_step"] = NEXT_STEP[result["status"]]
    result["note"] = "This check advises. CI runs the same engine and decides."
    result["data"] = data_source(engine.root)
    return result


def _ready(engine, req: dict, domain: str, unresolved: bool, result: dict) -> None:
    """Fold render into a ready result: the plan, the file and its units."""
    rel = f"workload-requests/{domain}/{req['workload']}.json"
    try:
        engine.renderable_components(req)
    except NotRenderable as e:
        result["blocked"].append({"item": "components", "reason": str(e)})
        result["status"] = "blocked"
        return
    result["plan"] = _plan(engine, req, domain)
    rendered = [p["resourceGroup"] for p in result["plan"] if p.get("onboarding") == "in-request"]
    if rendered:
        result["warnings"].append(
            f"This request also onboards {', '.join(rendered)}: the PR carries each resource group and the "
            "pipeline's deploy access on it, rendered by the engine (modules/iac-deploy-workloads-nonprod-rg-grant), "
            "so merging needs one cloud-engineers approval (merge policy: nonprod-onboarding). On merge, deploy-units "
            "creates the group and its grants, then deploys the unit. Tell the requester before they open the PR."
        )
    waiting = [p["resourceGroup"] for p in result["plan"] if p.get("onboarding") == "cloud-team"]
    if waiting:
        result["warnings"].append(
            f"First deploy needs cloud-team onboarding for {', '.join(waiting)}: the cloud team creates each resource "
            "group and grants the pipeline its deploy access (modules/iac-deploy-workloads-nonprod-rg-grant). Until "
            "then the PR's what-if can't preview it and deploy-units skips it. Tell the requester before they open the PR."
        )
    result["file"] = {"path": rel, "content": _dumps({"$schema": REQUEST_SCHEMA_REF, **{k: v for k, v in req.items() if k != "$schema"}})}
    if unresolved:
        result["units"] = [{"path": engine.unit_path(req, domain, env)} for env in req["environments"]]
        result["unitsNote"] = "IDs aren't filled in yet, so only the unit paths are shown. --resolve fills them; then --all writes these units."
    else:
        result["units"] = [
            {"path": u.path, "files": u.files, "onboarding": u.onboarding} for u in engine.render_request(req, domain, rel)
        ]
