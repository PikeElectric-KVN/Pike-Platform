"""Start a registered Container Apps Job and wait for its execution (ADR-0013 Phase 3).

The only thing Airflow does to a job. It's the same call ci/units/run-job.sh
makes: POST .../jobs/<name>/start with no body (no template override, so the
job runs exactly as deployed), then read the execution history until that
execution ends. Airflow's identity holds Pike Container Apps Job Starter on
each job it may start, granted by the job's unit, and nothing else.

No Airflow import here, so the tests run without Airflow. The DAG factory
(dags/pike_dags.py) wraps it in an operator.
"""

from __future__ import annotations

import json
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone
from typing import Callable

ARM = "https://management.azure.com"
API = "2024-03-01"
SCOPE = "https://management.azure.com/.default"
ENDED = {"Succeeded", "Failed", "Stopped", "Degraded"}
RUNNING = {"Running", "Processing"}


class JobFailed(RuntimeError):
    """The execution ended in anything but Succeeded, or outlived its timeout."""


def _default_token() -> str:
    # The user-assigned identity named by AZURE_CLIENT_ID (set on every
    # Airflow container app), through the container's identity endpoint.
    import os

    from azure.identity import ManagedIdentityCredential

    return ManagedIdentityCredential(client_id=os.environ["AZURE_CLIENT_ID"]).get_token(SCOPE).token


def _default_send(method: str, url: str, token: str) -> tuple[int, dict]:
    headers = {"Authorization": f"Bearer {token}"}
    if method == "POST":
        # An empty body still needs a JSON content type: left unset, urllib
        # sends application/x-www-form-urlencoded and ARM answers 415. This is
        # what az rest sends for run-job.sh's empty start.
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(url, method=method, headers=headers)
    try:
        with urllib.request.urlopen(req, data=b"" if method == "POST" else None, timeout=60) as resp:
            body = resp.read()
            return resp.status, json.loads(body) if body else {}
    except urllib.error.HTTPError as e:
        body = e.read()
        try:
            return e.code, json.loads(body) if body else {}
        except ValueError:
            return e.code, {"error": {"message": body.decode(errors="replace")[:500]}}


def _parse_time(value: str | None) -> datetime | None:
    if not value:
        return None
    try:
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return None


class Jobs:
    """ARM calls for one job. token() and send() are replaceable for tests."""

    def __init__(self, subscription_id: str, resource_group: str, job: str,
                 token: Callable[[], str] = _default_token,
                 send: Callable[[str, str, str], tuple[int, dict]] = _default_send,
                 sleep: Callable[[float], None] = time.sleep,
                 clock: Callable[[], float] = time.monotonic,
                 log: Callable[[str], None] = print):
        self.base = f"{ARM}/subscriptions/{subscription_id}/resourceGroups/{resource_group}/providers/Microsoft.App/jobs/{job}"
        self.job = job
        self._token, self._send, self._sleep, self._clock, self._log = token, send, sleep, clock, log

    def _call(self, method: str, path: str) -> dict:
        status, body = self._send(method, f"{self.base}{path}?api-version={API}", self._token())
        if status >= 400:
            message = (body.get("error") or {}).get("message", "") if isinstance(body, dict) else ""
            raise RuntimeError(f"{method} {self.job}{path}: HTTP {status} {message}".strip())
        return body

    def trigger_type(self) -> str:
        """The job's live trigger: Schedule, Manual or Event."""
        return ((self._call("GET", "").get("properties") or {}).get("configuration") or {}).get("triggerType") or ""

    def start(self) -> str:
        """Starts one execution with no body (never a template override). Returns its name."""
        name = self._call("POST", "/start").get("name")
        if not name:
            raise RuntimeError(f"starting {self.job} returned no execution name")
        return name

    def executions(self) -> list[dict]:
        return list(self._call("GET", "/executions").get("value") or [])

    def running_since(self, since: datetime) -> str | None:
        """The newest execution still running that started at or after since:
        on a retry, the one the previous try started, so it isn't started twice."""
        found = []
        for e in self.executions():
            props = e.get("properties") or {}
            started = _parse_time(props.get("startTime"))
            if props.get("status") in RUNNING and started and started >= since:
                found.append((started, e.get("name")))
        return max(found)[1] if found else None

    def wait(self, execution: str, timeout_seconds: int, poll_seconds: int = 30) -> str:
        """Polls until the execution ends. Returns Succeeded, or raises JobFailed
        with how it ended (or that it outlived its timeout plus five minutes)."""
        deadline = self._clock() + timeout_seconds + 300
        status = ""
        while True:
            match = [e for e in self.executions() if e.get("name") == execution]
            status = ((match[0].get("properties") or {}).get("status") or "") if match else ""
            if status in ENDED:
                break
            if self._clock() >= deadline:
                raise JobFailed(f"{self.job} execution {execution} is still {status or 'unknown'} after its {timeout_seconds}s timeout")
            self._sleep(poll_seconds)
        self._log(f"{self.job} execution {execution} ended {status}")
        if status != "Succeeded":
            raise JobFailed(
                f"{self.job} execution {execution} ended {status}. Logs: the Jobs workbook, or "
                f"ContainerAppConsoleLogs_CL | where ContainerGroupName_s startswith '{execution}-'"
            )
        return status

    def run(self, timeout_seconds: int, retry_since: datetime | None = None, poll_seconds: int = 30) -> str:
        """Start (or, on a retry, pick up the execution the last try started) and wait."""
        execution = self.running_since(retry_since) if retry_since else None
        if execution:
            self._log(f"{self.job}: picking up execution {execution}, started by an earlier try")
        else:
            execution = self.start()
            self._log(f"Started {self.job} execution {execution} at {datetime.now(timezone.utc).isoformat()}")
        return self.wait(execution, timeout_seconds, poll_seconds)
