"""A job's settings per environment, and Airflow's start grant (2026-11-21).

A job may run on its own in one tier and only when started in the others:
ofs-spl runs every two hours under Airflow in uat, while dev and qa, which
share uat's test site, stay manual. jobs[].environments.<env> overrides the
job's trigger, cron, timeout, orchestrator and missed-run window there, and
each environment's unit is rendered from its own view of the jobs. A unit
whose jobs are in a DAG grants the band's Airflow Job Starter on each one
(modules/job-start-grants), and its rendered grant lists that role so the
deploy identity may assign it.

Throwaway roots get the real schemas, capability folders, domains and modules,
so nothing here writes to the repo."""

import json
import shutil
from pathlib import Path

import pytest

from pike_request_engine import Engine
from pike_request_engine import airflow as airflow_mod
from pike_request_engine import jobs as jobs_mod

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
DOMAIN = "field-services"
STARTER = jobs_mod.JOB_STARTER_ROLE_GUID
UAT_SCHEDULE = {"trigger": "schedule", "cron": "0 */2 * * *", "orchestrator": "airflow", "missedRunAlertHours": 3}


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / DOMAIN).mkdir(parents=True)
    (tmp_path / "workloads" / DOMAIN).mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "modules").symlink_to(REPO / "modules")
    band = tmp_path / airflow_mod.AIRFLOW_UNITS["nonprod"]
    band.mkdir(parents=True)
    shutil.copy(REPO / airflow_mod.AIRFLOW_UNITS["nonprod"] / "unit.json", band / "unit.json")
    return tmp_path


def request(job_changes=None, **changes):
    req = json.loads(FIXTURE.read_text())
    req.pop("$schema")
    job = {"name": "crewsync", "trigger": "manual", "timeoutSeconds": 3600, "environments": {"uat": dict(UAT_SCHEDULE)}}
    job.update(job_changes or {})
    req.update(
        workload="crewsync",
        githubRepo="crewsync",
        components=[{"name": "crewsync", "archetype": "container-apps-job", "alerts": True}],
        jobs=[{k: v for k, v in job.items() if v is not None}],
        monitoring={"alertEmails": ["fs-ops@pike.com"]},
    )
    req.update(changes)
    return req


def findings(engine, req):
    return [m for _, _, m in engine.findings(req, DOMAIN, req["workload"])]


def units(root, req):
    path = root / "workload-requests" / DOMAIN / f"{req['workload']}.json"
    path.write_text(json.dumps(req, indent=2))
    return {u.path.rsplit("-", 1)[-1]: u for u in Engine(root).render(path)}


# ------------------------------------------------------------- resolve


def test_an_override_applies_only_in_its_environment():
    jobs = [{"name": "a", "trigger": "manual", "timeoutSeconds": 600, "environments": {"uat": dict(UAT_SCHEDULE)}}]
    assert jobs_mod.resolve(jobs, "dev") == [{"name": "a", "trigger": "manual", "timeoutSeconds": 600}]
    assert jobs_mod.resolve(jobs, "uat") == [{"name": "a", "timeoutSeconds": 600, **UAT_SCHEDULE}]


def test_a_trigger_override_without_a_cron_drops_the_jobs_cron():
    jobs = [{"name": "a", "trigger": "schedule", "cron": "0 2 * * *", "timeoutSeconds": 600,
             "environments": {"dev": {"trigger": "manual"}}}]
    assert jobs_mod.resolve(jobs, "dev") == [{"name": "a", "trigger": "manual", "timeoutSeconds": 600}]
    assert jobs_mod.resolve(jobs, "qa")[0]["cron"] == "0 2 * * *"


# ------------------------------------------------------------- the request


def test_a_job_orchestrated_in_uat_only_is_valid(root):
    assert findings(Engine(root), request()) == []


def test_settings_for_an_environment_the_request_lacks_are_refused(root):
    msgs = findings(Engine(root), request({"environments": {"prod": {"timeoutSeconds": 600}}}))
    assert any('has settings for "prod", which isn\'t one of the request\'s environments' in m for m in msgs)


def test_a_schedule_override_needs_a_cron(root):
    msgs = findings(Engine(root), request({"environments": {"uat": {"trigger": "schedule"}}}))
    assert any("runs on a schedule in uat but has no cron there" in m for m in msgs)


def test_a_missed_run_window_on_a_tier_where_nothing_starts_the_job_is_refused(root):
    msgs = findings(Engine(root), request({"missedRunAlertHours": 3, "environments": {"uat": dict(UAT_SCHEDULE)}}))
    assert sum("has missedRunAlertHours but nothing starts it on its own" in m for m in msgs) == 1


def test_the_schema_refuses_an_override_of_a_field_that_must_match_everywhere(root):
    msgs = findings(Engine(root), request({"environments": {"uat": {"after": ["other"]}}}))
    assert msgs and any("environments" in m for m in msgs)


# ------------------------------------------------------------- the units


def test_only_the_overridden_tier_is_orchestrated(root):
    by_env = units(root, request())
    jobs = {env: json.loads(u.files["jobs.json"])["jobs"][0] for env, u in by_env.items()}
    assert jobs["dev"]["triggerType"] == jobs["qa"]["triggerType"] == "Manual"
    assert jobs["dev"]["dag"] is None and jobs["qa"]["dag"] is None
    assert (jobs["uat"]["triggerType"], jobs["uat"]["dag"], jobs["uat"]["dagCron"], jobs["uat"]["orchestrator"]) == (
        "Manual", "field-services-crewsync-uat-crewsync", "0 */2 * * *", "airflow"
    )


def test_the_orchestrated_tier_grants_airflow_job_starter_on_its_jobs(root):
    by_env = units(root, request())
    uat = by_env["uat"]
    param = uat.files["main.bicepparam"]
    assert f"param jobStarterRoleGuid = '{STARTER}'" in param
    assert f"param airflowPrincipalId = '{airflow_mod.PRINCIPALS['nonprod']}'" in param
    assert "param airflowStartJobs = [\n  'crewsync'\n]" in param
    assert "param jobMissedRunHours = 3" in param
    wrapper = uat.files["main.bicep"]
    assert "module airflowStartGrants '../../../../modules/job-start-grants/main.bicep'" in wrapper
    assert "principalIds: [airflowPrincipalId]" in wrapper
    grant = next(iter(uat.onboarding.values()))
    assert f"'{STARTER}' // Pike Container Apps Job Starter" in grant


def test_the_other_tiers_grant_airflow_nothing(root):
    for env in ("dev", "qa"):
        u = units(root, request())[env]
        assert "airflow" not in u.files["main.bicepparam"].lower()
        assert "jobMissedRunHours" not in u.files["main.bicepparam"]
        assert "airflowStartGrants" not in u.files.get("main.bicep", "")
        assert STARTER not in next(iter(u.onboarding.values()))


def test_a_request_without_overrides_renders_as_before(root):
    plain = request({"environments": None})
    by_env = units(root, plain)
    assert all(json.loads(u.files["jobs.json"])["jobs"][0]["dag"] is None for u in by_env.values())
    assert all("airflowStartJobs" not in u.files["main.bicepparam"] for u in by_env.values())


# ------------------------------------------------------------- jobs-only files


def test_a_jobs_only_file_applies_and_checks_overrides(tmp_path):
    """MDM's jobs.json takes the same environments field: each unit's
    jobs.json is rendered from its own tier's view, and an override for a
    tier the file has no unit in is refused."""
    root = tmp_path
    shutil.copytree(REPO / "domains", root / "domains")
    shutil.copytree(REPO / "capabilities", root / "capabilities")
    (root / "workload-requests").mkdir()
    for f in ("request.schema.json", "jobs-request.schema.json"):
        shutil.copy(REPO / "workload-requests" / f, root / "workload-requests" / f)
    unit = "workloads/mdm/nonprod/rg-mdm-dev"
    (root / unit).mkdir(parents=True)
    for f in ("unit.json", "main.bicepparam"):
        shutil.copy(REPO / unit / f, root / unit / f)
    # MDM's real request sets orchestrator airflow, which needs the
    # nonprod Airflow unit to exist in the checkout.
    airflow = root / "workloads/platform/prod/rg-platform-airflow-nonprod"
    airflow.mkdir(parents=True)
    shutil.copy(REPO / "workloads/platform/prod/rg-platform-airflow-nonprod/unit.json", airflow / "unit.json")
    doc = json.loads((REPO / "workload-requests/mdm/jobs.json").read_text())
    job = next(j for j in doc["jobs"] if j["name"] == "hcm-extractor" and not j.get("after"))
    job["environments"] = {"dev": {"timeoutSeconds": 900}}
    path = root / "workload-requests/mdm/jobs.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc))
    engine = Engine(root)
    assert engine.validate_jobs(path) == []
    rendered = json.loads(engine.render_jobs(path)[0].files["jobs.json"])
    assert next(j for j in rendered["jobs"] if j["name"] == "hcm-extractor")["replicaTimeout"] == 900
    job["environments"] = {"qa": {"timeoutSeconds": 900}}
    path.write_text(json.dumps(doc))
    assert any('has settings for "qa"' in m for m in engine.validate_jobs(path))
