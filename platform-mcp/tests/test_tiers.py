"""Tier policy in the engine (implementation plan G4, M8, A0). Accepted
2026-11-05: refuse, not raise; the same guard runs on catalog edits.

A prod request that needs more than a shared instance it uses delivers is
refused, with the reason and the escalation route, and the shared instance
is left as it is. The creation-only guard refuses a resolved change to a
creation-only setting of anything that already exists, whether a request,
a catalog edit or a domain file caused it.

Throwaway roots get the real schemas, capability folders and modules, and a
copy of field-services with a dev and a prod Service Bus namespace, so
nothing here depends on what the real domain files hold."""

import json
import shutil
import subprocess
from pathlib import Path

import anyio
import pytest
from mcp import Client

from pike_platform_mcp import server
from pike_request_engine import Engine
from pike_request_engine import tiers
from pike_request_engine.__main__ import main as cli
from pike_request_engine.capabilities import write_request_schema

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
DOMAIN = "field-services"
DEV_NAMESPACE = {"namespaceName": "sb-fieldservices-dev-eastus2-001", "resourceGroupName": "rg-fieldservices-dev"}
PROD_NAMESPACE = {"namespaceName": "sb-fieldservices-prod-eastus2-001", "resourceGroupName": "rg-fieldservices-prod"}
MESSAGING = {"queues": [{"name": "work-items", "send": ["crewboard"], "listen": ["crewboard"]}]}
# A prod profile below zonal: what pinning a live non-HA instance looks like.
NON_HA = {
    "stage": "prod",
    "resilience": "none",
    "rtoMinutes": None,
    "rpoMinutes": None,
    "description": "Fixture: a live prod namespace with no zone redundancy, pinned as it is.",
    "settings": {"skuName": "Basic"},
}


def edit_json(path, change):
    value = json.loads(path.read_text())
    change(value)
    path.write_text(json.dumps(value, indent=2))


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads" / DOMAIN).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "modules").symlink_to(REPO / "modules")

    def topology(dom):
        dom["tiers"]["dev"]["serviceBus"] = dict(DEV_NAMESPACE)
        # The real prod tier without its rendered grant (the prod grant
        # module has no Service Bus grants), plus a namespace.
        prod = {k: v for k, v in dom["tiers"]["prod"].items() if k != "prodGrant"}
        prod.update(serviceBus=dict(PROD_NAMESPACE))
        dom["tiers"]["prod"] = prod

    edit_json(tmp_path / "domains" / f"{DOMAIN}.json", topology)
    return tmp_path


def request(**changes):
    req = json.loads(FIXTURE.read_text())
    req.pop("$schema")
    req.update(workload="crewboard", githubRepo="crewboard", environments=["dev", "prod"], messaging=MESSAGING)
    for k, v in changes.items():
        if v is None:
            req.pop(k, None)
        else:
            req[k] = v
    return req


def findings(root, req):
    return Engine(root).findings(req, DOMAIN, req["workload"])


def of_kind(found, kind):
    return [m for k, _, m in found if k == kind]


def non_ha_prod_namespace(root):
    edit_json(root / "capabilities/messaging/catalog.json", lambda c: c["profiles"].update({"prod-non-ha": NON_HA}))
    edit_json(root / "domains" / f"{DOMAIN}.json", lambda d: d["tiers"]["prod"]["serviceBus"].update(profile="prod-non-ha"))


# --------------------------------------------- refuse, not raise: requests


def test_the_real_catalogs_state_every_profiles_tier_and_recovery():
    for name, cat in Engine(REPO).capabilities.items():
        for pname, spec in cat["profiles"].items():
            assert {"resilience", "rtoMinutes", "rpoMinutes"} <= spec.keys(), (name, pname)
        assert tiers.RANK[cat["profiles"][cat["prod"]["default"]]["resilience"]] >= tiers.RANK["zonal"], name
    assert Engine(REPO).capabilities["messaging"]["sharedIn"] == "serviceBus"


def test_a_prod_request_on_a_zonal_shared_namespace_passes_at_the_default(root):
    found = findings(root, request())
    assert of_kind(found, "refused") == [] and of_kind(found, "problem") == []


def test_a_request_that_states_zonal_within_what_the_namespace_delivers_passes(root):
    # prod-premium commits to no regional recovery time, so only the level is compared.
    found = findings(root, request(prod={"resilience": {"profile": "zonal"}}))
    assert of_kind(found, "refused") == []


def test_a_non_prod_request_is_never_compared(root):
    non_ha_prod_namespace(root)
    found = findings(root, request(environments=["dev"]))
    assert of_kind(found, "refused") == []


def test_a_prod_component_on_a_non_ha_shared_resource_is_refused_not_raised(root):
    non_ha_prod_namespace(root)
    before = (root / "domains" / f"{DOMAIN}.json").read_text()
    [refusal] = of_kind(findings(root, request()), "refused")
    for words in ("sb-fieldservices-prod-eastus2-001", 'profile "prod-non-ha"', "its resilience is none, below zonal",
                  "refuses rather than raise a shared resource", "ask the cloud team", tiers.ESCALATION):
        assert words in refusal, refusal
    # Nothing was raised: the domain file is untouched.
    assert (root / "domains" / f"{DOMAIN}.json").read_text() == before


def test_a_regional_rto_the_shared_profile_cant_meet_is_refused(root):
    # The strategy's example: zonal with a 15-minute regional RTO.
    req = request(prod={"resilience": {"profile": "zonal", "rtoMinutes": 15, "rpoMinutes": 5}})
    [refusal] = of_kind(findings(root, req), "refused")
    assert "its RTO after a regional outage is no committed time, and this needs 15 minutes" in refusal
    assert "its RPO after a regional outage is no committed time, and this needs 5 minutes" in refusal


def test_a_shared_profile_that_meets_the_stated_rto_and_rpo_passes(root):
    edit_json(root / "capabilities/messaging/catalog.json",
              lambda c: c["profiles"]["prod-premium"].update(rtoMinutes=10, rpoMinutes=1))
    req = request(prod={"resilience": {"profile": "zonal", "rtoMinutes": 15, "rpoMinutes": 5}})
    assert of_kind(findings(root, req), "refused") == []


def test_above_zonal_is_refused_until_the_secondary_region_exists_and_needs_a_justification(root):
    found = findings(root, request(prod={"resilience": {"profile": "regional-dr"}}))
    refused = of_kind(found, "refused")
    assert any('resilience "regional-dr" isn\'t available yet' in m and "D-REGION" in m for m in refused), refused
    # The zonal namespace can't serve it either.
    assert any("below regional-dr" in m for m in refused), refused
    assert [f for k, f, _ in found if k == "required"] == ["request.prod.resilience.justification"]


def test_resilience_on_a_non_prod_request_is_a_problem(root):
    found = findings(root, request(environments=["dev"], prod={"resilience": {"profile": "zonal"}}))
    assert any("prod isn't one of the environments" in m for m in of_kind(found, "problem"))


def test_a_shared_instance_on_an_unknown_profile_is_cloud_team_setup(root):
    edit_json(root / "domains" / f"{DOMAIN}.json", lambda d: d["tiers"]["prod"]["serviceBus"].update(profile="prod-gold"))
    assert any('names profile "prod-gold"' in m for m in of_kind(findings(root, request()), "topology"))


def test_ci_refuses_to_generate_a_refused_request(root):
    non_ha_prod_namespace(root)
    path = root / "workload-requests" / DOMAIN / "crewboard.json"
    path.write_text(json.dumps(request(), indent=2))
    report = Engine(root).generate([path])
    assert report.units == [] and any("refuses rather than raise" in p for p in report.problems)


# ------------------------------------------------------------ check_request


def call(tool, **arguments):
    async def run():
        async with Client(server.mcp) as client:
            result = await client.call_tool(tool, arguments)
            assert not result.is_error, result.content
            return result.structured_content

    return anyio.run(run)


@pytest.fixture
def repo(root, monkeypatch):
    monkeypatch.setenv("PIKE_PLATFORM_REPO", str(root))
    return root


def test_check_request_refuses_with_the_reason_and_the_escalation_route(repo):
    non_ha_prod_namespace(repo)
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "out_of_scope"
    [item] = r["out_of_scope"]
    assert item["item"] == "messaging" and item["escalation"].startswith("docs/capability-intake.md")
    assert "below zonal" in item["reason"]


def test_check_request_asks_for_the_justification_above_zonal(repo):
    r = call("check_request", request=request(prod={"resilience": {"profile": "regional-dr"}}), domain=DOMAIN)
    assert r["status"] == "out_of_scope"
    assert any(m["field"] == "prod.resilience.justification" and "cost decision" in m["question"] for m in r["missing"])


def test_check_request_passes_prod_at_the_default_and_says_so(repo):
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "ready", r
    assert any(w.startswith("prod: no resilience stated, so it gets zonal") for w in r["warnings"])
    r = call("check_request", request=request(prod={"resilience": {"profile": "zonal"}}), domain=DOMAIN)
    assert r["status"] == "ready" and not any("no resilience stated" in w for w in r["warnings"])


# ------------------------------------------------- the creation-only guard


def git(root, *args):
    subprocess.run(["git", "-C", str(root), *args], check=True, capture_output=True)


@pytest.fixture
def history(root):
    """root as a git repo with one commit, the base the guard compares with."""
    git(root, "init", "-q")
    git(root, "-c", "user.email=t@example.com", "-c", "user.name=t", "add", "-A")
    git(root, "-c", "user.email=t@example.com", "-c", "user.name=t", "commit", "-qm", "base")
    return root


def guard(root, capsys):
    code = cli(["--root", str(root), "--guard", "--base", "HEAD"])
    return code, json.loads(capsys.readouterr().out)["refused"]


def postgres(root, change):
    edit_json(root / "capabilities/postgresql-flexible-server/catalog.json", change)


def test_an_unchanged_tree_passes(history, capsys):
    assert guard(history, capsys) == (0, [])


def test_a_catalog_edit_to_a_creation_only_setting_is_refused(history, capsys):
    postgres(history, lambda c: c["profiles"]["prod-standard"]["settings"].update(geoRedundantBackup="Disabled"))
    code, [refusal] = guard(history, capsys)
    assert code == 1
    for words in ('capabilities/postgresql-flexible-server profile "prod-standard"', 'geoRedundantBackup would change from "Enabled" to "Disabled"',
                  "Azure can't turn geo-redundant backup on or off", "refused, not applied", "add a new profile", tiers.ESCALATION):
        assert words in refusal, refusal


def test_setting_a_creation_only_value_a_profile_left_to_the_module_is_a_change_too(history, capsys):
    # The live non-prod servers have geo-backup on from the module default (G5 inventory).
    postgres(history, lambda c: c["profiles"]["dev-small"]["settings"].update(geoRedundantBackup="Disabled"))
    code, [refusal] = guard(history, capsys)
    assert code == 1 and "from unset (the module's default) to \"Disabled\"" in refusal


def test_dropping_the_marker_in_the_same_edit_doesnt_get_past_the_guard(history, capsys):
    def change(c):
        c["profiles"]["prod-standard"]["settings"]["geoRedundantBackup"] = "Disabled"
        c["creationOnly"] = {}
    postgres(history, change)
    assert guard(history, capsys)[0] == 1


def test_other_settings_and_new_profiles_pass(history, capsys):
    def change(c):
        c["profiles"]["prod-standard"]["settings"]["skuName"] = "Standard_D8ds_v5"
        c["profiles"]["prod-no-geo"] = {**c["profiles"]["prod-standard"], "settings": {**c["profiles"]["prod-standard"]["settings"], "geoRedundantBackup": "Disabled"}}
    postgres(history, change)
    assert guard(history, capsys) == (0, [])


def test_a_domain_edit_that_moves_a_shared_instance_across_a_creation_only_setting_is_refused(history, capsys):
    def change(c):
        c["creationOnly"] = {"skuName": "Fixture: treated as fixed at creation."}
        c["profiles"]["prod-non-ha"] = NON_HA
    edit_json(history / "capabilities/messaging/catalog.json", change)
    git(history, "-c", "user.email=t@example.com", "-c", "user.name=t", "commit", "-qam", "marker")
    edit_json(history / "domains" / f"{DOMAIN}.json", lambda d: d["tiers"]["prod"]["serviceBus"].update(profile="prod-non-ha"))
    code, [refusal] = guard(history, capsys)
    assert code == 1
    assert refusal.startswith(f"domains/{DOMAIN}.json tiers.prod.serviceBus: skuName would change")
    assert '(profile "prod-premium" to "prod-non-ha")' in refusal


# A capability whose requests get their own resource (none do yet; databases
# become request sections in P3), with a zonal and a regional-dr prod profile.
OWN = {
    "$schema": "../capability.schema.json",
    "capability": "fixture-db",
    "status": "supported",
    "description": "Fixture: a per-request database.",
    "module": "modules/postgresql-flexible-server",
    "requestSection": "fixtureDb",
    "nonprod": {"default": "dev", "fallbacks": []},
    "prod": {"default": "prod-zonal"},
    "profiles": {
        "dev": {"stage": "nonprod", "resilience": "none", "rtoMinutes": None, "rpoMinutes": None, "description": "d", "settings": {"geoRedundantBackup": "Disabled"}},
        "prod-zonal": {"stage": "prod", "resilience": "zonal", "rtoMinutes": 720, "rpoMinutes": 60, "description": "z", "settings": {"geoRedundantBackup": "Enabled"}},
        "prod-dr": {"stage": "prod", "resilience": "regional-dr", "rtoMinutes": 60, "rpoMinutes": 5, "description": "r", "settings": {"geoRedundantBackup": "Disabled"}},
    },
    "creationOnly": {"geoRedundantBackup": "Fixture: fixed at creation."},
}


@pytest.fixture
def own(root):
    (root / "capabilities/fixture-db").mkdir()
    (root / "capabilities/fixture-db/catalog.json").write_text(json.dumps(OWN))
    (root / "capabilities/fixture-db/request-section.schema.json").write_text(json.dumps({"type": "object"}))
    write_request_schema(root, Engine(root).capabilities)
    committed = request(fixtureDb={})
    (root / "workload-requests" / DOMAIN / "crewboard.json").write_text(json.dumps(committed, indent=2))
    return root


def test_a_request_moving_its_own_resource_across_a_creation_only_setting_is_refused(own, capsys):
    path = own / "workload-requests" / DOMAIN / "crewboard.json"
    git(own, "init", "-q")
    git(own, "add", "-A")
    git(own, "-c", "user.email=t@example.com", "-c", "user.name=t", "commit", "-qm", "base")
    edit_json(path, lambda r: r.update(prod={"resilience": {"profile": "regional-dr", "justification": "dispatch"}}))
    code, [refusal] = guard(own, capsys)
    assert code == 1
    assert refusal.startswith(f"workload-requests/{DOMAIN}/crewboard.json prod fixtureDb: geoRedundantBackup would change")
    assert '(profile "prod-zonal" to "prod-dr")' in refusal


def test_check_request_runs_the_guard_against_the_committed_request(own, monkeypatch):
    monkeypatch.setenv("PIKE_PLATFORM_REPO", str(own))
    req = request(fixtureDb={}, prod={"resilience": {"profile": "regional-dr", "justification": "dispatch"}})
    r = call("check_request", request=req, domain=DOMAIN)
    guarded = [i for i in r["out_of_scope"] if i["item"] == "creation-only setting"]
    assert len(guarded) == 1 and "geoRedundantBackup would change" in guarded[0]["reason"]
    assert guarded[0]["escalation"].startswith("docs/capability-intake.md")
    # A new environment builds something new, so the guard has nothing to compare.
    r = call("check_request", request=request(workload="newboard", githubRepo="newboard", fixtureDb={}), domain=DOMAIN)
    assert not [i for i in r["out_of_scope"] if i["item"] == "creation-only setting"]


def test_a_base_that_cant_be_read_fails_loudly(root, capsys):
    assert cli(["--root", str(root), "--guard", "--base", "HEAD"]) == 1


def test_ci_runs_the_guard_on_every_catalog_domain_and_request_edit():
    workflow = (REPO / ".github/workflows/iac-ci.yml").read_text()
    assert 'generate-from-request.sh --guard --base "$(git merge-base "origin/$BASE_REF" HEAD)"' in workflow
    relevant = workflow.split("            relevant:\n", 1)[1].split("what_if_gate:", 1)[0]
    for path in ("'capabilities/**'", "'domains/**'", "'workload-requests/**'"):
        assert path in relevant, path



def test_get_capabilities_says_what_each_profile_commits_to():
    offer = Engine(REPO).offer()
    assert offer["families"]["database"]["postgresql-flexible-server"]["resilience"]["prod-standard"] == {
        "resilience": "zonal", "rtoMinutes": 720, "rpoMinutes": 60,
    }
    assert offer["supported"]["messaging"]["resilience"]["nonprod-standard"] == {
        "resilience": "none", "rtoMinutes": None, "rpoMinutes": None,
    }
