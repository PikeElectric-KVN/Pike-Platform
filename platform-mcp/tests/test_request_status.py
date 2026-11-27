"""Behaviour tests for request status (implementation plan F7), at its
interface: status(engine, request, sources), the CLI and the MCP tool.

GitHub is replaced by fixtures (tests/fixtures/request-status): a PR list as
`gh pr list --json` returns it, and deploy-units runs with their
deploy-plan.json and job conclusions. A throwaway repo root gets the real
request schema and domain topology, as in test_request_engine.py."""

import copy
import json
import shutil
from pathlib import Path

import pytest

from pike_platform_mcp import server
from pike_request_engine import Engine
from pike_request_engine.status import SourceUnavailable, main, status

REPO = Path(__file__).resolve().parents[2]
FIXTURES = Path(__file__).parent / "fixtures/request-status"
REQUEST = "workload-requests/field-services/crewboard.json"
UNIT = "workloads/field-services/nonprod/rg-crewboard-{}"
ALL = [REQUEST] + [UNIT.format(e) for e in ("dev", "qa", "uat")]


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests/field-services").mkdir(parents=True)
    (tmp_path / "workloads").mkdir()
    (tmp_path / "ci/units").mkdir(parents=True)
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "ci/units/granted-nonprod-units.txt").write_text(
        "# granted\nfield-services-nonprod-rg-crewboard-dev\nfield-services-nonprod-rg-crewboard-uat\n"
    )
    req = json.loads((REPO / "ci/units/fixtures/requests/field-services/pdf-extractor.json").read_text())
    req.update(workload="crewboard", githubRepo="crewboard", environments=["dev", "qa", "uat"])
    (tmp_path / REQUEST).write_text(json.dumps(req, indent=2))
    return tmp_path


class Fixtures:
    """Sources from the fixture files; records which plans were downloaded."""

    def __init__(self, on_main=ALL, prs=None, runs=None):
        self.main = set(on_main)
        self.prs = json.loads((FIXTURES / "prs.json").read_text()) if prs is None else prs
        self.runs = json.loads((FIXTURES / "runs.json").read_text()) if runs is None else runs
        self.downloaded = []

    def on_main(self, path):
        return path in self.main

    def pull_requests(self):
        return self.prs

    def deploy_runs(self):
        yield from ({k: v for k, v in r.items() if k not in ("plan", "jobs")} for r in self.runs)

    def _run(self, run_id):
        return next(r for r in self.runs if r["databaseId"] == run_id)

    def deploy_plan(self, run_id):
        self.downloaded.append(run_id)
        return copy.deepcopy(self._run(run_id)["plan"])

    def run_jobs(self, run_id):
        return self._run(run_id)["jobs"]


def units(report):
    return {u["path"].rsplit("-", 1)[1]: u for u in report["units"]}


def run(run_id, stage="nonprod", status_="completed", jobs=None, skipped=None):
    """One deploy-units run whose plan names crewboard's dev unit."""
    unit = {"name": "field-services-nonprod-rg-crewboard-dev", "path": UNIT.format("dev")}
    plan = {"waves": [] if skipped else [{"stage": stage, "units": [unit]}],
            "skipped": [{**unit, "reason": skipped}] if skipped else []}
    return {"databaseId": run_id, "headSha": "abc", "status": status_, "conclusion": "success",
            "createdAt": "2026-11-06T00:00:00Z", "url": f"https://example/runs/{run_id}",
            "jobs": jobs or {"plan": "success", "whatif-recheck": None, "deploy": None}, "plan": plan}


class TestRequestFile:
    def test_no_request(self, root):
        report = status(Engine(root), "nothing-here", Fixtures())
        assert report["present"] is False and report["stage"] == "no-request"

    @pytest.mark.parametrize("ref", ["crewboard", REQUEST])
    def test_found_by_workload_name_or_path(self, root, ref):
        assert status(Engine(root), ref)["request"] == REQUEST

    def test_invalid_request_lists_its_problems_and_no_units(self, root):
        req = json.loads((root / REQUEST).read_text())
        req["owner"] = "Field_Services"
        (root / REQUEST).write_text(json.dumps(req))
        report = status(Engine(root), "crewboard", Fixtures())
        assert report["stage"] == "invalid" and report["valid"] is False
        assert any("request.owner" in p for p in report["problems"])
        assert report["units"] == []

    def test_several_components_are_valid_but_not_renderable(self, root):
        req = json.loads((root / REQUEST).read_text())
        req["components"] = [{"name": "crewboard-api", "archetype": "api-service"},
                             {"name": "crewboard-worker", "archetype": "worker"}]
        (root / REQUEST).write_text(json.dumps(req))
        report = status(Engine(root), "crewboard")
        assert report["valid"] is True and report["stage"] == "not-renderable"
        assert "components can't be rendered yet" in report["notRenderable"]
        assert report["units"] == []

    def test_offline_lists_the_engines_units(self, root):
        report = status(Engine(root), "crewboard")
        assert report["stage"] == "valid" and report["github"] == "skipped (offline)"
        assert [u["name"] for u in report["units"]] == [
            f"field-services-nonprod-rg-crewboard-{e}" for e in ("dev", "qa", "uat")
        ]
        assert "onMain" not in report["units"][0]


class TestPullRequests:
    def test_prs_that_touch_each_unit(self, root):
        report = status(Engine(root), "crewboard", Fixtures())
        u = units(report)
        assert u["dev"]["lastMergedPR"]["number"] == 11  # newest merge, not #10; #8 (rg-crewboard-devx) isn't this unit
        assert u["qa"]["lastMergedPR"]["number"] == 10   # #9 was closed unmerged
        assert u["uat"]["lastMergedPR"] is None
        assert [p["number"] for p in u["uat"]["openPRs"]] == [12]
        assert report["requestFile"]["lastMergedPR"]["number"] == 10

    def test_in_review_while_an_open_pr_carries_a_unit(self, root):
        report = status(Engine(root), "crewboard", Fixtures(on_main=ALL[:3]))
        assert units(report)["uat"]["onMain"] is False
        assert report["stage"] == "in-review"

    def test_not_submitted_without_main_or_an_open_pr(self, root):
        report = status(Engine(root), "crewboard", Fixtures(on_main=[], prs=[]))
        assert report["stage"] == "not-submitted"

    def test_github_unavailable_keeps_the_local_report(self, root):
        class Down(Fixtures):
            def pull_requests(self):
                raise SourceUnavailable("gh pr list failed: not signed in")

        report = status(Engine(root), "crewboard", Down())
        assert report["github"].startswith("unavailable: gh pr list failed")
        assert report["stage"] == "valid" and len(report["units"]) == 3


class TestDeployState:
    def test_newest_run_that_names_each_unit(self, root):
        sources = Fixtures()
        report = status(Engine(root), "crewboard", sources)
        u = units(report)
        # Run 105 is preview-only for every unit, so it's passed over.
        assert u["uat"]["deploy"]["state"] == "in-progress" and u["uat"]["deploy"]["run"]["databaseId"] == 104
        assert u["dev"]["deploy"]["state"] == "deployed" and u["dev"]["deploy"]["run"]["databaseId"] == 103
        assert u["qa"]["deploy"]["state"] == "planned"  # in the plan, but not granted
        assert "granted-nonprod-units.txt" in u["qa"]["deploy"]["detail"]
        # Every unit was found by run 103, so run 101's older failure is never read.
        assert sources.downloaded == [105, 104, 103]
        assert report["stage"] == "merged" and report["summary"].startswith("On main; 1 of 3 unit(s) deployed.")

    def test_expired_artifact_is_passed_over(self, root):
        sources = Fixtures(runs=json.loads((FIXTURES / "runs.json").read_text())[3:])
        dev = units(status(Engine(root), "crewboard", sources))["dev"]
        assert dev["deploy"]["state"] == "deploy-failed" and dev["deploy"]["run"]["databaseId"] == 101

    def test_not_seen_when_no_run_names_the_unit(self, root):
        report = status(Engine(root), "crewboard", Fixtures(runs=[]))
        assert {u["deploy"]["state"] for u in report["units"]} == {"not-seen"}

    @pytest.mark.parametrize("given, state", [
        (run(1, jobs={"plan": "success", "whatif-recheck": "success", "deploy": "success"}), "deployed"),
        (run(1, jobs={"plan": "success", "whatif-recheck": "success", "deploy": "failure"}), "deploy-failed"),
        (run(1, jobs={"plan": "success", "whatif-recheck": "success", "deploy": "cancelled"}), "deploy-cancelled"),
        (run(1, jobs={"plan": "success", "whatif-recheck": "failure", "deploy": None}), "blocked"),
        (run(1), "planned"),
        (run(1, stage="prod"), "planned"),
        (run(1, status_="queued"), "in-progress"),
        (run(1, skipped="adoption mode: never automatic"), "skipped"),
    ])
    def test_states(self, root, given, state):
        dev = units(status(Engine(root), "crewboard", Fixtures(runs=[given])))["dev"]
        assert dev["deploy"]["state"] == state

    def test_deployed_when_every_unit_is(self, root):
        req = json.loads((root / REQUEST).read_text())
        req["environments"] = ["dev"]
        (root / REQUEST).write_text(json.dumps(req))
        done = run(1, jobs={"plan": "success", "whatif-recheck": "success", "deploy": "success"})
        report = status(Engine(root), "crewboard", Fixtures(on_main=ALL[:2], runs=[done]))
        assert report["stage"] == "deployed"

    def test_a_failed_deploy_is_the_stage(self, root):
        failed = run(1, jobs={"plan": "success", "whatif-recheck": "success", "deploy": "failure"})
        assert status(Engine(root), "crewboard", Fixtures(runs=[failed]))["stage"] == "deploy-failed"


class TestEntryPoints:
    def test_cli_offline(self, root, capsys):
        assert main(["crewboard", "--root", str(root), "--offline"]) == 0
        assert json.loads(capsys.readouterr().out)["stage"] == "valid"

    def test_cli_no_request_exits_1(self, root, capsys):
        assert main(["nothing-here", "--root", str(root), "--offline"]) == 1

    def test_mcp_tool(self, root, monkeypatch):
        monkeypatch.setenv("PIKE_PLATFORM_REPO", str(root))
        report = server.request_status("crewboard", github=False)
        assert report["stage"] == "valid" and len(report["units"]) == 3


class TestOnboarding:
    """A new workload's resource group needs a cloud-team grant before its
    first deploy; the report says so before the PR merges."""

    def test_each_nonprod_unit_says_whether_it_is_granted(self, root):
        u = units(status(Engine(root), "crewboard"))
        assert (u["dev"]["granted"], u["qa"]["granted"], u["uat"]["granted"]) == (True, False, True)
        assert u["dev"]["stage"] == "nonprod"

    def test_ungranted_units_are_named_offline(self, root):
        report = status(Engine(root), "crewboard")
        assert report["onboarding"]["units"] == ["field-services-nonprod-rg-crewboard-qa"]
        assert "iac-deploy-workloads-nonprod-rg-grant" in report["onboarding"]["detail"]
        assert report["summary"].endswith("1 unit(s) wait for cloud-team onboarding (see 'onboarding').")

    def test_no_onboarding_when_every_unit_is_granted(self, root):
        (root / "ci/units/granted-nonprod-units.txt").write_text(
            "\n".join(f"field-services-nonprod-rg-crewboard-{e}" for e in ("dev", "qa", "uat")) + "\n")
        report = status(Engine(root), "crewboard")
        assert "onboarding" not in report and "onboarding" not in report["summary"]

    def test_units_not_on_main_read_no_deploy_runs(self, root):
        sources = Fixtures(on_main=[], prs=[])
        report = status(Engine(root), "crewboard", sources)
        assert {u["deploy"]["state"] for u in report["units"]} == {"not-merged"}
        assert sources.downloaded == []
        assert report["stage"] == "not-submitted"

    def test_only_merged_units_are_looked_up(self, root):
        sources = Fixtures(on_main=ALL[:3])  # uat is still in its PR
        u = units(status(Engine(root), "crewboard", sources))
        assert u["uat"]["deploy"]["state"] == "not-merged"
        assert u["dev"]["deploy"]["state"] == "deployed"
