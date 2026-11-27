"""Registered job triggers (ADR-0013 Phase 1, capabilities/jobs).

A request's jobs section renders jobs.json into each of its units. A
domain whose units are hand-written (MDM; Joel, 2026-11-16) registers its
jobs in workload-requests/<domain>/jobs.json instead, which renders only
jobs.json into the units it names and never touches the rest of them.
ci/units/job-triggers.sh applies the file (tested in Pester); here: the
section's rules, rendering, generate and --check, and the registry.

Throwaway roots get the real schemas, capability folders and domains, a
hand-written unit like MDM's, and the pdf-extractor fixture request."""

import json
import shutil
from pathlib import Path

import pytest

from pike_request_engine import Engine
from pike_request_engine import jobs as jobs_mod
from pike_request_engine import registry

REPO = Path(__file__).resolve().parents[2]
PLAIN = REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json"
HAND_UNIT = "workloads/mdm/nonprod/rg-mdm-dev"
HAND_PARAM = """using './main.bicep'

param components = [
  { appName: 'hcm-extractor', kind: 'job', alerts: true, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [] }
  { appName: 'concur-project-task-sync', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [] }
]
"""


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests" / "field-services").mkdir(parents=True)
    (tmp_path / "workload-requests" / "mdm").mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copytree(REPO / "capabilities", tmp_path / "capabilities")
    for name in ("request.schema.json", "jobs-request.schema.json"):
        shutil.copy(REPO / "workload-requests" / name, tmp_path / "workload-requests/")
    unit = tmp_path / HAND_UNIT
    unit.mkdir(parents=True)
    (unit / "main.bicepparam").write_text(HAND_PARAM)
    (unit / "main.bicep").write_text("targetScope = 'resourceGroup'\n")
    (unit / "unit.json").write_text(json.dumps({"name": "mdm-nonprod-rg-mdm-dev", "scope": "resourceGroup", "resourceGroup": "rg-mdm-dev",
                                                "subscriptionId": "ad482d17-e1b7-496f-9d97-f56b905c6530", "mode": "managed", "stage": "nonprod",
                                                "stack": {"actionOnUnmanage": "detachAll", "denySettingsMode": "none"}}))
    return tmp_path


def write_request(root, jobs=None, **changes):
    req = json.loads(PLAIN.read_text())
    req.pop("$schema", None)
    if jobs is not None:
        req["jobs"] = jobs
    req.update(changes)
    path = root / "workload-requests/field-services" / f"{req['workload']}.json"
    path.write_text(json.dumps(req, indent=2))
    return path


def write_jobs_only(root, jobs, units=None):
    path = root / "workload-requests/mdm/jobs.json"
    path.write_text(json.dumps({"units": units or {"dev": HAND_UNIT}, "jobs": jobs}, indent=2))
    return path


NIGHTLY = {"name": "nightly-export", "component": "pdf-extractor", "trigger": "schedule", "cron": "0 4 * * *", "timeoutSeconds": 3600}


# ----------------------------------------------------------- the section


def test_a_request_with_jobs_renders_jobs_json_into_each_unit(root):
    path = write_request(root, jobs=[NIGHTLY, {"name": "pdf-extractor", "trigger": "manual", "timeoutSeconds": 600, "after": ["nightly-export"]}])
    engine = Engine(root)
    assert engine.validate(path) == []
    units = engine.render(path)
    assert [u.path.rsplit("-", 1)[-1] for u in units] == ["dev", "qa", "uat"]
    doc = json.loads(units[0].files["jobs.json"])
    assert doc["source"] == "workload-requests/field-services/pdf-extractor.json"
    assert [json.loads(u.files["jobs.json"])["environment"] for u in units] == ["dev", "qa", "uat"]
    assert doc["$comment"].startswith(jobs_mod.MARKER)
    assert doc["jobs"] == [
        {"name": "nightly-export", "component": "pdf-extractor", "triggerType": "Schedule", "cronExpression": "0 4 * * *",
         "replicaTimeout": 3600, "parallelism": 1, "replicaCompletionCount": 1, "after": [],
         "dag": "field-services-pdf-extractor-dev-pdf-extractor"},
        {"name": "pdf-extractor", "component": "pdf-extractor", "triggerType": "Manual",
         "replicaTimeout": 600, "parallelism": 1, "replicaCompletionCount": 1, "after": ["nightly-export"],
         "dag": "field-services-pdf-extractor-dev-pdf-extractor"},
    ]


def test_a_request_without_jobs_renders_no_jobs_file(root):
    assert all("jobs.json" not in u.files for u in Engine(root).render(write_request(root)))


@pytest.mark.parametrize("job, message", [
    ({"name": "pdf-extractor", "trigger": "schedule", "timeoutSeconds": 60}, "missing required property 'cron'"),
    ({"name": "pdf-extractor", "trigger": "manual", "cron": "0 1 * * *", "timeoutSeconds": 60}, "should not be valid"),
    ({"name": "pdf-extractor", "trigger": "schedule", "cron": "every day", "timeoutSeconds": 60}, "does not match"),
    ({"name": "pdf-extractor", "trigger": "hourly", "timeoutSeconds": 60}, "is not one of"),
    ({"name": "pdf-extractor", "trigger": "manual", "timeoutSeconds": 10}, "less than the minimum"),
    ({"name": "pdf-extractor", "trigger": "manual"}, "missing required property 'timeoutSeconds'"),
    ({"name": "pdf-extractor", "trigger": "manual", "timeoutSeconds": 60, "image": "x"}, "unknown property 'image'"),
])
def test_the_schema_refuses(root, job, message):
    problems = Engine(root).validate(write_request(root, jobs=[job]))
    assert any(message in p for p in problems), problems


@pytest.mark.parametrize("jobs, message", [
    ([NIGHTLY, NIGHTLY], 'job "nightly-export" is listed more than once'),
    ([{**NIGHTLY, "component": "someone-else"}], 'runs as its component "someone-else", which isn\'t a component of the unit'),
    ([{"name": "other-job", "trigger": "manual", "timeoutSeconds": 60}], 'job "other-job" runs as it, which isn\'t a component'),
    ([{**NIGHTLY, "after": ["missing"]}], 'runs after "missing", which isn\'t a job here'),
    ([{**NIGHTLY, "after": ["nightly-export"]}], 'job "nightly-export" can\'t run after itself'),
    ([{**NIGHTLY, "after": ["b"]}, {"name": "b", "component": "pdf-extractor", "trigger": "manual", "timeoutSeconds": 60, "after": ["nightly-export"]}],
     "after makes a cycle: b -> nightly-export -> b"),
])
def test_the_section_rules(root, jobs, message):
    problems = Engine(root).validate(write_request(root, jobs=jobs))
    assert any(message in p for p in problems), problems


def test_jobs_is_a_reserved_workload_name(root):
    req = json.loads(PLAIN.read_text())
    req["workload"] = "jobs"
    found = Engine(root).findings(req, "field-services")
    assert any('"jobs" is reserved' in m for _, _, m in found)


def test_removing_a_requests_jobs_removes_its_generated_jobs_file(root):
    path = write_request(root, jobs=[NIGHTLY])
    engine = Engine(root)
    assert engine.generate([path]).ok
    unit = root / "workloads/field-services/nonprod/rg-pdf-extractor-dev"
    assert (unit / "jobs.json").is_file()
    write_request(root)
    assert Engine(root).generate([path]).ok
    assert not (unit / "jobs.json").exists()
    assert Engine(root).check([path]).ok


# ------------------------------------------------------ jobs-only files


def test_requests_leaves_out_jobs_only_files(root):
    write_jobs_only(root, [{"name": "hcm-extractor", "trigger": "schedule", "cron": "*/15 * * * *", "timeoutSeconds": 3600}])
    write_request(root)
    engine = Engine(root)
    assert [p.name for p in engine.requests()] == ["pdf-extractor.json"]
    assert [p.name for p in engine.jobs_requests()] == ["jobs.json"]


def test_a_jobs_only_file_writes_only_jobs_json_into_the_hand_written_unit(root):
    path = write_jobs_only(root, [
        {"name": "hcm-extractor", "trigger": "schedule", "cron": "*/15 * * * *", "timeoutSeconds": 3600},
        {"name": "concur-list-bulk-probe", "component": "concur-project-task-sync", "trigger": "manual", "timeoutSeconds": 3600},
    ])
    engine = Engine(root)
    assert engine.validate_jobs(path) == []
    before = {p.name: p.read_bytes() for p in (root / HAND_UNIT).iterdir()}
    report = engine.generate([path])
    assert report.ok, report.problems
    after = {p.name: p.read_bytes() for p in (root / HAND_UNIT).iterdir()}
    assert set(after) - set(before) == {"jobs.json"}
    assert all(after[n] == before[n] for n in before), "the hand-written unit's own files are untouched"
    doc = json.loads(after["jobs.json"])
    assert doc["source"] == "workload-requests/mdm/jobs.json"
    assert [j["component"] for j in doc["jobs"]] == ["hcm-extractor", "concur-project-task-sync"]
    assert Engine(root).check().ok


@pytest.mark.parametrize("units, jobs, message", [
    ({"dev": "workloads/mdm/nonprod/rg-mdm-missing"}, None, "isn't a unit (no unit.json)"),
    ({"qa": HAND_UNIT}, None, 'mdm has no "qa" tier'),
    ({"dev": "workloads/mdm/prod/rg-mdm-dev"}, None, "isn't one of mdm's nonprod units"),
    (None, [{"name": "not-a-component", "trigger": "manual", "timeoutSeconds": 60}], 'job "not-a-component" runs as it, which isn\'t a component of the unit'),
])
def test_a_jobs_only_file_refuses(root, units, jobs, message):
    path = write_jobs_only(root, jobs or [{"name": "hcm-extractor", "trigger": "manual", "timeoutSeconds": 60}], units)
    problems = Engine(root).validate_jobs(path)
    assert any(message in p for p in problems), problems


def test_a_jobs_only_file_refuses_a_generated_unit(root):
    req = write_request(root)
    assert Engine(root).generate([req]).ok
    path = write_jobs_only(root, [{"name": "pdf-extractor", "trigger": "manual", "timeoutSeconds": 60}],
                           {"dev": "workloads/field-services/nonprod/rg-pdf-extractor-dev"})
    # Wrong domain folder for the unit, and generated: both stop it.
    problems = Engine(root).validate_jobs(path)
    assert any("isn't one of mdm's nonprod units" in p for p in problems), problems


def test_check_finds_a_hand_edited_or_orphaned_jobs_file(root):
    path = write_jobs_only(root, [{"name": "hcm-extractor", "trigger": "schedule", "cron": "*/15 * * * *", "timeoutSeconds": 3600}])
    assert Engine(root).generate([path]).ok
    rendered = root / HAND_UNIT / "jobs.json"
    rendered.write_text(rendered.read_text().replace("*/15 * * * *", "*/5 * * * *"))
    report = Engine(root).check()
    assert any("jobs.json doesn't match its request" in p for p in report.problems), report.problems
    path.unlink()
    report = Engine(root).check()
    assert any("is a generated jobs file with no request" in p for p in report.problems), report.problems


def test_the_generator_never_overwrites_a_hand_written_jobs_file(root):
    (root / HAND_UNIT / "jobs.json").write_text('{"jobs": []}\n')
    path = write_jobs_only(root, [{"name": "hcm-extractor", "trigger": "manual", "timeoutSeconds": 60}])
    report = Engine(root).generate([path])
    assert any("jobs.json is hand-written" in p for p in report.problems)


def test_the_jobs_only_schema_is_assembled_from_the_folder(root):
    schema = json.loads((REPO / "workload-requests/jobs-request.schema.json").read_text())
    section = json.loads((REPO / "capabilities/jobs/request-section.schema.json").read_text())
    assert schema["properties"]["jobs"] == {**section, "x-capability": "jobs"}
    assert set(schema["properties"]) == {"$schema", "$comment", "units", "jobs"}


# ------------------------------------------------------------ the repo


def test_mdm_registers_every_live_dev_job_from_deploy_dev():
    """The 13 scheduled, 4 manual and 1 event jobs in rg-mdm-dev, with the
    crons and timeouts pike-master-data's deploy-dev.yml set on 2026-11-16
    (the Phase 1 gate compared them with live: zero changes), plus
    concur-delegate-probe, registered 2026-11-20 (pike-master-data#342).
    The nightly chain is Airflow's (runbook step 10): its two full re-reads
    keep their crons as the DAG's schedule, and the export runs after both."""
    doc = json.loads((REPO / "workload-requests/mdm/jobs.json").read_text())
    assert Engine(REPO).validate_jobs(REPO / "workload-requests/mdm/jobs.json") == []
    by = {j["name"]: j for j in doc["jobs"]}
    assert sorted(j["trigger"] for j in doc["jobs"]).count("schedule") == 13
    assert {n for n, j in by.items() if j["trigger"] == "manual"} == {
        "concur-dead-letter-resubmit",
        "concur-list-bulk-probe",
        "concur-delegate-probe",
        "full-export-job",
    }
    chain = ("hcm-extractor-full-reread", "ppm-extractor-full-reread", "full-export-job")
    assert {n for n, j in by.items() if j.get("orchestrator") == "airflow"} == set(chain)
    assert (by["hcm-extractor-full-reread"]["cron"], by["ppm-extractor-full-reread"]["cron"]) == (
        "7 2 * * *",
        "2 3 * * *",
    )
    assert by["b2-canary"]["trigger"] == "event"
    assert (by["hcm-extractor"]["cron"], by["hcm-extractor"]["timeoutSeconds"]) == ("*/15 * * * *", 3600)
    assert (by["concur-reconcile"]["cron"], by["concur-reconcile"]["timeoutSeconds"]) == ("0 6 * * *", 10800)
    assert by["concur-list-bulk-probe"]["component"] == "concur-project-task-sync"
    assert by["concur-delegate-probe"]["component"] == "concur-dead-letter-resubmit"


def test_the_repo_check_covers_the_jobs_files():
    report = Engine(REPO).check()
    assert report.ok, report.problems
    assert HAND_UNIT in report.units


# ------------------------------------------------------------ registry


def test_the_registry_lists_every_registered_job_with_its_units(root):
    write_jobs_only(root, [{"name": "hcm-extractor", "trigger": "schedule", "cron": "*/15 * * * *", "timeoutSeconds": 3600}])
    req = write_request(root, jobs=[NIGHTLY])
    engine = Engine(root)
    report = engine.generate([req, root / "workload-requests/mdm/jobs.json"])
    assert report.ok, report.problems
    reg = registry.project(engine)
    assert reg["summary"]["jobs"] == 2
    assert reg["summary"]["jobTriggers"] == {"schedule": 2}
    by = {j["name"]: j for j in reg["jobs"]}
    assert by["nightly-export"]["registeredIn"] == "workload-requests/field-services/pdf-extractor.json"
    assert by["nightly-export"]["entry"] == "pdf-extractor"
    assert [u["environment"] for u in by["nightly-export"]["units"]] == ["dev", "qa", "uat"]
    want = {"cron": "*/15 * * * *", "timeZone": "UTC", "timeoutSeconds": 3600, "trigger": "schedule",
            "registeredIn": "workload-requests/mdm/jobs.json", "domain": "mdm"}
    assert {k: by["hcm-extractor"][k] for k in want} == want
    assert by["hcm-extractor"]["units"][0]["unit"] == HAND_UNIT
    entry = next(e for e in reg["entries"] if e["name"] == "pdf-extractor")
    assert not any(p["capability"] == "jobs" for p in entry["provides"]), "a job isn't something the workload provides to others"
