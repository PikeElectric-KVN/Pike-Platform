"""Behaviour tests for the platform rules, run against a real pike-platform
checkout (PIKE_PLATFORM_REPO, default: the repo this folder is in). They assert on the
request outcomes a developer would see, not on internals.

The check_request tests here send the old request shape, which the
compatibility adapter (legacy.py) accepts until rules version 0.2.0. They're
the old behaviour that must keep working until then; delete them with the
adapter. The request-file shape is tested in test_check_request.py."""

import json
import re
from pathlib import Path

import pytest

from pike_platform_mcp import rules

COMPLETE = {
    "domain": "field-services",
    "workloadName": "crewboard",
    "environments": ["dev"],
    "applicationName": "Crew Board",
    "owner": "field-services-team",
    "costCenter": "CC-FIELDSERVICES",
    "githubRepo": "PikeElectric/crewboard",
    "resources": [
        {"type": "database", "engine": "postgresql-flexible-server", "tier": "dev-small", "adminGroup": "Azure - crewboard DB Admins"},
        {"type": "container-app", "archetype": "api-service", "secretsOfficerGroup": "Azure - crewboard Secrets Officers"},
    ],
}


def with_(**changes):
    return {**COMPLETE, **changes}


def test_complete_request_is_ready_and_platform_supplies_topology():
    r = rules.check_request(COMPLETE)
    assert r["status"] == "ready", r
    app = next(p for p in r["plan"] if p["resource"] == "container-app")
    assert any("cae-fieldservices-dev" in x for x in app["platformSupplies"]["containerAppsEnvironment"])
    assert any("crfieldservicesnonprod" in x for x in app["platformSupplies"]["containerRegistry"])


def test_every_old_shape_answer_is_marked_deprecated():
    for request in (COMPLETE, {"resources": []}, with_(domain="pipeline-safety")):
        assert rules.check_request(request)["deprecated"]["removedIn"] == "0.2.0"


def test_empty_request_asks_the_basic_questions():
    r = rules.check_request({"resources": []})
    assert r["status"] == "needs_info"
    asked = {m["field"] for m in r["missing"]}
    assert {"domain", "environments", "workloadName", "owner", "costCenter", "resources"} <= asked


def test_loose_wording_is_understood_and_follow_ups_asked():
    r = rules.check_request(with_(resources=[{"type": "postgres"}, {"type": "worker"}], githubRepo=None))
    assert r["status"] == "needs_info"
    asked = {m["field"] for m in r["missing"]}
    assert "resources[0] (postgres).tier" in asked
    assert "resources[1] (worker).secretsOfficerGroup" in asked
    assert "githubRepo" in asked


def test_unsupported_resource_is_out_of_scope_with_escalation():
    r = rules.check_request(with_(resources=COMPLETE["resources"] + [{"type": "cosmos db"}]))
    assert r["status"] == "out_of_scope"
    assert r["out_of_scope"][0]["item"] == "cosmos db"
    assert "capability-intake" in r["out_of_scope"][0]["escalation"]


def test_network_and_rbac_are_cloud_team_only():
    r = rules.check_request(with_(resources=[{"type": "subnet"}, {"type": "role-assignment"}]))
    assert r["status"] == "out_of_scope"
    assert all("cloud-team-only" in o["reason"] for o in r["out_of_scope"])



@pytest.mark.parametrize("asked", ["load-balancer", "load balancer", "Load Balancer", "loadbalancer", "lb"])
def test_a_load_balancer_is_cloud_team_network_work(asked):
    # docs/plans/load-balancer.md LB5: internal load balancers are built by
    # the cloud team with the workload they front, never self-service.
    r = rules.check_request(with_(resources=[{"type": asked}]))
    assert r["status"] == "out_of_scope", r
    assert all("cloud-team-only" in o["reason"] for o in r["out_of_scope"])

def test_dev_tier_refused_in_prod_and_prod_says_how_it_deploys():
    r = rules.check_request(with_(environments=["prod"], resources=[COMPLETE["resources"][0]]))
    assert any("dev/staging only" in p["problem"] for p in r["problems"])
    assert any(w.startswith("prod: ") and "deploy-prod.yml" in w for w in r["warnings"])


def test_unknown_domain_is_out_of_scope():
    r = rules.check_request(with_(domain="pipeline-safety"))
    assert r["status"] == "out_of_scope"
    assert "new domain" in r["out_of_scope"][0]["reason"].lower() or "doesn't exist" in r["out_of_scope"][0]["reason"]


def test_person_as_owner_and_bad_cost_center_are_problems():
    r = rules.check_request(with_(owner="jane.doe@pike.com", costCenter="1234"))
    assert r["status"] == "needs_info"
    assert {p["field"] for p in r["problems"]} == {"owner", "costCenter"}


@pytest.mark.parametrize("owner", ["Field_Services", "FieldServices", "field_services", "-field-services", "field.services"])
def test_owner_outside_the_request_schema_pattern_is_a_problem(owner):
    r = rules.check_request(with_(owner=owner))
    assert [p["field"] for p in r["problems"]] == ["owner"]


@pytest.mark.parametrize("owner", ["field-services-team", "it-infrastructure", "team2"])
def test_owner_inside_the_request_schema_pattern_is_accepted(owner):
    r = rules.check_request(with_(owner=owner))
    assert not [p for p in r["problems"] if p["field"] == "owner"]


def test_every_unsupported_entry_explains_itself():
    for name, entry in rules._caps()["unsupported"].items():
        assert entry["reason"].strip(), name
        r = rules.check_request(with_(resources=[{"type": entry["aliases"][0]}]))
        assert r["status"] == "out_of_scope", name


NONPROD_SUB = "03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"  # Field Services - Non-Prod, from its unit.json


def fake_graph(rgs, resources):
    def graph(query, subscriptions):
        assert NONPROD_SUB in subscriptions
        return rgs if query.startswith("resourcecontainers") else resources
    return graph


def test_live_view_reports_drift_against_the_repo():
    live = rules.live_view(
        "field-services",
        graph=fake_graph(
            rgs=[
                {"name": "rg-fieldservices-dev", "subscriptionId": NONPROD_SUB},
                {"name": "rg-fieldservices-handmade", "subscriptionId": NONPROD_SUB},
                {"name": "rg-cae-fieldservices-dev-eastus2-001-managed", "subscriptionId": NONPROD_SUB,
                 "managedBy": "/subscriptions/x/resourcegroups/rg-fieldservices-dev/providers/microsoft.app/managedenvironments/cae"},
            ],
            resources=[
                {"name": "cae-fieldservices-dev-eastus2-001", "type": "microsoft.app/managedenvironments",
                 "resourceGroup": "rg-fieldservices-dev", "subscriptionId": NONPROD_SUB},
                {"name": "vm-made-in-portal", "type": "microsoft.compute/virtualmachines",
                 "resourceGroup": "rg-fieldservices-dev", "subscriptionId": NONPROD_SUB},
                {"name": "kv-crewboard-dev-x7q", "type": "microsoft.keyvault/vaults", "tags": {"ManagedBy": "pike-platform"},
                 "resourceGroup": "rg-fieldservices-dev", "subscriptionId": NONPROD_SUB},
            ],
        ),
    )
    assert live["available"]
    dev = live["resourceGroups"]["rg-fieldservices-dev"]
    assert dev["inAzure"] == 3 and dev["taggedAsIaC"] == 1 and dev["notInRepoCount"] == 1
    assert dev["notInRepo"][0]["name"] == "vm-made-in-portal"
    assert live["resourceGroupsWithoutUnit"] == ["rg-fieldservices-handmade"]
    assert "rg-fieldservices-qa" in live["unitsNotFoundInAzure"]
    assert "cloud-team" in live["note"]


def test_check_request_never_calls_azure(monkeypatch):
    # describe_domain's tests run on a fixture topology (test_topology.py).
    monkeypatch.setattr(rules, "_graph", lambda *a: (_ for _ in ()).throw(AssertionError("called Azure")))
    assert rules.check_request(COMPLETE)["status"] == "ready"


MCP_DIR = Path(rules.__file__).resolve().parent


def test_extending_guide_names_only_functions_that_exist():
    guide = (MCP_DIR.parent / "EXTENDING.md").read_text()
    source = "".join(p.read_text() for p in MCP_DIR.glob("*.py"))
    # Private helpers (`_name`) the guide tells you to edit, and check_request.
    named = set(re.findall(r"`(_[a-z][a-z0-9_]*)`", guide)) | {"check_request"}
    for name in named:
        assert f"def {name}(" in source, f"EXTENDING.md names `{name}`, which the server doesn't define"


def test_catalogs_that_say_the_mcp_reads_them_are_read():
    source = (MCP_DIR / "rules.py").read_text()
    for catalog in sorted(rules.platform_repo().glob("golden-paths/*/catalog.json")):
        comment = json.loads(catalog.read_text()).get("$comment", "")
        if re.search(r"MCP reads it", comment):
            rel = catalog.relative_to(rules.platform_repo()).as_posix()
            assert rel in source, f"{rel} says the MCP reads it, but rules.py doesn't"


def test_storage_in_the_old_shape_points_at_the_request_file_section():
    # Storage is supported (Field Services storage-ready, 2026-11-11), but only
    # as the request file's storage section; the old shape can't express it.
    r = rules.check_request(with_(resources=[{"type": "blob-storage"}]))
    assert r["status"] == "out_of_scope"
    assert "'storage' section" in r["out_of_scope"][0]["reason"]
    assert "isn't in the platform catalog" not in r["out_of_scope"][0]["reason"]
