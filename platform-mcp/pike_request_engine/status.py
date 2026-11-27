"""Request status (implementation plan F7): where a workload request has got to.

Given a request file (or a workload name), reports:
  - whether the request file is present and valid (Engine.validate);
  - the units the engine renders for it (Engine.render);
  - for the request file and each unit: whether it's on main, the open PRs
    that change it and the last merged PR that did;
  - for each unit, its last deploy state, from the deploy-plan artifact of
    the newest deploy-units run whose plan names it. A unit not on main has
    never been deployed (deploy-units runs on main), so no run is read for it;
  - for each non-prod unit, whether the non-prod deploy identity is granted
    its resource group (ci/units/granted-nonprod-units.txt). A new workload's
    resource group and grant are a cloud-team step before its first deploy,
    and the report says so before the PR merges, not after.

Read-only: it never writes files, opens PRs or calls Azure. GitHub and git
lookups go through a Sources object; GhSources runs gh and git for real, and
tests pass fixtures instead.

The interface:
  status(engine, request, sources)  the report, as a dict
  find_request(engine, request)     a request path from a path or workload name
  GhSources(root)                   the gh/git-backed Sources

CLI:  python -m pike_request_engine.status <request.json | workload> [--root <repo>] [--offline]
Stdout: JSON report. Exit: 0 report produced, 1 usage error or no such request.
"""

from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Iterable, Protocol

from . import Engine, untrusted_text, NotRenderable, _dumps

REPO = "PikeElectric/pike-platform"
GRANTED = "ci/units/granted-nonprod-units.txt"


class SourceUnavailable(Exception):
    """gh or git couldn't answer; the report says so instead of failing."""


class Sources(Protocol):
    def on_main(self, path: str) -> bool:
        """Whether path (a file or folder, repo-relative) exists on main."""

    def pull_requests(self) -> list[dict]:
        """Recent PRs, newest first, as `gh pr list --json number,title,state,url,mergedAt,files` returns them."""

    def deploy_runs(self) -> Iterable[dict]:
        """deploy-units runs on main, newest first: databaseId, headSha, status, conclusion, createdAt, url."""

    def deploy_plan(self, run_id: int) -> dict | None:
        """That run's deploy-plan.json, or None if its artifact has expired."""

    def run_jobs(self, run_id: int) -> dict[str, str | None]:
        """That run's job conclusions by job name (plan, whatif-recheck, deploy)."""


# ------------------------------------------------------------------ report


def find_request(engine: Engine, request: str, confine: bool = False) -> Path | None:
    """A request path from a file path or a bare workload name.

    confine: only a .json file under the repo's workload-requests/, given
    relative to the repo root. The MCP tool passes it, since its caller may be
    anyone (hosted, P5-1); the CLI takes any path, as before."""
    path = Path(request)
    if path.suffix == ".json" or "/" in request:
        if confine:
            if path.is_absolute() or path.suffix != ".json":
                return None
            path = (engine.root / path).resolve()
            if not path.is_relative_to((engine.root / "workload-requests").resolve()):
                return None
            return path if path.is_file() else None
        if not path.is_absolute() and not path.exists():
            path = engine.root / path
        return path if path.is_file() else None
    found = [p for p in engine.requests() if p.stem == request]
    return found[0] if len(found) == 1 else None


def status(engine: Engine, request: str, sources: Sources | None = None, confine: bool = False) -> dict:
    """Where the request has got to. Without sources, only the local checks run.
    confine: see find_request."""
    path = find_request(engine, request, confine)
    if path is None:
        return {
            "request": request,
            "present": False,
            "stage": "no-request",
            "summary": f"No request file found for '{request}'. Requests live at workload-requests/<domain>/<workload>.json.",
        }
    path = path.resolve()
    try:
        rel = path.relative_to(engine.root).as_posix()
    except ValueError:
        rel = path.as_posix()
    report: dict = {"request": rel, "present": True, "problems": engine.validate(path), "units": []}
    report["valid"] = not report["problems"]
    if report["valid"]:
        try:
            report["units"] = [_unit(u.path, u.files["unit.json"]) for u in engine.render(path)]
        except NotRenderable as e:
            report["notRenderable"] = str(e)
        granted = _granted(engine)
        for unit in report["units"]:
            if unit["stage"] == "nonprod":
                unit["granted"] = unit["name"] in granted
        waiting = [u["name"] for u in report["units"] if u.get("granted") is False]
        if waiting:
            report["onboarding"] = {
                "units": waiting,
                "detail": f"Not in {GRANTED} yet. Before deploy-units can deploy these, the cloud team creates each "
                          "resource group and deploys its grant (modules/iac-deploy-workloads-nonprod-rg-grant, "
                          "docs/runbooks/pipeline-identities.md). Until then the PR's what-if can't preview them either.",
            }

    if sources is None:
        report["github"] = "skipped (offline)"
    else:
        try:
            _github(engine, report, sources)
        except SourceUnavailable as e:
            report["github"] = f"unavailable: {e}"
    report["stage"], report["summary"] = _stage(report)
    return report


def _unit(path: str, unit_json: str) -> dict:
    unit = json.loads(unit_json)
    return {"path": path, "name": unit["name"], "stage": unit.get("stage")}


def _github(engine: Engine, report: dict, sources: Sources) -> None:
    prs = sources.pull_requests()
    report["requestFile"] = {"onMain": sources.on_main(report["request"]), **_prs_touching(prs, report["request"], folder=False)}
    for unit in report["units"]:
        unit["onMain"] = sources.on_main(unit["path"])
        unit.update(_prs_touching(prs, unit["path"], folder=True))
    merged = [u for u in report["units"] if u["onMain"]]
    for unit in report["units"]:
        if not unit["onMain"]:
            unit["deploy"] = {"state": "not-merged", "detail": "Not on main yet; deploy-units deploys from main only."}
    if merged:
        _deploy_states(engine, merged, sources)
    report["github"] = "ok"


def _prs_touching(prs: list[dict], path: str, folder: bool) -> dict:
    """The open PRs that change path, and the newest merged one that did."""

    def touches(pr):
        return any(f["path"] == path or (folder and f["path"].startswith(path + "/")) for f in pr.get("files") or [])

    hits = [pr for pr in prs if touches(pr)]
    summary = lambda pr: {**{k: pr.get(k) for k in ("number", "url", "mergedAt")}, "title": untrusted_text(pr.get("title"))}
    merged = sorted((pr for pr in hits if pr.get("state") == "MERGED"), key=lambda pr: pr.get("mergedAt") or "", reverse=True)
    return {
        "openPRs": [summary(pr) for pr in hits if pr.get("state") == "OPEN"],
        "lastMergedPR": summary(merged[0]) if merged else None,
    }


def _granted(engine: Engine) -> set[str]:
    try:
        lines = (engine.root / GRANTED).read_text().splitlines()
    except OSError:
        return set()
    return {l.strip() for l in lines if l.strip() and not l.startswith("#")}


def _deploy_states(engine: Engine, units: list[dict], sources: Sources) -> None:
    """Each unit's state in the newest deploy-units run whose plan names it.

    deploy-units deploys only the nonprod wave, and only units listed in
    ci/units/granted-nonprod-units.txt (read from this checkout, which may
    differ from the list at the time of the run)."""
    granted = _granted(engine)
    pending = {u["path"]: u for u in units}
    scanned = 0
    for run in sources.deploy_runs():
        if not pending:
            break
        scanned += 1
        plan = sources.deploy_plan(run["databaseId"])
        if plan is None:
            continue
        where = {u["path"]: ("wave", w) for w in plan.get("waves", []) for u in w.get("units", [])}
        # A global tooling change lists every unit as preview-only; that says
        # nothing about the unit, so keep looking for an older run that does.
        where.update({s["path"]: ("skipped", s) for s in plan.get("skipped", [])
                      if not (s.get("reason") or "").startswith("preview only")})
        named = [p for p in pending if p in where]
        if not named:
            continue
        jobs = sources.run_jobs(run["databaseId"]) if any(where[p][0] == "wave" for p in named) else {}
        for p in named:
            unit = pending.pop(p)
            kind, entry = where[p]
            unit["deploy"] = {
                "run": {k: run.get(k) for k in ("databaseId", "headSha", "createdAt", "url", "conclusion")},
                **_deploy_state(run, kind, entry, jobs, unit["name"] in granted),
            }
    for unit in pending.values():
        unit["deploy"] = {"state": "not-seen", "detail": f"No plan in the last {scanned} deploy-units run(s) names this unit."}


def _deploy_state(run: dict, kind: str, entry: dict, jobs: dict, granted: bool) -> dict:
    if kind == "skipped":
        return {"state": "skipped", "detail": entry.get("reason")}
    if run.get("status") != "completed":
        return {"state": "in-progress", "detail": "The deploy-units run hasn't finished."}
    if entry.get("stage") != "nonprod":
        return {"state": "planned", "detail": f"In the {entry.get('stage')} wave; no deploy identity exists for it yet (ADR-0008 §6)."}
    if not granted:
        return {"state": "planned", "detail": f"Not in {GRANTED}, so the deploy job skips it."}
    deploy = jobs.get("deploy")
    if deploy == "success":
        return {"state": "deployed", "detail": "The deploy job succeeded."}
    if deploy in ("failure", "timed_out"):
        return {"state": "deploy-failed", "detail": "The deploy job failed; the run's summary says which unit."}
    if deploy == "cancelled":
        return {"state": "deploy-cancelled", "detail": "The deploy job was cancelled."}
    recheck = jobs.get("whatif-recheck")
    if recheck in ("failure", "timed_out"):
        return {"state": "blocked", "detail": "The pre-deploy what-if re-check blocked the deploy."}
    return {"state": "planned", "detail": "The deploy job didn't run (dry run: DEPLOY_WHATIF_ENABLED is off)."}


def _stage(report: dict) -> tuple[str, str]:
    if not report["valid"]:
        return "invalid", f"The request has {len(report['problems'])} problem(s) to fix before it can be generated."
    if "notRenderable" in report:
        return "not-renderable", "The request is valid, but its units can't be generated yet: cloud-team work."
    stage, summary = _github_stage(report)
    if "onboarding" in report and stage != "deployed":
        summary += f" {len(report['onboarding']['units'])} unit(s) wait for cloud-team onboarding (see 'onboarding')."
    return stage, summary


def _github_stage(report: dict) -> tuple[str, str]:
    units = report["units"]
    if report.get("github") != "ok":
        return "valid", f"The request is valid and renders {len(units)} unit(s). PR and deploy state weren't checked ({report['github']})."
    on_main = report["requestFile"]["onMain"] and all(u["onMain"] for u in units)
    if not on_main:
        open_prs = report["requestFile"]["openPRs"] or any(u["openPRs"] for u in units)
        if open_prs:
            return "in-review", "The request or some of its units are in an open PR, not on main yet."
        return "not-submitted", "The request or some of its units aren't on main, and no open PR changes them."
    states = [u["deploy"]["state"] for u in units]
    if all(s == "deployed" for s in states):
        return "deployed", f"All {len(units)} unit(s) are on main and deployed."
    if any(s in ("deploy-failed", "blocked") for s in states):
        return "deploy-failed", "On main, but a deploy failed or was blocked; see each unit's deploy run."
    done = states.count("deployed")
    return "merged", f"On main; {done} of {len(units)} unit(s) deployed."


# ----------------------------------------------------------------- gh / git


class GhSources:
    """Sources backed by the gh CLI and the local git checkout."""

    def __init__(self, root: Path | str, repo: str = REPO, ref: str = "origin/main", pr_limit: int = 200, run_limit: int = 20):
        self.root, self.repo, self.ref = Path(root), repo, ref
        self.pr_limit, self.run_limit = pr_limit, run_limit

    def _run(self, cmd: list[str]) -> subprocess.CompletedProcess:
        try:
            return subprocess.run(cmd, capture_output=True, text=True, cwd=self.root)
        except OSError as e:
            raise SourceUnavailable(f"{cmd[0]} isn't installed") from e

    def _gh_json(self, args: list[str]):
        result = self._run(["gh", *args, "-R", self.repo])
        if result.returncode != 0:
            raise SourceUnavailable(f"gh {args[0]} {args[1]} failed: {result.stderr.strip()[:200]}")
        return json.loads(result.stdout)

    def on_main(self, path: str) -> bool:
        result = self._run(["git", "cat-file", "-e", f"{self.ref}:{path}"])
        if result.returncode not in (0, 128):
            raise SourceUnavailable(f"git cat-file failed: {result.stderr.strip()[:200]}")
        return result.returncode == 0

    def pull_requests(self) -> list[dict]:
        return self._gh_json(["pr", "list", "--state", "all", "--limit", str(self.pr_limit),
                              "--json", "number,title,state,url,mergedAt,files"])

    def deploy_runs(self) -> Iterable[dict]:
        yield from self._gh_json(["run", "list", "--workflow", "deploy-units.yml", "--branch", "main",
                                  "--limit", str(self.run_limit),
                                  "--json", "databaseId,headSha,status,conclusion,createdAt,url"])

    def deploy_plan(self, run_id: int) -> dict | None:
        with tempfile.TemporaryDirectory() as tmp:
            result = self._run(["gh", "run", "download", str(run_id), "-n", "deploy-plan", "-D", tmp, "-R", self.repo])
            plan = Path(tmp) / "deploy-plan.json"
            if result.returncode != 0 or not plan.is_file():
                return None
            return json.loads(plan.read_text())

    def run_jobs(self, run_id: int) -> dict[str, str | None]:
        jobs = self._gh_json(["run", "view", str(run_id), "--json", "jobs"])["jobs"]
        return {j["name"]: j.get("conclusion") or None for j in jobs}


# ---------------------------------------------------------------------- CLI


def main(argv: list[str]) -> int:
    root, offline, requests = None, False, []
    args = iter(argv)
    for a in args:
        if a == "--root":
            root = next(args, "")
        elif a == "--offline":
            offline = True
        elif a.startswith("-"):
            print(f"::error::Unknown argument: {a}", file=sys.stderr)
            return 1
        else:
            requests.append(a)
    if len(requests) != 1:
        print("::error::Give one request file or workload name.", file=sys.stderr)
        return 1
    engine = Engine(root or Path(__file__).resolve().parents[2])
    report = status(engine, requests[0], None if offline else GhSources(engine.root))
    sys.stdout.write(_dumps(report))
    return 0 if report["present"] else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
