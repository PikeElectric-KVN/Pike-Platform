"""Every Pike DAG, built from dags.json beside this file (ADR-0013 Phase 3).

dags.json is generated from the jobs sections of the band's workload requests
(ci/units/generate-from-request.sh); nobody writes a DAG by hand. Each entry
is one chain of after (or one orchestrated job): a task per job that starts
the existing Container Apps Job and waits for it (plugins/pike_aca.py), and
the after edges between them. Nothing here runs job code, and nothing reads
a DAG run's conf, so a trigger can't change what a job does.

A DAG runs on its first jobs' crons, but a scheduled run starts a job only
if the job's live trigger is Manual, which it is once its request says
orchestrator airflow. Until then the run skips the job (Azure's cron starts
it, as before), so one thing ever starts a job, and cutting a chain over is
a change to the job's own unit alone. A run someone triggers by hand starts
every job, in order.

Access (ADR-0013 D6): the domain's op role triggers, clears and re-runs its
own DAGs, its viewer role reads them, and only Admin (the cloud team) sees
every DAG and Airflow's settings. The roles come from Entra app roles at
sign-in (webserver_config.py); pike_roles.py creates them.
"""

from __future__ import annotations

import json
from datetime import datetime, timedelta, timezone
from pathlib import Path

from airflow.exceptions import AirflowSkipException
from airflow.sdk import DAG, BaseOperator
from airflow.providers.standard.sensors.python import PythonSensor

import pike_aca

SPEC = Path(__file__).with_name("dags.json")
START = datetime(2026, 11, 1, tzinfo=timezone.utc)
# Op: trigger a run, clear (re-run) and mark tasks, pause. Viewer: read.
OP_ACCESS = {"DAGs": {"can_read", "can_edit"}, "DAG Runs": {"can_read", "can_create"}}
VIEWER_ACCESS = {"DAGs": {"can_read"}, "DAG Runs": {"can_read"}}


class ContainerAppsJobOperator(BaseOperator):
    """Starts one Container Apps Job with no template override and waits
    until its execution ends; fails unless it Succeeded. In a scheduled run
    it skips a job whose live trigger isn't Manual (Azure still starts it).
    On a retry it picks up the execution the earlier try started, if that's
    still running, instead of starting the job a second time."""

    ui_color = "#bfd7ea"

    def __init__(self, *, subscription_id: str, resource_group: str, job_name: str,
                 job_timeout_seconds: int, poll_seconds: int = 30, **kwargs):
        super().__init__(**kwargs)
        self.subscription_id = subscription_id
        self.resource_group = resource_group
        self.job_name = job_name
        self.job_timeout_seconds = job_timeout_seconds
        self.poll_seconds = poll_seconds

    def execute(self, context):
        ti = context["ti"]
        retry_since = None
        if getattr(ti, "try_number", 1) > 1:
            run = context.get("dag_run")
            retry_since = getattr(run, "start_date", None) or getattr(run, "run_after", None)
        jobs = pike_aca.Jobs(self.subscription_id, self.resource_group, self.job_name, log=self.log.info)
        if _is_scheduled(context):
            trigger = jobs.trigger_type()
            if trigger != "Manual":
                raise AirflowSkipException(
                    f"{self.job_name}'s own {trigger or 'unknown'} trigger starts it in Azure, so this scheduled run doesn't. "
                    "Airflow starts it once its request sets orchestrator airflow (ADR-0013)."
                )
        return jobs.run(self.job_timeout_seconds, retry_since=retry_since, poll_seconds=self.poll_seconds)


def _is_scheduled(context) -> bool:
    return getattr(context.get("dag_run"), "run_type", None) == "scheduled"


def _offset_reached(offset_minutes: int, **context) -> bool:
    """A scheduled run's later first jobs start when Azure's cron used to
    start them: offset_minutes after the run's scheduled time. A run someone
    triggered starts them at once."""
    if not _is_scheduled(context):
        return True
    run = context["dag_run"]
    when = getattr(run, "run_after", None) or getattr(run, "logical_date", None)
    return when is None or datetime.now(timezone.utc) >= when + timedelta(minutes=offset_minutes)


def build(spec: dict) -> DAG:
    """One DAG from one dags.json entry."""
    roles = spec["roles"]
    doc = (
        f"Generated from `{spec['source']}` ({spec['environment']}); jobs in `{spec['resourceGroup']}` "
        f"(`{spec['unit']}`). Each task starts its Container Apps Job and waits for it. "
        + ("Orchestrated: Azure's own trigger is Manual and this DAG starts the chain on its schedule."
           if spec.get("orchestrated") else
           "Not cut over yet: Azure's cron starts these jobs, so scheduled runs skip them. "
           "Trigger this DAG by hand only to run the chain in order.")
        + " Change it in the request, never here (ADR-0013)."
    )
    dag = DAG(
        dag_id=spec["dagId"],
        schedule=spec["schedule"],
        start_date=START,
        catchup=False,
        max_active_runs=1,
        is_paused_upon_creation=False,
        tags=[spec["domain"], spec["environment"], "orchestrated" if spec.get("orchestrated") else "azure-cron"],
        doc_md=doc,
        access_control={roles["op"]: OP_ACCESS, roles["viewer"]: VIEWER_ACCESS},
        default_args={
            "owner": spec["domain"],
            # One retry: a lost worker picks the running execution back up.
            "retries": 1,
            "retry_delay": timedelta(minutes=5),
        },
    )
    tasks = {}
    with dag:
        for t in spec["tasks"]:
            tasks[t["job"]] = ContainerAppsJobOperator(
                task_id=t["job"],
                subscription_id=spec["subscriptionId"],
                resource_group=spec["resourceGroup"],
                job_name=t["job"],
                job_timeout_seconds=t["timeoutSeconds"],
                execution_timeout=timedelta(seconds=t["timeoutSeconds"] + 900),
            )
            if t.get("startOffsetMinutes"):
                wait = PythonSensor(
                    task_id=f"wait-{t['startOffsetMinutes']}m-{t['job']}"[:250],
                    python_callable=_offset_reached,
                    op_kwargs={"offset_minutes": t["startOffsetMinutes"]},
                    mode="reschedule",
                    poke_interval=60,
                    timeout=(t["startOffsetMinutes"] + 60) * 60,
                )
                wait >> tasks[t["job"]]
        for t in spec["tasks"]:
            for before in t["after"]:
                tasks[before] >> tasks[t["job"]]
    return dag


for _spec in json.loads(SPEC.read_text()).get("dags", []):
    globals()[_spec["dagId"]] = build(_spec)
