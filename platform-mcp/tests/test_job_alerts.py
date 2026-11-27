"""Job run alerts from a workload request (Joel, 2026-11-20).

A container-apps-job component with alerts: true gets modules/alerts-job-runs
in each environment's unit: a log alert on a failed execution and, with its
job's missedRunAlertHours, one on no successful execution in that window,
both on the domain's Container Apps environment and emailed by an action group
to monitoring.alertEmails. Creating a log alert needs read on its scope, so
the unit's rendered grants (non-prod and prod) give the deploy and plan
identities Reader on that environment (readEnvironmentName).

Throwaway roots get the real schemas, capability folders, domains and modules,
so nothing here writes to the repo."""

import json
import shutil
import subprocess
from pathlib import Path

import pytest

from pike_request_engine import Engine, components, job_alerts

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
DOMAIN = "field-services"
DEV_GRANT = "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-crewsync-dev.bicepparam"
PROD_GRANT = "modules/iac-deploy-workloads-prod-rg-grant/instances/field-services-prod-rg-crewsync-prod.bicepparam"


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
    req.pop("$schema")
    req.update(
        workload="crewsync",
        githubRepo="crewsync",
        components=[{"name": "crewsync", "archetype": "container-apps-job", "alerts": True}],
        jobs=[{"name": "crewsync", "trigger": "schedule", "cron": "0 */2 * * *", "timeoutSeconds": 3600, "missedRunAlertHours": 3}],
        monitoring={"alertEmails": ["fs-ops@pike.com"]},
    )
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
    return [m for _, _, m in engine.findings(req, DOMAIN, req["workload"])]


def params(text):
    return [l.split(" //")[0].rstrip() for l in text.splitlines() if l.startswith(("param ", "using "))]


def unit(root, req, env="dev"):
    return next(u for u in Engine(root).render(write(root, req)) if u.path.endswith(f"-{env}"))


# ------------------------------------------------------------- the request


def test_a_scheduled_job_with_alerts_and_addresses_is_valid(root):
    assert findings(Engine(root), request()) == []


def test_alerts_is_for_a_job_component_today(root):
    req = request(components=[{"name": "crewsync", "archetype": "api-service", "alerts": True}], jobs=None)
    assert any('component "crewsync" is a api-service; alerts: true is for a container-apps-job' in m for m in findings(Engine(root), req))


def test_alerts_need_somewhere_to_go(root):
    assert any("has alerts: true but the request has no monitoring.alertEmails" in m for m in findings(Engine(root), request(monitoring=None)))


def test_an_address_twice_in_another_case_is_a_problem(root):
    req = request(monitoring={"alertEmails": ["fs-ops@pike.com", "FS-Ops@pike.com"]})
    assert any('lists "fs-ops@pike.com" more than once' in m for m in findings(Engine(root), req))


@pytest.mark.parametrize("job, words", [
    ({"trigger": "manual"}, "nothing starts it on its own (trigger manual"),
    ({"component": "crewsync-worker", "name": "crewsync"}, "missedRunAlertHours is for the job named like its component"),
])
def test_a_missed_run_needs_a_job_that_runs_on_its_own_and_is_watched(root, job, words):
    j = {"name": "crewsync", "trigger": "schedule", "cron": "0 */2 * * *", "timeoutSeconds": 3600, "missedRunAlertHours": 3}
    j.update(job)
    if j["trigger"] != "schedule":
        j.pop("cron")
    comps = [{"name": "crewsync", "archetype": "container-apps-job", "alerts": True},
             {"name": "crewsync-worker", "archetype": "container-apps-job"}]
    assert any(words in m for m in findings(Engine(root), request(components=comps, jobs=[j]))), findings(Engine(root), request(jobs=[j]))


def test_a_missed_run_needs_its_component_alerting(root):
    req = request(components=[{"name": "crewsync", "archetype": "container-apps-job"}])
    assert any("has missedRunAlertHours but component \"crewsync\" doesn't have alerts: true" in m for m in findings(Engine(root), req))


def test_an_airflow_job_can_have_a_missed_run_alert(root):
    req = request(jobs=[{"name": "crewsync", "trigger": "schedule", "cron": "0 2 * * *", "timeoutSeconds": 3600,
                         "orchestrator": "airflow", "missedRunAlertHours": 26}], environments=["dev"])
    assert not [m for m in findings(Engine(root), req) if "missedRunAlertHours" in m]


@pytest.mark.parametrize("hours", [0, 49])
def test_the_window_is_one_to_forty_eight_hours(root, hours):
    req = request()
    req["jobs"][0]["missedRunAlertHours"] = hours
    assert any("missedRunAlertHours" in m for m in findings(Engine(root), req))


def test_job_alerts_reads_the_component_and_its_job():
    req = request()
    [comp] = components(req)
    assert job_alerts(req, comp) == 3
    req["jobs"][0].pop("missedRunAlertHours")
    assert job_alerts(req, comp) == 0
    assert job_alerts(req, {**comp, "alerts": False}) is None
    assert job_alerts(req, {**comp, "archetype": "worker"}) is None


# ------------------------------------------------------------- the unit


def test_the_unit_deploys_its_wrapper_with_the_alerts(root):
    u = unit(root, request())
    p = params(u.files["main.bicepparam"])
    assert p[0] == "using './main.bicep'"
    assert "param alertEmails = [" in p and "param jobAlertsEnabled = true" in p and "param jobMissedRunHours = 3" in p
    wrapper = u.files["main.bicep"]
    assert "module actionGroup '../../../../modules/action-group/main.bicep' = {" in wrapper
    assert "module jobRunAlerts '../../../../modules/alerts-job-runs/main.bicep' = if (jobAlertsEnabled) {" in wrapper
    assert "    emailAddresses: alertEmails\n" in wrapper
    assert ("    containerAppsEnvironmentId: resourceId(containerAppsEnvironmentResourceGroupName, "
            "'Microsoft.App/managedEnvironments', containerAppsEnvironmentName)\n") in wrapper
    assert "    missedRunHours: jobMissedRunHours\n" in wrapper


def test_without_a_window_only_the_failed_run_alert(root):
    req = request()
    req["jobs"][0].pop("missedRunAlertHours")
    u = unit(root, req)
    assert "param jobMissedRunHours" not in u.files["main.bicepparam"]
    assert "missedRunHours" not in u.files["main.bicep"]
    assert "module jobRunAlerts" in u.files["main.bicep"]


def test_addresses_without_alerts_change_nothing(root):
    req = request(components=[{"name": "crewsync", "archetype": "container-apps-job"}])
    req["jobs"][0].pop("missedRunAlertHours")
    u = unit(root, req)
    assert params(u.files["main.bicepparam"])[0] == "using '../../../../modules/app-platform-stack/main.bicep'"
    assert "main.bicep" not in u.files


# ------------------------------------------------------------- the grants


def test_the_grants_give_reader_on_the_environment(root):
    dev = unit(root, request())
    assert "    readEnvironmentName: 'cae-fieldservices-dev-eastus2-001'\n" in dev.onboarding[DEV_GRANT]
    prod = unit(root, request(environments=["dev", "prod"]), env="prod")
    [text] = prod.onboarding.values()
    assert "    readEnvironmentName: " in text


def test_no_alerts_no_environment_read(root):
    req = request(components=[{"name": "crewsync", "archetype": "container-apps-job"}])
    req["jobs"][0].pop("missedRunAlertHours")
    assert "readEnvironmentName" not in unit(root, req).onboarding[DEV_GRANT]


@pytest.mark.skipif(shutil.which("az") is None, reason="needs az bicep")
def test_the_rendered_unit_and_grant_compile(root):
    u = unit(root, request(environments=["dev"]))
    folder = root / u.path
    folder.mkdir(parents=True)
    for name, text in u.files.items():
        (folder / name).write_text(text)
    module = root / "grant-module"
    (module / "instances").mkdir(parents=True)
    for f in (REPO / "modules/iac-deploy-workloads-nonprod-rg-grant").glob("*.bicep"):
        (module / f.name).symlink_to(f)
    grant = module / "instances" / Path(DEV_GRANT).name
    grant.write_text(u.onboarding[DEV_GRANT])

    def build(path):
        out = subprocess.run(["az", "bicep", "build-params", "--file", str(path), "--stdout"], capture_output=True, text=True, timeout=300)
        assert out.returncode == 0, out.stderr
        return json.loads(out.stdout)

    built = build(folder / "main.bicepparam")
    p = json.loads(built["parametersJson"])["parameters"]
    assert p["alertEmails"]["value"] == ["fs-ops@pike.com"]
    assert p["jobMissedRunHours"]["value"] == 3
    g = json.loads(build(grant)["parametersJson"])["parameters"]
    env_rg = next(s for s in g["sharedResourceGroups"]["value"] if s["name"] == "rg-fieldservices-dev")
    assert env_rg["readEnvironmentName"] == "cae-fieldservices-dev-eastus2-001"
