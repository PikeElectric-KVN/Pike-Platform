"""check_request on the request engine (implementation plan F6), at the tool's
interface: each test calls the MCP tool through an in-process MCP client, the
way ops-request-assistant and Claude Code call it, and asserts on what comes
back. The old shape's behaviour is in test_rules.py; here it's the adapter's
contract (mapping, old field names, deprecation)."""

import json
import re
import tomllib
from pathlib import Path

import anyio
import pytest
from mcp import Client

from pike_platform_mcp import legacy, server
from pike_request_engine import Engine
from pike_request_engine import check as checker

REPO = Path(__file__).resolve().parents[2]
FIXTURES = REPO / "ci/units/fixtures/requests"
PACKAGE_VERSION = tomllib.loads((REPO / "platform-mcp/pyproject.toml").read_text())["project"]["version"]
DOMAIN = "field-services"

# A request as a person gives it: no IDs, which --resolve fills in later.
CREWBOARD = {
    "workload": "crewboard",
    "applicationName": "Crew Board",
    "owner": "field-services-team",
    "costCenter": "CC-FIELDSERVICES",
    "environments": ["dev", "qa"],
    "githubRepo": "crewboard",
    "secretsOfficers": [{"name": "Azure - Crewboard Secrets Officers"}],
}

# What the assistant's database form sends today (old field names).
OLD_DATABASE_FORM = {
    "domain": DOMAIN,
    "workloadName": "crewboard",
    "applicationName": "Crew Board",
    "owner": "field-services-team",
    "costCenter": "CC-FIELDSERVICES",
    "environments": ["dev"],
    "resources": [{"type": "database", "engine": "postgresql-flexible-server", "tier": "dev-small", "adminGroup": "Azure - crewboard DB Admins"}],
}
OLD_APP_AND_DATABASE = {
    **OLD_DATABASE_FORM,
    "githubRepo": "PikeElectric/crewboard",
    "resources": OLD_DATABASE_FORM["resources"] + [
        {"type": "container-app", "archetype": "api-service", "secretsOfficerGroup": "Azure - Crewboard Secrets Officers"}
    ],
}


def call(tool, **arguments):
    async def run():
        async with Client(server.mcp) as client:
            result = await client.call_tool(tool, arguments)
            assert not result.is_error, result.content
            return result.structured_content

    return anyio.run(run)


def check(request, **kw):
    return call("check_request", request=request, **kw)


def fixture(name, folder=FIXTURES / DOMAIN):
    req = json.loads((folder / f"{name}.json").read_text())
    req.pop("$schema")
    return req


# --------------------------------------------------------------- new shape


def test_a_committed_request_is_ready_and_carries_its_file_and_rendered_units():
    req = fixture("pdf-extractor")
    r = check(req, domain=DOMAIN)
    assert r["status"] == "ready", r
    assert "deprecated" not in r
    assert r["file"]["path"] == "workload-requests/field-services/pdf-extractor.json"
    written = json.loads(r["file"]["content"])
    assert written.pop("$schema") == "../request.schema.json"
    assert written == req
    # Render folded in: the same units, byte for byte, the CLI generates.
    expected = Engine(REPO).render(FIXTURES / DOMAIN / "pdf-extractor.json")
    assert r["units"] == [{"path": u.path, "files": u.files, "onboarding": u.onboarding} for u in expected]
    # Each non-prod unit carries its grant instance (the onboarding the pipeline needs).
    assert all(len(u["onboarding"]) == 1 for u in r["units"])
    assert [p["unit"] for p in r["plan"]] == [u.path for u in expected]


def test_a_possible_duplicate_warns_and_never_refuses():
    # D-DUP (R7): pdf-extractor's units are hand-written in this repo, so
    # the registry already has it. The request is still ready.
    r = check(fixture("pdf-extractor"), domain=DOMAIN)
    assert r["status"] == "ready"
    found = {x["name"]: x for x in r["existing"]}
    dev = found["field-services-nonprod-rg-pdf-extractor-dev"]
    assert dev["source"] == "adopted" and dev["owner"] == "field-services-team"
    assert "would create resource group 'rg-pdf-extractor-dev', which this already has" in dev["matches"]
    assert [w for w in r["warnings"] if w.startswith("Possible duplicate")]
    # Nothing like crewboard exists: no 'existing', no warning.
    r = check(CREWBOARD, domain=DOMAIN)
    assert "existing" not in r and not [w for w in r["warnings"] if "duplicate" in w]


def test_find_existing_looks_a_name_up():
    r = call("find_existing", name="ca-pdf-extractor-qa")
    assert "field-services-nonprod-rg-pdf-extractor-qa" in {x["name"] for x in r["matches"]}
    assert call("find_existing", name="no-such-workload-anywhere")["matches"] == []


def test_a_new_request_without_ids_is_ready_with_its_unit_paths():
    r = check(CREWBOARD, domain=DOMAIN)
    assert r["status"] == "ready", r
    assert r["units"] == [
        {"path": "workloads/field-services/nonprod/rg-crewboard-dev"},
        {"path": "workloads/field-services/nonprod/rg-crewboard-qa"},
    ]
    assert "--resolve" in r["unitsNote"]
    assert json.loads(r["file"]["content"])["secretsOfficers"] == [{"name": "Azure - Crewboard Secrets Officers"}]
    dev = r["plan"][0]
    assert dev["platformSupplies"]["containerAppsEnvironment"] == ["cae-fieldservices-dev-eastus2-001 (rg-fieldservices-dev)"]


def test_an_empty_request_asks_for_every_required_section_and_the_domain():
    r = check({})
    assert r["status"] == "needs_info"
    asked = {m["field"] for m in r["missing"]}
    assert asked == {"domain", "workload", "applicationName", "owner", "costCenter", "environments", "githubRepo", "secretsOfficers"}
    assert all(m["question"].strip() for m in r["missing"])


def test_problems_are_the_engines_own_findings():
    bad = {**CREWBOARD, "costCenter": "1234", "skuName": "P1v3"}
    r = check(bad, domain=DOMAIN)
    assert r["status"] == "needs_info"
    by_field = {p["field"]: p["problem"] for p in r["problems"]}
    assert by_field["costCenter"].startswith("request.costCenter: '1234' does not match ^CC-[A-Z0-9-]+$")
    assert by_field["request"] == "request: unknown property 'skuName'"


def test_a_missing_component_field_is_asked_for_by_its_path():
    r = check({**CREWBOARD, "components": [{"name": "crewboard-api"}]}, domain=DOMAIN)
    assert {m["field"] for m in r["missing"]} == {"components[0].archetype"}


@pytest.mark.parametrize("changes, item, words", [
    ({"environments": ["dev", "stg"]}, "environments", 'environment "stg" is not set up for field-services'),
    ({"components": [{"name": "crewboard-api", "archetype": "api-service"}, {"name": "crewboard-worker", "archetype": "worker"}]},
     "components", "D-COMPONENTS"),
])
def test_what_the_platform_cant_build_yet_is_blocked(changes, item, words):
    r = check({**CREWBOARD, **changes}, domain=DOMAIN)
    assert r["status"] == "blocked"
    assert any(b["item"] == item and words in b["reason"] for b in r["blocked"]), r["blocked"]
    assert "file" not in r


def test_an_unknown_domain_is_out_of_scope_and_domains_resolve_loosely():
    r = check(CREWBOARD, domain="pipeline-safety")
    assert r["status"] == "out_of_scope"
    assert "capability-intake" in r["out_of_scope"][0]["escalation"]
    assert check(CREWBOARD, domain="Field Services")["status"] == "ready"


# ------------------------------------------------------------------- MDM

# MDM's topology (domains/mdm.json): one dev tier on its hand-written platform
# (workloads/mdm/nonprod/rg-mdm-shared, rg-mdm-dev), no onboarding block.
VENDOR_SYNC = {
    "workload": "vendor-sync",
    "applicationName": "Vendor Sync",
    "owner": "pike-master-data-team",
    "costCenter": "CC-MDM",
    "environments": ["dev"],
    "githubRepo": "vendor-sync",
    "secretsOfficers": [{"name": "Azure - MDM Non-Prod Secrets Officers"}],
    "messaging": {"queues": [{"name": "vendor-changes", "send": ["vendor-sync"], "listen": ["vendor-sync"]}]},
    "database": {"engine": "postgresql-flexible-server", "profile": "dev-general-purpose"},
}


def test_an_mdm_request_is_ready_on_mdm_s_own_platform():
    r = check(VENDOR_SYNC, domain="mdm")
    assert r["status"] == "ready", r
    assert r["units"] == [{"path": "workloads/mdm/nonprod/rg-vendor-sync-dev"}]
    [dev] = r["plan"]
    supplies = dev["platformSupplies"]
    sub = "/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530"
    assert supplies["containerAppsEnvironment"] == ["cae-mdm-dev-eastus2-001 (rg-mdm-dev)"]
    assert supplies["containerRegistry"] == ["crmdmnonprodeastus2001 (rg-mdm-shared)"]
    assert supplies["logAnalyticsWorkspace"] == [
        f"{sub}/resourceGroups/rg-mdm-dev/providers/Microsoft.OperationalInsights/workspaces/log-mdm-dev-eastus2-001"]
    assert supplies["serviceBusNamespace"] == ["sb-mdm-dev-eastus2-001 (rg-mdm-dev)"]
    assert supplies["postgresSubnet"] == [
        f"{sub}/resourceGroups/rg-mdm-shared/providers/Microsoft.Network/virtualNetworks/vnet-mdm-dev-eastus2-001/subnets/snet-postgres-dev"]
    assert supplies["privateDnsZone"] == [
        "/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink"
        "/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com"]


def test_mdm_dev_renders_onboarding_on_the_new_group_only():
    # Its environment's group, rg-mdm-dev, is itself a granted unit: the live
    # Grantor there is rg-mdm-dev's own, so MDM dev names rg-mdm-dev as
    # sharedGrantsBy and the rendered grant covers only the new group
    # (tests/test_shared_grants.py; Joel, 2026-11-24).
    [dev] = check(VENDOR_SYNC, domain="mdm")["plan"]
    assert (dev["granted"], dev["onboarding"]) == (False, "in-request")


def test_mdm_has_only_a_dev_tier():
    r = check({**VENDOR_SYNC, "environments": ["dev", "qa"]}, domain="mdm")
    assert r["status"] == "blocked"
    assert any(b["item"] == "environments" and 'environment "qa" is not set up for mdm' in b["reason"] for b in r["blocked"]), r


# ------------------------------------------------------------------- edits


def test_an_edit_replaces_one_section_and_the_answer_can_be_edited_again():
    first = check({**CREWBOARD, "owner": "Jane Doe"}, domain=DOMAIN)
    assert first["status"] == "needs_info"
    second = check(first["request"], domain=DOMAIN, edit={"section": "owner", "value": "field-services-team"})
    assert second["status"] == "ready", second
    assert second["request"] == CREWBOARD


def test_an_edit_replaces_the_whole_section_never_merges():
    officers = [{"name": "A"}, {"name": "B"}]
    r = check({**CREWBOARD, "secretsOfficers": officers}, domain=DOMAIN,
              edit={"section": "secretsOfficers", "value": [{"name": "C"}]})
    assert r["request"]["secretsOfficers"] == [{"name": "C"}]
    assert {k: v for k, v in r["request"].items() if k != "secretsOfficers"} == {k: v for k, v in CREWBOARD.items() if k != "secretsOfficers"}


def test_an_edit_to_null_removes_the_section():
    r = check({**CREWBOARD, "components": [{"name": "crewboard", "archetype": "worker"}]}, domain=DOMAIN,
              edit={"section": "components", "value": None})
    assert "components" not in r["request"] and r["status"] == "ready"


@pytest.mark.parametrize("edit, field", [
    ({"section": "skuName", "value": "P1v3"}, "edit.section"),
    ({"section": "owner"}, "edit"),
])
def test_a_bad_edit_is_a_problem_and_changes_nothing(edit, field):
    r = check(CREWBOARD, domain=DOMAIN, edit=edit)
    assert r["status"] == "needs_info"
    assert [p["field"] for p in r["problems"]] == [field]
    assert r["request"] == CREWBOARD


# ------------------------------------------------------------- rulesVersion


@pytest.mark.parametrize("request_, domain", [
    (CREWBOARD, DOMAIN),                                 # ready
    ({}, None),                                          # needs_info
    ({**CREWBOARD, "environments": ["prod"]}, DOMAIN),   # blocked
    (CREWBOARD, "pipeline-safety"),                      # out_of_scope
    (OLD_DATABASE_FORM, None),                           # old shape
])
def test_every_answer_carries_the_rules_version_pinned_with_the_package(request_, domain):
    r = check(request_, domain=domain)
    assert r["rulesVersion"] == PACKAGE_VERSION


def test_every_answer_says_where_its_data_came_from():
    data = check(CREWBOARD, domain=DOMAIN)["data"]
    assert set(data) in ({"available", "commit", "main", "matchesMain"}, {"available", "reason"})


# ------------------------------------------------------ the old shape (adapter)


def test_the_assistants_database_form_still_works_and_is_marked_deprecated():
    r = check(OLD_DATABASE_FORM)
    assert r["status"] == "ready", r
    assert r["deprecated"]["removedIn"] == legacy.REMOVED_IN
    assert [(p["environment"], p["resource"], p["engine"], p["tier"]) for p in r["plan"]] == [
        ("dev", "database", "postgresql-flexible-server", "dev-small")
    ]
    # A database has no request-file section yet, so there is no file.
    assert "file" not in r


def test_the_old_shape_reports_fields_under_their_old_names():
    r = check({**OLD_DATABASE_FORM, "workloadName": None, "owner": "Jane Doe",
               "resources": [{"type": "database", "engine": "postgresql-flexible-server"}]})
    assert r["status"] == "needs_info"
    assert {m["field"] for m in r["missing"]} == {"workloadName", "resources[0] (database).tier", "resources[0] (database).adminGroup"}
    assert [p["field"] for p in r["problems"]] == ["owner"]


def test_the_old_shape_with_an_app_maps_onto_the_request_file():
    r = check(OLD_APP_AND_DATABASE)
    assert r["status"] == "ready", r
    assert r["request"] == {
        **{k: v for k, v in CREWBOARD.items() if k != "environments"},
        "environments": ["dev"],
        "components": [{"name": "crewboard", "archetype": "api-service"}],
    }
    assert r["file"]["path"] == "workload-requests/field-services/crewboard.json"
    assert {p["resource"] for p in r["plan"]} == {"database", "container-app"}


def test_an_old_app_missing_its_group_and_repo_is_asked_under_old_names():
    old = {**OLD_APP_AND_DATABASE, "githubRepo": None, "resources": [{"type": "worker"}]}
    r = check(old)
    assert {m["field"] for m in r["missing"]} == {"githubRepo", "resources[0] (worker).secretsOfficerGroup"}


def test_the_old_shape_cant_be_edited():
    r = check(OLD_DATABASE_FORM, edit={"section": "owner", "value": "x"})
    assert [p["field"] for p in r["problems"]] == ["edit"]


# ------------------------------------------------- what the server tells clients


def test_the_instructions_name_only_things_the_tools_return_or_take():
    caps = call("get_capabilities")
    answers = [
        check(fixture("pdf-extractor"), domain=DOMAIN),
        check({}),
        check(OLD_DATABASE_FORM),
        call("describe_domain", domain=DOMAIN, live=False),
        call("find_existing", name="pdf-extractor"),
        caps,
    ]

    async def tools():
        async with Client(server.mcp) as client:
            return (await client.list_tools()).tools

    listed = anyio.run(tools)
    names = {t.name for t in listed} | {p for t in listed for p in t.input_schema["properties"]}
    keys = set(names)
    for a in answers:
        keys |= set(a)
    keys |= {"live"}  # describe_domain's live section, off above so the test never calls Azure
    for quoted in re.findall(r"'([A-Za-z_]+)'", server.INSTRUCTIONS):
        assert quoted in keys, f"INSTRUCTIONS mention '{quoted}', which no tool takes or returns"
    for status in re.findall(r"status is (\w+)", server.INSTRUCTIONS):
        assert status in {"ready", "needs_info", "blocked", "out_of_scope"}, status
    for tool in re.findall(r"\b([a-z]+_[a-z_]+)\b", server.INSTRUCTIONS):
        if tool in {"needs_info", "out_of_scope", "next_step", "request_fields"}:
            continue
        assert tool in {t.name for t in listed}, f"INSTRUCTIONS name a tool '{tool}' the server doesn't have"
    assert "request_fields" in caps


def test_the_tool_description_and_request_fields_list_every_request_section():
    async def describe():
        async with Client(server.mcp) as client:
            return next(t for t in (await client.list_tools()).tools if t.name == "check_request").description

    description = anyio.run(describe)
    caps = call("get_capabilities")
    schema = Engine(REPO).request_schema()
    for section in schema["properties"]:
        if section == "$schema":
            continue
        assert section in description, section
        assert section in caps["request_fields"], section
    assert "domain" in caps["request_fields"]
    assert legacy.REMOVED_IN in description


def test_a_new_workload_is_ready_and_told_its_pr_carries_the_onboarding():
    r = check(CREWBOARD, domain=DOMAIN)
    assert r["status"] == "ready", r
    assert [(p["granted"], p["onboarding"]) for p in r["plan"]] == [(False, "in-request")] * 2
    [warning] = [w for w in r["warnings"] if "onboard" in w]
    assert "also onboards rg-crewboard-dev, rg-crewboard-qa" in warning
    assert "iac-deploy-workloads-nonprod-rg-grant" in warning
    assert "nonprod-onboarding" in warning
    assert "cloud team creates" not in warning


def test_without_an_onboarding_block_the_cloud_team_still_onboards_by_hand():
    class NoOnboarding(Engine):
        def domain(self, name):
            dom = super().domain(name)
            return dom and {k: v for k, v in dom.items() if k != "onboarding"}

    r = checker.check(NoOnboarding(REPO), CREWBOARD, DOMAIN)
    assert r["status"] == "ready", r
    assert [p["onboarding"] for p in r["plan"]] == ["cloud-team"] * 2
    [warning] = [w for w in r["warnings"] if "onboard" in w]
    assert warning.startswith("First deploy needs cloud-team onboarding for rg-crewboard-dev, rg-crewboard-qa")


def test_a_granted_workload_has_no_onboarding_warning():
    r = check(fixture("pdf-extractor"), domain=DOMAIN)
    assert all(p["granted"] for p in r["plan"])
    assert not any("onboarding" in p for p in r["plan"])
    assert not any("onboard" in w for w in r["warnings"])
