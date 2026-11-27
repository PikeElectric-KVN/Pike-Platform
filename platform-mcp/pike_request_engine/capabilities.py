"""Capability folders (implementation plan F4, M2).

Each capability lives in capabilities/<name>/: a catalog.json in the one
shape every capability uses (capabilities/capability.schema.json), and
optionally a request-section.schema.json, the part of the workload request
it adds. Modules read their catalog with loadJsonContent; Python reads it
here. Engine wraps these functions; nothing here touches the network.

  load(root)                     every folder's catalog, by name
  problems(root, catalogs)       the contract over every folder
  request_schema(root, catalogs) workload-requests/request.schema.json, assembled
  jobs_request_schema(root, catalogs)
                                 workload-requests/jobs-request.schema.json, assembled
  database_catalog_v1(catalogs)  the old golden-paths/database-request/catalog.json shape
"""

from __future__ import annotations

import json
from pathlib import Path

from jsonschema import Draft202012Validator

FOLDER = "capabilities"
SECTION_FILE = "request-section.schema.json"
REQUEST_SCHEMA = "workload-requests/request.schema.json"
# A domain's jobs-only file (workload-requests/<domain>/jobs.json, ADR-0013):
# the jobs section alone, for a domain whose units are hand-written (MDM).
# Its jobs property is the jobs folder's section, assembled the same way.
JOBS_REQUEST_SCHEMA = "workload-requests/jobs-request.schema.json"
# Kept for database-request v1 callers, which read it from their pinned tag.
# Remove it with the next database-request major (AGENTS.md section 5).
DATABASE_CATALOG_V1 = "golden-paths/database-request/catalog.json"
# Marks a request property that a capability folder supplies.
OWNER_KEY = "x-capability"


def load(root: Path) -> dict[str, dict]:
    """capabilities/<name>/catalog.json for every folder, by folder name, sorted."""
    folder = root / FOLDER
    if not folder.is_dir():
        return {}
    return {
        p.parent.name: json.loads(p.read_text())
        for p in sorted(folder.glob("*/catalog.json"), key=lambda p: p.parent.name)
    }


def _section(root: Path, name: str) -> dict | None:
    path = root / FOLDER / name / SECTION_FILE
    return json.loads(path.read_text()) if path.is_file() else None


def request_schema(root: Path, catalogs: dict[str, dict]) -> dict:
    """The committed request schema with the capability-supplied properties
    replaced by each folder's request section. With no sections it's the
    committed file unchanged."""
    schema = json.loads((root / REQUEST_SCHEMA).read_text())
    props = {k: v for k, v in schema.get("properties", {}).items() if not (isinstance(v, dict) and OWNER_KEY in v)}
    for name, cat in catalogs.items():
        section = _section(root, name)
        if section is not None and cat.get("requestSection"):
            props[cat["requestSection"]] = {**section, OWNER_KEY: name}
    return {**schema, "properties": props}


def jobs_request_schema(root: Path, catalogs: dict[str, dict]) -> dict:
    """The committed jobs-only schema with each capability-supplied property
    (only jobs) replaced by its folder's current section. Unlike the request
    schema it never gains other sections: a jobs-only file holds jobs."""
    schema = json.loads((root / JOBS_REQUEST_SCHEMA).read_text())
    props = dict(schema.get("properties", {}))
    for key, value in schema.get("properties", {}).items():
        if isinstance(value, dict) and OWNER_KEY in value:
            section = _section(root, value[OWNER_KEY])
            props[key] = {**(section or {}), OWNER_KEY: value[OWNER_KEY]}
    return {**schema, "properties": props}


def database_catalog_v1(catalogs: dict[str, dict]) -> dict:
    """The database family in database-request v1's catalog shape:
    {engine: {module, description, tiers: {profile: {settings..., description}}}}."""
    return {
        name: {
            "module": cat["module"],
            "description": cat["description"],
            "tiers": {p: {**spec["settings"], "description": spec["description"]} for p, spec in cat["profiles"].items()},
        }
        for name, cat in catalogs.items()
        if cat.get("family") == "database"
    }


def _schema_problems(validator: Draft202012Validator, instance, prefix: str) -> list[str]:
    out = []
    for e in sorted(validator.iter_errors(instance), key=lambda e: list(map(str, e.absolute_path))):
        path = "".join(f"[{p}]" if isinstance(p, int) else f".{p}" for p in e.absolute_path)
        out.append(f"{prefix}{path}: {e.message}")
    return out


def problems(root: Path, catalogs: dict[str, dict]) -> list[str]:
    """Every folder against the shared shape, and the files derived from the folders."""
    validator = Draft202012Validator(json.loads((root / FOLDER / "capability.schema.json").read_text()))
    out: list[str] = []
    for name, cat in catalogs.items():
        where = f"{FOLDER}/{name}/catalog.json"
        schema_problems = _schema_problems(validator, cat, where)
        if schema_problems:
            out += schema_problems
            continue
        if cat["capability"] != name:
            out.append(f'{where}: capability "{cat["capability"]}" must match its folder name "{name}"')
        if not (root / cat["module"] / "main.bicep").is_file():
            out.append(f"{where}: module {cat['module']} has no main.bicep")
        profiles = cat["profiles"]

        def stage_of(profile: str, field: str, stage: str) -> None:
            if profile not in profiles:
                out.append(f'{where}: {field} "{profile}" is not a profile')
            elif profiles[profile]["stage"] != stage:
                out.append(f'{where}: {field} "{profile}" is a {profiles[profile]["stage"]} profile, not {stage}')

        stage_of(cat["nonprod"]["default"], "nonprod.default", "nonprod")
        for fb in cat["nonprod"]["fallbacks"]:
            stage_of(fb, "nonprod.fallbacks", "nonprod")
        if cat["nonprod"]["default"] in cat["nonprod"]["fallbacks"]:
            out.append(f"{where}: nonprod.fallbacks repeats the default")
        stage_of(cat["prod"]["default"], "prod.default", "prod")
        for pname, spec in profiles.items():
            if spec["stage"] == "nonprod" and (spec["resilience"], spec["rtoMinutes"], spec["rpoMinutes"]) != ("none", None, None):
                out.append(f'{where}: profile "{pname}" is non-prod, which commits to nothing: resilience "none", rtoMinutes and rpoMinutes null')
        prod_default = profiles.get(cat["prod"]["default"], {})
        if prod_default.get("stage") == "prod" and prod_default.get("resilience") == "none":
            out.append(f'{where}: prod.default "{cat["prod"]["default"]}" commits to no resilience; prod gets zonal or above by default (§2.5)')
        if cat.get("sharedIn") and not cat.get("requestSection"):
            out.append(f"{where}: sharedIn needs a requestSection: requests reach a shared instance through their section")
        settings = {k for spec in profiles.values() for k in spec["settings"]}
        for field in cat["creationOnly"]:
            if field not in settings:
                out.append(f'{where}: creationOnly "{field}" is not a setting of any profile')
        has_section = (root / FOLDER / name / SECTION_FILE).is_file()
        if has_section != bool(cat.get("requestSection")):
            out.append(f"{where}: requestSection and {SECTION_FILE} go together; set both or neither")

    committed = json.loads((root / REQUEST_SCHEMA).read_text())
    if request_schema(root, catalogs) != committed:
        out.append(
            f"{REQUEST_SCHEMA} doesn't match the capability folders' request sections: "
            "run ci/units/generate-from-request.sh --capabilities --write and commit the result"
        )
    jobs_schema = root / JOBS_REQUEST_SCHEMA
    if jobs_schema.is_file() and jobs_request_schema(root, catalogs) != json.loads(jobs_schema.read_text()):
        out.append(
            f"{JOBS_REQUEST_SCHEMA} doesn't match the jobs folder's request section: "
            "run ci/units/generate-from-request.sh --capabilities --write and commit the result"
        )
    v1 = root / DATABASE_CATALOG_V1
    if v1.is_file() and json.loads(v1.read_text()) != database_catalog_v1(catalogs):
        out.append(
            f"{DATABASE_CATALOG_V1} is database-request v1's copy of the database capability folders and no longer "
            "matches them: make the same change there (it's removed with the next database-request major)"
        )
    return out


def write_request_schema(root: Path, catalogs: dict[str, dict]) -> bool:
    """Writes the assembled request schema (and the jobs-only schema, when
    the checkout has one) where they differ; True if it wrote either."""
    wrote = False
    for rel, assemble in ((REQUEST_SCHEMA, request_schema), (JOBS_REQUEST_SCHEMA, jobs_request_schema)):
        path = root / rel
        if not path.is_file():
            continue
        assembled = assemble(root, catalogs)
        if assembled == json.loads(path.read_text()):
            continue
        path.write_text(json.dumps(assembled, indent=2, ensure_ascii=False) + "\n")
        wrote = True
    return wrote


def offer(catalogs: dict[str, dict]) -> dict:
    """What the folders contribute to the MCP's get_capabilities: supported
    capabilities, grouped by family (a family's members are its engines), and
    the others with the reason they aren't self-service yet."""
    supported: dict[str, dict] = {}
    families: dict[str, dict] = {}
    not_supported: dict[str, dict] = {}
    for name, cat in catalogs.items():
        if cat["status"] != "supported":
            not_supported[name] = {"reason": cat["statusNote"], "aliases": cat.get("aliases", [name])}
            continue
        entry = {
            "description": cat["description"],
            "tiers": {p: spec["description"] for p, spec in cat["profiles"].items()},
            "resilience": {p: {k: spec[k] for k in ("resilience", "rtoMinutes", "rpoMinutes")} for p, spec in cat["profiles"].items()},
            "nonprod": cat["nonprod"],
            "prod": cat["prod"],
            "creationOnly": sorted(cat["creationOnly"]),
        }
        if cat.get("family"):
            families.setdefault(cat["family"], {})[name] = entry
        else:
            supported[name] = entry
    return {"supported": supported, "families": families, "not_supported": not_supported}
