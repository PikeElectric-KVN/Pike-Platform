"""Domain topology (plan F5): domains/<domain>.json is the only per-domain
source, platform/<band>.json holds what every domain in a band shares.

The consistency test runs on this repo, offline: every subscription,
resource group, resource and unit a domain or band file names must be
declared by a unit, and every onboarding ID by a grant instance. Everything
else runs on a made-up repo (fixtures/topology) with the real schemas, so the
answers don't move when live topology does."""

import json
import shutil
from pathlib import Path

import pytest

from pike_platform_mcp import legacy, rules
from pike_request_engine import topology, units

REPO = Path(__file__).resolve().parents[2]
FIXTURE = Path(__file__).resolve().parent / "fixtures/topology"


def test_every_id_in_the_repo_s_topology_files_is_declared_by_a_unit():
    assert topology.problems(REPO) == []


def test_the_retired_new_service_lookup_stays_retired():
    assert not (REPO / "golden-paths/new-service/domains.json").exists()


@pytest.fixture
def root(tmp_path, monkeypatch):
    shutil.copytree(FIXTURE, tmp_path, dirs_exist_ok=True)
    shutil.copy(REPO / "domains/domain.schema.json", tmp_path / "domains/")
    shutil.copy(REPO / "platform/band.schema.json", tmp_path / "platform/")
    monkeypatch.setenv("PIKE_PLATFORM_REPO", str(tmp_path))
    return tmp_path


def edit(path: Path, change) -> None:
    data = json.loads(path.read_text())
    change(data)
    path.write_text(json.dumps(data))


# ------------------------------------------------------------ consistency


def test_the_fixture_is_consistent(root):
    assert topology.problems(root) == []


@pytest.mark.parametrize(
    "change, expected",
    [
        (lambda d: d["tiers"]["dev"].update(sharedAcrName="crnotdeclared"),
         "domains/demo.json tiers.dev.sharedAcrName: Microsoft.ContainerRegistry/registries crnotdeclared in rg-demo-shared"),
        (lambda d: d["tiers"]["dev"].update(containerAppsEnvironmentResourceGroupName="rg-elsewhere"),
         "tiers.dev.containerAppsEnvironmentName: Microsoft.App/managedEnvironments cae-demo-dev in rg-elsewhere"),
        (lambda d: d["tiers"]["dev"].update(logAnalyticsWorkspaceId=d["tiers"]["dev"]["logAnalyticsWorkspaceId"].replace("log-demo-dev", "log-gone")),
         "tiers.dev.logAnalyticsWorkspaceId: Microsoft.OperationalInsights/workspaces log-gone"),
        (lambda d: d["tiers"]["dev"]["serviceBus"].update(namespaceName="sb-handmade"),
         "tiers.dev.serviceBus: Microsoft.ServiceBus/namespaces sb-handmade"),
        (lambda d: d["tiers"]["dev"]["postgres"].update(delegatedSubnetId=d["tiers"]["dev"]["postgres"]["delegatedSubnetId"].replace("vnet-demo-nonprod", "vnet-handmade")),
         "tiers.dev.postgres.delegatedSubnetId: Microsoft.Network/virtualNetworks vnet-handmade"),
        (lambda d: d["tiers"]["dev"]["postgres"].update(privateDnsZoneId=d["tiers"]["dev"]["postgres"]["privateDnsZoneId"].replace("rg-dns", "rg-dns-copy")),
         "tiers.dev.postgres.privateDnsZoneId: Microsoft.Network/privateDnsZones privatelink.postgres.database.azure.com in rg-dns-copy"),
        (lambda d: d["tiers"]["dev"]["dependsOn"].append("demo-nonprod-rg-missing"),
         "tiers.dev.dependsOn: unit demo-nonprod-rg-missing isn't declared"),
        (lambda d: d["tiers"]["dev"].update(subscriptionId="00000000-0000-0000-0000-0000000000ff"),
         "tiers.dev.subscriptionId: subscription 00000000-0000-0000-0000-0000000000ff isn't declared"),
        (lambda d: d["bands"]["prod"]["virtualNetworks"].append({"name": "vnet-portal", "resourceGroupName": "rg-demo-prod"}),
         "bands.prod.virtualNetworks[1]: Microsoft.Network/virtualNetworks vnet-portal"),
        (lambda d: d["bands"]["prod"].update(resourceGroupName="rg-demo-handmade"),
         "bands.prod.resourceGroupName: resource group rg-demo-handmade"),
        (lambda d: d["onboarding"].update(deployPrincipalId="99999999-9999-9999-9999-999999999999"),
         "onboarding.deployPrincipalId: onboarding ID 99999999-9999-9999-9999-999999999999 isn't declared by any unit or grant instance"),
        (lambda d: d["tiers"]["dev"]["onboarding"].update(registryGrantorAssignmentName="99999999-9999-9999-9999-999999999999"),
         "tiers.dev.onboarding.registryGrantorAssignmentName: onboarding ID"),
    ],
)
def test_an_id_no_unit_declares_is_reported(root, change, expected):
    edit(root / "domains/demo.json", change)
    found = topology.problems(root)
    # A wrong subscription also leaves the tier's resources undeclared; the
    # first message names the cause.
    assert found and expected in found[0], found


# A module unit names its resources inside module calls, as MDM's do
# (workloads/mdm/nonprod/*): the checker works the names out from the unit's
# literal params, one local module deep.
SERVICE_BUS_MODULE = """\
param workloadName string
param environment string
param regionCode string = 'eastus2'
param instance string = '001'
param name string = ''

var raw = empty(name) ? 'sb-${workloadName}-${environment}-${regionCode}-${instance}' : name
var namespaceName = toLower(take(replace(raw, '_', '-'), 50))

module namespace 'br/public:avm/res/service-bus/namespace:0.17.1' = {
  name: take('deploy-${namespaceName}', 64)
  params: {
    // A comment, and a line the subset can't read, are skipped.
    #disable-next-line BCP334
    name: namespaceName
    location: resourceGroup().location
  }
}
"""

MODULE_UNIT = """\
param workloadName string
param environment string

var regionCode = 'eastus2'

module logAnalytics 'br/public:avm/res/operational-insights/workspace:0.16.1' = {
  name: 'log-analytics'
  params: {
    name: 'log-${workloadName}-${environment}-${regionCode}-001'
  }
}

module serviceBus '../../../../modules/demo-sb/main.bicep' = {
  name: 'service-bus'
  params: {
    workloadName: toUpper(workloadName)
    environment: environment
    regionCode: regionCode
  }
}

module stacks '../../../../modules/demo-sb/main.bicep' = [for c in components: {
  name: 'stack-${c.name}'
  params: {
    workloadName: c.name
    environment: environment
  }
}]
"""


def module_unit(root: Path, environment: str = "dev") -> Path:
    (root / "modules/demo-sb").mkdir(parents=True, exist_ok=True)
    (root / "modules/demo-sb/main.bicep").write_text(SERVICE_BUS_MODULE)
    unit = root / "workloads/demo/nonprod/rg-demo-messaging"
    (unit / "main.bicep").write_text(MODULE_UNIT)
    (unit / "main.bicepparam").write_text(
        f"using './main.bicep'\n\nparam workloadName = 'demo'\nparam environment = '{environment}' // the tier\n")
    edit(root / "domains/demo.json", lambda d: d["tiers"]["dev"]["serviceBus"].update(namespaceName="sb-demo-dev-eastus2-001"))
    return unit


def test_a_module_unit_s_computed_names_are_worked_out_from_its_params(root):
    unit = module_unit(root)
    params = {"workloadName": "demo", "environment": "dev"}
    # The AVM call's name, and the local module's, through its defaults,
    # empty(), the ternary, replace, take and toLower. The looped call's
    # names depend on its loop and aren't guessed.
    assert units.module_names(unit / "main.bicep", params) == {"log-demo-dev-eastus2-001", "sb-demo-dev-eastus2-001"}
    # depth=0: the unit's own calls only; local modules aren't followed.
    assert units.module_names(unit / "main.bicep", params, depth=0) == {"log-demo-dev-eastus2-001"}
    # A param the unit doesn't give literally is unknown, so is what it builds.
    assert units.module_names(unit / "main.bicep", {"workloadName": "demo"}) == set()


def test_names_two_local_modules_deep_are_worked_out(root):
    # unit -> outer -> demo-sb, the shape rg-mdm-shared has had since its
    # VNet moved into modules/domain-network, which calls modules/network.
    module_unit(root)
    (root / "modules/outer").mkdir(parents=True, exist_ok=True)
    (root / "modules/outer/main.bicep").write_text(
        "param workloadName string\nparam environment string\n\n"
        "module inner '../demo-sb/main.bicep' = {\n  name: 'inner'\n  params: {\n"
        "    workloadName: workloadName\n    environment: environment\n  }\n}\n")
    nested = root / "workloads/demo/nonprod/rg-demo-nested"
    nested.mkdir(parents=True, exist_ok=True)
    (nested / "main.bicep").write_text(
        "param workloadName string\nparam environment string\n\n"
        "module outer '../../../../modules/outer/main.bicep' = {\n  name: 'outer'\n  params: {\n"
        "    workloadName: workloadName\n    environment: environment\n  }\n}\n")
    params = {"workloadName": "demo", "environment": "dev"}
    assert "sb-demo-dev-eastus2-001" in units.module_names(nested / "main.bicep", params)
    assert "sb-demo-dev-eastus2-001" not in units.module_names(nested / "main.bicep", params, depth=1)


def test_a_conditional_module_call_s_names_are_worked_out(root):
    # modules/domain-platform's optional pieces: module x '...' = if (cond) {.
    module_unit(root)
    cond = root / "workloads/demo/nonprod/rg-demo-conditional"
    cond.mkdir(parents=True, exist_ok=True)
    (cond / "main.bicep").write_text(
        "param workloadName string\nparam environment string\nparam enabled bool = true\n\n"
        "module sb '../../../../modules/demo-sb/main.bicep' = if (enabled) {\n  name: 'sb'\n  params: {\n"
        "    workloadName: workloadName\n    environment: environment\n  }\n}\n")
    assert "sb-demo-dev-eastus2-001" in units.module_names(cond / "main.bicep", {"workloadName": "demo", "environment": "dev"})


def test_a_name_a_module_unit_computes_counts_as_declared(root):
    module_unit(root)
    assert topology.problems(root) == []


def test_a_name_a_module_unit_doesnt_compute_is_reported(root):
    module_unit(root, environment="qa")
    [found] = topology.problems(root)
    assert "tiers.dev.serviceBus: Microsoft.ServiceBus/namespaces sb-demo-dev-eastus2-001 in rg-demo-messaging" in found


@pytest.mark.parametrize("expression, value", [
    ("'a-${x}-${toLower(y)}'", "a-1-b"),
    ("!empty(x) ? 'set' : 'unset'", "set"),
    ("take('abcdef', 3)", "abc"),
    ("x.y", None),
    ("resourceGroup().location", None),
    ("missing", None),
    ("'unterminated", None),
])
def test_the_expression_subset(expression, value):
    assert units.evaluate(expression, {"x": "1", "y": "B"}) == value


def test_band_files_are_checked_too(root):
    edit(root / "platform/prod.json", lambda d: d["hubVirtualNetwork"].update(name="vnet-hub-2"))
    assert topology.problems(root) == [
        "platform/prod.json hubVirtualNetwork: Microsoft.Network/virtualNetworks vnet-hub-2 in rg-hub "
        "(subscription 00000000-0000-0000-0000-00000000000c) isn't declared by any unit"
    ]


def test_names_are_matched_case_insensitively_as_azure_does(root):
    edit(root / "domains/demo.json", lambda d: d["tiers"]["dev"].update(sharedAcrResourceGroupName="RG-Demo-Shared"))
    assert topology.problems(root) == []


def test_schema_and_file_name_are_checked(root):
    edit(root / "platform/nonprod.json", lambda d: d.update(band="prod"))
    edit(root / "domains/demo.json", lambda d: d["bands"]["prod"].update(colour="blue"))
    found = topology.problems(root)
    assert 'platform/nonprod.json: band must be "nonprod", the file name' in found
    assert any(p.startswith("domains/demo.json: bands.prod:") and "colour" in p for p in found), found


# ------------------------------------------------------- describe_domain


def test_describe_domain_reads_the_domain_and_band_files(root):
    d = rules.describe_domain("demo")
    assert d["topology"] == "domains/demo.json"
    assert d["requestableTiers"] == ["dev"]
    dev = d["tiers"]["dev"]
    assert [r["name"] for r in dev["resourceGroups"]] == ["rg-demo-dev"]
    assert dev["platform"] == {
        "subscriptionId": "00000000-0000-0000-0000-00000000000a",
        "containerAppsEnvironment": ["cae-demo-dev (rg-demo-dev)"],
        "containerRegistry": ["crdemononprod (rg-demo-shared)"],
        "logAnalyticsWorkspace": ["log-demo-dev (rg-demo-dev)"],
        "serviceBusNamespace": ["sb-demo-dev (rg-demo-messaging)"],
        "virtualNetwork": ["vnet-demo-nonprod (rg-demo-shared)"],
        "hubVirtualNetwork": ["vnet-hub (rg-hub)"],
        "privateDnsZones": "rg-dns",
    }
    assert d["bands"]["prod"] == {
        "subscriptionId": "00000000-0000-0000-0000-00000000000b",
        "resourceGroup": "rg-demo-prod",
        "logAnalyticsWorkspace": ["log-demo-prod (rg-demo-prod)"],
        "virtualNetwork": ["vnet-demo-prod (rg-demo-prod)"],
        "hubVirtualNetwork": ["vnet-hub (rg-hub)"],
        "privateDnsZones": "rg-dns",
    }


def test_a_unit_s_resources_are_not_platform_pieces(root):
    # rg-demo-shared declares a registry and a network; only the domain file says
    # which ones a tier uses. Drop them from it and describe_domain doesn't guess.
    edit(root / "domains/demo.json", lambda d: d.pop("bands"))
    d = rules.describe_domain("demo")
    assert "virtualNetwork" not in d["tiers"]["dev"]["platform"]
    assert d["bands"] == {}
    assert "platform" not in d["tiers"]["shared"]


def test_a_domain_without_a_topology_file_says_so(root):
    (root / "domains/demo.json").unlink()
    d = rules.describe_domain("demo")
    assert d["exists"] and d["topology"] is None
    assert "cloud-team" in d["message"]
    assert d["tiers"]["dev"]["resourceGroups"]


def test_domain_names_resolve_loosely(root):
    (root / "workloads/field-services").mkdir()
    assert rules.describe_domain("Field Services")["domain"] == "field-services"
    assert rules.describe_domain("fieldservices")["domain"] == "field-services"
    assert rules.describe_domain("Demo")["domain"] == "demo"
    assert rules.describe_domain("nope")["exists"] is False


def test_live_view_failure_still_returns_the_repo_view(root, monkeypatch):
    def broken(query, subscriptions):
        raise RuntimeError("AuthorizationFailed")
    monkeypatch.setattr(rules, "_graph", broken)
    monkeypatch.setattr(rules, "_live_unavailable", lambda: None)
    d = rules.describe_domain("demo", live=True)
    assert d["tiers"]["dev"]["platform"]["containerAppsEnvironment"]
    assert d["live"] == {"available": False, "reason": "Resource Graph query failed: AuthorizationFailed"}


def test_repo_view_never_calls_azure(root, monkeypatch):
    monkeypatch.setattr(rules, "_graph", lambda *a: (_ for _ in ()).throw(AssertionError("called Azure")))
    assert "live" not in rules.describe_domain("demo")


# ----------------------------------------------------------------- blocked


def database(env: str, topology_view: dict | None) -> dict:
    result = {"missing": [], "problems": [], "out_of_scope": [], "blocked": [], "warnings": [], "plan": []}
    res = {"type": "database", "engine": "postgresql-flexible-server", "tier": "dev-small", "adminGroup": "g"}
    catalog = {"postgresql-flexible-server": {"tiers": {"dev-small": {}, "prod-standard": {}}}}
    legacy._database(result, "resources[0]", "database", res, [env], topology_view, catalog, rules._norm, "x", rules._domain_has)
    return result


@pytest.mark.parametrize("env, vnet", [("dev", "vnet-demo-nonprod (rg-demo-shared)"), ("prod", "vnet-demo-prod (rg-demo-prod)")])
def test_a_database_gets_the_band_s_network_from_the_domain_file(root, env, vnet):
    r = database(env, rules.describe_domain("demo"))
    assert r["blocked"] == []
    assert r["plan"][0]["platformSupplies"]["virtualNetwork"] == [vnet]


def test_a_database_is_blocked_when_the_domain_file_has_no_network_for_its_band(root):
    edit(root / "domains/demo.json", lambda d: d["bands"]["prod"].pop("virtualNetworks"))
    view = rules.describe_domain("demo")
    assert database("dev", view)["blocked"] == []
    blocked = database("prod", view)["blocked"]
    assert len(blocked) == 1 and "bands.prod.virtualNetworks in domains/demo.json" in blocked[0]["reason"]


# ------------------------------------------------- landing zone (GAPS #130)


def test_the_repo_s_bands_name_the_landing_zone_and_every_one_is_declared():
    """platform/<band>.json is what landing-zone/exports.bicep publishes to
    hand-written units, so each band carries the hub firewall, its central
    workspace and the zones the hub resolves from, and every one is declared
    by a unit (the first test above checks that)."""
    for name, band in topology.bands(REPO).items():
        assert band["hubFirewall"]["privateIpAddress"], name
        assert band["logAnalyticsWorkspace"]["name"] == f"law-platform-{name}"
        assert {"privatelink.postgres.database.azure.com", "privatelink.vaultcore.azure.net",
                "privatelink.blob.core.windows.net", "privatelink.file.core.windows.net"} <= set(band["privateDnsZones"]["zones"])
    refs = [r.where for r in topology.references("platform/nonprod.json", topology.bands(REPO)["nonprod"])]
    assert "platform/nonprod.json hubFirewall" in refs
    assert "platform/nonprod.json privateDnsZones.zones.privatelink.vaultcore.azure.net" in refs


@pytest.mark.parametrize(
    "change, expected",
    [
        (lambda d: d.update(hubFirewall={"subscriptionId": d["hubVirtualNetwork"]["subscriptionId"],
                                         "resourceGroupName": d["hubVirtualNetwork"]["resourceGroupName"],
                                         "name": "fw-gone", "privateIpAddress": "10.0.0.4"}),
         "platform/nonprod.json hubFirewall: Microsoft.Network/azureFirewalls fw-gone"),
        (lambda d: d["privateDnsZones"].update(zones={"privatelink.vaultcore.azure.net": {
            "subscriptionId": d["privateDnsZones"]["subscriptionId"], "resourceGroupName": "rg-nowhere"}}),
         "platform/nonprod.json privateDnsZones.zones.privatelink.vaultcore.azure.net: Microsoft.Network/privateDnsZones privatelink.vaultcore.azure.net in rg-nowhere"),
    ],
)
def test_a_band_naming_landing_zone_pieces_no_unit_declares_is_refused(root, change, expected):
    edit(root / "platform/nonprod.json", change)
    assert any(p.startswith(expected) for p in topology.problems(root)), topology.problems(root)
