"""The developers request section (Joel, 2026-11-16).

A request's optional `developers` names ONE Entra group, never a person. In
non-prod (dev, qa, uat) each unit's rendered grant instance gives that group
Reader on the app's resource group and Log Analytics Reader on the domain
tier's workspace (modules/iac-deploy-workloads-nonprod-rg-grant,
developer-read.bicep), applied by id-iac-onboard-nonprod, whose condition
the domain's onboarding-grant instance widens to exactly that
(developerWorkspaces). Prod gets nothing standing: a prod unit has no
rendered grant, and a request whose environments are all prod is refused.
The roles are fixed in the module; a request can't name one.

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
from pike_request_engine import DEVELOPER_ROLES, Engine, LookupFailed

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
DOMAIN = "field-services"
GROUP = {"name": "Azure - Crewboard Developers", "objectId": "11111111-2222-3333-4444-555555555555"}
GRANTS = "modules/iac-deploy-workloads-nonprod-rg-grant/instances"
ONBOARDING = REPO / "modules/iac-onboard-nonprod-grant/instances/field-services-nonprod.bicepparam"
READER = "acdd72a7-3385-48ef-bd42-f606fba81ae7"
LOG_ANALYTICS_READER = "73c42c96-874c-492b-b04d-ab87d138a893"


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads" / DOMAIN).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "modules").symlink_to(REPO / "modules")
    return tmp_path


def request(**changes):
    req = json.loads(FIXTURE.read_text())
    req.update(workload="crewboard", githubRepo="crewboard", developers=dict(GROUP))
    req.pop("$schema")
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


def add_prod_tier(dom):
    """A prod tier for the tests: Field Services has none in the domain file yet."""
    prod = json.loads(json.dumps(dom["tiers"]["dev"]))
    prod.update(stage="prod", subscriptionId=dom["bands"]["prod"]["subscriptionId"], logAnalyticsWorkspaceId=dom["bands"]["prod"]["logAnalyticsWorkspaceId"])
    for k in ("onboarding", "postgres", "storage"):
        prod.pop(k, None)
    dom["tiers"]["prod"] = prod


def findings(engine, req):
    return engine.findings(req, DOMAIN, req.get("workload"))


def by_kind(engine, req, kind):
    return [m for k, _, m in findings(engine, req) if k == kind]


def grant(unit):
    [text] = unit.onboarding.values()
    return text


def params(text):
    """param lines without comments: what Bicep sees."""
    return [l.split(" //")[0].rstrip() for l in text.splitlines() if l.startswith("param ")]


# ------------------------------------------------------------- the section


def test_a_request_with_a_resolved_group_is_valid(root):
    assert findings(Engine(root), request()) == []


@pytest.mark.parametrize("developers, words", [
    ({"name": "someone@pike.com", "type": "User", "objectId": GROUP["objectId"]}, "request.developers.type: 'Group' was expected"),
    ({"objectId": GROUP["objectId"]}, "request.developers: missing required property 'name'"),
    ({"name": ""}, "request.developers.name:"),
    ({**GROUP, "objectId": "nope"}, "request.developers.objectId: 'nope' does not match"),
    ({**GROUP, "role": "Contributor"}, "request.developers: unknown property 'role'"),
    ({**GROUP, "roleDefinitionId": READER}, "request.developers: unknown property 'roleDefinitionId'"),
    ([GROUP], "request.developers:"),
])
def test_the_schema_takes_one_group_and_nothing_else(root, developers, words):
    found = [m for _, _, m in findings(Engine(root), request(developers=developers))]
    assert any(words in m for m in found), found


def test_a_group_without_an_object_id_is_resolved_not_typed(root):
    req = request(developers={"name": GROUP["name"]})
    assert by_kind(Engine(root), req, "unresolved") == [
        f'request: developers "{GROUP["name"]}" has no objectId; run generate-from-request.sh --resolve on the request'
    ]


def test_a_domain_without_developer_read_is_cloud_team_setup(root):
    edit_domain(root, lambda d: d["onboarding"].pop("developerRead"))
    [m] = by_kind(Engine(root), request(), "topology")
    assert "onboarding.developerRead isn't set" in m and "cloud-team setup" in m
    # A request without developers doesn't care.
    assert findings(Engine(root), request(developers=None)) == []


def test_a_domain_that_renders_no_grants_is_cloud_team_setup(root):
    edit_domain(root, lambda d: d.pop("onboarding"))
    assert any("no onboarding block" in m for m in by_kind(Engine(root), request(), "topology"))


def test_a_workspace_outside_the_tiers_subscription_is_cloud_team_setup(root):
    other = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-x/providers/Microsoft.OperationalInsights/workspaces/log-x"
    edit_domain(root, lambda d: d["tiers"]["qa"].update(logAnalyticsWorkspaceId=other))
    [m] = by_kind(Engine(root), request(), "topology")
    assert 'tier "qa"' in m and "own subscription" in m


def test_field_services_is_set_up_for_developer_read():
    dom = json.loads((REPO / "domains/field-services.json").read_text())
    assert dom["onboarding"]["developerRead"] is True


# ------------------------------------------------------------------ prod


def test_a_prod_only_request_is_refused(root):
    edit_domain(root, add_prod_tier)
    req = request(environments=["prod"])
    [m] = by_kind(Engine(root), req, "refused")
    assert "dev, qa and uat only" in m and "prod has no standing access" in m


def test_prod_renders_nothing_for_developers(root):
    edit_domain(root, add_prod_tier)
    req = request(environments=["dev", "prod"])
    engine = Engine(root)
    assert by_kind(engine, req, "refused") == []
    units = {u.name: u for u in engine.render(write(root, req))}
    prod = units["field-services-prod-rg-crewboard-prod"]
    # No grant instance for a prod unit, and nothing about the group in its files.
    assert prod.onboarding == {}
    for text in prod.files.values():
        assert "developer" not in text.lower() and GROUP["objectId"] not in text
    assert "param developerGroupPrincipalId" in grant(units["field-services-nonprod-rg-crewboard-dev"])
    # The same unit renders identically with or without the group.
    without = {u.name: u for u in engine.render_request(request(environments=["dev", "prod"], developers=None), DOMAIN, "r")}
    assert without["field-services-prod-rg-crewboard-prod"].files == engine.render_request(req, DOMAIN, "r")[1].files


def test_check_request_refuses_prod_only_and_warns_on_a_mixed_request(repo):
    edit_domain(repo, add_prod_tier)
    r = call("check_request", request=request(environments=["prod"]), domain=DOMAIN)
    assert r["status"] == "out_of_scope", r
    assert any(o["item"] == "developers" and "prod has no standing access" in o["reason"] for o in r["out_of_scope"]), r
    r = call("check_request", request=request(environments=["dev", "prod"]), domain=DOMAIN)
    assert any(w.startswith("developers: the group gets standing read in dev, qa and uat only") for w in r["warnings"]), r


# ------------------------------------------------------------- rendering


def test_each_non_prod_grant_names_the_group_and_its_tiers_workspace(root):
    dom = json.loads((root / "domains/field-services.json").read_text())
    units = Engine(root).render(write(root, request()))
    assert [u.name for u in units] == [f"field-services-nonprod-rg-crewboard-{e}" for e in ("dev", "qa", "uat")]
    for unit, env in zip(units, ("dev", "qa", "uat")):
        text = grant(unit)
        assert f"param developerGroupPrincipalId = '{GROUP['objectId']}'\n" in text
        assert f"param developerWorkspaceId = '{dom['tiers'][env]['logAnalyticsWorkspaceId']}'\n" in text
        assert f"// developers: {GROUP['name']} (an Entra group) reads rg-crewboard-{env} and queries\n" in text


def test_developers_add_two_params_to_the_grant_and_change_nothing_else(root):
    """The section can't widen anything: with it, a grant gains exactly the
    group and the workspace (no role, no allowlist entry), and the unit
    itself (app-platform-stack) is byte for byte the same."""
    engine = Engine(root)
    with_group = engine.render_request(request(), DOMAIN, "r")
    without = engine.render_request(request(developers=None), DOMAIN, "r")
    for a, b in zip(with_group, without):
        assert a.files == b.files
        added = [p for p in params(grant(a)) if p not in params(grant(b))]
        assert [p.split(" = ")[0] for p in added] == ["param developerGroupPrincipalId", "param developerWorkspaceId"]
        assert [p for p in params(grant(b)) if p not in params(grant(a))] == []


def test_no_role_can_be_rendered_from_the_request(root):
    """Whatever the request says, a rendered grant gains no GUID but the
    group's: no role, least of all a write or data role. A name trying to
    break out of its comment line stays in it."""
    engine = Engine(root)
    guid = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")
    base = engine.render_request(request(developers=None), DOMAIN, "r")
    plain = engine.render_request(request(), DOMAIN, "r")
    hostile = {**GROUP, "name": "x'\nparam appGrantableRoleIds = ['8e3af657-a8ff-443c-a75c-2fe8c4bcb635']"}
    for unit, before, normal in zip(engine.render_request(request(developers=hostile), DOMAIN, "r"), base, plain):
        for text in (grant(unit), grant(normal)):
            assert set(guid.findall(text)) - set(guid.findall(grant(before))) <= {GROUP["objectId"], "8e3af657-a8ff-443c-a75c-2fe8c4bcb635"}
        assert set(guid.findall(grant(normal))) - set(guid.findall(grant(before))) == {GROUP["objectId"]}
        assert params(grant(unit)) == params(grant(normal))
        assert "8e3af657" not in "\n".join(params(grant(unit)))


def test_the_engine_names_only_read_roles():
    assert dict(DEVELOPER_ROLES) == {READER: "Reader", LOG_ANALYTICS_READER: "Log Analytics Reader"}


def test_the_onboarding_identity_may_grant_on_every_rendered_workspace(root):
    """The grant is applied as id-iac-onboard-nonprod, which may assign Log
    Analytics Reader only on the workspaces its instance lists. Every
    workspace a rendered grant names must be one of them."""
    text = ONBOARDING.read_text()
    listed = set(re.findall(r"resourceGroupName: '([^']+)'\s+workspaceName: '([^']+)'", text))
    for unit in Engine(root).render(write(root, request())):
        ws = re.search(r"param developerWorkspaceId = '([^']+)'", grant(unit))[1].split("/")
        assert (ws[4], ws[8]) in listed, (unit.name, listed)


@pytest.mark.skipif(shutil.which("az") is None, reason="needs az bicep")
def test_the_rendered_grant_compiles(root):
    unit = Engine(root).render(write(root, request(environments=["dev"])))[0]
    module = root / "grant-module"
    (module / "instances").mkdir(parents=True)
    for f in (REPO / "modules/iac-deploy-workloads-nonprod-rg-grant").glob("*.bicep"):
        (module / f.name).symlink_to(f)
    path = module / "instances" / f"{unit.name}.bicepparam"
    path.write_text(grant(unit))
    out = subprocess.run(["az", "bicep", "build-params", "--file", str(path), "--stdout"], capture_output=True, text=True, timeout=300)
    assert out.returncode == 0, out.stderr
    p = json.loads(json.loads(out.stdout)["parametersJson"])["parameters"]
    assert p["developerGroupPrincipalId"]["value"] == GROUP["objectId"]
    assert p["developerWorkspaceId"]["value"].endswith("/workspaces/log-fieldservices-dev-eastus2-001")


# --------------------------------------------------------------- resolve


def test_resolve_looks_the_group_up_as_a_group(root):
    path = write(root, request(developers={"name": GROUP["name"]}))
    calls = []

    def lookup(cmd, error):
        calls.append(cmd)
        return GROUP["objectId"]

    Engine(root).resolve(path, lookup)
    assert calls == [["az", "ad", "group", "show", "--group", GROUP["name"], "--query", "id", "-o", "tsv"]]
    assert json.loads(path.read_text())["developers"] == GROUP


def test_resolve_leaves_a_resolved_group_alone(root):
    path = write(root, request())

    def lookup(cmd, error):
        raise AssertionError(f"unexpected lookup {cmd}")

    Engine(root).resolve(path, lookup)


def test_resolve_reports_a_missing_group(root):
    path = write(root, request(developers={"name": "Nope"}))

    def lookup(cmd, error):
        raise LookupFailed(error)

    with pytest.raises(LookupFailed, match="Couldn't find Entra group 'Nope' \\(developers\\)"):
        Engine(root).resolve(path, lookup)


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


def test_check_request_takes_developers_as_ready(repo):
    r = call("check_request", request=request(developers={"name": GROUP["name"]}), domain=DOMAIN)
    assert r["status"] == "ready", r
