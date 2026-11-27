"""Airflow's DAG list from the jobs sections (ADR-0013 Phase 3).

Every chain of after becomes one DAG in the band's Airflow
(workloads/platform/prod/rg-platform-airflow-nonprod/airflow/dags/dags.json). orchestrator
airflow hands a chain to Airflow: its jobs go Manual in Azure. Here: the
rules, the rendering, generate and --check, and the committed file."""

import json
import re
import shutil
from pathlib import Path

import pytest

from pike_request_engine import Engine
from pike_request_engine import airflow as airflow_mod
from pike_request_engine import jobs as jobs_mod

from test_jobs import HAND_UNIT, root, write_jobs_only, write_request  # noqa: F401  (root is a fixture)

REPO = Path(__file__).resolve().parents[2]
AIRFLOW_UNIT = airflow_mod.AIRFLOW_UNITS["nonprod"]

HCM = {"name": "hcm-extractor", "trigger": "schedule", "cron": "7 2 * * *", "timeoutSeconds": 7200}
SYNC = {"name": "concur-project-task-sync", "trigger": "schedule", "cron": "2 3 * * *", "timeoutSeconds": 7200}
EXPORT = {"name": "concur-dead-letter", "component": "hcm-extractor", "trigger": "schedule", "cron": "0 4 * * *",
          "timeoutSeconds": 3600, "after": ["hcm-extractor", "concur-project-task-sync"]}


def orchestrated(*jobs):
    out = []
    for j in jobs:
        j = {**j, "orchestrator": "airflow"}
        if j.get("after"):
            j["trigger"] = "manual"
            j.pop("cron", None)
        out.append(j)
    return out


@pytest.fixture
def with_airflow(root):  # noqa: F811
    unit = root / AIRFLOW_UNIT
    unit.mkdir(parents=True)
    shutil.copy(REPO / AIRFLOW_UNIT / "unit.json", unit / "unit.json")
    return root


# ------------------------------------------------------------ the chains


def test_every_chain_of_after_is_one_dag_and_unlinked_jobs_none():
    jobs = [HCM, SYNC, EXPORT, {"name": "lonely", "trigger": "schedule", "cron": "0 1 * * *", "timeoutSeconds": 60}]
    chains = jobs_mod.chains(jobs)
    assert [[j["name"] for j in c] for c in chains] == [["hcm-extractor", "concur-project-task-sync", "concur-dead-letter"]]
    assert jobs_mod.dag_id("workload-requests/mdm/jobs.json", "dev", chains[0]) == "mdm-dev-concur-dead-letter"
    assert jobs_mod.dag_id("workload-requests/field-services/unittrack.json", "qa", chains[0]) == "field-services-unittrack-qa-concur-dead-letter"


def test_an_orchestrated_job_on_its_own_is_a_dag_but_an_event_job_never():
    alone = orchestrated(HCM)
    assert [[j["name"] for j in c] for c in jobs_mod.chains(alone)] == [["hcm-extractor"]]
    assert jobs_mod.chains([{"name": "b2-canary", "trigger": "event", "timeoutSeconds": 300, "orchestrator": "airflow"}]) == []


def test_several_daily_first_jobs_start_when_azure_started_them():
    cron, offsets = jobs_mod.dag_schedule([HCM, SYNC, EXPORT])
    assert cron == "7 2 * * *"
    assert offsets == {"hcm-extractor": 0, "concur-project-task-sync": 55}


def test_one_first_job_keeps_any_cron():
    assert jobs_mod.dag_schedule([{**HCM, "cron": "*/15 * * * *"}, {**EXPORT, "after": ["hcm-extractor"]}]) == ("*/15 * * * *", {"hcm-extractor": 0})


def test_several_first_jobs_that_dont_run_daily_have_no_shared_schedule():
    with pytest.raises(ValueError, match="each must run once a day"):
        jobs_mod.dag_schedule([{**HCM, "cron": "*/15 * * * *"}, SYNC, EXPORT])


# ----------------------------------------------------------- the rules


@pytest.mark.parametrize("jobs, message", [
    ([HCM, {**SYNC, "orchestrator": "airflow"}, EXPORT], "set orchestrator on every job of the chain"),
    ([{**HCM, "orchestrator": "airflow"}, {**SYNC, "orchestrator": "airflow"}, {**EXPORT, "orchestrator": "airflow"}],
     'job "concur-dead-letter" runs after other jobs under Airflow, so its trigger is manual'),
    ([{"name": "hcm-extractor", "trigger": "manual", "timeoutSeconds": 7200, "orchestrator": "airflow"}] + orchestrated(SYNC, EXPORT),
     'job "hcm-extractor" is the first of its chain under Airflow, so it needs a schedule trigger'),
    (orchestrated({**HCM, "cron": "*/15 * * * *"}, SYNC, EXPORT), "each must run once a day"),
    ([HCM, {"name": "b2-canary", "component": "hcm-extractor", "trigger": "event", "timeoutSeconds": 300, "after": ["hcm-extractor"]}],
     'job "b2-canary" is an event job: KEDA starts it per message'),
])
def test_orchestration_rules(with_airflow, jobs, message):
    problems = Engine(with_airflow).validate_jobs(write_jobs_only(with_airflow, jobs))
    assert any(message in p for p in problems), problems


def test_a_whole_orchestrated_chain_is_valid(with_airflow):
    assert Engine(with_airflow).validate_jobs(write_jobs_only(with_airflow, orchestrated(HCM, SYNC, EXPORT))) == []


def test_no_job_can_be_orchestrated_where_the_band_has_no_airflow(root):  # noqa: F811
    problems = Engine(root).validate_jobs(write_jobs_only(root, orchestrated(HCM, SYNC, EXPORT)))
    assert any("there's no nonprod Airflow yet" in p for p in problems), problems


def test_prod_has_no_airflow_yet_so_a_prod_request_cant_orchestrate(with_airflow):
    path = write_request(with_airflow, jobs=orchestrated({**HCM, "component": "pdf-extractor"}),
                         environments=["dev", "prod"])
    problems = Engine(with_airflow).validate(path)
    assert any("there's no prod Airflow yet" in p for p in problems), problems


# -------------------------------------------------------- the rendering


def test_an_orchestrated_job_is_manual_in_azure_and_keeps_its_cron_for_the_dag(with_airflow):
    path = write_jobs_only(with_airflow, orchestrated(HCM, SYNC, EXPORT))
    engine = Engine(with_airflow)
    doc = json.loads(engine.render_jobs(path)[0].files["jobs.json"])
    by = {j["name"]: j for j in doc["jobs"]}
    assert {j["triggerType"] for j in doc["jobs"]} == {"Manual"}
    assert all("cronExpression" not in j for j in doc["jobs"])
    assert by["hcm-extractor"]["dagCron"] == "7 2 * * *" and "dagCron" not in by["concur-dead-letter"]
    assert {j["orchestrator"] for j in doc["jobs"]} == {"airflow"}
    assert {j["dag"] for j in doc["jobs"]} == {"mdm-dev-concur-dead-letter"}


def test_a_chain_not_yet_orchestrated_keeps_azures_cron(with_airflow):
    doc = json.loads(Engine(with_airflow).render_jobs(write_jobs_only(with_airflow, [HCM, SYNC, EXPORT]))[0].files["jobs.json"])
    assert [j["triggerType"] for j in doc["jobs"]] == ["Schedule"] * 3
    assert all("orchestrator" not in j and "dagCron" not in j for j in doc["jobs"])
    assert {j["dag"] for j in doc["jobs"]} == {"mdm-dev-concur-dead-letter"}


@pytest.mark.parametrize("cut_over", [False, True])
def test_dags_json_lists_each_chain_with_its_schedule_either_way(with_airflow, cut_over):
    """Scheduled before and after the cutover: a scheduled run starts only
    jobs whose live trigger is Manual (dags/pike_dags.py), so the cutover is
    the jobs' own unit alone and this file doesn't change with it."""
    jobs = orchestrated(HCM, SYNC, EXPORT) if cut_over else [HCM, SYNC, EXPORT]
    engine = Engine(with_airflow)
    write_jobs_only(with_airflow, jobs)
    assert engine.generate(engine.jobs_requests()).ok
    spec = json.loads((with_airflow / AIRFLOW_UNIT / airflow_mod.FILE).read_text())
    assert spec["$comment"].startswith(airflow_mod.MARKER) and spec["band"] == "nonprod"
    (dag,) = spec["dags"]
    assert dag == {
        "dagId": "mdm-dev-concur-dead-letter",
        "domain": "mdm",
        "environment": "dev",
        "source": "workload-requests/mdm/jobs.json",
        "unit": HAND_UNIT,
        "subscriptionId": "ad482d17-e1b7-496f-9d97-f56b905c6530",
        "resourceGroup": "rg-mdm-dev",
        "schedule": "7 2 * * *",
        "orchestrated": cut_over,
        "roles": {"op": "mdm-op", "viewer": "mdm-viewer"},
        "tasks": [
            {"job": "hcm-extractor", "timeoutSeconds": 7200, "after": []},
            {"job": "concur-project-task-sync", "timeoutSeconds": 7200, "after": [], "startOffsetMinutes": 55},
            {"job": "concur-dead-letter", "timeoutSeconds": 3600, "after": ["hcm-extractor", "concur-project-task-sync"]},
        ],
    }
    assert engine.check().problems == []


def test_check_catches_a_stale_or_hand_edited_dag_list(with_airflow):
    engine = Engine(with_airflow)
    write_jobs_only(with_airflow, [HCM, SYNC, EXPORT])
    assert engine.generate(engine.jobs_requests()).ok
    path = with_airflow / AIRFLOW_UNIT / airflow_mod.FILE
    path.write_text(path.read_text().replace("7 2 * * *", "0 0 * * *"))
    assert any("dags.json doesn't match the jobs sections" in p for p in engine.check().problems)
    path.unlink()
    assert any("dags.json is missing" in p for p in engine.check().problems)


def test_no_dag_list_without_the_bands_airflow_unit(root):  # noqa: F811
    engine = Engine(root)
    write_jobs_only(root, [HCM, SYNC, EXPORT])
    assert engine.generate(engine.jobs_requests()).ok
    assert not (root / AIRFLOW_UNIT / airflow_mod.FILE).exists()


# ------------------------------------------------------- the committed file


def test_the_committed_dag_list_has_mdms_nightly_chain():
    spec = json.loads((REPO / AIRFLOW_UNIT / airflow_mod.FILE).read_text())
    by = {d["dagId"]: d for d in spec["dags"]}
    nightly = by["mdm-dev-full-export-job"]
    assert nightly["schedule"] == "7 2 * * *"
    assert nightly["resourceGroup"] == "rg-mdm-dev"
    tasks = {t["job"]: t for t in nightly["tasks"]}
    assert tasks["full-export-job"]["after"] == ["hcm-extractor-full-reread", "ppm-extractor-full-reread"]
    # ppm's full re-read starts at 03:02, as Azure's cron starts it today.
    assert tasks["ppm-extractor-full-reread"]["startOffsetMinutes"] == 55
    assert {d["domain"] for d in spec["dags"]} == {"mdm", "field-services"}


def test_the_committed_dag_list_runs_ofs_spl_in_uat_only():
    """ofs-spl is orchestrated in uat (every 15 minutes since 2026-11-23,
    dry run at 500 records a run), and in no other tier: dev and qa share
    uat's test site, so they stay manual (2026-11-21)."""
    spec = json.loads((REPO / AIRFLOW_UNIT / airflow_mod.FILE).read_text())
    ofs = [d for d in spec["dags"] if d["source"] == "workload-requests/field-services/ofs-spl.json"]
    assert [(d["dagId"], d["environment"], d["schedule"], d["orchestrated"]) for d in ofs] == [
        ("field-services-ofs-spl-uat-ofs-spl", "uat", "*/15 * * * *", True)
    ]
    assert ofs[0]["roles"] == {"op": "field-services-op", "viewer": "field-services-viewer"}


def test_every_dag_job_is_granted_to_airflow_in_its_unit():
    """Each unit grants Airflow's identity Job Starter on exactly its jobs in
    a DAG: rg-mdm-dev's main.bicep filters registeredJobs on dag, and a
    generated unit lists them in airflowStartJobs."""
    spec = json.loads((REPO / AIRFLOW_UNIT / airflow_mod.FILE).read_text())
    by_unit: dict[str, set[str]] = {}
    for d in spec["dags"]:
        by_unit.setdefault(d["unit"], set()).update(t["job"] for t in d["tasks"])
    assert HAND_UNIT in by_unit
    for unit, in_dags in by_unit.items():
        jobs = json.loads((REPO / unit / "jobs.json").read_text())["jobs"]
        assert in_dags == {j["name"] for j in jobs if j["dag"]}, unit
        if unit == HAND_UNIT:
            assert "j.?dag" in (REPO / unit / "main.bicep").read_text()
        else:
            param = (REPO / unit / "main.bicepparam").read_text()
            listed = set(re.findall(r"^  '([a-z0-9-]+)'$", param.split("param airflowStartJobs = [", 1)[1].split("]", 1)[0], re.M))
            assert listed == in_dags, unit
            assert "module airflowStartGrants" in (REPO / unit / "main.bicep").read_text(), unit
