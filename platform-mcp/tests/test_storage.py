"""The storage request section (plan S-3, decision G1).

A request's blob containers, and each component's read or readwrite access
on them, land in the request's own unit: its generated main.bicep deploys
app-platform-stack and, beside it, modules/storage-account/containers.bicep
scoped to the domain tier's account resource group (the account is
cloud-team owned, one per domain and tier, decided 2026-11-03). Not a switch
in app-platform-stack: Bicep inlines a module whatever its condition, and
the stack's compiled size is capped (2026-11-10). The account comes from
domains/<domain>.json (tiers.<env>.storage); without one the request is
blocked, as cloud-team setup.

A non-prod unit's rendered grant gives the deploy identity, on the account,
Pike IaC Deploy Blob Containers and an RBAC Grantor conditioned to the two
blob data roles, and Deployment Records on its resource group
(storage-grants.bicep). The domain's onboarding block names both role GUIDs.

Removing a container or an access detaches it (every unit is detachAll), so
check_request says so, and names what a change would leave behind.

Throwaway roots get the real schemas, capability folders and modules, and a
copy of field-services with an account in each tier, so nothing here depends
on a domain having one in the real repo (none does yet)."""

import json
import re
import shutil
import subprocess
from pathlib import Path

import anyio
import pytest
from mcp import Client

from pike_platform_mcp import server
from pike_request_engine import Engine, storage_grants
from pike_request_engine import check as check_mod
from pike_request_engine import topology as topology_mod

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/storage/field-services/crewboard.json"
PLAIN = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
EXPECTED = Path(__file__).parent / "fixtures/storage"
DOMAIN = "field-services"
DEV_UNIT = "workloads/field-services/nonprod/rg-crewboard-dev"
DEV_GRANT = "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-crewboard-dev.bicepparam"
RECORDS_GUID = "11111111-1111-1111-1111-111111111111"
CONTAINERS_GUID = "22222222-2222-2222-2222-222222222222"


def account(env):
    # modules/storage-account's own name: st<domain><tier><region><instance>, at most 24.
    return {"accountName": f"stfieldservices{env}eastus2001"[:24], "resourceGroupName": f"rg-fieldservices-{env}"}


def edit_domain(root, change):
    path = root / "domains" / f"{DOMAIN}.json"
    dom = json.loads(path.read_text())
    change(dom)
    path.write_text(json.dumps(dom, indent=2))


def storage_ready(dom):
    dom["onboarding"].update(deploymentRecordsRoleGuid=RECORDS_GUID, blobContainersRoleGuid=CONTAINERS_GUID)
    for env, tier in dom["tiers"].items():
        if tier["stage"] == "nonprod":  # no storage in prod yet
            tier["storage"] = account(env)


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads" / DOMAIN).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "modules").symlink_to(REPO / "modules")
    edit_domain(tmp_path, storage_ready)
    return tmp_path


def request(**changes):
    req = json.loads(FIXTURE.read_text())
    for k, v in changes.items():
        if v is None:
            req.pop(k, None)
        else:
            req[k] = v
    return req


def write(root, req, name="crewboard"):
    path = root / "workload-requests" / DOMAIN / f"{name}.json"
    path.write_text(json.dumps(req, indent=2))
    return path


def findings(engine, req):
    return engine.findings(req, DOMAIN, req.get("workload"))


def messages(engine, req):
    return [m for _, _, m in findings(engine, req)]


# ------------------------------------------------------------- the section


def test_the_capability_folder_supplies_the_section_and_passes_the_contract():
    engine = Engine(REPO)
    assert engine.capability_problems() == []
    cat = engine.capabilities["storage"]
    assert cat["requestSection"] == "storage" and cat["sharedIn"] == "storage"
    section = engine.request_schema()["properties"]["storage"]
    assert section["x-capability"] == "storage"
    # Nothing the platform supplies can be asked for.
    assert set(section["properties"]) == {"containers"}
    assert set(section["properties"]["containers"]["items"]["properties"]) == {"name", "read", "readwrite"}
    assert cat["access"]["read"]["role"] == "Storage Blob Data Reader"
    assert cat["access"]["readwrite"]["role"] == "Storage Blob Data Contributor"


def test_the_catalog_is_supported_once_field_services_is_storage_ready():
    """S-1's units were applied and checked on 2026-11-11: three accounts in
    rg-fieldservices-shared, private endpoints in snet-pe-nonprod, the blob
    zone link. So the catalog is supported and the MCP offers storage."""
    engine = Engine(REPO)
    assert engine.capabilities["storage"]["status"] == "supported"
    tiers = engine.domain("field-services")["tiers"]
    assert {env: t["storage"]["accountName"] for env, t in tiers.items() if "storage" in t} == {
        "dev": "stfieldsvcdeveastus2001", "qa": "stfieldsvcqaeastus2001", "uat": "stfieldsvcuateastus2001"}
    assert "storage" not in engine.offer()["not_supported"]


def test_a_request_with_storage_validates(root):
    assert messages(Engine(root), request()) == []


@pytest.mark.parametrize("storage, words", [
    ({}, "missing required property 'containers'"),
    ({"containers": []}, "must list at least one entry"),
    ({"containers": [{"name": "Crew_Exports"}]}, "'Crew_Exports' does not match"),
    ({"containers": [{"name": "ab"}]}, "'ab' does not match"),
    ({"containers": [{"name": "crew--exports"}]}, "'crew--exports' does not match"),
    ({"containers": [{"name": "crew-exports-"}]}, "'crew-exports-' does not match"),
    ({"containers": [{"name": "x" * 64}]}, "does not match"),
    ({"containers": [{"name": "c1", "publicAccess": "Blob"}]}, "unknown property 'publicAccess'"),
    ({"containers": [{"name": "c1", "sas": True}]}, "unknown property 'sas'"),
    ({"containers": [{"name": "c1"}], "skuName": "Standard_LRS"}, "unknown property 'skuName'"),
    ({"containers": [{"name": "c1", "read": []}]}, "must list at least one entry"),
    ({"containers": [{"name": "c1", "read": ["crewboard", "crewboard"]}]}, "has duplicate entries"),
    ({"containers": [{"name": "c1", "readwrite": ["billing"]}]}, 'container "c1" readwrite names component "billing"'),
    ({"containers": [{"name": "c1"}, {"name": "c1"}]}, 'container "c1" is listed more than once'),
    ({"containers": [{"name": "c1", "read": ["crewboard"], "readwrite": ["crewboard"]}]}, 'lists component "crewboard" under both read and readwrite'),
])
def test_the_rules_of_the_section(root, storage, words):
    found = messages(Engine(root), request(storage=storage))
    assert any(words in m for m in found), found


def test_container_names_are_unique_in_the_domain(root):
    write(root, request(workload="dispatch", githubRepo="dispatch"), name="dispatch")
    found = messages(Engine(root), request())
    assert any('"crew-exports" already belongs to workload-requests/field-services/dispatch.json' in m for m in found), found


def test_a_request_never_clashes_with_its_own_committed_file(root):
    write(root, request())
    assert messages(Engine(root), request()) == []


def test_a_tier_without_an_account_is_cloud_team_setup(root):
    edit_domain(root, lambda d: d["tiers"]["qa"].pop("storage"))
    topology = [m for kind, _, m in findings(Engine(root), request()) if kind == "topology"]
    assert topology == ['request: field-services has no storage account for "qa" yet (no storage in its tier in domains/field-services.json): cloud-team setup']


def test_the_real_field_services_is_storage_ready_so_the_fixture_has_no_storage_findings():
    found = Engine(REPO).findings(request(), DOMAIN, "crewboard")
    assert [m for kind, _, m in found if "storage" in m] == []


@pytest.mark.parametrize("key", ["deploymentRecordsRoleGuid", "blobContainersRoleGuid"])
def test_a_domain_without_the_grant_roles_is_cloud_team_setup(root, key):
    edit_domain(root, lambda d: d["onboarding"].pop(key))
    found = [m for kind, _, m in findings(Engine(root), request(environments=["dev"])) if kind == "topology"]
    assert found == [f"domains/field-services.json: onboarding has no {key}, so a storage unit's grant can't reach the storage account: cloud-team setup"]


def test_the_domain_schema_takes_a_storage_block_and_no_more():
    schema = json.loads((REPO / "domains/domain.schema.json").read_text())
    block = schema["$defs"]["tier"]["properties"]["storage"]
    assert block["required"] == ["accountName", "resourceGroupName"]
    assert set(block["properties"]) == {"accountName", "resourceGroupName", "profile"}
    assert re.fullmatch(block["properties"]["accountName"]["pattern"], "stfieldservicesdeveastus")
    assert not re.fullmatch(block["properties"]["accountName"]["pattern"], "stfieldservicesdeveastus2001")


def test_the_topology_check_needs_a_unit_declaring_the_account():
    data = json.loads((REPO / "domains/field-services.json").read_text())
    storage_ready(data)
    refs = [r for r in topology_mod.references("domains/field-services.json", data) if r.where.endswith(".storage")]
    assert [(r.type, r.resource_group, r.name) for r in refs] == [
        ("Microsoft.Storage/storageAccounts", f"rg-fieldservices-{env}", account(env)["accountName"]) for env in ("dev", "qa", "uat")
    ]
    declared = topology_mod._Declared(REPO)
    assert not any(declared.has(r) for r in refs)


# ------------------------------------------------------------- rendering


def test_grants_follow_read_and_readwrite_per_component():
    st = {"containers": [
        {"name": "a", "readwrite": ["api"], "read": ["worker"]},
        {"name": "b", "read": ["api"]},
        {"name": "c"},
    ]}
    assert storage_grants(st, "api") == [{"container": "a", "access": "readwrite"}, {"container": "b", "access": "read"}]
    assert storage_grants(st, "worker") == [{"container": "a", "access": "read"}]
    assert storage_grants(st, "someone-else") == []


def test_the_fixture_renders_the_expected_unit_and_grant(root):
    """The whole dev unit and grant, pinned. A deliberate change to the
    render updates tests/fixtures/storage/ in the same PR (*.expected, so no
    Bicep tooling mistakes them for templates)."""
    unit = next(u for u in Engine(root).render(write(root, request())) if u.path == DEV_UNIT)
    assert sorted(unit.files) == ["main.bicep", "main.bicepparam", "unit.json"]
    for name, text in unit.files.items():
        assert text == (EXPECTED / "rg-crewboard-dev" / f"{name}.expected").read_text(), name
    assert list(unit.onboarding) == [DEV_GRANT]
    assert unit.onboarding[DEV_GRANT] == (EXPECTED / f"{Path(DEV_GRANT).name}.expected").read_text()


def test_every_tier_gets_its_own_account(root):
    for unit in Engine(root).render(write(root, request())):
        env = unit.path.rsplit("-", 1)[-1]
        st = account(env)
        assert f"param storageAccountName = '{st['accountName']}'\n" in unit.files["main.bicepparam"]
        assert f"param storageResourceGroupName = '{st['resourceGroupName']}'\n" in unit.files["main.bicepparam"]
        [grant] = unit.onboarding.values()
        assert f"    accountName: '{st['accountName']}'\n" in grant


def test_a_request_without_storage_renders_exactly_as_before(root):
    with_st = Engine(root).render(write(root, request()))
    plain = Engine(root).render(write(root, request(storage=None)))
    for a, b in zip(with_st, plain):
        assert sorted(b.files) == ["main.bicepparam", "unit.json"]
        assert "storage" not in b.files["main.bicepparam"]
        assert b.files["main.bicepparam"] == a.files["main.bicepparam"].split("// storage (")[0].replace(
            "using './main.bicep'\n", "using '../../../../modules/app-platform-stack/main.bicep'\n"
        )
        assert a.files["unit.json"] == b.files["unit.json"]
        [grant_a], [grant_b] = a.onboarding.values(), b.onboarding.values()
        assert "storage" not in grant_b and "blobContainersRoleGuid" not in grant_b
        assert grant_b == grant_a.split("\n// storage:")[0].replace(
            f"param deploymentRecordsRoleGuid = '{RECORDS_GUID}'\nparam blobContainersRoleGuid = '{CONTAINERS_GUID}'\n", ""
        )


def test_the_committed_units_still_match_their_requests():
    assert Engine(REPO).check().problems == []


def test_a_storage_unit_deploys_its_wrapper_and_never_the_stack_alone(root):
    for unit in Engine(root).render(write(root, request())):
        param, wrapper = unit.files["main.bicepparam"], unit.files["main.bicep"]
        assert "\nusing './main.bicep'\n" in param
        # The wrapper declares exactly what the bicepparam sets.
        assert re.findall(r"^param (\w+) ", wrapper, re.M) == re.findall(r"^param (\w+) = ", param, re.M)
        stack = wrapper.split("module stack '../../../../modules/app-platform-stack/main.bicep' = {\n")[1].split("\n}\n")[0]
        assert "storage" not in stack
        assert "module storage '../../../../modules/storage-account/containers.bicep' = {\n" in wrapper
        assert "  scope: resourceGroup(storageResourceGroupName)\n" in wrapper
        assert "principalId: stack.outputs.deployIdentityPrincipalId" in wrapper
        assert "module database" not in wrapper
        assert "import { containerGrantType } from '../../../../modules/storage-account/containers.bicep'\n" in wrapper
        for out in ("deployIdentityClientId", "deployIdentityId"):
            assert f"output {out} string = stack.outputs.{out}\n" in wrapper
        assert "output blobEndpoint string = storage.outputs.blobEndpoint\n" in wrapper


def test_a_unit_with_storage_messaging_and_a_database_deploys_all_three(root):
    def ready(d):
        d["tiers"]["dev"]["serviceBus"] = {"namespaceName": "sb-fieldservices-dev-eastus2-001", "resourceGroupName": "rg-fieldservices-dev"}
    edit_domain(root, ready)
    req = request(environments=["dev"], database={"engine": "postgresql-flexible-server"},
                  messaging={"queues": [{"name": "work-items", "send": ["crewboard"]}]})
    assert messages(Engine(root), req) == []
    [unit] = Engine(root).render(write(root, req))
    wrapper = unit.files["main.bicep"]
    assert "import { componentGrantType, queueType, topicType } from '../../../../modules/service-bus/types.bicep'\n" \
           "import { containerGrantType } from '../../../../modules/storage-account/containers.bicep'\n\n" in wrapper
    for m in ("module stack ", "module database ", "module storage "):
        assert wrapper.count(m) == 1, m
    assert "output postgresServerName string = database.outputs.postgresServerName\n" in wrapper
    [grant] = unit.onboarding.values()
    assert "vnetName: 'vnet-fieldservices-nonprod-eastus2-001'" in grant and "param storageAccounts = [" in grant


def test_the_database_only_wrapper_is_unchanged(root):
    """The wrapper's database-only output is byte-for-byte what P3 rendered."""
    db = json.loads((REPO / "ci/units/fixtures/requests/database/field-services/crewboard.json").read_text())
    [unit] = Engine(root).render(write(root, {**db, "environments": ["dev"]}))
    wrapper = unit.files["main.bicep"]
    assert "Storage" not in wrapper and "storage" not in wrapper
    assert "// The request has a database: modules/app-platform-stack (Key Vault and\n" in wrapper
    assert wrapper.endswith("output migrateIdentityPrincipalId string = database.outputs.migrateIdentityPrincipalId\n")


def test_the_grant_names_the_account_and_the_two_role_guids(root):
    text = Engine(root).render(write(root, request()))[0].onboarding[DEV_GRANT]
    assert f"param deploymentRecordsRoleGuid = '{RECORDS_GUID}'\n" in text
    assert f"param blobContainersRoleGuid = '{CONTAINERS_GUID}'\n" in text
    assert text.endswith(
        "param storageAccounts = [\n  {\n    resourceGroupName: 'rg-fieldservices-dev'\n"
        "    accountName: 'stfieldservicesdeveastus'\n  }\n]\n"
    )
    # Never Contributor on the account: the app RG's allowlist is unchanged.
    assert text.count("'b24988ac-6180-42a0-ab88-20f7382dd24c' // Contributor") == 1


@pytest.mark.skipif(shutil.which("az") is None, reason="needs az bicep")
def test_the_rendered_unit_and_grant_compile(root):
    unit = Engine(root).render(write(root, request()))[0]
    folder = root / unit.path
    folder.mkdir(parents=True)
    for name, text in unit.files.items():
        (folder / name).write_text(text)
    module = root / "grant-module"
    (module / "instances").mkdir(parents=True)
    for f in (REPO / "modules/iac-deploy-workloads-nonprod-rg-grant").glob("*.bicep"):
        (module / f.name).symlink_to(f)
    grant = module / "instances" / Path(DEV_GRANT).name
    grant.write_text(unit.onboarding[DEV_GRANT])

    def build(path):
        out = subprocess.run(["az", "bicep", "build-params", "--file", str(path), "--stdout"], capture_output=True, text=True, timeout=300)
        assert out.returncode == 0, out.stderr
        return json.loads(out.stdout)

    built = build(folder / "main.bicepparam")
    p = json.loads(built["parametersJson"])["parameters"]
    assert p["storageContainers"]["value"] == ["crew-exports", "crew-photos"]
    assert p["storageGrants"]["value"] == [{"container": "crew-exports", "access": "readwrite"}, {"container": "crew-photos", "access": "read"}]
    arm = json.loads(built["templateJson"])
    resources = arm["resources"].values() if isinstance(arm["resources"], dict) else arm["resources"]
    storage = next(r for r in resources if "accountName" in r["properties"]["parameters"])
    assert storage["resourceGroup"] == "[parameters('storageResourceGroupName')]"
    inner = storage["properties"]["template"]["resources"]
    inner = inner.values() if isinstance(inner, dict) else inner
    types = sorted({r["type"] for r in inner if not r.get("existing")})
    assert types == ["Microsoft.Authorization/roleAssignments", "Microsoft.Storage/storageAccounts/blobServices/containers"]
    assert {"deployIdentityClientId", "deployIdentityId", "blobEndpoint"} <= set(arm["outputs"])
    g = json.loads(build(grant)["parametersJson"])["parameters"]
    assert g["storageAccounts"]["value"] == [{"resourceGroupName": "rg-fieldservices-dev", "accountName": "stfieldservicesdeveastus"}]
    assert g["blobContainersRoleGuid"]["value"] == CONTAINERS_GUID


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


def test_check_request_plans_storage_and_what_the_platform_supplies(repo):
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "ready", r
    dev = r["plan"][0]
    assert dev["platformSupplies"]["storageAccount"] == ["stfieldservicesdeveastus (rg-fieldservices-dev)"]
    assert dev["platformSupplies"]["storageProfile"] == [
        "nonprod-standard (skuName Standard_ZRS, blobSoftDeleteRetentionDays 7, containerSoftDeleteRetentionDays 7, "
        "versioning False, blobReadLogs False)"
    ]
    assert dev["storage"] == {
        "account": "stfieldservicesdeveastus",
        "profile": "nonprod-standard",
        "containers": ["crew-exports", "crew-photos"],
        "grants": {"crewboard": [{"container": "crew-exports", "access": "readwrite"}, {"container": "crew-photos", "access": "read"}]},
    }
    assert check_mod.STORAGE_DETACH in r["warnings"]
    assert "until the cloud team removes it" in check_mod.STORAGE_DETACH


def test_check_request_without_storage_says_nothing_about_it(repo):
    r = call("check_request", request=request(storage=None), domain=DOMAIN)
    assert r["status"] == "ready", r
    assert not any("storage" in w for w in r["warnings"])
    assert "storage" not in r["plan"][0] and "storageAccount" not in r["plan"][0]["platformSupplies"]


def test_check_request_names_what_a_change_drops_from_the_committed_request(repo):
    write(repo, request())
    smaller = {"containers": [{"name": "crew-photos"}]}
    r = call("check_request", request=request(), domain=DOMAIN, edit={"section": "storage", "value": smaller})
    dropped = next(w for w in r["warnings"] if w.startswith("storage: compared with the committed request"))
    for words in ('container "crew-exports"', 'container "crew-photos" read: "crewboard"', "detached, not deleted", "blobs"):
        assert words in dropped, dropped
    gone = call("check_request", request=request(), domain=DOMAIN, edit={"section": "storage", "value": None})
    assert any('container "crew-exports"' in w and 'container "crew-photos"' in w for w in gone["warnings"]), gone["warnings"]


def test_check_request_blocks_a_tier_without_an_account(repo):
    edit_domain(repo, lambda d: d["tiers"]["uat"].pop("storage"))
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "blocked"
    assert any(b["item"] == "storage" and 'no storage account for "uat"' in b["reason"] for b in r["blocked"]), r["blocked"]


def test_check_request_takes_storage_against_the_real_repo(monkeypatch):
    # Field Services' tiers have storage blocks since S-1, so nothing is
    # blocked. Joel's applies of the accounts land before the catalog flip.
    monkeypatch.setenv("PIKE_PLATFORM_REPO", str(REPO))
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "ready"
    assert r.get("blocked", []) == []


def test_get_capabilities_offers_the_storage_field_as_supported():
    caps = call("get_capabilities")
    assert "storage" in caps["request_fields"]
    assert "Storage Blob Data Reader" in caps["request_fields"]["storage"]
    assert "storage" in caps["supported"]
    assert "storage" not in caps["not_supported"]
