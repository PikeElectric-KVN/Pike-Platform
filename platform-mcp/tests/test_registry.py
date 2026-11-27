"""Behaviour tests for the registry projection (implementation plan R1, R2),
at its interface: project(engine), request_entry, adopted_entries, the unit
reader and the CLI.

Each test builds a throwaway repo tree: the real request schema, capability
schema and domain topology, plus fixture capability sections, requests,
subscription units and adopted units written here. Only the smoke test reads
the real repo."""

import json
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

from pike_request_engine import MARKER, Engine
from pike_request_engine import units as units_mod
from pike_request_engine.registry import adopted_entries, find_existing, main, project, request_entry, stem

REPO = Path(__file__).resolve().parents[2]
REQUESTS = REPO / "ci/units/fixtures/requests/components/field-services"
SUB = "11111111-2222-3333-4444-555555555555"
OTHER_SUB = "99999999-2222-3333-4444-555555555555"

# Request sections for the fixture capabilities: the tests supply the shape
# the registry reads (a grant as {name, access} components), whatever the
# repo's own sections are.
STORAGE_SECTION = {
    "type": "object",
    "additionalProperties": False,
    "properties": {
        "containers": {
            "type": "array",
            "items": {
                "type": "object",
                "additionalProperties": False,
                "properties": {
                    "name": {"type": "string"},
                    "container": {"type": "string"},
                    "access": {"type": "string"},
                    "components": {"type": "array"},
                },
            },
        }
    },
}
DATABASE_SECTION = {
    "type": "object",
    "additionalProperties": False,
    "required": ["engine", "name"],
    "properties": {
        "engine": {"enum": ["sql-database", "postgresql-flexible-server"]},
        "name": {"type": "string"},
        "access": {"type": "string"},
        "components": {"type": "array", "items": {"type": "string"}},
    },
}


def capability(root, name, section, schema):
    folder = root / "capabilities" / name
    folder.mkdir(parents=True)
    cat = json.loads((REPO / "capabilities" / name / "catalog.json").read_text())
    cat["requestSection"] = section
    (folder / "catalog.json").write_text(json.dumps(cat))
    (folder / "request-section.schema.json").write_text(json.dumps(schema))


def write_request(root, fixture, **changes):
    req = json.loads((REQUESTS / f"{fixture}.json").read_text())
    req.update(changes)
    path = root / "workload-requests/field-services" / f"{req['workload']}.json"
    path.write_text(json.dumps(req, indent=2))
    return path


def write_unit(root, path, unit, bicep="", param="using './main.bicep'\n"):
    folder = root / path
    folder.mkdir(parents=True)
    (folder / "unit.json").write_text(json.dumps(unit))
    (folder / "main.bicep").write_text(bicep)
    (folder / "main.bicepparam").write_text(param)


def rg_unit(name, rg, sub=SUB, mode="adoption"):
    return {"name": name, "scope": "resourceGroup", "resourceGroup": rg, "subscriptionId": sub,
            "mode": mode, "stage": "prod", "stack": {"actionOnUnmanage": "detachAll", "denySettingsMode": "none"}}


def bicep_tags(tags, indent="  "):
    if not tags:
        return "{}"
    return "{\n" + "".join(f"{indent}  '{k}': '{v}'\n" for k, v in tags.items()) + f"{indent}}}"


def resource(symbol, rtype, name, tags):
    return f"resource {symbol} '{rtype}@2024-03-01' = {{\n  name: '{name}'\n  location: 'eastus'\n  tags: {tags}\n}}\n\n"


# Adopted resource groups with complete, partial and missing tags, as the
# subscription unit codifies them live.
RG_TAGS = {
    "rg-complete": {"Owner": "team-a", "CostCenter": "CC-A", "Application": "App A"},
    "rg-partial": {"owner": "team-b", "environment": "prod"},
    "rg-missing": {},
    "rg-noisy": {"used by": "edw team", "cost-center": "4340", "hidden-link:/x": "Resource", "project": "edw-ai"},
}


@pytest.fixture
def root(tmp_path):
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    # The fixture storage section stands in for the real one, so the domain
    # gets an account per tier: without one, a storage request is blocked.
    dom_path = tmp_path / "domains/field-services.json"
    dom = json.loads(dom_path.read_text())
    dom["onboarding"].update(deploymentRecordsRoleGuid="00000000-0000-0000-0000-000000000001",
                             blobContainersRoleGuid="00000000-0000-0000-0000-000000000002")
    for env, tier in dom["tiers"].items():
        tier["storage"] = {"accountName": f"stfieldservices{env}eastus2001"[:24], "resourceGroupName": f"rg-fieldservices-{env}"}
    dom_path.write_text(json.dumps(dom, indent=2))
    (tmp_path / "workload-requests/field-services").mkdir(parents=True)
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "capabilities").mkdir()
    shutil.copy(REPO / "capabilities/capability.schema.json", tmp_path / "capabilities/")
    capability(tmp_path, "storage", "storage", STORAGE_SECTION)
    capability(tmp_path, "sql-database", "database", DATABASE_SECTION)
    capability(tmp_path, "postgresql-flexible-server", "database", DATABASE_SECTION)

    sub_bicep = "targetScope = 'subscription'\n\n" + "".join(
        resource(f"rg{i}", "Microsoft.Resources/resourceGroups", rg, bicep_tags(tags))
        for i, (rg, tags) in enumerate(RG_TAGS.items())
    ) + resource("rgx", "Microsoft.Resources/resourceGroups", "rg-var", "rgTags")
    write_unit(tmp_path, "subscription-vending/subscriptions/fixture-prod",
               {"name": "fixture-prod-subscription", "scope": "subscription", "subscriptionId": SUB,
                "mode": "adoption", "stage": "prod", "stack": {"actionOnUnmanage": "detachAll", "denySettingsMode": "none"}},
               sub_bicep)
    for rg in RG_TAGS:
        write_unit(tmp_path, f"workloads/fixture/prod/{rg}", rg_unit(f"fixture-prod-{rg}", rg))
    # rg-missing's resources carry owner tags of their own, and disagree.
    (tmp_path / "workloads/fixture/prod/rg-missing/main.bicep").write_text(
        resource("a", "Microsoft.Storage/storageAccounts", "sta", bicep_tags({"owner": "team-c"}))
        + resource("b", "Microsoft.Storage/storageAccounts", "stb", bicep_tags({"Owner": "team-c"}))
        + resource("c", "Microsoft.Storage/storageAccounts", "stc", bicep_tags({"Owner": "team-d"}))
        + resource("d", "Microsoft.Storage/storageAccounts", "std", "{}")
    )
    # A resource group whose subscription isn't codified, and one with tags from a variable.
    write_unit(tmp_path, "workloads/fixture/prod/rg-elsewhere", rg_unit("fixture-prod-rg-elsewhere", "rg-elsewhere", OTHER_SUB))
    write_unit(tmp_path, "workloads/fixture/prod/rg-var", rg_unit("fixture-prod-rg-var", "rg-var"))
    # A hand-written managed unit: its module turns params into tags.
    write_unit(tmp_path, "workloads/fixture/nonprod/rg-managed-dev", rg_unit("fixture-nonprod-rg-managed-dev", "rg-managed-dev", mode="managed"),
               "", "using '../../../../modules/app-platform-stack/main.bicep'\nparam tier = 'dev'\n"
                   "param costCenter = 'CC-M' // tag\nparam owner = 'team-m'\nparam applicationName = 'Managed \\'M\\''\n")
    return tmp_path


def by_name(registry):
    return {e["name"]: e for e in registry["entries"]}


# ------------------------------------------------------------------ R1


class TestRequests:
    def test_several_components(self, root):
        write_request(root, "crew-sync")
        entry = by_name(project(Engine(root)))["crew-sync"]
        assert entry["source"] == "request"
        assert [(c["name"], c["archetype"]) for c in entry["components"]] == [
            ("crew-sync-api", "api-service"), ("crew-sync-consumer", "worker"),
            ("crew-sync-nightly", "container-apps-job"), ("crew-sync-web", "static-frontend"),
        ]
        assert entry["owner"] == "field-services-team" and entry["costCenter"] == "CC-FIELDSERVICES"
        assert [r["unit"] for r in entry["resources"]] == [
            f"workloads/field-services/nonprod/rg-crew-sync-{e}" for e in ("dev", "qa", "uat")
        ]
        assert not any(r["committed"] for r in entry["resources"])
        assert entry["problems"] == []
        assert "workload-stack" in entry["notRenderable"]
        assert entry["provides"] == [] and entry["consumes"] == []

    def test_single_app_is_one_implicit_component(self, root):
        req = json.loads((REQUESTS / "crew-portal.json").read_text())
        del req["components"]
        (root / "workload-requests/field-services/crew-portal.json").write_text(json.dumps(req))
        entry = by_name(project(Engine(root)))["crew-portal"]
        assert [c["name"] for c in entry["components"]] == ["crew-portal"]

    def test_resources_are_the_units_the_engine_renders(self, root):
        engine = Engine(root)
        path = write_request(root, "crew-portal")
        assert [r["unit"] for r in request_entry(engine, path)["resources"]] == [u.path for u in engine.render(path)]
        engine.generate([path])
        entry = by_name(project(Engine(root)))["crew-portal"]
        assert all(r["committed"] for r in entry["resources"])
        # Generated units are the request's resources, not adopted entries.
        assert not [e for e in project(Engine(root))["entries"] if e["source"] == "adopted" and "crew-portal" in e["name"]]

    def test_consumes_derived_from_storage_and_database_sections(self, root):
        write_request(root, "crew-sync", storage={"containers": [
            {"name": "photos", "components": [{"name": "crew-sync-api", "access": "readwrite"},
                                               {"name": "crew-sync-web", "access": "read"}]},
            {"name": "exports"},
        ]}, database={"engine": "postgresql-flexible-server", "name": "crewsync", "access": "readwrite",
                      "components": ["crew-sync-api", "crew-sync-consumer"]})
        entry = by_name(project(Engine(root)))["crew-sync"]
        assert entry["problems"] == []
        assert entry["provides"] == [
            {"capability": "postgresql-flexible-server", "kind": "database", "name": "crewsync"},
            {"capability": "storage", "kind": "container", "name": "photos"},
            {"capability": "storage", "kind": "container", "name": "exports"},
        ]
        consumes = {(c["kind"], c["name"], c["access"], tuple(c["components"])): c for c in entry["consumes"]}
        assert set(consumes) == {
            ("database", "crewsync", "readwrite", ("crew-sync-api", "crew-sync-consumer")),
            ("container", "photos", "readwrite", ("crew-sync-api",)),
            ("container", "photos", "read", ("crew-sync-web",)),
        }
        # The role comes from the capability's catalog, so the registry and the grant agree.
        assert consumes[("container", "photos", "read", ("crew-sync-web",))]["role"] == "Storage Blob Data Reader"
        assert all(c["provider"] == "self" for c in entry["consumes"])
        comps = {c["name"]: c for c in entry["components"]}
        assert [(c["kind"], c["access"]) for c in comps["crew-sync-api"]["consumes"]] == [
            ("database", "readwrite"), ("container", "readwrite"),
        ]
        assert comps["crew-sync-nightly"]["consumes"] == []

    def test_consuming_another_workloads_thing_names_its_provider(self, root):
        write_request(root, "crew-sync", storage={"containers": [{"name": "photos"}]})
        write_request(root, "crew-portal", storage={"containers": [{"container": "photos", "access": "read"}]})
        consumes = by_name(project(Engine(root)))["crew-portal"]["consumes"]
        assert consumes == [{"capability": "storage", "kind": "container", "name": "photos", "access": "read",
                             "role": "Storage Blob Data Reader", "components": ["crew-portal-api"], "provider": "crew-sync"}]

    def test_bad_grants_are_problems_not_failures(self, root):
        write_request(root, "crew-sync", storage={"containers": [
            {"name": "photos", "components": [{"name": "nobody", "access": "admin"}]}]})
        problems = by_name(project(Engine(root)))["crew-sync"]["problems"]
        assert any("unknown component(s): nobody" in p for p in problems)
        assert any("access 'admin'" in p and "read, readwrite" in p for p in problems)

    def test_unreadable_request_is_reported(self, root):
        (root / "workload-requests/field-services/broken.json").write_text("{")
        entry = by_name(project(Engine(root)))["broken"]
        assert "can't be read as JSON" in entry["problems"][0]


# ------------------------------------------------------------------ R2


class TestAdoptedSeed:
    def test_complete_partial_and_missing_tags(self, root):
        seed = {e["resources"][0]["resourceGroup"]: e for e in adopted_entries(Engine(root))}
        complete, partial, missing = seed["rg-complete"], seed["rg-partial"], seed["rg-missing"]
        assert complete["source"] == "adopted" and complete["goldenPath"] is False
        assert (complete["owner"], complete["costCenter"], complete["application"]) == ("team-a", "CC-A", "App A")
        assert complete["tagStatus"] == "complete" and complete["flags"] == []

        assert partial["tagStatus"] == "partial" and partial["owner"] == "team-b"
        codes = {f["code"] for f in partial["flags"]}
        assert codes == {"owner-nonstandard-key", "environment-nonstandard-key", "costCenter-unknown", "application-unknown"}

        # No resource-group tags: the owner comes from its resources, which disagree.
        assert missing["owner"] == "team-c" and missing["tagSources"]["owner"]["from"] == "resources"
        assert missing["tagStatus"] == "partial"
        assert "owner-conflicting" in {f["code"] for f in missing["flags"]}
        assert missing["resources"][0]["resourceCount"] == 4

    def test_live_spellings_are_read_and_flagged(self, root):
        noisy = {e["resources"][0]["resourceGroup"]: e for e in adopted_entries(Engine(root))}["rg-noisy"]
        assert (noisy["owner"], noisy["costCenter"], noisy["application"]) == ("edw team", "4340", "edw-ai")
        assert noisy["tagStatus"] == "complete"
        assert {f["code"] for f in noisy["flags"]} == {"owner-nonstandard-key", "costCenter-nonstandard-key", "application-nonstandard-key"}

    def test_nothing_known_is_missing_not_an_error(self, root):
        seed = {e["resources"][0]["resourceGroup"]: e for e in adopted_entries(Engine(root))}
        elsewhere, var = seed["rg-elsewhere"], seed["rg-var"]
        assert elsewhere["tagStatus"] == "missing" and elsewhere["owner"] is None
        assert {"rg-tags-not-codified", "owner-unknown", "costCenter-unknown", "application-unknown"} <= {f["code"] for f in elsewhere["flags"]}
        assert "rg-tags-not-literal" in {f["code"] for f in var["flags"]}

    def test_managed_unit_tags_come_from_its_params(self, root):
        managed = {e["resources"][0]["resourceGroup"]: e for e in adopted_entries(Engine(root))}["rg-managed-dev"]
        assert (managed["owner"], managed["costCenter"], managed["application"], managed["environment"]) == ("team-m", "CC-M", "Managed 'M'", "dev")
        assert managed["tagStatus"] == "complete" and managed["flags"] == []
        assert managed["resources"][0]["mode"] == "managed"

    def test_summary_counts(self, root):
        summary = project(Engine(root))["summary"]
        assert summary["requests"] == 0 and summary["adopted"] == 7
        assert summary["adoptedTagStatus"] == {"complete": 3, "missing": 2, "partial": 2}
        assert summary["flags"]["owner-unknown"] == 2

    def test_read_only(self, root):
        before = sorted(p.relative_to(root).as_posix() for p in root.rglob("*"))
        project(Engine(root))
        assert sorted(p.relative_to(root).as_posix() for p in root.rglob("*")) == before


class TestUnitReader:
    def test_resources_and_tags(self):
        text = (
            "targetScope = 'subscription'\n"
            "resource a 'Microsoft.Resources/resourceGroups@2024-03-01' = {\n  name: 'rg-a'\n  tags: {\n"
            "    Owner: 'it\\'s me'\n    'cost-center': '4340'\n    'hidden-link:/x': 'Resource'\n  }\n}\n"
            "resource b 'Microsoft.Resources/resourceGroups@2024-03-01' = {\n  name: 'rg-b'\n  tags: {}\n}\n"
            "resource c 'Microsoft.Resources/resourceGroups@2024-03-01' = {\n  name: 'rg-c'\n  tags: tags\n}\n"
            "resource d 'Microsoft.Resources/resourceGroups@2024-03-01' existing = {\n  name: 'rg-d'\n}\n"
            "resource e 'Microsoft.Resources/resourceGroups@2024-03-01' = {\n  name: 'rg-e'\n}\n"
        )
        found = {r.name: r.tags for r in units_mod.resources(text)}
        assert found == {"rg-a": {"Owner": "it's me", "cost-center": "4340", "hidden-link:/x": "Resource"},
                         "rg-b": {}, "rg-c": None, "rg-e": {}}

    def test_reads_every_unit_root(self, root):
        paths = [u.path for u in Engine(root).units()]
        assert "subscription-vending/subscriptions/fixture-prod" in paths
        assert paths == sorted(paths) and len(paths) == 8


# ------------------------------------------------------------------- CLI


class TestCli:
    def test_summary(self, root, capsys):
        assert main(["--root", str(root), "--summary"]) == 0
        assert json.loads(capsys.readouterr().out) == {"summary": project(Engine(root))["summary"]}

    def test_filters(self, root, capsys):
        write_request(root, "crew-sync")
        assert main(["--root", str(root), "--source", "request"]) == 0
        assert [e["name"] for e in json.loads(capsys.readouterr().out)["entries"]] == ["crew-sync"]
        assert main(["--root", str(root), "--workload", "fixture-prod-rg-complete"]) == 0
        assert json.loads(capsys.readouterr().out)["entries"][0]["owner"] == "team-a"

    @pytest.mark.parametrize("args", [["--workload", "nope"], ["--source", "live"], ["--bogus"]])
    def test_usage_errors(self, root, args, capsys):
        assert main(["--root", str(root), *args]) == 1


# ------------------------------------------------------------------ R7


class TestFindExisting:
    def test_stem(self):
        assert stem("rg-pdf-extractor-dev") == stem("ca-pdf-extractor-uat") == stem("PDF Extractor") == "pdfextractor"
        assert stem("job-nightly-prod") == "nightly" and stem(None) == ""

    def test_request_against_adopted_units(self, root):
        # rg-complete's resource group carries Application 'App A'; add a Container App to it.
        (root / "workloads/fixture/prod/rg-complete/main.bicep").write_text(
            resource("ca", "Microsoft.App/containerApps", "ca-crew-photos-prod", "{}"))
        req = json.loads((REQUESTS / "crew-portal.json").read_text())
        req.update(workload="complete", applicationName="App-A", environments=["prod"],
                   components=[{"name": "crew-photos", "archetype": "api-service"}])
        found = {x["name"]: x for x in find_existing(Engine(root), req, domain="field-services")}
        assert found["fixture-prod-rg-complete"]["matches"] == [
            "workload 'complete' looks like its resource group 'rg-complete'",
            "applicationName 'App-A' looks like its Application tag 'App A'",
            "component 'crew-photos' looks like its Container App 'ca-crew-photos-prod'",
        ]
        assert found["fixture-prod-rg-complete"]["owner"] == "team-a"
        assert found["fixture-prod-rg-complete"]["where"] == "workloads/fixture/prod/rg-complete"

    def test_resource_group_collision_and_managed_app_names(self, root):
        req = {"workload": "managed", "environments": ["dev"], "components": [{"name": "query-api"}]}
        (root / "workloads/fixture/nonprod/rg-managed-dev/main.bicepparam").write_text(
            "using './main.bicep'\nparam apps = [\n  { appName: 'query-api', kind: 'app' }\n]\n")
        x = {x["name"]: x for x in find_existing(Engine(root), req)}["fixture-nonprod-rg-managed-dev"]
        assert x["matches"] == [
            "would create resource group 'rg-managed-dev', which this already has",
            "workload 'managed' looks like its resource group 'rg-managed-dev'",
            "component 'query-api' looks like its app 'query-api'",
        ]

    def test_requests_repo_provides_and_not_itself(self, root):
        write_request(root, "crew-sync", storage={"containers": [{"name": "photos"}]})
        req = json.loads((REQUESTS / "crew-portal.json").read_text())
        req.update(githubRepo="crew-sync", storage={"containers": [{"name": "photos"}]})
        found = find_existing(Engine(root), req, domain="field-services")
        assert [(x["name"], x["matches"]) for x in found] == [
            ("crew-sync", ["same githubRepo 'crew-sync'", "also provides container 'photos'"]),
        ]
        # The request's own file is no duplicate of itself.
        own = json.loads((root / "workload-requests/field-services/crew-sync.json").read_text())
        assert find_existing(Engine(root), own, domain="field-services") == []

    def test_by_name_and_nothing_found(self, root):
        found = find_existing(Engine(root), name="EDW AI")
        assert [(x["name"], x["matches"]) for x in found] == [
            ("fixture-prod-rg-noisy", ["'EDW AI' looks like its Application tag 'edw-ai'"])]
        assert find_existing(Engine(root), name="brand-new-thing") == []
        # Short stems would match too much to be worth a warning.
        assert find_existing(Engine(root), name="rg-a-dev") == []

    def test_partial_requests_dont_fail(self, root):
        for req in ({}, {"components": [{"archetype": "worker"}]}, {"workload": 3}, {"environments": "dev"}):
            assert find_existing(Engine(root), req) == []


# ------------------------------------------------------------------ smoke


def test_smoke_over_the_real_repo():
    """Runs over this checkout without errors, and seeds one entry per
    resource-group unit under workloads/ that no request generated."""
    registry = project(Engine(REPO))
    expected = 0
    for uj in (REPO / "workloads").rglob("unit.json"):
        unit = json.loads(uj.read_text())
        param = uj.parent / "main.bicepparam"
        generated = param.is_file() and MARKER in param.read_text().splitlines()[0]
        expected += unit.get("scope") == "resourceGroup" and not generated
    assert registry["summary"]["adopted"] == expected > 0
    assert sum(registry["summary"]["adoptedTagStatus"].values()) == expected
    adopted = [e for e in registry["entries"] if e["source"] == "adopted"]
    assert all(e["tagStatus"] in ("complete", "partial", "missing") for e in adopted)
    assert len({e["name"] for e in adopted}) == len(adopted)
    assert all(not e["problems"] for e in registry["entries"] if e["source"] == "request")


def test_cli_module_runs():
    result = subprocess.run([sys.executable, "-m", "pike_request_engine.registry", "--root", str(REPO), "--summary"],
                            capture_output=True, text=True, cwd=REPO / "platform-mcp")
    assert result.returncode == 0, result.stderr
    assert json.loads(result.stdout)["summary"]["adopted"] > 0
