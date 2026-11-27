"""Prod units from workload requests (strategy item F4, Joel 2026-11-16).

Field Services has a prod tier: the prod CAE, registry and workspace that
pdf-extractor's hand-written prod unit uses, the vault private endpoint
subnet and zone (docs/plans/prod-vault-private-endpoint.md), the prod Secrets
Officers group, and a Postgres subnet. For a prod environment the engine
renders:

- the unit, with the vault's private endpoint and the tier's officers in
  place of the request's (non-prod) ones; a database gets the prod catalog
  profile even when the request names a non-prod one;
- its modules/iac-deploy-workloads-prod-rg-grant instance, the same shape as
  pdf-extractor's hand-written one, marked as applied by hand (never by a
  pipeline), with no developer read;
- its line in the generated block of ci/units/granted-prod-units.txt.

Throwaway roots get the real schemas, capability folders and domains, so
nothing here writes to the repo."""

import json
import re
import shutil
import subprocess
from pathlib import Path

import pytest

from pike_request_engine import (
    GRANT_INSTANCES,
    GRANTED_PROD,
    MARKER,
    PROD_APPLIED_BY_HAND,
    PROD_GRANT_INSTANCES,
    Engine,
)
from pike_request_engine import check as check_mod

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
DOMAIN = "field-services"
PROD_SUB = "368a720d-0c06-465b-aefe-9d5645f77283"
PROD_DEPLOY = "62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2"
PROD_OFFICERS = "9553bed0-a079-4328-be87-37d467253f3c"
VAULT_ZONE = "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
PG_ZONE = "/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com"
PROD_GRANT = f"{PROD_GRANT_INSTANCES}/field-services-prod-rg-crewboard-prod.bicepparam"
PDF_PROD = REPO / "workloads/field-services/prod/rg-pdf-extractor-prod"
PDF_GRANT = REPO / PROD_GRANT_INSTANCES / "field-services-prod-rg-pdf-extractor-prod.bicepparam"


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads" / DOMAIN).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "ci/units").mkdir(parents=True)
    shutil.copy(REPO / GRANTED_PROD, tmp_path / GRANTED_PROD)
    # The hand-written prod instance, so check() sees it and leaves it alone.
    (tmp_path / PROD_GRANT_INSTANCES).mkdir(parents=True)
    shutil.copy(PDF_GRANT, tmp_path / PROD_GRANT_INSTANCES)
    return tmp_path


def edit_domain(root, change):
    path = root / "domains" / f"{DOMAIN}.json"
    dom = json.loads(path.read_text())
    change(dom)
    path.write_text(json.dumps(dom))


def request(**changes):
    req = json.loads(FIXTURE.read_text())
    req.update(workload="crewboard", githubRepo="crewboard", applicationName="Crew Board", environments=["dev", "prod"])
    for k, v in changes.items():
        if v is None:
            req.pop(k, None)
        else:
            req[k] = v
    return req


def write(root, req):
    path = root / "workload-requests" / DOMAIN / f"{req['workload']}.json"
    path.write_text(json.dumps(req, indent=2))
    return path


def render(root, req):
    return {u.path: u for u in Engine(root).render_request(req, DOMAIN, f"workload-requests/{DOMAIN}/{req['workload']}.json")}


def prod_unit(root, req=None):
    return render(root, req or request())["workloads/field-services/prod/rg-crewboard-prod"]


_LZ = re.compile(r"landingZone\.(nonprod|prod)\.privateDnsZoneIds\['([^']+)'\]")


def _landing_zone(m):
    """A landing-zone import (GAPS #130) as the literal ID it compiles to,
    from platform/<band>.json, as landing-zone/exports.bicep builds it."""
    z = json.loads((REPO / f"platform/{m.group(1)}.json").read_text())["privateDnsZones"]["zones"][m.group(2)]
    return f"'/subscriptions/{z['subscriptionId']}/resourceGroups/{z['resourceGroupName']}/providers/Microsoft.Network/privateDnsZones/{m.group(2)}'"


def params(text):
    """param/using lines without comments: what Bicep sees, with landing-zone
    imports resolved to the IDs they compile to."""
    return [_LZ.sub(_landing_zone, l.split(" //")[0].rstrip()) for l in text.splitlines() if l.startswith(("param ", "using "))]


def kinds(engine, req, kind):
    return [m for k, _, m in engine.findings(req, DOMAIN, req["workload"]) if k == kind]


# --------------------------------------------------------------- the tier


def test_the_prod_tier_names_what_pdf_extractor_s_prod_unit_uses():
    """Read from the hand-written prod unit and grant, never invented."""
    tier = Engine(REPO).domain(DOMAIN)["tiers"]["prod"]
    pdf = {l.split(" = ", 1)[0][6:]: l.split(" = ", 1)[1] for l in params((PDF_PROD / "main.bicepparam").read_text())[1:]}
    for key in ("logAnalyticsWorkspaceId", "sharedAcrName", "sharedAcrResourceGroupName",
                "containerAppsEnvironmentName", "containerAppsEnvironmentResourceGroupName"):
        assert pdf[key] == f"'{tier[key]}'", key
    assert pdf["keyVaultPrivateEndpointSubnetId"] == f"'{tier['keyVault']['privateEndpointSubnetId']}'"
    assert pdf["keyVaultPrivateDnsZoneId"] == f"'{tier['keyVault']['privateDnsZoneId']}'"
    assert pdf["secretsOfficerPrincipalIds"] == f"['{tier['secretsOfficers'][0]['objectId']}']"
    assert f"param deployPrincipalId = '{tier['prodGrant']['deployPrincipalId']}'" in PDF_GRANT.read_text()
    unit = json.loads((PDF_PROD / "unit.json").read_text())
    assert (tier["subscriptionId"], tier["dependsOn"]) == (unit["subscriptionId"], unit["dependsOn"])
    # The Postgres subnet is the one delegated to Postgres in the apps' VNet.
    assert tier["postgres"]["delegatedSubnetId"].startswith(tier["keyVault"]["privateEndpointSubnetId"].rsplit("/subnets/", 1)[0])
    assert tier["postgres"]["delegatedSubnetId"].endswith("/subnets/snet-db")
    assert "'snet-db'" in (REPO / "workloads/field-services/prod/rg-fieldservices-prod/main.bicep").read_text()


def test_a_prod_request_validates():
    assert Engine(REPO).findings(request(), DOMAIN, "crewboard") == []


# ---------------------------------------------------------------- the unit


def test_renders_a_prod_unit_in_the_prod_subscription(root):
    unit = prod_unit(root)
    assert unit.name == "field-services-prod-rg-crewboard-prod" and unit.stage == "prod"
    meta = json.loads(unit.files["unit.json"])
    assert meta["stage"] == "prod" and meta["subscriptionId"] == PROD_SUB and meta["resourceGroup"] == "rg-crewboard-prod"
    assert meta["mode"] == "managed"


def test_the_prod_unit_is_pdf_extractor_s_hand_written_one_for_the_same_request(root):
    """pdf-extractor's prod unit is stack plus a session share (#349); the
    request renders the stack's params, which must be the same."""
    req = json.loads(FIXTURE.read_text())
    req["environments"] = ["prod"]
    unit = render(root, req)["workloads/field-services/prod/rg-pdf-extractor-prod"]
    rendered = params(unit.files["main.bicepparam"])
    written = [l for l in params((PDF_PROD / "main.bicepparam").read_text()) if not l.startswith("param sessionSharePrivateDnsZoneId ")]
    assert rendered[0] == "using '../../../../modules/app-platform-stack/main.bicep'"
    assert written[0] == "using './main.bicep'"
    assert rendered[1:] == written[1:]
    assert json.loads(unit.files["unit.json"]) == json.loads((PDF_PROD / "unit.json").read_text())


def test_prod_uses_the_tier_s_officers_not_the_request_s(root):
    unit = prod_unit(root, request(secretsOfficers=[{"name": "someone@pike.com", "type": "User", "objectId": "11111111-1111-1111-1111-111111111111"}]))
    text = unit.files["main.bicepparam"]
    assert f"param secretsOfficerPrincipalIds = ['{PROD_OFFICERS}'] // Azure - Field Services Prod Secrets Officers" in text
    assert "officerPrincipalType" not in text and "11111111" not in text


def test_non_prod_units_don_t_change(root):
    dev = render(root, request())["workloads/field-services/nonprod/rg-crewboard-dev"]
    assert "keyVaultPrivate" not in dev.files["main.bicepparam"]
    assert list(dev.onboarding) == [f"{GRANT_INSTANCES}/field-services-nonprod-rg-crewboard-dev.bicepparam"]
    assert dev.stage == "nonprod"


# --------------------------------------------------------------- the grant


def test_renders_a_prod_grant_marked_as_applied_by_hand(root):
    unit = prod_unit(root)
    assert list(unit.onboarding) == [PROD_GRANT]
    text = unit.onboarding[PROD_GRANT]
    lines = text.splitlines()
    assert lines[0] == f"{MARKER} from"
    assert PROD_APPLIED_BY_HAND in lines
    assert "never applies prod instances" in text
    assert f"param deployPrincipalId = '{PROD_DEPLOY}'" in text
    assert "ad0f642c" not in text  # the non-prod deploy identity


def test_the_prod_grant_matches_pdf_extractor_s_hand_written_one(root):
    """Same identities, roles, allowlists and joins; pdf-extractor's adds its
    session share (environment storage and the file zone)."""
    req = json.loads(FIXTURE.read_text())
    req["environments"] = ["prod"]
    unit = render(root, req)["workloads/field-services/prod/rg-pdf-extractor-prod"]
    [rendered] = unit.onboarding.values()
    session = ("param environmentStorageRoleGuid ",)
    written = [l for l in params(PDF_GRANT.read_text()) if not l.startswith(session)]
    assert [l for l in params(rendered) if not l.startswith("param privateDnsZoneIds")] == \
        [l for l in written if not l.startswith("param privateDnsZoneIds")]
    body = lambda t: [l.strip() for l in t.split("param sharedResourceGroups = [", 1)[1].split("\n]", 1)[0].splitlines()
                      if l.strip() and not l.strip().startswith("//")]
    hand = [l.split(" //")[0] for l in body(PDF_GRANT.read_text()) if not l.startswith("managedEnvironmentName")]
    assert [l.split(" //")[0] for l in body(rendered)] == hand
    assert f"'{VAULT_ZONE}'" in rendered and "privatelink.file" not in rendered


def test_the_prod_grant_never_grants_developers(root):
    req = request(developers={"name": "Azure - Crewboard Non-Prod Developers", "objectId": "22222222-2222-2222-2222-222222222222"})
    units = render(root, req)
    dev = units["workloads/field-services/nonprod/rg-crewboard-dev"]
    assert "developerGroupPrincipalId" in next(iter(dev.onboarding.values()))
    prod = units["workloads/field-services/prod/rg-crewboard-prod"]
    assert "developer" not in prod.onboarding[PROD_GRANT].lower().replace("no developer read", "")
    assert "22222222" not in prod.onboarding[PROD_GRANT] and "22222222" not in prod.files["main.bicepparam"]


def test_a_prod_tier_without_prod_grant_renders_no_instance(root):
    edit_domain(root, lambda d: d["tiers"]["prod"].pop("prodGrant"))
    assert prod_unit(root).onboarding == {}
    assert kinds(Engine(root), request(), "topology") == []


# -------------------------------------------------------------- database


def test_a_database_gets_the_prod_profile_whatever_non_prod_profile_it_names(root):
    db = {"engine": "postgresql-flexible-server", "profile": "dev-general-purpose", "extensions": ["citext"]}
    req = request(database=db)
    engine = Engine(root)
    assert engine.findings(req, DOMAIN, "crewboard") == []
    units = render(root, req)
    dev = units["workloads/field-services/nonprod/rg-crewboard-dev"].files["main.bicepparam"]
    assert "param postgresSkuName = 'Standard_D2ds_v5'" in dev and "postgresGeoRedundantBackup" not in dev
    prod = prod_unit(root, req)
    text = prod.files["main.bicepparam"]
    for line in (
        "param postgresSkuName = 'Standard_D4ds_v5'",
        "param postgresTier = 'GeneralPurpose'",
        "param postgresHighAvailability = 'ZoneRedundant'",
        "param postgresGeoRedundantBackup = 'Enabled'",
        "param postgresBackupRetentionDays = 35",
        f"param postgresPrivateDnsZoneId = '{PG_ZONE}'",
        "param postgresExtensions = [",
    ):
        assert line in text, line
    assert "profile prod-standard" in text and "no GitHub credential in prod" in text
    assert re.search(r"postgresDelegatedSubnetId = '.*/vnet-fieldservices-prod-eastus2-001/subnets/snet-db'", text)
    wrapper = prod.files["main.bicep"]
    assert "param postgresGeoRedundantBackup ('Disabled' | 'Enabled')" in wrapper
    assert "param postgresBackupRetentionDays int" in wrapper
    assert "param keyVaultPrivateEndpointSubnetId string" in wrapper
    grant = prod.onboarding[PROD_GRANT]
    assert f"'{VAULT_ZONE}'" in grant and f"'{PG_ZONE}'" in grant
    assert "vnetName: 'vnet-fieldservices-prod-eastus2-001'" in grant


def test_a_prod_profile_on_a_non_prod_only_request_is_still_a_problem(root):
    req = request(environments=["dev"], database={"engine": "postgresql-flexible-server", "profile": "prod-standard"})
    problems = kinds(Engine(root), req, "problem")
    assert any('database profile "prod-standard" isn\'t offered for "dev"' in m for m in problems), problems


def test_a_postgres_subnet_outside_the_vault_endpoint_s_vnet_is_blocked(root):
    def move(d):
        pg = d["tiers"]["prod"]["postgres"]
        pg["delegatedSubnetId"] = pg["delegatedSubnetId"].replace("vnet-fieldservices-prod-eastus2-001", "vnet-fieldservices-prod")
    edit_domain(root, move)
    req = request(database={"engine": "postgresql-flexible-server"})
    assert any("Postgres subnet isn't in the vault private endpoint's VNet" in m for m in kinds(Engine(root), req, "topology"))


# ------------------------------------------------------------ what blocks


def test_a_prod_tier_without_a_key_vault_block_is_blocked(root):
    edit_domain(root, lambda d: d["tiers"]["prod"].pop("keyVault"))
    assert any('tier "prod" has no keyVault block' in m for m in kinds(Engine(root), request(), "topology"))


def test_a_vault_endpoint_outside_the_environment_s_group_is_blocked(root):
    edit_domain(root, lambda d: d["tiers"]["prod"].update(containerAppsEnvironmentResourceGroupName="rg-elsewhere"))
    assert any("vault private endpoint subnet isn't in the environment's resource group" in m
               for m in kinds(Engine(root), request(), "topology"))


@pytest.mark.parametrize("section, value", [
    ("messaging", {"queues": [{"name": "jobs", "send": ["crewboard"]}]}),
    ("storage", {"containers": [{"name": "uploads", "readwrite": ["crewboard"]}]}),
    ("archive", {}),
])
def test_messaging_and_storage_in_prod_are_cloud_team_work(root, section, value):
    found = kinds(Engine(root), request(environments=["prod"], **{section: value}), "topology")
    assert any(f"{section} in prod needs grants that modules/iac-deploy-workloads-prod-rg-grant doesn't give" in m for m in found), found


def test_check_request_says_how_prod_deploys_and_not_that_it_is_by_hand():
    r = check_mod.check(Engine(REPO), request(), domain=DOMAIN)
    assert r["status"] == "ready", r
    [w] = [w for w in r["warnings"] if w.startswith("prod: the request's PR")]
    assert "deploy-prod.yml" in w and "by hand" in w and "GAPS #148" not in w
    assert not any("no production deploy stage" in w for w in r["warnings"])
    [prod] = [p for p in r["plan"] if p["environment"] == "prod"]
    assert prod["granted"] is False and prod["onboarding"] == "prod-grant-by-hand"
    assert prod["platformSupplies"]["secretsOfficers"] == ["Azure - Field Services Prod Secrets Officers"]


# ------------------------------------------------------ generate and check


def test_generate_writes_the_prod_instance_and_the_granted_prod_block(root):
    path = write(root, request())
    report = Engine(root).generate([path])
    assert report.ok, report.problems
    assert PROD_GRANT in report.onboarding
    assert (root / PROD_GRANT).read_text().startswith(MARKER)
    text = (root / GRANTED_PROD).read_text()
    assert text.startswith("# Prod deployment unit names")  # the hand-written header stays
    block = text.split("# BEGIN GENERATED", 1)[1]
    assert "field-services-prod-rg-crewboard-prod" in block and "nonprod" not in block.split("\n", 4)[-1]
    assert "field-services-prod-rg-pdf-extractor-prod" in text.split("# BEGIN GENERATED", 1)[0]
    assert Engine(root).check([path]).ok


def test_check_fails_on_a_hand_edit_in_the_granted_prod_block(root):
    path = write(root, request())
    Engine(root).generate([path])
    granted = root / GRANTED_PROD
    granted.write_text(granted.read_text().replace("# END GENERATED", "field-services-prod-rg-sneaky-prod\n# END GENERATED"))
    assert any("granted-prod-units.txt's generated block doesn't match" in p for p in Engine(root).check([path]).problems)


def test_check_flags_a_generated_prod_instance_whose_environment_was_removed(root):
    path = write(root, request())
    Engine(root).generate([path])
    write(root, request(environments=["dev"]))
    problems = Engine(root).check([path]).problems
    assert any(p.startswith(PROD_GRANT) and "no request" in p for p in problems), problems


def test_the_hand_written_pdf_extractor_instance_is_never_overwritten(root):
    req = json.loads(FIXTURE.read_text())
    req["environments"] = ["prod"]
    report = Engine(root).generate([write(root, req)])
    assert any("hand-written" in p for p in report.problems), report.problems


# ----------------------------------------------------------- it compiles


@pytest.mark.skipif(shutil.which("az") is None, reason="needs az bicep")
def test_the_rendered_prod_unit_and_grant_compile(tmp_path, root):
    """Rendered into a copy of the real templates' layout: the unit next to
    modules/, the instance in the real prod grant module's instances/ (a
    temporary copy of the module folder)."""
    req = request(database={"engine": "postgresql-flexible-server", "profile": "dev-general-purpose"})
    unit = prod_unit(root, req)
    build = tmp_path / "build"
    (build / "modules").mkdir(parents=True)
    for m in (REPO / "modules").iterdir():
        if m.is_dir() and m.name != "iac-deploy-workloads-prod-rg-grant":
            (build / "modules" / m.name).symlink_to(m)
    grant = build / "modules/iac-deploy-workloads-prod-rg-grant"
    (grant / "instances").mkdir(parents=True)
    (grant / "main.bicep").symlink_to(REPO / "modules/iac-deploy-workloads-prod-rg-grant/main.bicep")
    (build / PROD_GRANT).write_text(unit.onboarding[PROD_GRANT])
    folder = build / unit.path
    folder.mkdir(parents=True)
    for name, text in unit.files.items():
        (folder / name).write_text(text)
    for f in (folder / "main.bicepparam", build / PROD_GRANT):
        r = subprocess.run(["az", "bicep", "build-params", "--file", str(f), "--stdout"], capture_output=True, text=True)
        assert r.returncode == 0, r.stderr
        p = json.loads(json.loads(r.stdout)["parametersJson"])["parameters"]
        if f.name == "main.bicepparam":
            assert p["postgresBackupRetentionDays"]["value"] == 35
            assert p["tier"]["value"] == "prod"
        else:
            assert p["deployPrincipalId"]["value"] == PROD_DEPLOY
            assert "developerGroupPrincipalId" not in p
