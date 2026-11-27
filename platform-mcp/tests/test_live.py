"""Behaviour tests for deploy facts joined to the registry (implementation
plan R6), at the interface: facts(), view(), markdown(), graph(), the CLI and
the MCP server's whats_running.

Resource Graph is never called: tests/fixtures/deploy-facts/rows.json is what
`az graph query -o json` returns for live.QUERY, and the repo is a throwaway
tree with one generated request, an adopted unit and a hand-written managed
unit."""

import json
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

from pike_platform_mcp import rules
from pike_request_engine import Engine
from pike_request_engine import live

REPO = Path(__file__).resolve().parents[2]
ROWS = Path(__file__).parent / "fixtures/deploy-facts/rows.json"
REQUESTS = REPO / "ci/units/fixtures/requests/components/field-services"
SUB = "11111111-2222-3333-4444-555555555555"
FS_SUB = "03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"


def write_unit(root, path, unit, bicep="", param="using './main.bicep'\n"):
    folder = root / path
    folder.mkdir(parents=True)
    (folder / "unit.json").write_text(json.dumps(unit))
    (folder / "main.bicep").write_text(bicep)
    (folder / "main.bicepparam").write_text(param)


def rg_unit(name, rg, mode="adoption"):
    return {"name": name, "scope": "resourceGroup", "resourceGroup": rg, "subscriptionId": SUB,
            "mode": mode, "stage": "nonprod", "stack": {"actionOnUnmanage": "detachAll", "denySettingsMode": "none"}}


def resource(symbol, rtype, name, tags="{}"):
    return f"resource {symbol} '{rtype}@2026-01-01' = {{\n  name: '{name}'\n  location: 'eastus'\n  tags: {tags}\n}}\n\n"


@pytest.fixture
def root(tmp_path):
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    (tmp_path / "workload-requests/field-services").mkdir(parents=True)
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    (tmp_path / "capabilities").mkdir()
    shutil.copy(REPO / "capabilities/capability.schema.json", tmp_path / "capabilities/")
    # crew-portal: one api-service component, dev and qa, units generated.
    # crew-sync: never generated, so nothing of it is expected live.
    for name in ("crew-portal", "crew-sync"):
        shutil.copy(REQUESTS / f"{name}.json", tmp_path / "workload-requests/field-services/")
    Engine(tmp_path).generate([tmp_path / "workload-requests/field-services/crew-portal.json"])
    # An adopted unit: an app and a job codified from live, owner on the RG.
    write_unit(tmp_path, "subscription-vending/subscriptions/fixture",
               {"name": "fixture-subscription", "scope": "subscription", "subscriptionId": SUB, "mode": "adoption",
                "stage": "nonprod", "stack": {"actionOnUnmanage": "detachAll", "denySettingsMode": "none"}},
               "targetScope = 'subscription'\n\n"
               + resource("rg", "Microsoft.Resources/resourceGroups", "rg-adopted", "{\n    Owner: 'legacy-team'\n  }"))
    write_unit(tmp_path, "workloads/fixture/nonprod/rg-adopted", rg_unit("fixture-nonprod-rg-adopted", "rg-adopted"),
               resource("api", "Microsoft.App/containerapps", "legacy-api")
               + resource("job", "Microsoft.App/jobs", "nightly")
               + resource("env", "Microsoft.App/managedEnvironments", "legacy-cae"))
    # A hand-written managed unit: the module doesn't create the apps; their
    # pipelines do, under the names its appName entries give.
    write_unit(tmp_path, "workloads/mdm/nonprod/rg-mdm-dev", rg_unit("mdm-nonprod-rg-mdm-dev", "rg-mdm-dev", "managed"),
               "param apps array\n",
               "using './main.bicep'\nparam tier = 'dev'\nparam owner = 'pike-master-data-team'\nparam apps = [\n"
               "  { appName: 'query-api', kind: 'app', alerts: true }\n"
               "  { appName: 'hcm-extractor', kind: 'job', alerts: true }\n"
               "  { appName: 'db-migrate', kind: 'job', alerts: false }\n]\n")
    return tmp_path


def rows():
    return live.load_rows(ROWS)


def by_name(items):
    return {x["name"]: x for x in items}


class TestFacts:
    def test_deploy_facts_per_app(self):
        f = by_name(live.facts(rows()))
        crew = f["ca-crew-portal-api-dev"]
        assert crew["kind"] == "app" and crew["environment"] == "cae-fieldservices-dev"
        assert crew["revision"] == "ca-crew-portal-api-dev--0000011"
        assert crew["latestRevision"] == "ca-crew-portal-api-dev--0000012"
        assert crew["url"] == "https://ca-crew-portal-api-dev.example-1234.eastus2.azurecontainerapps.io"
        assert crew["external"] is True
        assert crew["lastModifiedAt"] == "2026-11-05T14:02:11.123Z"
        assert crew["images"] == [{
            "container": "crew-portal-api",
            "image": "acrpikeshared.azurecr.io/crew-portal-api:3b0eed86a4f2473f65ee90efaa1f9a1031732529",
            "repository": "acrpikeshared.azurecr.io/crew-portal-api",
            "tag": "3b0eed86a4f2473f65ee90efaa1f9a1031732529", "digest": None,
        }]

    def test_image_tag_and_digest(self):
        api, sidecar = by_name(live.facts(rows()))["legacy-api"]["images"]
        assert (api["repository"], api["tag"]) == ("legacyacr.azurecr.io/team/legacy-api", "2.4")
        assert api["digest"] == "sha256:9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"
        assert (sidecar["repository"], sidecar["tag"]) == ("mcr.microsoft.com/k8se/quickstart", None)
        assert sidecar["digest"].endswith("0001")
        nginx = by_name(live.facts(rows()))["stray"]["images"][0]
        assert (nginx["repository"], nginx["tag"], nginx["digest"]) == ("docker.io/library/nginx", None, None)

    def test_jobs_and_empty_values(self):
        f = by_name(live.facts(rows()))
        job = f["job-hcm-extractor-dev"]
        assert job["kind"] == "job"
        assert job["url"] is None and job["external"] is None and job["revision"] is None
        assert f["stray"]["environment"] is None and f["elsewhere"]["tags"] == {}
        assert by_name(live.facts(rows()))["legacy-api"]["external"] is False

    def test_other_types_ignored_and_sorted(self):
        extra = {"id": "/subscriptions/x/resourceGroups/r/providers/Microsoft.App/managedEnvironments/e",
                 "name": "e", "type": "microsoft.app/managedenvironments"}
        out = live.facts([*reversed(rows()), extra])
        assert "e" not in by_name(out)
        assert [x["id"].lower() for x in out] == sorted(x["id"].lower() for x in out)

    def test_query_never_exports_container_env(self):
        # The allowlist: each container's name and image only. env can carry values.
        assert "pack('name', tostring(c.name), 'image', tostring(c.image))" in live.QUERY
        assert "env" not in live.QUERY.replace("environmentId", "").replace("managedEnvironmentId", "")
        assert "secrets" not in live.QUERY


class TestView:
    def test_request_component_matched_by_build_deploy_name(self, root):
        v = live.view(Engine(root), rows())
        crew = by_name(v["running"])["ca-crew-portal-api-dev"]
        assert crew["declared"] and crew["declaredAs"] == "crew-portal-api" and crew["declaredIn"] == "request"
        assert crew["workload"] == "crew-portal" and crew["source"] == "request"
        assert crew["owner"] == "field-services-team" and crew["costCenter"] == "CC-FIELDSERVICES"
        assert crew["unit"] == "workloads/field-services/nonprod/rg-crew-portal-dev"

    def test_declared_not_live(self, root):
        missing = {(x["workload"], x["name"], x["environment"]): x["reason"] for x in live.view(Engine(root), rows())["declaredNotLive"]}
        assert missing == {
            # Generated, never deployed.
            ("crew-portal", "crew-portal-api", "qa"): "not deployed yet",
            # Codified from live, gone since.
            ("fixture-nonprod-rg-adopted", "nightly", None): "deleted or renamed live",
            # A managed unit's appName the pipeline hasn't deployed.
            ("mdm-nonprod-rg-mdm-dev", "db-migrate", "dev"): "not deployed yet",
        }
        # crew-sync has no committed units, so it isn't expected anywhere.
        assert not [k for k in missing if k[0] == "crew-sync"]

    def test_adopted_and_managed_units_declare_apps(self, root):
        running = by_name(live.view(Engine(root), rows())["running"])
        assert running["legacy-api"]["declared"] and running["legacy-api"]["declaredIn"] == "main.bicep"
        assert running["legacy-api"]["owner"] == "legacy-team"
        assert running["query-api"]["declaredIn"] == "appName"
        assert running["job-hcm-extractor-dev"]["declaredAs"] == "hcm-extractor"
        assert running["query-api"]["owner"] == "pike-master-data-team"

    def test_live_undeclared(self, root):
        v = live.view(Engine(root), rows())
        und = by_name(v["liveUndeclared"])
        assert set(und) == {"stray", "ca-shadow-dev", "elsewhere"}
        assert und["stray"]["reason"] == "in a codified resource group, not in its unit"
        assert und["stray"]["unit"] == "workloads/fixture/nonprod/rg-adopted"
        assert und["stray"]["owner"] == "legacy-team"   # the resource group's owner
        assert und["ca-shadow-dev"]["reason"] == "resource group has no unit"
        assert und["ca-shadow-dev"]["owner"] == "platform-team"   # its own Owner tag
        assert und["elsewhere"]["owner"] is None
        # Everything live is in running, declared or not.
        assert len(v["running"]) == len(live.facts(rows()))
        assert v["summary"] == {"running": 7, "declaredRunning": 4, "declaredNotLive": 3,
                                "liveUndeclared": 3, "ownerUnknown": 1}

    def test_domain(self, root):
        v = live.view(Engine(root), rows(), "mdm")
        assert {x["name"] for x in v["running"]} == {"query-api", "job-hcm-extractor-dev", "ca-shadow-dev"}
        # ca-shadow-dev has no unit, but it's in mdm's subscription; elsewhere isn't.
        assert [x["name"] for x in v["liveUndeclared"]] == ["ca-shadow-dev"]
        assert [x["name"] for x in v["declaredNotLive"]] == ["db-migrate"]

    def test_nothing_live(self, root):
        v = live.view(Engine(root), [])
        assert v["running"] == [] and v["liveUndeclared"] == []
        assert len(v["declaredNotLive"]) == 7


class TestMarkdown:
    def test_report(self, root):
        md = live.markdown(live.view(Engine(root), rows()), "2026-11-06T05:00:00Z")
        assert md.startswith("# What's running and who owns it\n")
        assert "Resource Graph as of 2026-11-06T05:00:00Z." in md
        assert "7 Container Apps and jobs running; 4 declared in the registry, 3 not" in md
        assert ("| crew-portal | ca-crew-portal-api-dev | field-services-team | crew-portal-api:3b0eed86a4f2473f65ee90efaa1f9a1031732529"
                " | ca-crew-portal-api-dev--0000011 | [ca-crew-portal-api-dev.example-1234.eastus2.azurecontainerapps.io]"
                "(https://ca-crew-portal-api-dev.example-1234.eastus2.azurecontainerapps.io) | 2026-11-05 14:02 | yes |") in md
        assert "| job-hcm-extractor-dev (job) |" in md
        assert "legacy-api:2.4@sha256:9f86d081884c…" in md
        assert "**Declared, not live (3)**" in md and "**Live, not declared (3)**" in md
        assert "| ca-shadow-dev | rg-nounit | platform-team | — | resource group has no unit |" in md

    def test_clean(self, root):
        v = {"summary": {"running": 0, "declaredRunning": 0, "declaredNotLive": 0, "liveUndeclared": 0, "ownerUnknown": 0},
             "running": [], "declaredNotLive": [], "liveUndeclared": []}
        assert "Every declared Container App is running, and every running one is declared." in live.markdown(v)


class TestGraph:
    def test_pages_and_scope(self, monkeypatch):
        calls = []
        pages = [{"data": [{"id": "a"}], "skip_token": "t1"}, {"data": [{"id": "b"}], "skip_token": None}]

        def run(args, **kw):
            calls.append(args)
            return subprocess.CompletedProcess(args, 0, json.dumps(pages[len(calls) - 1]), "")

        monkeypatch.setattr(live.subprocess, "run", run)
        assert live.graph("q", management_group="mg-pike") == [{"id": "a"}, {"id": "b"}]
        assert calls[0][:4] == ["az", "graph", "query", "-q"]
        assert "--management-groups" in calls[0] and "--subscriptions" not in calls[0]
        assert calls[1][-2:] == ["--skip-token", "t1"]

    def test_failure(self, monkeypatch):
        monkeypatch.setattr(live.subprocess, "run",
                            lambda args, **kw: subprocess.CompletedProcess(args, 1, "", "ERROR: AuthorizationFailed\n"))
        with pytest.raises(RuntimeError, match="AuthorizationFailed"):
            live.graph("q", ["s"])


class TestCli:
    def run(self, *args):
        return subprocess.run([sys.executable, "-m", "pike_request_engine.live", *args],
                              capture_output=True, text=True, cwd=REPO / "platform-mcp")

    def test_facts_file(self, root, tmp_path):
        md = tmp_path / "whats-running.md"
        out = self.run("--root", str(root), "--facts", str(ROWS), "--markdown", str(md))
        assert out.returncode == 0, out.stderr
        assert json.loads(out.stdout)["summary"]["running"] == 7
        assert md.read_text().startswith("# What's running")

    def test_plain_list_and_domain(self, root, tmp_path):
        plain = tmp_path / "rows.json"
        plain.write_text(json.dumps(rows()))
        out = self.run("--root", str(root), "--facts", str(plain), "--domain", "mdm")
        assert json.loads(out.stdout)["summary"]["running"] == 3

    def test_declared_vs_live_section(self, root, tmp_path):
        # What drift-detect appends to its report (R9).
        md = tmp_path / "section.md"
        out = self.run("--root", str(root), "--facts", str(ROWS), "--markdown", str(md), "--section", "declared-vs-live")
        assert out.returncode == 0, out.stderr
        text = md.read_text()
        assert text.startswith("## Declared vs live\n")
        assert "# What's running" not in text and "| Workload | App | Owner | Image |" not in text
        assert "| crew-portal | crew-portal-api | rg-crew-portal-qa | workloads/field-services/nonprod/rg-crew-portal-qa | not deployed yet |" in text
        assert "| fixture-nonprod-rg-adopted | nightly | rg-adopted | workloads/fixture/nonprod/rg-adopted | deleted or renamed live |" in text
        assert "| stray | rg-adopted | legacy-team | workloads/fixture/nonprod/rg-adopted | in a codified resource group, not in its unit |" in text

    def test_query(self):
        out = self.run("--query")
        assert out.returncode == 0 and out.stdout == live.QUERY + "\n"

    @pytest.mark.parametrize("args", [[], ["--bogus"], ["--facts", "x.json", "--azure"],
                                      ["--facts", "x.json", "--section", "declared-vs-live"],
                                      ["--facts", "x.json", "--markdown", "m.md", "--section", "other"]])
    def test_usage(self, args):
        assert self.run(*args).returncode == 1

    def test_bad_input(self, tmp_path):
        bad = tmp_path / "bad.json"
        bad.write_text('{"data": 3}')
        out = self.run("--facts", str(bad))
        assert out.returncode == 1 and "::error::" in out.stderr


class TestMcpTool:
    def test_scoped_to_the_units_subscriptions(self, root, monkeypatch):
        monkeypatch.setenv("PIKE_PLATFORM_REPO", str(root))
        (root / "workloads").mkdir(exist_ok=True)
        seen = []

        def graph(query, subs):
            seen.append((query, subs))
            return rows()

        r = rules.whats_running(graph=graph)
        assert r["available"] and seen == [(live.QUERY, r["subscriptions"])]
        assert r["subscriptions"] == sorted([FS_SUB, SUB])
        assert r["summary"]["running"] == 7
        r = rules.whats_running("mdm", graph=graph)
        assert seen[-1][1] == [SUB] and r["summary"]["running"] == 3

    def test_unknown_domain_and_failure(self, root, monkeypatch):
        monkeypatch.setenv("PIKE_PLATFORM_REPO", str(root))
        assert rules.whats_running("nope", graph=lambda q, s: [])["available"] is False

        def boom(query, subs):
            raise RuntimeError("throttled")

        r = rules.whats_running(graph=boom)
        assert r == {"available": False, "reason": "Resource Graph query failed: throttled"}
