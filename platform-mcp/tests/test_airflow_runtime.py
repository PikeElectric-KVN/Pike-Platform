"""The Airflow-side code in rg-platform-airflow-nonprod (ADR-0013 Phase 3).

- plugins/pike_aca.py: start a job with no body and wait for it (no Airflow
  needed; ARM is faked).
- pike_roles.py: a domain's roles never reach DAGs as a whole, connections,
  variables or deletes.
- webserver_config.py: Entra only, roles from app roles, nobody in by
  default.
- pike_bootstrap.py: what each container does before Airflow starts.
- dags/pike_dags.py: the DAGs built from the committed dags.json, and the
  operator's skip and retry rules. Needs Airflow; skipped without it. The
  airflow-dags job in platform-mcp-tests.yml installs Airflow and runs it.
"""

import importlib
import importlib.util
import json
import sys
import types
from datetime import datetime, timedelta, timezone
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
UNIT = REPO / "workloads/platform/prod/rg-platform-airflow-nonprod"
AIRFLOW = UNIT / "airflow"


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


@pytest.fixture(scope="module")
def aca():
    return load("pike_aca", AIRFLOW / "plugins/pike_aca.py")


class FakeArm:
    """Records calls; answers from a list of execution-history pages."""

    def __init__(self, histories=None, start_name="exec-1", trigger="Manual", fail=None):
        self.calls, self.histories, self.start_name, self.trigger, self.fail = [], list(histories or []), start_name, trigger, fail

    def send(self, method, url, token):
        self.calls.append((method, url))
        assert token == "tok"
        if self.fail and self.fail in url:
            return 403, {"error": {"message": "AuthorizationFailed"}}
        if url.split("?")[0].endswith("/start"):
            return 202, {"name": self.start_name}
        if "/executions" in url:
            page = self.histories.pop(0) if len(self.histories) > 1 else self.histories[0]
            return 200, {"value": page}
        return 200, {"properties": {"configuration": {"triggerType": self.trigger}}}


def ex(name, status, start="2026-11-20T02:07:00Z"):
    return {"name": name, "properties": {"status": status, "startTime": start}}


def jobs_for(aca, arm, clock=None):
    t = [0.0]

    def tick():
        return t[0]

    def sleep(s):
        t[0] += s

    return aca.Jobs("sub-1", "rg-mdm-dev", "full-export-job", token=lambda: "tok", send=arm.send,
                    sleep=sleep, clock=clock or tick, log=lambda m: None)


# ------------------------------------------------------------- pike_aca


def test_start_posts_with_no_body_then_waits_for_that_execution(aca):
    arm = FakeArm(histories=[[ex("exec-1", "Running")], [ex("exec-1", "Running")], [ex("exec-1", "Succeeded")]])
    assert jobs_for(aca, arm).run(3600) == "Succeeded"
    method, url = arm.calls[0]
    assert method == "POST"
    assert url == ("https://management.azure.com/subscriptions/sub-1/resourceGroups/rg-mdm-dev/providers/"
                   "Microsoft.App/jobs/full-export-job/start?api-version=2024-03-01")
    assert [m for m, _ in arm.calls] == ["POST", "GET", "GET", "GET"]


def test_the_default_sender_sends_an_empty_body(aca, monkeypatch):
    seen = {}

    class Resp:
        status = 202

        def read(self):
            return b'{"name": "exec-9"}'

        def __enter__(self):
            return self

        def __exit__(self, *a):
            return False

    def urlopen(req, data=None, timeout=None):
        seen.update(method=req.get_method(), data=data, auth=req.get_header("Authorization"),
                    type=req.get_header("Content-type"))
        return Resp()

    monkeypatch.setattr(aca.urllib.request, "urlopen", urlopen)
    assert aca._default_send("POST", "https://x/start", "tok") == (202, {"name": "exec-9"})
    # ARM refuses an empty start with urllib's default form content type (HTTP 415).
    assert seen == {"method": "POST", "data": b"", "auth": "Bearer tok", "type": "application/json"}


def test_reads_send_no_content_type(aca, monkeypatch):
    seen = {}

    class Resp:
        status = 200

        def read(self):
            return b"{}"

        def __enter__(self):
            return self

        def __exit__(self, *a):
            return False

    def urlopen(req, data=None, timeout=None):
        seen.update(data=data, type=req.get_header("Content-type"))
        return Resp()

    monkeypatch.setattr(aca.urllib.request, "urlopen", urlopen)
    aca._default_send("GET", "https://x/executions", "tok")
    assert seen == {"data": None, "type": None}


@pytest.mark.parametrize("status", ["Failed", "Stopped", "Degraded"])
def test_any_end_but_succeeded_fails_the_task_and_says_where_the_logs_are(aca, status):
    arm = FakeArm(histories=[[ex("exec-1", status)]])
    with pytest.raises(aca.JobFailed, match=f"ended {status}.*ContainerGroupName_s startswith 'exec-1-'"):
        jobs_for(aca, arm).run(3600)


def test_an_execution_that_outlives_its_timeout_fails(aca):
    arm = FakeArm(histories=[[ex("exec-1", "Running")]])
    with pytest.raises(aca.JobFailed, match="still Running after its 600s timeout"):
        jobs_for(aca, arm).run(600, poll_seconds=60)


def test_a_retry_picks_up_the_running_execution_instead_of_starting_again(aca):
    since = datetime(2026, 11, 20, 2, 7, tzinfo=timezone.utc)
    arm = FakeArm(histories=[
        [ex("old", "Running", "2026-11-19T02:07:00Z"), ex("exec-1", "Running", "2026-11-20T02:07:05Z")],
        [ex("exec-1", "Succeeded", "2026-11-20T02:07:05Z")],
    ])
    assert jobs_for(aca, arm).run(3600, retry_since=since) == "Succeeded"
    assert "POST" not in [m for m, _ in arm.calls]


def test_a_retry_starts_again_when_nothing_from_this_run_is_running(aca):
    since = datetime(2026, 11, 20, 2, 7, tzinfo=timezone.utc)
    arm = FakeArm(histories=[[ex("exec-0", "Failed", "2026-11-20T02:07:05Z")], [ex("exec-1", "Succeeded")]])
    assert jobs_for(aca, arm).run(3600, retry_since=since) == "Succeeded"
    assert [m for m, _ in arm.calls].count("POST") == 1


def test_an_arm_refusal_is_an_error_not_a_hang(aca):
    with pytest.raises(RuntimeError, match="HTTP 403 AuthorizationFailed"):
        jobs_for(aca, FakeArm(fail="/start")).run(3600)


def test_it_reads_the_live_trigger(aca):
    assert jobs_for(aca, FakeArm(trigger="Schedule")).trigger_type() == "Schedule"


def test_only_start_and_reads_are_ever_sent(aca):
    """Job Starter allows jobs/start, jobs/read, jobs/executions/read and
    nothing else; the client never needs more."""
    text = (AIRFLOW / "plugins/pike_aca.py").read_text()
    assert '"POST", "/start"' in text
    assert "listSecrets" not in text and "PATCH" not in text and "DELETE" not in text and "/stop" not in text


# ------------------------------------------------------------ pike_roles


VIEWER = [("can_read", "DAGs"), ("menu_access", "DAGs"), ("can_read", "DAG Runs"), ("can_read", "Task Instances"),
          ("can_read", "Website")]
USER = [("can_edit", "DAGs"), ("can_delete", "DAGs"), ("can_create", "DAG Runs"), ("can_edit", "DAG Runs"),
        ("can_delete", "DAG Runs"), ("can_create", "Task Instances"), ("can_edit", "Task Instances"),
        ("can_delete", "Task Instances"), ("can_create", "Assets")]


def test_domain_roles_reach_no_dag_except_through_its_access_control():
    roles = load("pike_roles", AIRFLOW / "pike_roles.py")
    by = {r["role"]: set(r["perms"]) for r in roles.role_configs(VIEWER, USER, ["mdm"])}
    assert set(by) == {"mdm-viewer", "mdm-op"}
    for perms in by.values():
        assert not {p for p in perms if p[1] == "DAGs" and p[0] != "menu_access"}
    assert ("can_read", "Task Instances") in by["mdm-viewer"]
    assert by["mdm-op"] - by["mdm-viewer"] == {("can_create", "DAG Runs"), ("can_edit", "DAG Runs"),
                                               ("can_create", "Task Instances"), ("can_edit", "Task Instances")}
    assert not {p for p in by["mdm-op"] if p[0] == "can_delete" or p[1] in ("Connections", "Variables", "Pools", "Configurations")}


def test_domain_roles_read_their_dags_audit_log_and_no_more():
    """A run's Audit Log tab answered 403 for Field Services Job Owners
    (2026-11-23): /api/v2/eventLogs needs read on "Audit Logs", which FAB
    gives only Admin. Both domain roles read it; neither gets the menu
    entry or "All Audit Logs" (entries tied to no DAG)."""
    roles = load("pike_roles", AIRFLOW / "pike_roles.py")
    by = {r["role"]: r["perms"] for r in roles.role_configs(VIEWER, USER, ["mdm", "field-services"])}
    for perms in by.values():
        assert ("can_read", "Audit Logs") in perms
        assert perms.count(("can_read", "Audit Logs")) == 1
        assert not {p for p in perms if "Audit Log" in p[1] and p != ("can_read", "Audit Logs")}


# ------------------------------------------------------- webserver_config


@pytest.fixture
def fab_stub(monkeypatch):
    const = types.ModuleType("flask_appbuilder.const")
    const.AUTH_OAUTH = 4
    monkeypatch.setitem(sys.modules, "flask_appbuilder", types.ModuleType("flask_appbuilder"))
    monkeypatch.setitem(sys.modules, "flask_appbuilder.const", const)


def test_sign_in_is_entra_only_with_roles_from_app_roles(fab_stub, monkeypatch):
    monkeypatch.setenv("PIKE_SSO_TENANT_ID", "tenant-1")
    monkeypatch.setenv("PIKE_SSO_CLIENT_ID", "client-1")
    monkeypatch.setenv("PIKE_SSO_CLIENT_SECRET", "s3cret")
    monkeypatch.setenv("PIKE_AIRFLOW_DOMAINS", '["mdm"]')
    cfg = load("webserver_config", AIRFLOW / "webserver_config.py")
    assert cfg.AUTH_TYPE == 4
    assert cfg.AUTH_USER_REGISTRATION_ROLE == "Public"
    assert cfg.AUTH_ROLES_SYNC_AT_LOGIN is True
    assert cfg.AUTH_ROLES_MAPPING == {"Admin": ["Admin"], "mdm-op": ["mdm-op"], "mdm-viewer": ["mdm-viewer"]}
    (provider,) = cfg.OAUTH_PROVIDERS
    assert provider["name"] == "azure"
    app = provider["remote_app"]
    assert app["client_id"] == "client-1" and app["client_secret"] == "s3cret"
    assert all("tenant-1" in app[k] for k in ("access_token_url", "authorize_url", "api_base_url", "jwks_uri"))


def test_without_a_registration_nobody_can_sign_in(fab_stub, monkeypatch):
    monkeypatch.delenv("PIKE_SSO_CLIENT_ID", raising=False)
    monkeypatch.setenv("PIKE_SSO_TENANT_ID", "tenant-1")
    cfg = load("webserver_config", AIRFLOW / "webserver_config.py")
    assert cfg.OAUTH_PROVIDERS == []


def test_the_entra_registration_declares_every_role_airflow_maps():
    """Each app role value is exactly an Airflow role (case-sensitive), and
    each domain with a DAG has its op and viewer roles."""
    text = (REPO / "modules/entra-app-registration/instances/platform-airflow-nonprod.bicepparam").read_text()
    spec = json.loads((AIRFLOW / "dags/dags.json").read_text())
    for d in spec["dags"]:
        for role in d["roles"].values():
            assert f"value: '{role}'" in text
    assert "value: 'Admin'" in text
    assert "param appRoleAssignmentRequired = true" in text


# ------------------------------------------------------------- pike_dags


@pytest.fixture(scope="module")
def dags_mod():
    pytest.importorskip("airflow.sdk", reason="Airflow isn't installed (the airflow-dags CI job installs it)")
    sys.path.insert(0, str(AIRFLOW / "plugins"))
    try:
        return load("pike_dags", AIRFLOW / "dags/pike_dags.py")
    finally:
        sys.path.remove(str(AIRFLOW / "plugins"))


def test_every_committed_dag_builds(dags_mod):
    spec = json.loads((AIRFLOW / "dags/dags.json").read_text())
    built = {d.dag_id: d for d in (dags_mod.build(s) for s in spec["dags"])}
    assert set(built) == {s["dagId"] for s in spec["dags"]}
    nightly = built["mdm-dev-full-export-job"]
    assert nightly.max_active_runs == 1 and nightly.catchup is False
    export = nightly.get_task("full-export-job")
    assert export.upstream_task_ids == {"hcm-extractor-full-reread", "ppm-extractor-full-reread"}
    assert nightly.get_task("ppm-extractor-full-reread").upstream_task_ids == {"wait-55m-ppm-extractor-full-reread"}
    assert export.job_timeout_seconds == 3600 and export.execution_timeout == timedelta(seconds=3600 + 900)
    assert export.resource_group == "rg-mdm-dev"
    assert set(nightly.access_control) == {"mdm-op", "mdm-viewer"}
    assert nightly.access_control["mdm-viewer"] == {"DAGs": {"can_read"}, "DAG Runs": {"can_read"}}


def context(run_type, try_number=1, start=None):
    run = types.SimpleNamespace(run_type=run_type, start_date=start, run_after=start)
    return {"ti": types.SimpleNamespace(try_number=try_number), "dag_run": run}


def operator(dags_mod, monkeypatch, trigger="Manual"):
    calls = []

    class FakeJobs:
        def __init__(self, sub, rg, job, log=None):
            calls.append(("init", sub, rg, job))

        def trigger_type(self):
            calls.append(("trigger",))
            return trigger

        def run(self, timeout, retry_since=None, poll_seconds=30):
            calls.append(("run", timeout, retry_since))
            return "Succeeded"

    monkeypatch.setattr(dags_mod.pike_aca, "Jobs", FakeJobs)
    op = dags_mod.ContainerAppsJobOperator(task_id="full-export-job", subscription_id="sub-1", resource_group="rg-mdm-dev",
                                           job_name="full-export-job", job_timeout_seconds=3600)
    return op, calls


def test_a_scheduled_run_skips_a_job_azures_cron_still_starts(dags_mod, monkeypatch):
    from airflow.exceptions import AirflowSkipException

    op, calls = operator(dags_mod, monkeypatch, trigger="Schedule")
    with pytest.raises(AirflowSkipException, match="own Schedule trigger starts it"):
        op.execute(context("scheduled"))
    assert ("run", 3600, None) not in calls


def test_a_scheduled_run_starts_an_orchestrated_job(dags_mod, monkeypatch):
    op, calls = operator(dags_mod, monkeypatch, trigger="Manual")
    assert op.execute(context("scheduled")) == "Succeeded"
    assert calls[-1] == ("run", 3600, None)


def test_a_run_triggered_by_hand_starts_every_job_without_checking(dags_mod, monkeypatch):
    op, calls = operator(dags_mod, monkeypatch, trigger="Schedule")
    assert op.execute(context("manual")) == "Succeeded"
    assert ("trigger",) not in calls


def test_a_retry_passes_the_runs_start_so_a_running_execution_is_picked_up(dags_mod, monkeypatch):
    start = datetime(2026, 11, 20, 2, 7, tzinfo=timezone.utc)
    op, calls = operator(dags_mod, monkeypatch)
    op.execute(context("manual", try_number=2, start=start))
    assert calls[-1] == ("run", 3600, start)


def test_later_first_jobs_wait_their_offset_only_in_scheduled_runs(dags_mod):
    now = datetime.now(timezone.utc)
    assert dags_mod._offset_reached(55, **context("manual", start=now)) is True
    assert dags_mod._offset_reached(55, **context("scheduled", start=now)) is False
    assert dags_mod._offset_reached(55, **context("scheduled", start=now - timedelta(minutes=56))) is True


def test_nothing_reads_a_runs_conf():
    """A trigger can't change what a job does: no conf, no params, no templates."""
    import re

    code = "\n".join(l for l in (AIRFLOW / "dags/pike_dags.py").read_text().splitlines() if not l.lstrip().startswith("#"))
    assert not re.search(r"\.conf\b|\[[\"']conf[\"']\]|\bparams\b|template_fields", code)


# --------------------------------------------------------- pike_bootstrap


@pytest.fixture
def boot():
    return load("pike_bootstrap", AIRFLOW / "pike_bootstrap.py")


class Recorder:
    def __init__(self, returncodes=None):
        self.calls, self.codes = [], list(returncodes or [])

    def __call__(self, args, check=False):
        self.calls.append(args)
        return types.SimpleNamespace(returncode=self.codes.pop(0) if self.codes else 0)


def test_the_api_server_migrates_creates_roles_reads_the_sign_in_secret_then_serves(boot, monkeypatch):
    run, execs = Recorder(), []
    monkeypatch.setattr(boot, "read_secret", lambda uri, name: "s3cret" if name == "airflow-sso-client-secret" else "")
    env = {"AIRFLOW_HOME": "/opt/airflow", "PIKE_SSO_CLIENT_ID": "client-1", "PIKE_KEY_VAULT_URI": "https://kv/"}
    boot.main("api-server", run=run, execvp=lambda f, a: execs.append(a), env=env)
    assert run.calls[0] == ["airflow", "db", "migrate"]
    assert run.calls[1][1] == "/opt/airflow/pike_roles.py"
    assert env["PIKE_SSO_CLIENT_SECRET"] == "s3cret"
    assert execs == [["airflow", "api-server", "--proxy-headers"]]


def test_without_the_sign_in_secret_it_serves_with_nobody_able_to_sign_in(boot, monkeypatch):
    monkeypatch.setattr(boot, "read_secret", lambda uri, name: "")
    env = {"AIRFLOW_HOME": "/opt/airflow", "PIKE_SSO_CLIENT_ID": "client-1", "PIKE_KEY_VAULT_URI": "https://kv/"}
    boot.main("api-server", run=Recorder(), execvp=lambda f, a: None, env=env)
    assert "PIKE_SSO_CLIENT_ID" not in env and "PIKE_SSO_CLIENT_SECRET" not in env


@pytest.mark.parametrize("component", ["scheduler", "dag-processor"])
def test_the_others_wait_for_the_migration_and_never_migrate(boot, component):
    run, execs = Recorder(returncodes=[1, 0]), []
    original = boot.wait_for_db
    boot.wait_for_db = lambda run=None: original(run=run, sleep=lambda s: None)
    try:
        boot.main(component, run=run, execvp=lambda f, a: execs.append(a), env={"AIRFLOW_HOME": "/opt/airflow"})
    finally:
        boot.wait_for_db = original
    assert all(c[:3] == ["airflow", "db", "check-migrations"] for c in run.calls) and len(run.calls) == 2
    assert execs == [["airflow", component]]


def test_an_unknown_component_is_refused(boot):
    with pytest.raises(SystemExit):
        boot.main("webserver", run=Recorder(), execvp=lambda f, a: None, env={"AIRFLOW_HOME": "/x"})


def test_a_missing_secret_reads_as_empty_and_other_errors_raise(boot):
    import io
    import urllib.error

    def opener(code):
        def urlopen(req, timeout=None):
            assert req.full_url == "https://kv.vault.azure.net/secrets/airflow-sso-client-secret?api-version=7.4"
            assert req.get_header("Authorization") == "Bearer tok"
            raise urllib.error.HTTPError(req.full_url, code, "x", {}, io.BytesIO(b""))
        return urlopen

    assert boot.read_secret("https://kv.vault.azure.net/", "airflow-sso-client-secret", token=lambda s: "tok", urlopen=opener(404)) == ""
    with pytest.raises(urllib.error.HTTPError):
        boot.read_secret("https://kv.vault.azure.net/", "airflow-sso-client-secret", token=lambda s: "tok", urlopen=opener(403))
