"""New-domain kit (plan A-4): pike_request_engine.domain_kit renders a new
domain's onboarding grant, Secrets Officers group, topology file, onboarding
roles' scope entry and merge-policy entry from one domain description.

Two kinds of test:
- the shared constants (platform/onboarding/nonprod.json) are the values the
  hand-written Field Services and MDM pieces use, so a rendered domain gets
  exactly what those got;
- renders of a made-up domain, checked against the schemas and the modules
  they feed, and against MDM's hand-written pieces where the shape is the same.
"""

import copy
import json
import re
import subprocess
from pathlib import Path

import pytest
from jsonschema import Draft202012Validator

from pike_request_engine import domain_kit as kit

REPO = Path(__file__).resolve().parents[2]
CONSTS = json.loads((REPO / "platform/onboarding/nonprod.json").read_text())
SUB = "11111111-2222-3333-4444-555555555555"

DESC = {
    "domain": "acme",
    "displayName": "Acme Services",
    "owner": "pike-acme-team",
    "costCenter": "CC-ACME",
    "applicationName": "Acme Platform",
    "team": {"developers": "acme-developers", "leads": "acme-leads"},
    "bands": {"nonprod": {"subscriptionId": SUB, "addressBlock": "10.240.160.0/22", "tiers": ["dev", "qa", "uat"],
                          "serviceBus": False, "storage": False}},
}


def desc(**band):
    d = copy.deepcopy(DESC)
    d["bands"]["nonprod"].update(band)
    return d


def _params(path: str) -> dict[str, str]:
    """A bicepparam's single-line params, raw (comments stripped)."""
    out = {}
    for line in (REPO / path).read_text().splitlines():
        m = re.match(r"^param (\w+) = '([^']*)'", line)
        if m:
            out[m.group(1)] = m.group(2)
    return out


def _build_params(text: str, using_dir: Path, tmp_path: Path) -> dict:
    """Compile a rendered bicepparam beside its module, as bicep would."""
    f = using_dir / f"zz-test-{tmp_path.name}.bicepparam"
    f.write_text(text)
    try:
        out = subprocess.run(["az", "bicep", "build-params", "--file", str(f), "--stdout"], capture_output=True, text=True)
    finally:
        f.unlink()
    assert out.returncode == 0, out.stderr
    return json.loads(json.loads(out.stdout)["parametersJson"])["parameters"]


# ------------------------------------------------------------ the constants

def test_the_constants_match_their_schema():
    schema = json.loads((REPO / "platform/onboarding/onboarding.schema.json").read_text())
    assert list(Draft202012Validator(schema).iter_errors(CONSTS)) == []


@pytest.mark.parametrize("instance", ["mdm-nonprod", "field-services-nonprod"])
def test_the_onboarding_constants_are_the_hand_written_instances(instance):
    p = _params(f"modules/iac-onboard-nonprod-grant/instances/{instance}.bicepparam")
    assert p["onboardIdentitySubscriptionId"] == CONSTS["onboardIdentity"]["subscriptionId"]
    assert p["onboardIdentityResourceGroupName"] == CONSTS["onboardIdentity"]["resourceGroupName"]
    assert p["onboardIdentityName"] == CONSTS["onboardIdentity"]["name"]
    assert p["creatorRoleGuid"] == CONSTS["roles"]["creator"]
    assert p["onboardingGrantorRoleGuid"] == CONSTS["roles"]["onboardingGrantor"]
    assert p["deployGrantorRoleGuid"] == CONSTS["roles"]["deployGrantor"]
    assert p["whatIfOperatorRoleGuid"] == CONSTS["roles"]["whatIfOperator"]
    assert p["networkJoinerRoleGuid"] == CONSTS["roles"]["networkJoiner"]
    assert p["networkJoinPrincipalId"] == CONSTS["deployPrincipalId"]
    assert p["actionGroupId"] == CONSTS["alert"]["actionGroupId"]
    assert (p["costCenter"], p["owner"], p["applicationName"]) == (
        CONSTS["alert"]["costCenter"], CONSTS["alert"]["owner"], CONSTS["alert"]["applicationName"])


def test_the_onboarding_constants_are_field_services_topology():
    o = json.loads((REPO / "domains/field-services.json").read_text())["onboarding"]
    r = CONSTS["roles"]
    assert (o["deployPrincipalId"], o["planPrincipalId"]) == (CONSTS["deployPrincipalId"], CONSTS["planPrincipalId"])
    assert (o["grantorRoleGuid"], o["whatIfOperatorRoleGuid"], o["networkJoinerRoleGuid"]) == (
        r["deployGrantor"], r["whatIfOperator"], r["networkJoiner"])
    assert (o["deploymentRecordsRoleGuid"], o["blobContainersRoleGuid"]) == (r["deploymentRecords"], r["blobContainers"])


def test_the_secrets_officers_owner_is_mdms():
    text = (REPO / "modules/entra-security-group/instances/mdm-nonprod-secrets-officers.bicepparam").read_text()
    assert all(o in text for o in CONSTS["secretsOfficersOwnerIds"])


def test_the_roles_scope_list_is_data_and_compiles_to_the_same_scopes():
    data = json.loads((REPO / kit.ASSIGNABLE).read_text())
    out = subprocess.run(["az", "bicep", "build-params", "--file",
                          str(REPO / "modules/iac-onboard-nonprod-roles/instances/roles.bicepparam"), "--stdout"],
                         capture_output=True, text=True, check=True)
    scopes = json.loads(json.loads(out.stdout)["parametersJson"])["parameters"]["assignableScopes"]["value"]
    assert scopes == [f"/subscriptions/{s['subscriptionId']}" for s in data["subscriptions"]]
    # Field Services and MDM only, both hand-maintained (D5: no third domain yet).
    assert [s.get("domainRequest") for s in data["subscriptions"]] == [None, None]


# ------------------------------------------------------------ names and subnets

def test_names_follow_the_modules_that_create_them():
    n = kit.names(DESC)
    assert n["registry"] == "cracmenonprodeastus2001"
    assert n["virtualNetwork"] == "vnet-acme-dev-eastus2-001"
    assert n["tiers"]["qa"]["containerAppsEnvironment"] == "cae-acme-qa-eastus2-001"
    assert n["tiers"]["dev"]["storageAccount"] == "stacmedeveastus2001"
    assert n["tiers"]["uat"]["unit"] == "acme-nonprod-rg-acme-uat"


def test_mdms_names_come_out_as_mdm_has_them():
    # The conventions are MDM's: its live names, rendered from a description.
    mdm = copy.deepcopy(DESC)
    mdm.update(domain="mdm", displayName="Master Data Platform")
    n = kit.names(mdm)
    topo = json.loads((REPO / "domains/mdm.json").read_text())
    dev = topo["tiers"]["dev"]
    assert n["registry"] == dev["sharedAcrName"]
    assert n["sharedResourceGroup"] == dev["sharedAcrResourceGroupName"]
    assert n["tiers"]["dev"]["containerAppsEnvironment"] == dev["containerAppsEnvironmentName"]
    assert n["tiers"]["dev"]["serviceBusNamespace"] == dev["serviceBus"]["namespaceName"]
    assert n["virtualNetwork"] == topo["bands"]["nonprod"]["virtualNetworks"][0]["name"]
    assert dev["dependsOn"] == [n["subscriptionUnit"], n["sharedUnit"], n["tiers"]["dev"]["unit"]]


def test_mdms_dev_subnets_come_out_as_rg_mdm_shared_declares_them():
    text = (REPO / "workloads/mdm/nonprod/rg-mdm-shared/main.bicepparam").read_text()
    live = dict(re.findall(r"name: '(snet-[a-z-]+)', addressPrefix: '([0-9./]+)'", text))
    rendered = {s["name"]: s["addressPrefix"] for s in kit.subnets("10.240.44.0/22", ["dev", "qa", "uat"])}
    assert {k: rendered[k] for k in live} == live


def test_the_tier_subnets_tile_the_block_without_overlap():
    import ipaddress
    subs = [ipaddress.ip_network(s["addressPrefix"]) for s in kit.subnets("10.240.160.0/22", ["dev", "qa", "uat"])]
    block = ipaddress.ip_network("10.240.160.0/22")
    assert all(s.subnet_of(block) for s in subs)
    assert not any(a.overlaps(b) for i, a in enumerate(subs) for b in subs[i + 1:])
    assert len(subs) == 9


def test_a_block_that_isnt_a_22_isnt_renderable():
    with pytest.raises(kit.NotRenderable, match="isn't a /22"):
        kit.subnets("10.240.160.0/23", ["dev"])


def test_nothing_renders_before_the_subscription_exists():
    with pytest.raises(kit.NotRenderable, match="no subscriptionId yet"):
        kit.onboarding_grant(desc(subscriptionId=None), CONSTS)


# ------------------------------------------------------------ the rendered files

@pytest.fixture
def band_file():
    # The band file's landing-zone fields (GAPS #130), as platform/nonprod.json has them.
    return json.loads((REPO / "platform/nonprod.json").read_text())


def test_the_topology_file_matches_the_domain_schema(band_file):
    schema = json.loads((REPO / "domains/domain.schema.json").read_text())
    for d in (DESC, desc(serviceBus=True, storage=True)):
        topo = kit.domain_topology(d, CONSTS, band_file)
        assert list(Draft202012Validator(schema).iter_errors(topo)) == []


def test_the_topology_file_points_new_tiers_at_the_central_workspace(band_file):
    # ADR-0014: new domains send to law-platform-nonprod.
    topo = kit.domain_topology(DESC, CONSTS, band_file)
    assert {t["logAnalyticsWorkspaceId"].rsplit("/", 1)[1] for t in topo["tiers"].values()} == {"law-platform-nonprod"}


def test_the_topology_file_names_the_postgres_subnet_and_the_hub_zone(band_file):
    t = kit.domain_topology(DESC, CONSTS, band_file)["tiers"]["qa"]
    assert t["postgres"]["delegatedSubnetId"] == (
        f"/subscriptions/{SUB}/resourceGroups/rg-acme-shared/providers/Microsoft.Network/virtualNetworks/"
        "vnet-acme-dev-eastus2-001/subnets/snet-postgres-qa")
    assert t["postgres"]["privateDnsZoneId"] == json.loads((REPO / "domains/mdm.json").read_text())["tiers"]["dev"]["postgres"]["privateDnsZoneId"]


def test_service_bus_and_storage_appear_only_when_asked(band_file):
    plain = kit.domain_topology(DESC, CONSTS, band_file)
    full = kit.domain_topology(desc(serviceBus=True, storage=True), CONSTS, band_file)
    assert "serviceBus" not in plain["tiers"]["dev"] and "storage" not in plain["tiers"]["dev"]
    assert "deploymentRecordsRoleGuid" not in plain["onboarding"]
    assert full["tiers"]["dev"]["serviceBus"] == {"namespaceName": "sb-acme-dev-eastus2-001", "resourceGroupName": "rg-acme-dev"}
    assert full["tiers"]["dev"]["storage"] == {"accountName": "stacmedeveastus2001", "resourceGroupName": "rg-acme-dev"}
    assert full["onboarding"]["blobContainersRoleGuid"] == CONSTS["roles"]["blobContainers"]


def test_grantor_assignment_names_are_stable_guids_per_domain_and_tier(band_file):
    a = kit.domain_topology(DESC, CONSTS, band_file)["tiers"]
    b = kit.domain_topology(DESC, CONSTS, band_file)["tiers"]
    names = [t["onboarding"][k] for t in a.values() for k in ("registryGrantorAssignmentName", "environmentGrantorAssignmentName")]
    assert a == b
    assert len(set(names)) == 6
    assert all(re.fullmatch(r"[0-9a-f-]{36}", n) for n in names)


def test_the_onboarding_grant_compiles_against_its_module(tmp_path):
    p = _build_params(kit.onboarding_grant(desc(storage=True), CONSTS), REPO / "modules/iac-onboard-nonprod-grant/instances", tmp_path)
    assert p["vnetJoins"]["value"] == [{"resourceGroupName": "rg-acme-shared", "vnetName": "vnet-acme-dev-eastus2-001"}]
    assert p["assignablePrincipalIds"]["value"] == [CONSTS["deployPrincipalId"], CONSTS["planPrincipalId"]]
    assert p["deployOnlyRoleGuids"]["value"] == [CONSTS["roles"]["deploymentRecords"], CONSTS["roles"]["blobContainers"]]
    assert p["alertResourceGroupName"]["value"] == "rg-acme-shared"
    assert "developerWorkspaces" not in p


def test_the_onboarding_grant_has_mdms_params_when_mdms_shape(tmp_path):
    # Same subscription-level shape as MDM's hand-written instance: same params,
    # apart from the domain's own VNet and alert RG.
    mdm = desc()
    mdm.update(domain="mdm", displayName="Master Data Platform")
    mdm["bands"]["nonprod"]["subscriptionId"] = "ad482d17-e1b7-496f-9d97-f56b905c6530"
    rendered = _build_params(kit.onboarding_grant(mdm, CONSTS), REPO / "modules/iac-onboard-nonprod-grant/instances", tmp_path)
    out = subprocess.run(["az", "bicep", "build-params", "--file",
                          str(REPO / "modules/iac-onboard-nonprod-grant/instances/mdm-nonprod.bicepparam"), "--stdout"],
                         capture_output=True, text=True, check=True)
    live = json.loads(json.loads(out.stdout)["parametersJson"])["parameters"]
    assert rendered == live


def test_the_secrets_officers_group_compiles_against_its_module(tmp_path):
    p = _build_params(kit.secrets_officers(DESC, CONSTS), REPO / "modules/entra-security-group/instances", tmp_path)
    (g,) = p["groups"]["value"]
    assert g["displayName"] == "Azure - Acme Services Non-Prod Secrets Officers"
    assert g["mailNickname"] == "azure-acme-nonprod-secrets-officers"
    assert p["ownerIds"]["value"] == CONSTS["secretsOfficersOwnerIds"]


def test_every_rendered_bicepparam_says_it_is_generated(band_file, tmp_path):
    (tmp_path / "platform/onboarding").mkdir(parents=True)
    (tmp_path / "platform/onboarding/nonprod.json").write_text(json.dumps(CONSTS))
    (tmp_path / "platform/nonprod.json").write_text(json.dumps(band_file))
    files = kit.kit_files(DESC, tmp_path)
    assert sorted(files) == ["domains/acme.json", "modules/entra-security-group/instances/acme-nonprod-secrets-officers.bicepparam",
                             "modules/iac-onboard-nonprod-grant/instances/acme-nonprod.bicepparam"]
    for path, text in files.items():
        if path.endswith(".bicepparam"):
            assert text.startswith(f"// {kit.GENERATED} from\n// domain-requests/acme.json")
        else:
            assert json.loads(text)["generatedFrom"] == "domain-requests/acme.json"


# ------------------------------------------------------------ the shared lists

def test_the_roles_scope_entry_is_added_after_the_hand_maintained_ones():
    current = json.loads((REPO / kit.ASSIGNABLE).read_text())
    out = kit.with_assignable_subscription(current, DESC)
    assert out["subscriptions"][:2] == current["subscriptions"]
    assert out["subscriptions"][2] == {"subscriptionId": SUB, "name": "Acme Services Non-Prod", "domainRequest": "domain-requests/acme.json"}
    # Rendering again replaces the domain's entry rather than adding another.
    assert kit.with_assignable_subscription(out, DESC) == out


def test_a_subscription_already_in_the_scope_list_is_refused():
    current = json.loads((REPO / kit.ASSIGNABLE).read_text())
    with pytest.raises(kit.NotRenderable, match="already in"):
        kit.with_assignable_subscription(current, desc(subscriptionId="ad482d17-e1b7-496f-9d97-f56b905c6530"))


def test_the_merge_policy_entry_is_off_and_protects_the_domains_platform_groups():
    current = json.loads((REPO / kit.MERGE_POLICY).read_text())
    out = kit.with_merge_policy(current, DESC)
    assert out["domains"]["field-services"] == current["domains"]["field-services"]
    assert out["domains"]["acme"] == {
        "enabled": False,
        "developers": "acme-developers",
        "leads": "acme-leads",
        "protectedResourceGroups": ["rg-acme-shared", "rg-acme-dev", "rg-acme-qa", "rg-acme-uat"],
        "domainRequest": "domain-requests/acme.json",
    }


def test_a_hand_written_merge_policy_entry_is_never_replaced():
    current = json.loads((REPO / kit.MERGE_POLICY).read_text())
    fs = copy.deepcopy(DESC)
    fs["domain"] = "field-services"
    with pytest.raises(kit.NotRenderable, match="hand-written entry"):
        kit.with_merge_policy(current, fs)
