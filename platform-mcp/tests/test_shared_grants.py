"""A tier whose onboarding names sharedGrantsBy (MDM dev, Joel 2026-11-24).

The deploy identity's grants on the tier's registry and environment resource
groups (and its Network Joiner on the Postgres VNet) belong to one unit's
hand-written grant instance. In MDM dev that is rg-mdm-dev's: its app-RG
Grantor is also the environment's, so a rendered instance naming it would
redeploy it with only Container Apps Contributor and stop rg-mdm-dev's
deploys. Rendered instances in such a tier grant on their own resource group
only, and the engine refuses a request the owner's instance doesn't cover."""

import json
import shutil
from pathlib import Path

import pytest

from pike_request_engine import GRANT_INSTANCES, MARKER, Engine

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
DOMAIN = "field-services"
OWNER = "field-services-nonprod-rg-owner-dev"
DEV = f"{GRANT_INSTANCES}/field-services-nonprod-rg-crewboard-dev.bicepparam"

# What the owner's instance must allow: the registry and environment roles,
# and the Postgres VNet for a database request.
COVERS = """param sharedResourceGroups = [
  {
    name: 'rg-fieldservices-shared'
    grantableRoleIds: [
      '7f951dda-4ed3-4680-a7ca-43fe172d538d' // AcrPull
      '8311e382-0749-4cb8-b61a-304f252e45ec' // AcrPush
    ]
    vnetName: 'vnet-fieldservices-nonprod-eastus2-001'
  }
  {
    name: 'rg-fieldservices-dev'
    grantableRoleIds: [
      '358470bc-b998-42bd-ab17-a7e34c199c0f' // Container Apps Contributor
    ]
  }
]
"""


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads").mkdir()
    (tmp_path / GRANT_INSTANCES).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    dom = tmp_path / "domains" / f"{DOMAIN}.json"
    topology = json.loads(dom.read_text())
    topology["tiers"]["dev"]["onboarding"] = {"resourceGroupLocation": "eastus2", "sharedGrantsBy": OWNER}
    dom.write_text(json.dumps(topology))
    owner(tmp_path, COVERS)
    return tmp_path


def owner(root, body, header="// Hand-written grant for the owner unit.\n"):
    (root / GRANT_INSTANCES / f"{OWNER}.bicepparam").write_text(header + "using '../main.bicep'\n\n" + body)


def write(root, **changes):
    req = json.loads(FIXTURE.read_text())
    req.pop("$schema", None)
    req.update(workload="crewboard", githubRepo="crewboard", environments=["dev"])
    req.update(changes)
    path = root / "workload-requests" / DOMAIN / "crewboard.json"
    path.write_text(json.dumps(req, indent=2))
    return path


def topology_findings(root, path):
    return [m for m in Engine(root).validate(path)]


def test_the_rendered_grant_touches_only_its_own_resource_group(root):
    path = write(root, database={"engine": "postgresql-flexible-server"})
    assert topology_findings(root, path) == []
    text = Engine(root).render(path)[0].onboarding[DEV]
    assert text.startswith(MARKER)
    assert "param createAppResourceGroup = true" in text
    assert "param sharedResourceGroups = []" in text
    # No shared Grantor names, no VNet join: those assignments are the owner's.
    assert "grantor:" not in text and "vnetName" not in text and "networkJoinerRoleGuid" not in text
    assert f"are\n// {OWNER}'s" in text


def test_the_schema_takes_names_or_an_owner_never_both(root):
    dom = root / "domains" / f"{DOMAIN}.json"
    topology = json.loads(dom.read_text())
    topology["tiers"]["dev"]["onboarding"]["environmentGrantorAssignmentName"] = "faa4eb77-7a8e-4528-9fb3-b565c644a135"
    dom.write_text(json.dumps(topology))
    assert any("domains/field-services.json" in m for m in topology_findings(root, write(root))), "both accepted"


def test_an_owner_without_its_instance_is_cloud_team_setup(root):
    (root / GRANT_INSTANCES / f"{OWNER}.bicepparam").unlink()
    msgs = topology_findings(root, write(root))
    assert any(f"names sharedGrantsBy {OWNER}, which has no" in m for m in msgs), msgs


def test_the_owner_must_be_hand_written(root):
    owner(root, COVERS, header=MARKER + " from\n")
    msgs = topology_findings(root, write(root))
    assert any("must name a hand-written grant instance" in m for m in msgs), msgs


def test_an_owner_that_does_not_allow_container_apps_contributor_blocks(root):
    owner(root, COVERS.replace("'358470bc-b998-42bd-ab17-a7e34c199c0f' // Container Apps Contributor", ""))
    msgs = topology_findings(root, write(root))
    assert any("doesn't give Container Apps Contributor" in m for m in msgs), msgs


def test_a_database_needs_the_owner_s_vnet_join(root):
    owner(root, COVERS.replace("    vnetName: 'vnet-fieldservices-nonprod-eastus2-001'\n", ""))
    assert not any("Network Joiner" in m for m in topology_findings(root, write(root)))
    msgs = topology_findings(root, write(root, database={"engine": "postgresql-flexible-server"}))
    assert any("Network Joiner on the Postgres VNet" in m for m in msgs), msgs


def test_job_run_alerts_need_the_environment_reader_it_cannot_give(root):
    path = write(
        root,
        components=[{"name": "crewboard", "archetype": "container-apps-job", "alerts": True}],
        jobs=[{"name": "crewboard", "trigger": "schedule", "cron": "0 */2 * * *", "timeoutSeconds": 3600, "missedRunAlertHours": 3}],
        monitoring={"alertEmails": ["fs-ops@pike.com"]},
    )
    msgs = topology_findings(root, path)
    assert any("job run alerts" in m and "need Reader on cae-fieldservices-dev-eastus2-001" in m for m in msgs), msgs


def test_mdm_dev_s_owner_covers_expense_writeback():
    # The real repo: rg-mdm-dev's hand-written instance gives what
    # expense-writeback (with its database) needs, and its rendered grant
    # leaves every shared assignment alone.
    engine = Engine(REPO)
    path = REPO / "workload-requests/mdm/expense-writeback.json"
    assert engine.validate(path) == []
    text = engine.render(path)[0].onboarding[f"{GRANT_INSTANCES}/mdm-nonprod-rg-expense-writeback-dev.bicepparam"]
    assert "param sharedResourceGroups = []" in text
    assert "268fba63-448f-52e4-a34d-a7ea556fd1a6" not in text  # rg-mdm-dev's Grantor
