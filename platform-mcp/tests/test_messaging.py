"""The messaging request section (implementation plan A4, decision G1).

A request's queues, topics and subscriptions, and each component's send or
listen access on them, land in the request's own unit through
modules/app-platform-stack, which calls modules/service-bus/entities.bicep
in the domain tier's namespace resource group. The namespace comes from
domains/<domain>.json (tiers.<env>.serviceBus); without one the request is
blocked, as cloud-team setup.

Removing messaging from a request detaches it (Joel, 2026-11-06): every
unit is detachAll, and the what-if gate can't see stack removals. So
check_request says so, and names exactly what a change would leave behind.

Throwaway roots get the real schemas, capability folders and modules, and a
copy of field-services with a namespace in dev, so nothing here depends on
a domain having one in the real repo."""

import json
import shutil
import subprocess
from pathlib import Path

import anyio
import pytest
from mcp import Client

from pike_platform_mcp import server
from pike_request_engine import Engine, messaging_grants
from pike_request_engine import check as check_mod

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
DOMAIN = "field-services"
NAMESPACE = {"namespaceName": "sb-fieldservices-dev-eastus2-001", "resourceGroupName": "rg-fieldservices-dev"}

MESSAGING = {
    "queues": [{"name": "work-items", "send": ["crewboard"], "listen": ["crewboard"]}],
    "topics": [{
        "name": "crew-changes",
        "send": ["crewboard"],
        "subscriptions": [{"name": "board", "listen": ["crewboard"]}, {"name": "audit"}],
    }],
}


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads" / DOMAIN).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "modules").symlink_to(REPO / "modules")
    dom_path = tmp_path / "domains" / f"{DOMAIN}.json"
    dom = json.loads(dom_path.read_text())
    dom["tiers"]["dev"]["serviceBus"] = NAMESPACE
    dom_path.write_text(json.dumps(dom, indent=2))
    return tmp_path


def request(**changes):
    req = json.loads(FIXTURE.read_text())
    req.update(workload="crewboard", githubRepo="crewboard", environments=["dev"], messaging=MESSAGING)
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


def messages(engine, req, domain=DOMAIN):
    return [m for _, _, m in engine.findings(req, domain, req.get("workload"))]


# ------------------------------------------------------------- the section


def test_the_capability_folder_supplies_the_section_and_passes_the_contract():
    engine = Engine(REPO)
    assert engine.capability_problems() == []
    section = engine.request_schema()["properties"]["messaging"]
    assert section["x-capability"] == "messaging"
    assert engine.capabilities["messaging"]["access"]["send"]["role"] == "Azure Service Bus Data Sender"
    assert engine.capabilities["messaging"]["access"]["listen"]["role"] == "Azure Service Bus Data Receiver"


def test_a_request_with_messaging_validates(root):
    assert messages(Engine(root), request()) == []


@pytest.mark.parametrize("messaging, words", [
    ({}, "request.messaging:"),
    ({"queues": [{"name": "Work_Items"}]}, "request.messaging.queues[0].name: 'Work_Items' does not match"),
    ({"queues": [{"name": "q1", "settings": {}}]}, "unknown property 'settings'"),
    ({"topics": [{"name": "t1"}]}, "missing required property 'subscriptions'"),
    ({"queues": [{"name": "q1", "send": []}]}, "must list at least one entry"),
    ({"queues": [{"name": "q1", "send": ["crewboard", "crewboard"]}]}, "has duplicate entries"),
    ({"queues": [{"name": "q1", "send": ["billing"]}]}, 'queue "q1" send names component "billing"'),
    ({"topics": [{"name": "t1", "subscriptions": [{"name": "s", "listen": ["billing"]}]}]}, 'subscription "t1/s" listen names component "billing"'),
    ({"queues": [{"name": "dup"}], "topics": [{"name": "dup", "subscriptions": [{"name": "s"}]}]}, 'entity "dup" is listed more than once'),
    ({"topics": [{"name": "t1", "subscriptions": [{"name": "s"}, {"name": "s"}]}]}, 'topic "t1" lists subscription "s" more than once'),
])
def test_the_rules_of_the_section(root, messaging, words):
    found = messages(Engine(root), request(messaging=messaging))
    assert any(words in m for m in found), found


def test_access_names_a_listed_component_when_the_request_has_several(root):
    comps = [{"name": "crew-api", "archetype": "api-service"}, {"name": "crew-worker", "archetype": "worker"}]
    ok = {"queues": [{"name": "q1", "send": ["crew-api"], "listen": ["crew-worker"]}]}
    assert messages(Engine(root), request(components=comps, messaging=ok)) == []
    bad = {"queues": [{"name": "q1", "send": ["crewboard"]}]}
    assert any('names component "crewboard"' in m for m in messages(Engine(root), request(components=comps, messaging=bad)))


def test_entity_names_are_unique_in_the_domain(root):
    write(root, request(workload="dispatch", githubRepo="dispatch"), name="dispatch")
    found = messages(Engine(root), request())
    assert any('"work-items" already belongs to workload-requests/field-services/dispatch.json' in m for m in found), found
    assert any('"crew-changes" already belongs to' in m for m in found), found

def test_a_request_never_clashes_with_its_own_committed_file(root):
    write(root, request())
    assert messages(Engine(root), request()) == []


def test_a_tier_without_a_namespace_is_cloud_team_setup(root):
    findings = Engine(root).findings(request(environments=["dev", "qa"]), DOMAIN, "crewboard")
    topology = [m for kind, _, m in findings if kind == "topology"]
    assert topology == ['request: field-services has no Service Bus namespace for "qa" yet (no serviceBus in its tier in domains/field-services.json): cloud-team setup']


# ------------------------------------------------------------- rendering


def test_grants_follow_send_and_listen_per_component():
    assert messaging_grants(MESSAGING, "crewboard") == [
        {"scope": "queue", "queue": "work-items", "access": "send"},
        {"scope": "queue", "queue": "work-items", "access": "receive"},
        {"scope": "topic", "topic": "crew-changes", "access": "send"},
        {"scope": "subscription", "topic": "crew-changes", "subscription": "board", "access": "receive"},
    ]
    assert messaging_grants(MESSAGING, "someone-else") == []


def test_the_unit_carries_the_namespace_entities_and_grants(root):
    unit = Engine(root).render(write(root, request()))[0]
    text = unit.files["main.bicepparam"]
    assert "param serviceBusNamespaceName = 'sb-fieldservices-dev-eastus2-001'" in text
    assert "param serviceBusResourceGroupName = 'rg-fieldservices-dev'" in text
    assert "param messagingQueues = [\n  {\n    name: 'work-items'\n  }\n]" in text
    assert "    subscriptions: [\n      {\n        name: 'board'\n      }\n      {\n        name: 'audit'\n      }\n    ]" in text
    assert "    scope: 'subscription'\n    topic: 'crew-changes'\n    subscription: 'board'\n    access: 'receive'" in text
    assert "detaches it" in text
    # Same unit.json as without messaging: still detachAll, same stack settings.
    plain = Engine(root).render(write(root, request(messaging=None)))[0]
    assert unit.files["unit.json"] == plain.files["unit.json"]
    assert json.loads(unit.files["unit.json"])["stack"] == {"actionOnUnmanage": "detachAll", "denySettingsMode": "none"}


def test_a_request_without_messaging_renders_exactly_as_before(root):
    text = Engine(root).render(write(root, request(messaging=None)))[0].files["main.bicepparam"]
    assert "serviceBus" not in text and "messaging" not in text


def test_the_committed_units_still_match_their_requests():
    assert Engine(REPO).check().problems == []


@pytest.mark.skipif(shutil.which("az") is None, reason="needs az bicep")
def test_the_rendered_unit_compiles_and_reaches_the_namespace_across_resource_groups(root):
    unit = Engine(root).render(write(root, request()))[0]
    folder = root / unit.path
    folder.mkdir(parents=True)
    (folder / "main.bicepparam").write_text(unit.files["main.bicepparam"])
    built = subprocess.run(
        ["az", "bicep", "build-params", "--file", str(folder / "main.bicepparam"), "--stdout"],
        capture_output=True, text=True, timeout=300,
    )
    assert built.returncode == 0, built.stderr
    out = json.loads(built.stdout)
    params = json.loads(out["parametersJson"])["parameters"]
    assert params["serviceBusNamespaceName"]["value"] == "sb-fieldservices-dev-eastus2-001"
    assert [g["access"] for g in params["messagingGrants"]["value"]] == ["send", "receive", "send", "receive"]
    template = json.loads(out["templateJson"])
    resources = template["resources"]
    resources = resources.values() if isinstance(resources, dict) else resources
    messaging = next(r for r in resources if r.get("type") == "Microsoft.Resources/deployments" and "messaging" in r["name"])
    assert messaging["condition"] == "[not(empty(parameters('serviceBusNamespaceName')))]"
    assert messaging["resourceGroup"] == "[parameters('serviceBusResourceGroupName')]"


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


def test_check_request_plans_messaging_and_says_removal_detaches(repo):
    r = call("check_request", request=request(), domain=DOMAIN)
    assert r["status"] == "ready", r
    dev = r["plan"][0]
    assert dev["platformSupplies"]["serviceBusNamespace"] == ["sb-fieldservices-dev-eastus2-001 (rg-fieldservices-dev)"]
    assert dev["messaging"]["entities"] == [{"name": "work-items", "type": "queue"}, {"name": "crew-changes", "type": "topic"}]
    assert check_mod.DETACH in r["warnings"]
    assert "until the cloud team removes it" in check_mod.DETACH


def test_check_request_without_messaging_has_no_detach_warning(repo):
    r = call("check_request", request=request(messaging=None), domain=DOMAIN)
    assert r["status"] == "ready", r
    assert not any("messaging" in w for w in r["warnings"])


def test_check_request_names_what_a_change_drops_from_the_committed_request(repo):
    write(repo, request())
    smaller = {"topics": [{"name": "crew-changes", "subscriptions": [{"name": "board"}]}]}
    r = call("check_request", request=request(), domain=DOMAIN, edit={"section": "messaging", "value": smaller})
    dropped = next(w for w in r["warnings"] if "compared with the committed request" in w)
    for words in ('queue "work-items"', 'subscription "crew-changes/audit"', 'topic "crew-changes" send: "crewboard"',
                  'subscription "crew-changes/board" listen: "crewboard"', "detached, not deleted"):
        assert words in dropped, dropped


def test_check_request_blocks_a_tier_without_a_namespace(repo):
    r = call("check_request", request=request(environments=["qa"]), domain=DOMAIN)
    assert r["status"] == "blocked"
    assert any(b["item"] == "messaging" and "no Service Bus namespace" in b["reason"] for b in r["blocked"]), r["blocked"]


def test_get_capabilities_offers_messaging_and_no_longer_lists_service_bus_as_unsupported():
    caps = call("get_capabilities")
    assert "messaging" in caps["supported"]
    assert "messaging" in caps["request_fields"]
    assert "service-bus" not in caps["not_supported"]
