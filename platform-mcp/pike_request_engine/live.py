"""Deploy facts: what's running, joined to the registry (implementation plan R6).

Pulled, not pushed: build-deploy records nothing. A read-only Resource Graph
query reads each Container App's and Container Apps job's deploy facts, and
they're joined to the registry projection (registry.py) by subscription,
resource group and name. Like the registry, nothing here is committed: the
nightly deploy-facts workflow publishes the result as an artifact, and the
MCP server's whats_running tool runs it as the caller's own az login.

The query is the export allowlist, as in ci/inventory/snapshot.sh: image
references, revision names, ingress FQDN, state and timestamps. Never the
container env, secrets or anything else under properties. Widening it is a
reviewed change to QUERY.

What's declared, per registry entry:
  - request: each Container Apps component (archetype api-service, worker,
    container-apps-job, or none stated) in each environment's resource group;
    build-deploy names the app after the component.
  - adopted: each Microsoft.App/containerApps and Microsoft.App/jobs resource
    in the unit's main.bicep, and for a hand-written managed unit (whose
    module doesn't create the app; the app's pipeline does) each appName in
    its main.bicepparam or main.bicep.
A declared name matches a live app named <name>, ca-<name>, <name>-<tier>,
ca-<name>-<tier> or job-<name>[-<tier>] in the same resource group: callers
choose build-deploy's app-name, and those are the names in use.

The interface:
  facts(rows)                 Resource Graph rows -> deploy facts
  declared(engine, registry)  what the registry says should be running
  join(declared, facts)       running / declaredNotLive / liveUndeclared
  view(engine, rows)          the whole thing, with a summary
  markdown(view)              "what's running and who owns it"

  graph(query, subscriptions)  one read-only Resource Graph query, every page

CLI:  python -m pike_request_engine.live [--root <repo>]
          (--facts <rows.json> | --azure [--management-group <id>] [--rows-out <file>])
          [--markdown <file> [--section declared-vs-live]] [--domain <domain>]
      python -m pike_request_engine.live --query
  --facts reads saved rows (`az graph query -o json` output or a list);
  --azure runs QUERY as the signed-in az login over everything it can read.
  --section declared-vs-live writes only that section (drift-detect, R9).
Stdout: JSON (or the KQL, with --query). Exit: 0 ok, 1 usage, input or query error.
"""

from __future__ import annotations

import json
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

from . import Engine, _dumps, untrusted_text
from . import registry as _registry

APP = "microsoft.app/containerapps"
JOB = "microsoft.app/jobs"
KIND = {APP: "app", JOB: "job"}
# Request archetypes that build-deploy runs as a Container App or job. A
# static-frontend isn't one; None is a single-app request with no archetype.
ARCHETYPE_KIND = {None: "app", "api-service": "app", "worker": "app", "container-apps-job": "job"}

# One row per app or job. mv-expand + make_list keeps only each container's
# name and image, so the env (which can carry values) never leaves Azure.
QUERY = """resources
| where type in~ ('microsoft.app/containerapps', 'microsoft.app/jobs')
| mv-expand c = properties.template.containers
| summarize containers = make_list(pack('name', tostring(c.name), 'image', tostring(c.image))),
    name = any(name), type = any(tolower(type)), resourceGroup = any(resourceGroup),
    subscriptionId = any(subscriptionId), tags = any(tags),
    environmentId = any(tostring(coalesce(properties.environmentId, properties.managedEnvironmentId))),
    latestRevisionName = any(tostring(properties.latestRevisionName)),
    latestReadyRevisionName = any(tostring(properties.latestReadyRevisionName)),
    fqdn = any(tostring(properties.configuration.ingress.fqdn)),
    external = any(tostring(properties.configuration.ingress.external)),
    provisioningState = any(tostring(properties.provisioningState)),
    runningStatus = any(tostring(properties.runningStatus)),
    lastModifiedAt = any(tostring(systemData.lastModifiedAt)),
    createdAt = any(tostring(systemData.createdAt))
    by id
| order by id asc"""

_DIGEST = re.compile(r"@(sha256:[0-9a-f]{64})$")
_APP_NAME = re.compile(r"appName: '([^']+)'(?:.*?kind: '(app|job)')?")


def _key(sub: str | None, rg: str | None, name: str | None) -> tuple[str, str, str]:
    return ((sub or "").lower(), (rg or "").lower(), (name or "").lower())


def _image(container: dict) -> dict:
    """A container's image split into repository, tag and digest."""
    ref = container.get("image") or ""
    digest = _DIGEST.search(ref)
    rest = ref[: digest.start()] if digest else ref
    repo, _, tag = rest.rpartition(":") if ":" in rest.rsplit("/", 1)[-1] else (rest, "", "")
    return {"container": container.get("name"), "image": ref, "repository": repo or rest,
            "tag": tag or None, "digest": digest.group(1) if digest else None}


def _none(value):
    return value if value not in ("", None) else None


def facts(rows: list[dict]) -> list[dict]:
    """Resource Graph rows (QUERY) as deploy facts, sorted by id."""
    out = []
    for r in rows:
        rtype = (r.get("type") or "").lower()
        if rtype not in KIND:
            continue
        fqdn = _none(r.get("fqdn"))
        env = _none(r.get("environmentId"))
        out.append({
            "id": r.get("id"),
            "name": r.get("name"),
            "kind": KIND[rtype],
            "subscriptionId": r.get("subscriptionId"),
            "resourceGroup": r.get("resourceGroup"),
            "environment": env.rsplit("/", 1)[-1] if env else None,
            "images": [_image(c) for c in r.get("containers") or [] if isinstance(c, dict)],
            "revision": _none(r.get("latestReadyRevisionName")),
            "latestRevision": _none(r.get("latestRevisionName")),
            "url": f"https://{fqdn}" if fqdn else None,
            "external": str(r.get("external")).lower() in ("true", "1") if fqdn else None,
            "provisioningState": _none(r.get("provisioningState")),
            "runningStatus": _none(r.get("runningStatus")),
            # Any change to the resource, which for an app is almost always a deploy.
            "lastModifiedAt": _none(r.get("lastModifiedAt")),
            "createdAt": _none(r.get("createdAt")),
            # Tags are free text anyone with write on the resource can set.
            "tags": {untrusted_text(k, 128): untrusted_text(v) for k, v in (r.get("tags") or {}).items()},
        })
    return sorted(out, key=lambda f: (f["id"] or "").lower())


def _owner(entry: dict) -> dict:
    return {"workload": entry["name"], "source": entry["source"], "domain": entry["domain"],
            "owner": entry.get("owner"), "costCenter": entry.get("costCenter")}


def _names(name: str, tier: str | None) -> list[str]:
    """Live names a declared app may have (see the module docstring)."""
    out = [name, f"ca-{name}"]
    if tier:
        out += [f"{name}-{tier}", f"ca-{name}-{tier}", f"job-{name}-{tier}"]
    return [n.lower() for n in out + [f"job-{name}"]]


def _managed_apps(unit) -> list[tuple[str, str]]:
    """(appName, kind) a hand-written managed unit declares."""
    found = []
    if unit.params.get("appName"):
        found.append((unit.params["appName"], "app"))
    param = unit.folder / "main.bicepparam"
    text = (unit.bicep or "") + "\n" + (param.read_text(errors="replace") if param.is_file() else "")
    for m in _APP_NAME.finditer(text):
        found.append((m.group(1), m.group(2) or "app"))
    return found


def declared(engine: Engine, registry: dict) -> list[dict]:
    """Every Container App and job the registry says should exist."""
    units = {u.path: u for u in engine.units()}
    out = []

    def add(e, r, name, kind, tier, via, committed=True):
        out.append({**_owner(e), "name": name, "kind": kind, "environment": tier, "declaredIn": via,
                    "subscriptionId": r["subscriptionId"], "resourceGroup": r["resourceGroup"],
                    "unit": r["unit"], "committed": committed, "names": _names(name, tier)})

    for e in registry["entries"]:
        if e["source"] == "request":
            for comp in e.get("components", []):
                kind = ARCHETYPE_KIND.get(comp["archetype"])
                for r in e.get("resources", []) if kind else []:
                    if r.get("unit"):
                        add(e, r, comp["name"], kind, r["environment"], "request", r["committed"])
            continue
        for r in e.get("resources", []):
            unit = units.get(r["unit"])
            if not unit:
                continue
            tier = unit.params.get("tier") or unit.params.get("environment") or e.get("environment")
            for res in unit.resources:
                kind = KIND.get(res.type.lower())
                if kind and res.name:
                    add(e, r, res.name, kind, tier, "main.bicep")
            if unit.unit.get("mode") == "managed":
                for name, kind in _managed_apps(unit):
                    add(e, r, name, kind, tier, "appName")
    return out


def _live_owner(tags: dict) -> str | None:
    hit = _registry._find_tag(tags, "owner")
    return hit[1] if hit else None


def join(registry: dict, decl: list[dict], live: list[dict]) -> dict:
    """running, declaredNotLive and liveUndeclared, each sorted. An owner the
    registry doesn't know is taken from the app's own live tags."""
    by_key = {_key(f["subscriptionId"], f["resourceGroup"], f["name"]): f for f in live}
    taken = set()
    running, missing = [], []
    for d in decl:
        rg = _key(d["subscriptionId"], d["resourceGroup"], "")[:2]
        k = next((rg + (n,) for n in d.pop("names") if rg + (n,) in by_key and rg + (n,) not in taken), None)
        if k:
            taken.add(k)
            f = by_key[k]
            running.append({**d, "name": f["name"], "declaredAs": d["name"], "declared": True,
                            "owner": d["owner"] or _live_owner(f["tags"]), "facts": f})
        elif d["committed"]:
            # The pipeline deploys a request's or appName's app; a resource in
            # main.bicep was live when it was codified.
            missing.append({**d, "reason": "deleted or renamed live" if d["declaredIn"] == "main.bicep" else "not deployed yet"})
    rg_entry = {}
    for e in registry["entries"]:
        for r in e.get("resources", []):
            if r.get("resourceGroup"):
                rg_entry[_key(r.get("subscriptionId"), r["resourceGroup"], "")[:2]] = (e, r.get("unit"))
    undeclared = []
    for k, f in by_key.items():
        if k in taken:
            continue
        hit = rg_entry.get(k[:2])
        row = {"name": f["name"], "kind": f["kind"], "subscriptionId": f["subscriptionId"],
               "resourceGroup": f["resourceGroup"], "declared": False, "facts": f}
        if hit:
            e, unit = hit
            row.update({**_owner(e), "unit": unit, "reason": "in a codified resource group, not in its unit"})
            row["owner"] = row["owner"] or _live_owner(f["tags"])
        else:
            row.update({"workload": None, "source": None, "domain": None, "unit": None,
                        "owner": _live_owner(f["tags"]), "costCenter": None,
                        "reason": "resource group has no unit"})
        undeclared.append(row)
        running.append(row)
    order = lambda x: (x.get("domain") or "~", (x["resourceGroup"] or "").lower(), x["name"].lower())
    return {"running": sorted(running, key=order), "declaredNotLive": sorted(missing, key=order),
            "liveUndeclared": sorted(undeclared, key=order)}


def subscriptions(engine: Engine, domain: str | None = None) -> list[str]:
    """The subscriptions the repo's units name (one domain's units, if given)."""
    prefix = f"workloads/{domain}/" if domain else ""
    return sorted({u.unit["subscriptionId"].lower() for u in engine.units()
                   if u.unit.get("subscriptionId") and u.path.startswith(prefix)})


def view(engine: Engine, rows: list[dict], domain: str | None = None) -> dict:
    """What's running and who owns it, from Resource Graph rows. With a
    domain: its entries, and apps in its subscriptions that no unit owns."""
    registry = _registry.project(engine)
    live = facts(rows)
    joined = join(registry, declared(engine, registry), live)
    if domain:
        subs = set(subscriptions(engine, domain))
        mine = lambda x: x.get("domain") == domain or (x.get("domain") is None and (x["subscriptionId"] or "").lower() in subs)
        joined = {k: [x for x in v if mine(x)] for k, v in joined.items()}
    return {
        "summary": {
            "running": len(joined["running"]),
            "declaredRunning": sum(1 for x in joined["running"] if x["declared"]),
            "declaredNotLive": len(joined["declaredNotLive"]),
            "liveUndeclared": len(joined["liveUndeclared"]),
            "ownerUnknown": sum(1 for x in joined["running"] if not x.get("owner")),
        },
        **joined,
    }


# ------------------------------------------------------------- markdown


def _cell(value) -> str:
    return str(value).replace("|", "\\|").replace("\n", " ") if value not in (None, "") else "—"


def _img(f: dict) -> str:
    parts = []
    for i in f["images"]:
        ref = i["repository"].rsplit("/", 1)[-1] + (f":{i['tag']}" if i["tag"] else "")
        parts.append(ref + (f"@{i['digest'][:19]}…" if i["digest"] else ""))
    return ", ".join(parts)


def running_table(rows: list[dict]) -> list[str]:
    lines = ["| Workload | App | Owner | Image | Revision | URL | Last change | Declared |",
             "|---|---|---|---|---|---|---|---|"]
    for x in rows:
        f = x["facts"]
        url = f"[{f['url'][8:]}]({f['url']})" if f["url"] else None
        lines.append("| " + " | ".join(_cell(v) for v in (
            x.get("workload"), f"{x['name']} ({x['kind']})" if x["kind"] == "job" else x["name"], x.get("owner"),
            _img(f), f["revision"], url, (f["lastModifiedAt"] or "")[:16].replace("T", " "),
            "yes" if x["declared"] else "no",
        )) + " |")
    return lines


def declared_vs_live(v: dict) -> list[str]:
    """The declared-vs-live section (R9): what the registry and Azure disagree on."""
    lines = ["## Declared vs live", ""]
    if not v["declaredNotLive"] and not v["liveUndeclared"]:
        return lines + ["Every declared Container App is running, and every running one is declared.", ""]
    if v["declaredNotLive"]:
        lines += [f"**Declared, not live ({len(v['declaredNotLive'])})**", "",
                  "| Workload | App | Resource group | Unit | Why |", "|---|---|---|---|---|"]
        lines += ["| " + " | ".join(_cell(c) for c in (x["workload"], x["name"], x["resourceGroup"], x["unit"], x["reason"])) + " |"
                  for x in v["declaredNotLive"]]
        lines.append("")
    if v["liveUndeclared"]:
        lines += [f"**Live, not declared ({len(v['liveUndeclared'])})**", "",
                  "| App | Resource group | Owner (tag) | Unit | Why |", "|---|---|---|---|---|"]
        lines += ["| " + " | ".join(_cell(c) for c in (x["name"], x["resourceGroup"], x.get("owner"), x.get("unit"), x["reason"])) + " |"
                  for x in v["liveUndeclared"]]
        lines.append("")
    return lines


def markdown(v: dict, generated_at: str | None = None) -> str:
    s = v["summary"]
    lines = ["# What's running and who owns it", ""]
    if generated_at:
        lines += [f"Resource Graph as of {generated_at}.", ""]
    lines += [f"{s['running']} Container Apps and jobs running; {s['declaredRunning']} declared in the registry, "
              f"{s['liveUndeclared']} not; {s['ownerUnknown']} with no known owner. "
              f"{s['declaredNotLive']} declared but not live.", ""]
    lines += running_table(v["running"]) + [""] + declared_vs_live(v)
    return "\n".join(lines)


# ------------------------------------------------------------------ CLI


def graph(query: str, subscriptions: list[str] | None = None, management_group: str | None = None) -> list[dict]:
    """Every page of one read-only Resource Graph query, as the caller's az
    login. Scoped to the subscriptions or management group given, else to
    everything the caller can read. Raises RuntimeError if az fails."""
    rows: list[dict] = []
    skip: str | None = None
    while True:
        args = ["az", "graph", "query", "-q", query, "--first", "1000", "-o", "json"]
        if subscriptions:
            args += ["--subscriptions", *subscriptions]
        if management_group:
            args += ["--management-groups", management_group]
        if skip:
            args += ["--skip-token", skip]
        out = subprocess.run(args, capture_output=True, text=True, timeout=90)
        if out.returncode != 0:
            raise RuntimeError(out.stderr.strip().splitlines()[-1] if out.stderr.strip() else "az graph query failed")
        page = json.loads(out.stdout)
        rows.extend(page.get("data", []))
        skip = page.get("skip_token")
        if not skip:
            return rows



def load_rows(path: Path | str) -> list[dict]:
    """Rows from `az graph query -o json` output (a {data: [...]} page) or a plain list."""
    data = json.loads(Path(path).read_text())
    rows = data.get("data") if isinstance(data, dict) else data
    if not isinstance(rows, list):
        raise ValueError("expected a Resource Graph result ({\"data\": [...]}) or a list of rows")
    return rows


def main(argv: list[str]) -> int:
    root, rows_path, rows_out, md, domain, mg, section, azure = None, None, None, None, None, None, None, False
    args = iter(argv)
    for a in args:
        if a == "--query":
            sys.stdout.write(QUERY + "\n")
            return 0
        if a == "--azure":
            azure = True
        elif a in ("--root", "--facts", "--rows-out", "--markdown", "--domain", "--management-group", "--section"):
            value = next(args, "")
            if a == "--root":
                root = value
            elif a == "--facts":
                rows_path = value
            elif a == "--rows-out":
                rows_out = value
            elif a == "--markdown":
                md = value
            elif a == "--domain":
                domain = value
            elif a == "--section":
                section = value
            else:
                mg = value
        else:
            print(f"::error::Unknown argument: {a}", file=sys.stderr)
            return 1
    if section not in (None, "declared-vs-live") or (section and not md):
        print("::error::--section takes declared-vs-live, with --markdown.", file=sys.stderr)
        return 1
    if bool(rows_path) == azure:
        print("::error::Give one of --facts <rows.json> or --azure (or --query for the KQL).", file=sys.stderr)
        return 1
    try:
        rows = graph(QUERY, management_group=mg) if azure else load_rows(rows_path)
    except (OSError, ValueError, RuntimeError, subprocess.TimeoutExpired) as e:
        print(f"::error::{rows_path or 'Resource Graph'}: {e}", file=sys.stderr)
        return 1
    if rows_out:
        Path(rows_out).write_text(_dumps({"data": rows}))
    v = view(Engine(root or Path(__file__).resolve().parents[2]), rows, domain)
    if md:
        if section:
            Path(md).write_text("\n".join(declared_vs_live(v)))
        else:
            Path(md).write_text(markdown(v, datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ") if azure else None))
    sys.stdout.write(_dumps(v))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
