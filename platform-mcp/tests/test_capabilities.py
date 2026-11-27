"""Contract tests for the capability folders (implementation plan F4, M2).

Every capabilities/<name>/ folder must fit the one shape
(capabilities/capability.schema.json plus the cross-field rules in
pike_request_engine.capabilities), and the files derived from the folders
must still match them. The rules themselves are tested on throwaway roots,
so a broken rule fails here even while the real folders are fine."""

import json
import shutil
from pathlib import Path

import pytest

from pike_platform_mcp import rules
from pike_request_engine import Engine
from pike_request_engine.__main__ import main as cli

REPO = Path(__file__).resolve().parents[2]
FOLDERS = sorted(p.parent.name for p in (REPO / "capabilities").glob("*/catalog.json"))


@pytest.mark.parametrize("name", FOLDERS)
def test_every_folder_fits_the_contract(name):
    problems = Engine(REPO).capability_problems()
    assert [p for p in problems if f"capabilities/{name}/" in p] == []


def test_the_derived_files_match_the_folders():
    assert Engine(REPO).capability_problems() == []


def test_the_database_and_storage_catalogs_are_folders():
    assert {"sql-database", "postgresql-flexible-server", "storage"} <= set(FOLDERS)
    assert not (REPO / "golden-paths/storage-request/catalog.json").exists()


def test_database_request_v1_still_resolves_from_its_old_catalog_path():
    # v1 callers pull golden-paths/database-request/catalog.json from their tag;
    # the copy stays until the next database-request major.
    legacy = json.loads((REPO / "golden-paths/database-request/catalog.json").read_text())
    assert legacy == Engine(REPO).database_catalog_v1()
    assert set(legacy) == {"sql-database", "postgresql-flexible-server"}


def test_app_storage_reads_its_folder():
    bicep = (REPO / "modules/app-storage/main.bicep").read_text()
    assert "loadJsonContent('../../capabilities/storage/catalog.json')" in bicep


# ------------------------------------------------- the rules, on fixtures


@pytest.fixture
def root(tmp_path):
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    (tmp_path / "workload-requests").mkdir()
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    for cat in Engine(REPO).capabilities.values():
        (tmp_path / cat["module"]).mkdir(parents=True, exist_ok=True)
        (tmp_path / cat["module"] / "main.bicep").write_text("")
    return tmp_path


def edit(root, name, change):
    path = root / "capabilities" / name / "catalog.json"
    cat = json.loads(path.read_text())
    change(cat)
    path.write_text(json.dumps(cat, indent=2))


def test_fixture_root_is_clean(root):
    assert Engine(root).capability_problems() == []


@pytest.mark.parametrize("change, expected", [
    (lambda c: c.pop("status"), "'status' is a required property"),
    (lambda c: c.update(status="beta"), "'beta' is not one of"),
    (lambda c: c.update(status="preview"), "'statusNote' is a required property"),
    (lambda c: c.update(capability="postgres"), 'must match its folder name "postgresql-flexible-server"'),
    (lambda c: c.update(module="modules/nowhere"), "modules/nowhere has no main.bicep"),
    (lambda c: c["nonprod"].update(default="prod-standard"), 'nonprod.default "prod-standard" is a prod profile, not nonprod'),
    (lambda c: c["nonprod"].update(fallbacks=["dev-huge"]), 'nonprod.fallbacks "dev-huge" is not a profile'),
    (lambda c: c["nonprod"].update(fallbacks=["dev-small"]), "nonprod.fallbacks repeats the default"),
    (lambda c: c["prod"].update(default="dev-small"), 'prod.default "dev-small" is a nonprod profile, not prod'),
    # G4: every profile states its resilience and RTO/RPO; non-prod commits to nothing.
    (lambda c: c["profiles"]["dev-small"].update(resilience="zonal"), 'is non-prod, which commits to nothing'),
    (lambda c: c["profiles"]["dev-small"].update(rtoMinutes=60), 'is non-prod, which commits to nothing'),
    (lambda c: c["profiles"]["prod-standard"].pop("resilience"), "'resilience' is a required property"),
    (lambda c: c["profiles"]["prod-standard"].pop("rtoMinutes"), "'rtoMinutes' is a required property"),
    (lambda c: c["profiles"]["prod-standard"].pop("rpoMinutes"), "'rpoMinutes' is a required property"),
    (lambda c: c["profiles"]["prod-standard"].update(resilience="best"), "'best' is not one of"),
    (lambda c: c["profiles"]["prod-standard"].update(rtoMinutes=-1), "less than the minimum"),
    (lambda c: c["profiles"]["prod-standard"].update(resilience="none"), 'prod.default "prod-standard" commits to no resilience'),
    (lambda c: (c.pop("requestSection"), c.update(sharedIn="database")), "sharedIn needs a requestSection"),
    (lambda c: c["profiles"]["dev-small"]["settings"].update(tags={"a": "b"}), "is not of type"),
    (lambda c: c["creationOnly"].update(storageSizeGB="fixed"), 'creationOnly "storageSizeGB" is not a setting of any profile'),
    (lambda c: c.pop("requestSection"), "set both or neither"),
    (lambda c: c.update(tiers={}), "Additional properties are not allowed"),
])
def test_refuses(root, change, expected):
    edit(root, "postgresql-flexible-server", change)
    problems = Engine(root).capability_problems()
    assert any(expected in p for p in problems), problems


def test_a_profile_edit_must_reach_the_database_request_v1_copy(root):
    (root / "golden-paths/database-request").mkdir(parents=True)
    shutil.copy(REPO / "golden-paths/database-request/catalog.json", root / "golden-paths/database-request/")
    edit(root, "sql-database", lambda c: c["profiles"]["dev-small"]["settings"].update(skuName="GP_S_Gen5_1"))
    assert any("database-request v1's copy" in p for p in Engine(root).capability_problems())


# ------------------------------------------- the request schema, assembled


SECTION = {"type": "object", "additionalProperties": False, "properties": {"profile": {"enum": ["dev-small"]}}}


def add_section(root, name="sql-database", prop="sqlDatabase"):
    edit(root, name, lambda c: c.update(requestSection=prop))
    (root / "capabilities" / name / "request-section.schema.json").write_text(json.dumps(SECTION))


def test_with_no_sections_the_assembled_schema_is_the_committed_one():
    committed = json.loads((REPO / "workload-requests/request.schema.json").read_text())
    assert Engine(REPO).request_schema() == committed


def test_a_folder_section_becomes_a_request_property(root):
    add_section(root)
    engine = Engine(root)
    schema = engine.request_schema()
    assert schema["properties"]["sqlDatabase"] == {**SECTION, "x-capability": "sql-database"}
    assert any("doesn't match the capability folders' request sections" in p for p in engine.capability_problems())


def test_write_then_check_is_clean_and_a_removed_folder_drops_its_section(root, capsys):
    add_section(root)
    assert cli(["--root", str(root), "--capabilities", "--write"]) == 0
    report = json.loads(capsys.readouterr().out)
    assert report["wroteRequestSchema"] and report["ok"]
    assert "sqlDatabase" in json.loads((root / "workload-requests/request.schema.json").read_text())["properties"]
    shutil.rmtree(root / "capabilities/sql-database")
    assert cli(["--root", str(root), "--capabilities", "--write"]) == 0
    assert "sqlDatabase" not in json.loads((root / "workload-requests/request.schema.json").read_text())["properties"]


def test_requests_are_validated_against_the_assembled_schema(root):
    add_section(root)
    validator = Engine(root).request_validator
    errors = list(validator.iter_errors({"sqlDatabase": {"profile": "prod-huge"}}))
    assert any(list(e.absolute_path) == ["sqlDatabase", "profile"] for e in errors)


# ------------------------------------------------------- get_capabilities


def test_get_capabilities_offers_the_database_folders_as_engines():
    caps = rules.capabilities()
    engines = caps["supported"]["database"]["engines"]
    assert set(engines) == {name for name, c in Engine(REPO).capabilities.items() if c.get("family") == "database"}
    pg = engines["postgresql-flexible-server"]
    assert pg["nonprod"] == {"default": "dev-small", "fallbacks": ["dev-general-purpose"]}
    assert pg["creationOnly"] == ["geoRedundantBackup"]
    assert set(pg["tiers"]) == {"dev-small", "dev-general-purpose", "prod-standard"}


def test_a_folder_that_isnt_supported_is_reported_with_its_own_reason(root):
    edit(root, "storage", lambda c: c.update(status="preview", statusNote="Not storage-ready yet."))
    assert Engine(root).offer()["not_supported"]["storage"]["reason"] == "Not storage-ready yet."


def test_storage_is_supported_once_a_domain_is_storage_ready():
    caps = rules.capabilities()
    assert "storage" in caps["supported"]
    assert "storage" not in caps["not_supported"]


def test_offer_follows_status(root):
    edit(root, "sql-database", lambda c: c.update(status="retired", statusNote="Use postgresql-flexible-server."))
    offer = Engine(root).offer()
    assert "sql-database" not in offer["families"]["database"]
    assert offer["not_supported"]["sql-database"]["reason"] == "Use postgresql-flexible-server."
