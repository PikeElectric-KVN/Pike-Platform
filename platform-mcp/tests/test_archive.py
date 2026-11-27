"""The payload archive request section (plan C2) and the retention profiles
it uses (plan C1).

Lifecycle policies are account-wide (Azure keeps one per account), while
containers come from many requests. So the archive is a dedicated account
per domain tier (domains/<domain>.json tiers.<env>.archive), whose policy its
cloud-team unit sets once from its profile's retention; a request only adds
its container (named after the workload) and its components' readwrite on
it, from its own unit, exactly as storage does. The account's retention is
the request's only choice, and it can't change it: dev and qa are always
short (the storage catalog's forced profiles), and elsewhere a request
asking for another retention is refused, not applied.

No immutability (WORM): left out until D-RET (Joel, 2026-11-16).

Throwaway roots get the real schemas, capability folders and modules, and a
copy of field-services with an archive account in each tier, so nothing here
depends on a domain having one in the real repo (none does yet)."""

import json
import re
import shutil
import subprocess
from pathlib import Path

import anyio
import pytest
from mcp import Client

from pike_platform_mcp import server
from pike_request_engine import Engine, archive_container
from pike_request_engine import check as check_mod
from pike_request_engine import topology as topology_mod

REPO = Path(__file__).resolve().parents[2]
PLAIN = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
STORAGE_FIXTURE = REPO / "ci/units/fixtures/requests/storage/field-services/crewboard.json"
EXPECTED = Path(__file__).parent / "fixtures/archive"
DOMAIN = "field-services"
DEV_UNIT = "workloads/field-services/nonprod/rg-pdf-extractor-dev"
DEV_GRANT = "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-pdf-extractor-dev.bicepparam"
RECORDS_GUID = "11111111-1111-1111-1111-111111111111"
CONTAINERS_GUID = "22222222-2222-2222-2222-222222222222"


def archive_account(env):
    return {"accountName": f"stfsarch{env}eastus2001", "resourceGroupName": "rg-fieldservices-shared"}


def edit_domain(root, change):
    path = root / "domains" / f"{DOMAIN}.json"
    dom = json.loads(path.read_text())
    change(dom)
    path.write_text(json.dumps(dom, indent=2))


def archive_ready(dom):
    dom["onboarding"].update(deploymentRecordsRoleGuid=RECORDS_GUID, blobContainersRoleGuid=CONTAINERS_GUID)
    for env, tier in dom["tiers"].items():
        tier["archive"] = archive_account(env)
    # The real prod tier (F4) without its rendered grant, which has no
    # archive grants yet, so only the archive's own rules apply here.
    prod = {k: v for k, v in dom["tiers"]["prod"].items() if k not in ("prodGrant", "postgres")}
    prod.update(archive=archive_account("prod"))
    dom["tiers"]["prod"] = prod


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads" / DOMAIN).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "modules").symlink_to(REPO / "modules")
    edit_domain(tmp_path, archive_ready)
    return tmp_path


def request(base=PLAIN, **changes):
    req = json.loads(base.read_text())
    req["archive"] = {"retention": "standard"}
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


def findings(engine, req):
    return engine.findings(req, DOMAIN, req.get("workload"))


def messages(engine, req):
    return [m for _, _, m in findings(engine, req)]


# ------------------------------------------------------- catalogs (C1, C2)


def test_the_retention_profiles_are_short_and_standard_without_worm():
    cat = Engine(REPO).capabilities["storage"]
    ret = cat["retention"]
    assert ret["default"] == "standard"
    assert ret["forced"] == {"dev": "short", "qa": "short"}
    assert ret["profiles"]["short"] | {"description": ""} == {"description": "", "coolAfterDays": 7, "deleteAfterDays": 30}
    assert ret["profiles"]["standard"] | {"description": ""} == {
        "description": "", "coolAfterDays": 7, "coldAfterDays": 90, "deleteAfterDays": 365}
    # D-RET (Joel, 2026-11-16): no regulated/immutable profile until Security and the audit owner decide.
    assert set(ret["profiles"]) == {"short", "standard"}
    assert "immutab" not in json.dumps(ret["profiles"]).lower()
    # The request section offers exactly these.
    section = Engine(REPO).request_schema()["properties"]["archive"]
    assert section["properties"]["retention"]["enum"] == sorted(ret["profiles"])


def test_every_tier_moves_down_in_order_and_deletes_last():
    for name, p in Engine(REPO).capabilities["storage"]["retention"]["profiles"].items():
        steps = [p["coolAfterDays"], p.get("coldAfterDays", p["coolAfterDays"]), p["deleteAfterDays"]]
        assert steps == sorted(steps) and p["coolAfterDays"] < p["deleteAfterDays"], name


def test_the_archive_capability_passes_the_contract_and_is_preview_until_a_domain_has_an_account():
    engine = Engine(REPO)
    assert engine.capability_problems() == []
    cat = engine.capabilities["payload-archive"]
    assert (cat["module"], cat["requestSection"], cat["sharedIn"]) == ("modules/app-storage", "archive", "archive")
    assert cat["status"] == "preview"
    assert not any("archive" in t for t in engine.domain(DOMAIN)["tiers"].values())
    assert "payload-archive" in engine.offer()["not_supported"]
    # Nothing the platform supplies can be asked for.
    section = engine.request_schema()["properties"]["archive"]
    assert section["x-capability"] == "payload-archive" and set(section["properties"]) == {"retention"}


def test_each_archive_profile_is_the_storage_account_profile_for_its_stage_plus_a_retention():
    caps = Engine(REPO).capabilities
    storage, archive = caps["storage"], caps["payload-archive"]
    for name, p in archive["profiles"].items():
        account = storage["profiles"][storage[p["stage"]]["default"]]
        assert {k: p[k] for k in ("resilience", "rtoMinutes", "rpoMinutes")} == \
               {k: account[k] for k in ("resilience", "rtoMinutes", "rpoMinutes")}, name
        assert set(p["settings"]) == {"retention"} and p["settings"]["retention"] in storage["retention"]["profiles"], name
    assert archive["profiles"][archive["prod"]["default"]]["settings"]["retention"] == "standard"
    assert archive["profiles"][archive["nonprod"]["default"]]["settings"]["retention"] == "standard"


# ------------------------------------------------------------- the rules


def test_a_request_with_an_archive_validates(root):
    assert messages(Engine(root), request()) == []
    assert messages(Engine(root), request(archive={})) == []


@pytest.mark.parametrize("archive, words", [
    ({"retention": "regulated"}, "'regulated' is not one of"),
    ({"retention": "standard", "immutability": True}, "unknown property 'immutability'"),
    ({"containers": [{"name": "x"}]}, "unknown property 'containers'"),
    ({"skuName": "Standard_LRS"}, "unknown property 'skuName'"),
])
def test_the_section_takes_retention_and_nothing_else(root, archive, words):
    found = messages(Engine(root), request(archive=archive))
    assert any(words in m for m in found), found


def test_a_double_dash_workload_cant_name_a_container(root):
    req = request(workload="pdf--extractor")
    assert any("has a double dash" in m for m in messages(Engine(root), req))


def test_dev_and_qa_are_short_whatever_the_request_or_the_domain_file_says(root):
    edit_domain(root, lambda d: [d["tiers"][e]["archive"].update(profile="nonprod-standard") for e in ("dev", "qa")])
    engine = Engine(root)
    dom = engine.domain(DOMAIN)
    assert engine.archive_retention(dom, "dev") == ("nonprod-standard", "short")
    assert engine.archive_retention(dom, "qa") == ("nonprod-standard", "short")
    assert engine.archive_retention(dom, "uat") == ("nonprod-standard", "standard")
    assert engine.archive_retention(dom, "prod") == ("prod-standard", "standard")
    # Asking for standard in dev and qa isn't refused: they're forced, and the plan says short.
    assert messages(engine, request(environments=["dev", "qa"])) == []


def test_a_retention_the_tiers_account_doesnt_keep_is_refused_not_applied(root):
    found = findings(Engine(root), request(archive={"retention": "short"}))
    refused = [(f, m) for kind, f, m in found if kind == "refused"]
    assert refused == [(
        "request.archive.retention",
        'request: archive retention "short" isn\'t what field-services\'s "uat" archive account keeps ("standard", '
        "profile nonprod-standard). Its lifecycle is account-wide, so it isn't changed for one workload. Refused, not "
        'applied: ask for "standard", or ask the cloud team (docs/capability-intake.md).',
    )]


def test_a_short_uat_archive_takes_short_requests_and_refuses_standard(root):
    edit_domain(root, lambda d: d["tiers"]["uat"]["archive"].update(profile="nonprod-short"))
    assert messages(Engine(root), request(archive={"retention": "short"})) == []
    refused = [m for kind, _, m in findings(Engine(root), request()) if kind == "refused"]
    assert len(refused) == 1 and '"uat" archive account keeps ("short"' in refused[0]


def test_prod_is_compared_with_the_shared_account_like_any_shared_instance(root):
    req = request(environments=["dev", "prod"])
    assert messages(Engine(root), req) == []
    refused = [m for kind, _, m in findings(Engine(root), request(environments=["prod"], archive={"retention": "short"}))
               if kind == "refused"]
    assert len(refused) == 1 and '"prod" archive account keeps ("standard", profile prod-standard)' in refused[0]


def test_a_tier_without_an_archive_account_is_cloud_team_setup(root):
    edit_domain(root, lambda d: d["tiers"]["qa"].pop("archive"))
    topology = [m for kind, _, m in findings(Engine(root), request()) if kind == "topology"]
    assert topology == [
        'request: field-services has no payload archive account for "qa" yet (no archive in its tier in '
        "domains/field-services.json): cloud-team setup"
    ]


def test_the_real_field_services_has_no_archive_so_a_request_is_blocked():
    found = Engine(REPO).findings(request(), DOMAIN, "pdf-extractor")
    assert [kind for kind, f, _ in found if f == "request.archive"] == ["topology"] * 3


def test_the_archive_cant_be_the_storage_account(root):
    edit_domain(root, lambda d: d["tiers"]["dev"].update(storage=archive_account("dev")))
    topology = [m for kind, _, m in findings(Engine(root), request(environments=["dev"])) if kind == "topology"]
    assert topology == [
        "domains/field-services.json: tier \"dev\"'s archive is its storage account; the archive needs an account of its "
        "own, because its lifecycle deletes every blob in it: cloud-team setup"
    ]


def test_an_unknown_or_wrong_stage_profile_is_cloud_team_setup(root):
    edit_domain(root, lambda d: d["tiers"]["dev"]["archive"].update(profile="prod-standard"))
    topology = [m for kind, _, m in findings(Engine(root), request(environments=["dev"])) if kind == "topology"]
    assert topology == [
        'domains/field-services.json: tier "dev"\'s archive profile "prod-standard" isn\'t a nonprod profile of '
        "capabilities/payload-archive: cloud-team setup"
    ]


@pytest.mark.parametrize("key", ["deploymentRecordsRoleGuid", "blobContainersRoleGuid"])
def test_a_domain_without_the_grant_roles_is_cloud_team_setup(root, key):
    edit_domain(root, lambda d: d["onboarding"].pop(key))
    found = [m for kind, _, m in findings(Engine(root), request(environments=["dev"])) if kind == "topology"]
    assert found == [f"domains/field-services.json: onboarding has no {key}, so an archive unit's grant can't reach the archive account: cloud-team setup"]


def test_the_domain_schema_takes_an_archive_block_and_no_more():
    schema = json.loads((REPO / "domains/domain.schema.json").read_text())
    block = schema["$defs"]["tier"]["properties"]["archive"]
    assert block["required"] == ["accountName", "resourceGroupName"]
    assert set(block["properties"]) == {"accountName", "resourceGroupName", "profile"}
    assert re.fullmatch(block["properties"]["accountName"]["pattern"], "stfsarchdeveastus2001")


def test_the_topology_check_needs_a_unit_declaring_the_archive_account():
    data = json.loads((REPO / "domains/field-services.json").read_text())
    archive_ready(data)
    refs = [r for r in topology_mod.references("domains/field-services.json", data) if r.where.endswith(".archive")]
    assert [(r.type, r.resource_group, r.name) for r in refs] == [
        ("Microsoft.Storage/storageAccounts", "rg-fieldservices-shared", archive_account(env)["accountName"])
        for env in ("dev", "qa", "uat", "prod")
    ]
    assert not any(topology_mod._Declared(REPO).has(r) for r in refs)


# ------------------------------------------------------------- rendering


def test_the_container_is_the_workloads_name():
    assert archive_container({"workload": "pdf-extractor"}) == "pdf-extractor"


def test_the_fixture_renders_the_expected_unit_and_grant(root):
    """The whole dev unit and grant, pinned (tests/fixtures/archive/)."""
    unit = next(u for u in Engine(root).render(write(root, request())) if u.path == DEV_UNIT)
    assert sorted(unit.files) == ["main.bicep", "main.bicepparam", "unit.json"]
    for name, text in unit.files.items():
        assert text == (EXPECTED / "rg-pdf-extractor-dev" / f"{name}.expected").read_text(), name
    assert list(unit.onboarding) == [DEV_GRANT]
    assert unit.onboarding[DEV_GRANT] == (EXPECTED / f"{Path(DEV_GRANT).name}.expected").read_text()


def test_every_tier_gets_its_own_archive_account_and_says_its_retention(root):
    for unit in Engine(root).render(write(root, request())):
        env = unit.path.rsplit("-", 1)[-1]
        param = unit.files["main.bicepparam"]
        assert f"param archiveAccountName = '{archive_account(env)['accountName']}'\n" in param
        assert "param archiveContainers = [\n  'pdf-extractor'\n]\n" in param
        assert f"retention {'short' if env in ('dev', 'qa') else 'standard'}):" in param
        [grant] = unit.onboarding.values()
        assert f"    accountName: '{archive_account(env)['accountName']}'\n" in grant


def test_a_request_without_an_archive_renders_exactly_as_before(root):
    with_ar = Engine(root).render(write(root, request()))
    plain = Engine(root).render(write(root, request(archive=None)))
    for a, b in zip(with_ar, plain):
        assert sorted(b.files) == ["main.bicepparam", "unit.json"]
        assert b.files["main.bicepparam"] == a.files["main.bicepparam"].split("// archive (")[0].replace(
            "using './main.bicep'\n", "using '../../../../modules/app-platform-stack/main.bicep'\n"
        )
        [grant_a], [grant_b] = a.onboarding.values(), b.onboarding.values()
        assert grant_b == grant_a.split("\n// archive:")[0].replace(
            f"param deploymentRecordsRoleGuid = '{RECORDS_GUID}'\nparam blobContainersRoleGuid = '{CONTAINERS_GUID}'\n", ""
        )


def test_storage_and_archive_share_the_grant_one_account_each(root):
    def both(d):
        for env, t in d["tiers"].items():
            t["storage"] = {"accountName": f"stfieldsvc{env}eastus2001", "resourceGroupName": "rg-fieldservices-shared"}
    edit_domain(root, both)
    req = request(base=STORAGE_FIXTURE, environments=["dev"])
    assert messages(Engine(root), req) == []
    [unit] = Engine(root).render(write(root, req))
    [grant] = unit.onboarding.values()
    assert grant.endswith(
        "// storage: the request's containers go in stfieldsvcdeveastus2001.\n"
        "// archive: the request's payload container goes in stfsarchdeveastus2001.\n"
        "param storageAccounts = [\n"
        "  {\n    resourceGroupName: 'rg-fieldservices-shared'\n    accountName: 'stfieldsvcdeveastus2001'\n  }\n"
        "  {\n    resourceGroupName: 'rg-fieldservices-shared'\n    accountName: 'stfsarchdeveastus2001'\n  }\n"
        "]\n"
    )
    assert grant.count("param blobContainersRoleGuid") == 1
    wrapper = unit.files["main.bicep"]
    assert wrapper.count("module storage ") == 1 and wrapper.count("module archive ") == 1
    assert "// The request has storage: " in wrapper and "// Archive: " in wrapper
    assert "output blobEndpoint string = storage.outputs.blobEndpoint\n" in wrapper
    assert wrapper.endswith("output archiveBlobEndpoint string = archive.outputs.blobEndpoint\n")
    assert re.findall(r"^param (\w+) ", wrapper, re.M) == re.findall(r"^param (\w+) = ", unit.files["main.bicepparam"], re.M)


def test_the_storage_only_render_is_unchanged(root):
    """test_storage.py pins storage's render; the archive code never touches it."""
    def storage_ready(d):
        for env, t in d["tiers"].items():
            t["storage"] = {"accountName": f"stfieldservices{env}eastus2001"[:24], "resourceGroupName": f"rg-fieldservices-{env}"}
    edit_domain(root, storage_ready)
    unit = next(u for u in Engine(root).render(write(root, request(base=STORAGE_FIXTURE, archive=None)))
                if u.path.endswith("rg-crewboard-dev"))
    fixtures = Path(__file__).parent / "fixtures/storage"
    assert unit.files["main.bicep"] == (fixtures / "rg-crewboard-dev/main.bicep.expected").read_text()
    [grant] = unit.onboarding.values()
    assert grant == (fixtures / "field-services-nonprod-rg-crewboard-dev.bicepparam.expected").read_text()


def test_the_committed_units_still_match_their_requests():
    assert Engine(REPO).check().problems == []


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
    assert p["archiveContainers"]["value"] == ["pdf-extractor"]
    assert p["archiveGrants"]["value"] == [{"container": "pdf-extractor", "access": "readwrite"}]
    arm = json.loads(built["templateJson"])
    resources = arm["resources"].values() if isinstance(arm["resources"], dict) else arm["resources"]
    archive = next(r for r in resources if "accountName" in r["properties"]["parameters"])
    assert archive["resourceGroup"] == "[parameters('archiveResourceGroupName')]"
    inner = archive["properties"]["template"]["resources"]
    inner = inner.values() if isinstance(inner, dict) else inner
    # Containers and container-scoped roles only: never the account or its policy.
    types = sorted({r["type"] for r in inner if not r.get("existing")})
    assert types == ["Microsoft.Authorization/roleAssignments", "Microsoft.Storage/storageAccounts/blobServices/containers"]
    assert "archiveBlobEndpoint" in arm["outputs"]
    g = json.loads(build(grant)["parametersJson"])["parameters"]
    assert g["storageAccounts"]["value"] == [{"resourceGroupName": "rg-fieldservices-shared", "accountName": "stfsarchdeveastus2001"}]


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


def test_check_request_plans_the_archive_and_its_retention(repo):
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "ready", r
    by_env = {e["environment"]: e for e in r["plan"]}
    assert by_env["dev"]["platformSupplies"]["archiveAccount"] == ["stfsarchdeveastus2001 (rg-fieldservices-shared)"]
    assert by_env["dev"]["archive"] == {
        "account": "stfsarchdeveastus2001",
        "profile": "nonprod-standard",
        "retention": "short",
        "container": "pdf-extractor",
        "grants": {"pdf-extractor": [{"container": "pdf-extractor", "access": "readwrite"}]},
    }
    assert by_env["uat"]["archive"]["retention"] == "standard"
    assert check_mod.ARCHIVE_DETACH in r["warnings"]


def test_check_request_without_an_archive_says_nothing_about_it(repo):
    r = call("check_request", request=request(archive=None), domain=DOMAIN)
    assert r["status"] == "ready", r
    assert check_mod.ARCHIVE_DETACH not in r["warnings"]
    assert all("archive" not in e for e in r["plan"])


def test_check_request_refuses_a_retention_the_account_doesnt_keep(repo):
    r = call("check_request", request=request(archive={"retention": "short"}), domain=DOMAIN)
    assert r["status"] == "out_of_scope", r
