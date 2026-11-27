"""The database request section (plan P3-3; D1-D5 accepted 2026-11-10).

A request's `database` section renders a Postgres Flexible Server into the
request's own unit, through modules/app-database (P3-2): the unit gets a
generated main.bicep that deploys app-platform-stack and app-database side
by side, and its bicepparam sets app-database's postgres* params. A request
without one renders `using` app-platform-stack directly, as before. (P3-2
first put the database in app-platform-stack behind a switch; Bicep inlines
a module whatever its condition, and rg-mdm-dev's ~20 copies of the doubled
stack exceeded ARM's deployment size limit, 2026-11-10.) The platform supplies everything about it: the subnet and private
DNS zone from the domain tier's `postgres` block (P3-1), the size from the
catalog profile (the stage's default, or a fallback the request names), and
the admin, a migrate identity trusted only from the app repo's `migrate`
environment. A tier without a `postgres` block is blocked (cloud-team setup).

A non-prod unit's rendered grant also gives the deploy identity Network
Joiner on the subnet's VNet, which the domain's onboarding-grant instance
(modules/iac-onboard-nonprod-grant, vnetJoins) must allow. The hub zone's join
stays a cloud-team deploy (zone-instances/, O8 option A).

Throwaway roots get the real schemas, capability folders, domains and modules,
so nothing here writes to the repo."""

import json
import re
import shutil
import subprocess
from pathlib import Path

import anyio
import pytest
from mcp import Client

from pike_platform_mcp import server
from pike_request_engine import Engine, database_vnet
from pike_request_engine import check as check_mod
from pike_request_engine import tiers as tiers_mod

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
DB_FIXTURE = REPO / "ci/units/fixtures/requests/database/field-services/crewboard.json"
DOMAIN = "field-services"
DEV_GRANT = "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-crewboard-dev.bicepparam"
ONBOARDING = REPO / "modules/iac-onboard-nonprod-grant/instances/field-services-nonprod.bicepparam"


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads" / DOMAIN).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "modules").symlink_to(REPO / "modules")
    # Rendering tests start from Azure choosing the zone; the live pins are
    # checked on their own (test_field_services_pins_only_qa_to_zone_3).
    edit_domain(tmp_path, lambda d: [t.get("postgres", {}).pop("availabilityZone", None) for t in d["tiers"].values()])
    return tmp_path


@pytest.fixture
def gen_root(root):
    """root for generate(): each module linked in on its own, and the grant
    module's templates linked into a real folder, so the instances generate()
    writes land here and never in the repo's instances/."""
    (root / "modules").unlink()
    (root / "modules").mkdir()
    grants = ("iac-deploy-workloads-nonprod-rg-grant", "iac-deploy-workloads-prod-rg-grant")
    for m in (REPO / "modules").iterdir():
        if m.is_dir() and m.name not in grants:
            (root / "modules" / m.name).symlink_to(m)
    # Both stages' grant modules (F4 renders prod instances too), so this
    # root never sees, or writes to, the repo's own instances.
    for name in grants:
        grant = root / "modules" / name
        (grant / "instances").mkdir(parents=True)
        for f in (REPO / "modules" / name).glob("*.bicep"):
            (grant / f.name).symlink_to(f)
    return root


def request(**changes):
    req = json.loads(DB_FIXTURE.read_text())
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


def edit_domain(root, change):
    path = root / "domains" / f"{DOMAIN}.json"
    dom = json.loads(path.read_text())
    change(dom)
    path.write_text(json.dumps(dom, indent=2))


def findings(engine, req):
    return engine.findings(req, DOMAIN, req.get("workload"))


def messages(engine, req):
    return [m for _, _, m in findings(engine, req)]


# ------------------------------------------------------------- the section


def test_the_capability_folder_supplies_the_section_and_passes_the_contract():
    engine = Engine(REPO)
    assert engine.capability_problems() == []
    section = engine.request_schema()["properties"]["database"]
    assert section["x-capability"] == "postgresql-flexible-server"
    assert section["required"] == ["engine"]
    # Nothing the platform supplies can be asked for.
    assert set(section["properties"]) == {"engine", "profile", "extensions"}


def test_the_profile_choices_are_the_catalog_profiles():
    cat = Engine(REPO).capabilities["postgresql-flexible-server"]
    section = Engine(REPO).request_schema()["properties"]["database"]
    assert section["properties"]["profile"]["enum"] == list(cat["profiles"])


def test_the_fixture_validates_against_the_real_domain():
    assert Engine(REPO).validate(DB_FIXTURE) == []


@pytest.mark.parametrize("database, words", [
    ({}, "missing required property 'engine'"),
    ({"engine": "sql-database"}, "'sql-database' is not one of: postgresql-flexible-server"),
    ({"engine": "postgresql-flexible-server", "skuName": "Standard_D4ds_v5"}, "unknown property 'skuName'"),
    ({"engine": "postgresql-flexible-server", "admin": "me"}, "unknown property 'admin'"),
    ({"engine": "postgresql-flexible-server", "passwordAuth": True}, "unknown property 'passwordAuth'"),
    ({"engine": "postgresql-flexible-server", "profile": "huge"}, "'huge' is not one of"),
    ({"engine": "postgresql-flexible-server", "profile": "prod-standard"}, 'profile "prod-standard" isn\'t offered for "dev" (nonprod)'),
    ({"engine": "postgresql-flexible-server", "extensions": ["plpython3u"]}, "'plpython3u' is not one of"),
    ({"engine": "postgresql-flexible-server", "extensions": ["citext", "citext"]}, "has duplicate entries"),
])
def test_the_rules_of_the_section(root, database, words):
    found = messages(Engine(root), request(database=database))
    assert any(words in m for m in found), found


def test_a_tier_without_a_postgres_block_is_cloud_team_setup(root):
    edit_domain(root, lambda d: d["tiers"]["qa"].pop("postgres"))
    found = findings(Engine(root), request(environments=["dev", "qa"]))
    assert [m for kind, _, m in found if kind == "topology"] == [
        'request: field-services has no Postgres subnet for "qa" yet (no postgres in its tier in domains/field-services.json): cloud-team setup'
    ]


def test_a_subnet_the_grant_cant_reach_is_cloud_team_setup(root):
    other = "/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-elsewhere/providers/Microsoft.Network/virtualNetworks/vnet-x/subnets/snet-postgres-dev"
    edit_domain(root, lambda d: d["tiers"]["dev"]["postgres"].update(delegatedSubnetId=other))
    found = [m for kind, _, m in findings(Engine(root), request()) if kind == "topology"]
    assert any("Postgres subnet isn't in the registry's resource group (rg-fieldservices-shared)" in m for m in found), found


def test_a_domain_without_the_network_joiner_role_is_cloud_team_setup(root):
    edit_domain(root, lambda d: d["onboarding"].pop("networkJoinerRoleGuid"))
    found = [m for kind, _, m in findings(Engine(root), request()) if kind == "topology"]
    assert any("onboarding has no networkJoinerRoleGuid" in m for m in found), found


def test_a_profile_setting_the_stack_cant_pass_on_is_cloud_team_work(root):
    path = root / "capabilities/postgresql-flexible-server/catalog.json"
    cat = json.loads(path.read_text())
    cat["profiles"]["dev-small"]["settings"]["storageSizeGB"] = 64
    path.write_text(json.dumps(cat))
    found = [m for kind, _, m in findings(Engine(root), request()) if kind == "topology"]
    assert any("sets storageSizeGB, which modules/app-database doesn't pass" in m for m in found), found


# ------------------------------------------------------------- rendering


def test_the_unit_carries_the_tier_subnet_zone_and_default_profile(root):
    dom = json.loads((REPO / "domains/field-services.json").read_text())
    units = {u.path.rsplit("-", 1)[-1]: u for u in Engine(root).render(write(root, request()))}
    assert sorted(units) == ["dev", "qa", "uat"]
    for env, unit in units.items():
        pg = dom["tiers"][env]["postgres"]
        tail = unit.files["main.bicepparam"].split("param applicationName = 'Crew Board'\n")[1]
        assert tail == (
            f"// database (capabilities/postgresql-flexible-server, profile dev-small): psql-crewboard-{env}-eastus2-001,\n"
            f"// admin id-migrate-crewboard-{env} (the repo's `migrate` environment). Removing it detaches the server;\n"
            "// it stays in Azure, with its data, until the cloud team removes it.\n"
            f"param postgresDelegatedSubnetId = '{pg['delegatedSubnetId']}'\n"
            f"param postgresPrivateDnsZoneId = '{pg['privateDnsZoneId']}'\n"
            "param postgresSkuName = 'Standard_B2s'\n"
            "param postgresTier = 'Burstable'\n"
            "param postgresInstance = '001'\n"
        ), env
        assert pg["delegatedSubnetId"].endswith(f"/subnets/snet-postgres-{env}")


def test_field_services_pins_only_qa_to_zone_3():
    # Pinning zones (#430, #432) didn't help UnitTrack's Burstable servers: Azure
    # refuses them in East US 2 in every zone (GAPS.md #196). On D2ds_v5 (#435)
    # dev (zone 3) and uat (zone 1) came up with Azure choosing, but qa failed
    # SkuNotAvailable in the zone Azure picked (run 43344383515), so qa is
    # pinned to 3, where dev's D2ds_v5 was accepted. dev and uat stay unpinned.
    dom = json.loads((REPO / "domains/field-services.json").read_text())
    assert dom["tiers"]["qa"]["postgres"]["availabilityZone"] == 3
    assert all("availabilityZone" not in dom["tiers"][env]["postgres"] for env in ("dev", "uat"))


def test_a_tier_that_sets_a_zone_renders_it(root):
    edit_domain(root, lambda d: d["tiers"]["dev"]["postgres"].update(availabilityZone=2))
    units = {u.path.rsplit("-", 1)[-1]: u for u in Engine(root).render(write(root, request()))}
    assert units["dev"].files["main.bicepparam"].endswith(
        "// The tier's zone (domains/<domain>.json postgres.availabilityZone). Fixed at creation;\n"
        "// changing it doesn't move the server.\n"
        "param postgresAvailabilityZone = 2\n"
    )
    assert "postgresAvailabilityZone: postgresAvailabilityZone" in units["dev"].files["main.bicep"]
    assert "postgresAvailabilityZone" not in units["qa"].files["main.bicepparam"]


def test_unittrack_uses_general_purpose_because_burstable_is_refused_in_east_us_2():
    req = json.loads((REPO / "workload-requests/field-services/unittrack.json").read_text())
    assert req["database"]["profile"] == "dev-general-purpose"  # GAPS.md #196


def test_a_tier_without_a_zone_lets_azure_choose(root):
    for unit in Engine(root).render(write(root, request())):
        assert "postgresAvailabilityZone" not in unit.files["main.bicepparam"]
        assert "postgresAvailabilityZone" not in unit.files["main.bicep"]


def test_a_zone_outside_1_to_3_is_refused_by_the_domain_schema(root):
    edit_domain(root, lambda d: d["tiers"]["dev"]["postgres"].update(availabilityZone=4))
    found = findings(Engine(root), request())
    assert any("availabilityZone" in m for _, _, m in found), found


def test_a_named_fallback_profile_renders_its_settings(root):
    req = request(database={"engine": "postgresql-flexible-server", "profile": "dev-general-purpose"})
    text = Engine(root).render(write(root, req))[0].files["main.bicepparam"]
    assert "param postgresSkuName = 'Standard_D2ds_v5'\nparam postgresTier = 'GeneralPurpose'\nparam postgresHighAvailability = 'Disabled'\n" in text


def test_extensions_render_the_servers_allow_list(root):
    # UnitTrack's citext migration failed on an empty azure.extensions (2026-11-16).
    req = request(database={"engine": "postgresql-flexible-server", "extensions": ["citext", "pg_trgm"]})
    text = Engine(root).render(write(root, req))[0].files["main.bicepparam"]
    assert "param postgresExtensions = [\n  'citext'\n  'pg_trgm'\n]\n" in text
    wrapper = Engine(root).render(write(root, req))[0].files["main.bicep"]
    assert "param postgresExtensions string[]" in wrapper
    assert "postgresExtensions: postgresExtensions" in wrapper


def test_no_extensions_render_no_parameter(root):
    for database in ({"engine": "postgresql-flexible-server"}, {"engine": "postgresql-flexible-server", "extensions": []}):
        text = Engine(root).render(write(root, request(database=database)))[0].files["main.bicepparam"]
        assert "postgresExtensions" not in text


def test_only_offered_extensions_can_be_asked_for():
    section = Engine(REPO).request_schema()["properties"]["database"]["properties"]["extensions"]
    assert section["items"]["enum"] == ["citext", "pg_trgm", "pgcrypto", "uuid-ossp"]
    assert section["uniqueItems"] is True


def test_unittrack_asks_for_citext():
    req = json.loads((REPO / "workload-requests/field-services/unittrack.json").read_text())
    assert req["database"]["extensions"] == ["citext"]


def test_a_request_without_a_database_renders_exactly_as_before(root):
    with_db = Engine(root).render(write(root, request()))
    plain = Engine(root).render(write(root, request(database=None)))
    for a, b in zip(with_db, plain):
        assert "postgres" not in b.files["main.bicepparam"]
        assert sorted(b.files) == ["main.bicepparam", "unit.json"]
        assert "using '../../../../modules/app-platform-stack/main.bicep'\n" in b.files["main.bicepparam"]
        assert b.files["main.bicepparam"] == a.files["main.bicepparam"].split("// database (")[0].replace(
            "using './main.bicep'\n", "using '../../../../modules/app-platform-stack/main.bicep'\n"
        )
        assert a.files["unit.json"] == b.files["unit.json"]
        [grant_b] = b.onboarding.values()
        assert "vnetName" not in grant_b and "networkJoinerRoleGuid" not in grant_b


def test_a_database_unit_deploys_its_wrapper(root):
    for unit in Engine(root).render(write(root, request())):
        assert sorted(unit.files) == ["main.bicep", "main.bicepparam", "unit.json"]
        param, wrapper = unit.files["main.bicepparam"], unit.files["main.bicep"]
        assert "\nusing './main.bicep'\n" in param
        assert wrapper.startswith("// GENERATED by ci/units/generate-from-request.sh from\n")
        # The wrapper declares exactly what the bicepparam sets.
        assert re.findall(r"^param (\w+) ", wrapper, re.M) == re.findall(r"^param (\w+) = ", param, re.M)
        stack = wrapper.split("module stack '../../../../modules/app-platform-stack/main.bicep' = {\n")[1].split("\n}\n")[0]
        database = wrapper.split("module database '../../../../modules/app-database/main.bicep' = {\n")[1].split("\n}\n")[0]
        assert "postgres" not in stack
        assert "secretsOfficerPrincipalIds" in stack and "secretsOfficerPrincipalIds" not in database
        for name in ("postgresDelegatedSubnetId", "postgresPrivateDnsZoneId", "postgresSkuName", "postgresTier", "postgresInstance", "githubRepoId"):
            assert f"    {name}: {name}\n" in database, name
        # What ci/units/onboard-units.sh --outputs reads (P3-4).
        for out in ("deployIdentityClientId", "deployIdentityId"):
            assert f"output {out} string = stack.outputs.{out}\n" in wrapper
        for out in ("postgresServerName", "postgresServerFqdn", "postgresDatabaseName", "migrateIdentityClientId"):
            assert f"output {out} string = database.outputs.{out}\n" in wrapper


def test_the_grant_joins_the_subnets_vnet_on_the_registry_group_only(root):
    unit = Engine(root).render(write(root, request()))[0]
    text = unit.onboarding[DEV_GRANT]
    assert "param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026'\n" in text
    shared = text.split("param sharedResourceGroups = [\n")[1]
    registry, environment = shared.split("  }\n  {\n")
    assert "name: 'rg-fieldservices-shared'" in registry
    assert "    vnetName: 'vnet-fieldservices-nonprod-eastus2-001'\n" in registry
    assert "vnetName" not in environment
    assert text.count("vnetName") == 1
    # The hub zone's join is the cloud team's (zone-instances/), not this grant's.
    assert "privateDnsZoneIds" not in text


def test_the_onboarding_identity_may_make_exactly_the_vnet_join_rendered(root):
    """The grant is applied as id-iac-onboard-nonprod, whose conditions allow
    Network Joiner only on the VNets its instance lists, only for the deploy
    identity. Every tier's rendered VNet must be one of them."""
    text = ONBOARDING.read_text()
    joins = set(re.findall(r"resourceGroupName: '([^']+)'\s+vnetName: '([^']+)'", text))
    role = re.search(r"param networkJoinerRoleGuid = '([^']+)'", text)[1]
    principal = re.search(r"param networkJoinPrincipalId = '([^']+)'", text)[1]
    dom = json.loads((REPO / "domains/field-services.json").read_text())
    assert role == dom["onboarding"]["networkJoinerRoleGuid"]
    assert principal == dom["onboarding"]["deployPrincipalId"]
    for unit in Engine(root).render(write(root, request())):
        [grant] = unit.onboarding.values()
        rendered = set(re.findall(r"name: '([^']+)'\n(?:    [^\n]*\n)*?    vnetName: '([^']+)'", grant))
        assert rendered and rendered <= joins, (unit.name, rendered, joins)
        assert f"param deployPrincipalId = '{principal}'" in grant


def test_the_subnet_parser():
    sub = "/subscriptions/s/resourceGroups/rg-a/providers/Microsoft.Network/virtualNetworks/vnet-b/subnets/snet-c"
    assert database_vnet({"delegatedSubnetId": sub}) == ("s", "rg-a", "vnet-b")
    assert database_vnet({"delegatedSubnetId": "/subscriptions/s/resourceGroups/rg-a"}) is None


@pytest.mark.skipif(shutil.which("az") is None, reason="needs az bicep")
def test_the_rendered_unit_and_grant_compile(root):
    unit = Engine(root).render(write(root, request()))[0]
    folder = root / unit.path
    folder.mkdir(parents=True)
    for name, text in unit.files.items():
        (folder / name).write_text(text)
    # The grant module's files linked one by one, so the instance is written
    # beside them here and never into the repo (root/modules is a link to it).
    module = root / "grant-module"
    (module / "instances").mkdir(parents=True)
    for f in (REPO / "modules/iac-deploy-workloads-nonprod-rg-grant").glob("*.bicep"):
        (module / f.name).symlink_to(f)
    grant = module / "instances" / Path(DEV_GRANT).name
    grant.write_text(unit.onboarding[DEV_GRANT])

    def build(path):
        out = subprocess.run(["az", "bicep", "build-params", "--file", str(path), "--stdout"], capture_output=True, text=True, timeout=300)
        assert out.returncode == 0, out.stderr
        return json.loads(json.loads(out.stdout)["parametersJson"])["parameters"]

    p = build(folder / "main.bicepparam")
    assert p["postgresDelegatedSubnetId"]["value"].endswith("/subnets/snet-postgres-dev")
    assert p["postgresSkuName"]["value"] == "Standard_B2s"
    out = subprocess.run(["az", "bicep", "build", "--file", str(folder / "main.bicep"), "--stdout"], capture_output=True, text=True, timeout=300)
    assert out.returncode == 0, out.stderr
    arm = json.loads(out.stdout)
    assert len(arm["resources"]) == 2
    database = next(r for r in arm["resources"] if "postgresDelegatedSubnetId" in r["properties"]["parameters"])
    assert database["properties"]["parameters"]["postgresDelegatedSubnetId"]["value"] == "[parameters('postgresDelegatedSubnetId')]"
    assert "migrateIdentity" in database["properties"]["template"]["resources"]
    assert {"deployIdentityClientId", "deployIdentityId", "postgresServerName", "postgresServerFqdn", "postgresDatabaseName", "migrateIdentityClientId"} <= set(arm["outputs"])
    g = build(grant)
    assert [s.get("vnetName") for s in g["sharedResourceGroups"]["value"]] == ["vnet-fieldservices-nonprod-eastus2-001", None]
    assert g["networkJoinerRoleGuid"]["value"] == "c633f96c-2bfc-5e9d-b624-624da7fa3026"


@pytest.mark.skipif(shutil.which("az") is None, reason="needs az bicep")
def test_a_database_unit_with_messaging_compiles(root):
    """The wrapper imports the messaging types it declares parameters of."""
    edit_domain(root, lambda d: d["tiers"]["dev"].update(serviceBus={"namespaceName": "sb-fieldservices-dev-eastus2-001", "resourceGroupName": "rg-fieldservices-dev"}))
    messaging = {"queues": [{"name": "work-items", "send": ["crewboard"], "listen": ["crewboard"]}]}
    req = request(environments=["dev"], messaging=messaging)
    assert messages(Engine(root), req) == []
    unit = Engine(root).render(write(root, req))[0]
    assert "import { componentGrantType, queueType, topicType } from '../../../../modules/service-bus/types.bicep'\n" in unit.files["main.bicep"]
    folder = root / unit.path
    folder.mkdir(parents=True)
    for name, text in unit.files.items():
        (folder / name).write_text(text)
    out = subprocess.run(["az", "bicep", "build-params", "--file", str(folder / "main.bicepparam"), "--stdout"], capture_output=True, text=True, timeout=300)
    assert out.returncode == 0, out.stderr
    p = json.loads(json.loads(out.stdout)["parametersJson"])["parameters"]
    assert p["messagingQueues"]["value"] == [{"name": "work-items"}]


def test_generate_removes_the_wrapper_when_the_database_goes_and_check_flags_a_stale_one(gen_root):
    root = gen_root
    engine = Engine(root)
    path = write(root, request(environments=["dev"]))
    assert engine.generate([path]).ok
    wrapper = root / "workloads/field-services/nonprod/rg-crewboard-dev/main.bicep"
    assert wrapper.is_file()

    assert engine.check().problems == []
    write(root, request(environments=["dev"], database=None))
    assert any("main.bicep is generated but its request has no database" in m for m in engine.check().problems)
    assert engine.generate([path]).ok
    assert not wrapper.exists()
    assert engine.check().problems == []


def test_generate_never_overwrites_a_hand_written_wrapper(gen_root):
    root = gen_root
    path = write(root, request(environments=["dev"]))
    assert Engine(root).generate([path]).ok
    folder = root / "workloads/field-services/nonprod/rg-crewboard-dev"
    (folder / "main.bicep").write_text("// hand-written\n")
    report = Engine(root).generate([path])
    assert any("main.bicep is hand-written" in m for m in report.problems), report.problems
    assert (folder / "main.bicep").read_text() == "// hand-written\n"


# ------------------------------------------------------------ G4


def test_the_guard_resolves_the_profile_the_request_names(root):
    write(root, request())
    snap = tiers_mod.snapshot(root)
    key = "workload-requests/field-services/crewboard.json dev database"
    assert tiers_mod.resolved(snap)[key][1] == "dev-small"
    fallback = request(database={"engine": "postgresql-flexible-server", "profile": "dev-general-purpose"})
    after = snap.with_request("workload-requests/field-services/crewboard.json", fallback)
    assert tiers_mod.resolved(after)[key][1] == "dev-general-purpose"


def test_switching_a_built_server_to_a_profile_with_another_creation_only_value_is_refused(root):
    path = root / "capabilities/postgresql-flexible-server/catalog.json"
    cat = json.loads(path.read_text())
    cat["profiles"]["dev-small"]["settings"]["geoRedundantBackup"] = "Disabled"
    cat["profiles"]["dev-general-purpose"]["settings"]["geoRedundantBackup"] = "Enabled"
    path.write_text(json.dumps(cat))
    write(root, request())
    fallback = request(database={"engine": "postgresql-flexible-server", "profile": "dev-general-purpose"})
    snap = tiers_mod.snapshot(root)
    refusals = tiers_mod.guard(snap, snap.with_request("workload-requests/field-services/crewboard.json", fallback))
    assert any("crewboard.json dev database: geoRedundantBackup would change" in r for r in refusals), refusals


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


def test_check_request_plans_the_database_and_what_the_platform_supplies(repo):
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "ready", r
    dev = r["plan"][0]
    dom = json.loads((REPO / "domains/field-services.json").read_text())
    assert dev["platformSupplies"]["postgresSubnet"] == [dom["tiers"]["dev"]["postgres"]["delegatedSubnetId"]]
    assert dev["platformSupplies"]["privateDnsZone"] == [dom["tiers"]["dev"]["postgres"]["privateDnsZoneId"]]
    assert dev["platformSupplies"]["databaseProfile"] == ["dev-small (skuName Standard_B2s, tier Burstable)"]
    assert dev["database"] == {
        "engine": "postgresql-flexible-server",
        "profile": "dev-small",
        "server": "psql-crewboard-dev-eastus2-001",
        "database": "crewboard-db",
        "admin": "id-migrate-crewboard-dev",
        "migrateEnvironment": "migrate",
    }
    assert check_mod.DATABASE_ADMIN in r["warnings"]
    for words in ("`migrate` GitHub environment", "no person does", "until the cloud team removes it"):
        assert words in check_mod.DATABASE_ADMIN


def test_check_request_without_a_database_says_nothing_about_one(repo):
    r = call("check_request", request=request(database=None), domain=DOMAIN)
    assert r["status"] == "ready", r
    assert not any("database" in w for w in r["warnings"])
    assert "database" not in r["plan"][0] and "postgresSubnet" not in r["plan"][0]["platformSupplies"]


def test_check_request_blocks_a_tier_without_a_postgres_block(repo):
    edit_domain(repo, lambda d: d["tiers"]["uat"].pop("postgres"))
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "blocked"
    assert any(b["item"] == "database" and 'no Postgres subnet for "uat"' in b["reason"] for b in r["blocked"]), r["blocked"]


def test_check_request_asks_for_a_profile_that_stage_offers(repo):
    req = request(database={"engine": "postgresql-flexible-server", "profile": "prod-standard"})
    r = call("check_request", request=req, domain=DOMAIN)
    assert r["status"] == "needs_info"
    assert any(p["field"] == "database.profile" and '"dev-small" or "dev-general-purpose"' in p["problem"] for p in r["problems"]), r["problems"]


def test_get_capabilities_offers_the_database_section():
    caps = call("get_capabilities")
    assert "database" in caps["request_fields"]
    assert "migrate" in caps["request_fields"]["database"]
    assert "postgresql-flexible-server" in caps["supported"]["database"]["engines"]
    assert "database section" in caps["supported"]["database"]["description"]
