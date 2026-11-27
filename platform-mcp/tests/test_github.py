"""Behaviour tests for hosted GitHub reads (P5-3b, docs/plans/p5-hosted-platform-mcp.md
§6.2-6.3): the read-only App's tokens, request_status's Sources over the GitHub
API, and the mirror of main. GitHub is a fake request function; the mirror
clones a throwaway local git repo, so nothing leaves the machine."""

import io
import json
import subprocess
import zipfile

import jwt
import pytest
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa

from pike_platform_mcp import github
from pike_request_engine.check import data_source
from pike_request_engine.status import GhSources, SourceUnavailable

KEY = rsa.generate_private_key(public_exponent=65537, key_size=2048)
PEM = KEY.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8,
                        serialization.NoEncryption()).decode()
SETTINGS = github.GitHubSettings(app_id="12345", installation_id="678", private_key=PEM)


class FakeGitHub:
    """Answers by (method, url suffix); records every call."""

    def __init__(self, routes):
        self.routes, self.calls = routes, []

    def __call__(self, method, url, token=None, body=None, auth_scheme="Bearer"):
        self.calls.append((method, url, token, body))
        for (m, suffix), answer in self.routes.items():
            if m == method and url.endswith(suffix):
                answer = answer(body) if callable(answer) else answer
                status, payload = answer
                return status, payload if isinstance(payload, bytes) else json.dumps(payload).encode()
        return 404, b"{}"


def token_route(expires="2099-01-01T00:00:00Z"):
    return {("POST", "/app/installations/678/access_tokens"): (201, {"token": "ghs_inst", "expires_at": expires})}


class TestSettings:
    def test_none_when_unset(self):
        assert github.GitHubSettings.from_env({}) is None

    def test_half_configured_is_an_error(self):
        with pytest.raises(ValueError, match="PIKE_MCP_GITHUB_APP_KEY"):
            github.GitHubSettings.from_env({"PIKE_MCP_GITHUB_APP_ID": "1", "PIKE_MCP_GITHUB_INSTALLATION_ID": "2"})

    def test_from_env(self):
        s = github.GitHubSettings.from_env({"PIKE_MCP_GITHUB_APP_ID": "1", "PIKE_MCP_GITHUB_INSTALLATION_ID": "2",
                                            "PIKE_MCP_GITHUB_APP_KEY": "k", "PIKE_MCP_REFRESH_SECONDS": "60"})
        assert (s.app_id, s.installation_id, s.refresh_seconds) == ("1", "2", 60)


class TestAppToken:
    def test_read_only_token_for_pike_platform_only(self):
        fake = FakeGitHub(token_route())
        assert github.GitHubApp(SETTINGS, request=fake).token() == "ghs_inst"
        method, url, app_jwt, body = fake.calls[0]
        claims = jwt.decode(app_jwt, KEY.public_key(), algorithms=["RS256"])
        assert claims["iss"] == "12345" and claims["exp"] - claims["iat"] <= 600
        assert body == {"repositories": ["pike-platform"],
                        "permissions": {"contents": "read", "pull_requests": "read", "actions": "read", "metadata": "read"}}

    def test_cached_until_near_expiry(self):
        now = [1_000_000.0]
        fake = FakeGitHub(token_route("1970-01-12T14:00:00Z"))  # 1_000_800: 800 s after "now"
        app = github.GitHubApp(SETTINGS, request=fake, clock=lambda: now[0])
        app.token(), app.token()
        assert len(fake.calls) == 1
        now[0] += 600  # within five minutes of expiry
        app.token()
        assert len(fake.calls) == 2

    def test_failure(self):
        fake = FakeGitHub({("POST", "/access_tokens"): (401, {"message": "Bad credentials"})})
        with pytest.raises(SourceUnavailable, match="401"):
            github.GitHubApp(SETTINGS, request=fake).token()

    def test_token_is_never_forwarded_on_redirect(self, monkeypatch):
        seen = []

        def urlopen(request, timeout):
            seen.append(request)
            raise github.urllib.error.URLError("stop")

        monkeypatch.setattr(github.urllib.request, "urlopen", urlopen)
        with pytest.raises(SourceUnavailable):
            github._request("GET", "https://api.github.com/x", "ghs_inst")
        assert seen[0].unredirected_hdrs["Authorization"] == "Bearer ghs_inst"
        assert "Authorization" not in seen[0].headers


def pr(n, state="OPEN", files=("workloads/a/unit.json",)):
    return {"number": n, "title": f"pr {n}", "state": state, "url": f"https://github.com/x/pull/{n}",
            "mergedAt": None, "author": {"login": "someone"}, "files": {"nodes": [{"path": f} for f in files]}}


def graphql(pages):
    def answer(body):
        i = 0 if body["variables"]["after"] is None else int(body["variables"]["after"])
        return 200, {"data": {"repository": {"pullRequests": {
            "pageInfo": {"hasNextPage": i + 1 < len(pages), "endCursor": str(i + 1)}, "nodes": pages[i]}}}}
    return answer


def sources(routes, tmp_path, **kw):
    fake = FakeGitHub({**token_route(), **routes})
    app = github.GitHubApp(SETTINGS, request=fake)
    return github.GitHubAppSources(tmp_path, app, request=fake, **kw), fake


class TestSources:
    def test_pull_requests_have_the_gh_shape(self, tmp_path):
        s, _ = sources({("POST", "/graphql"): graphql([[pr(2), pr(1, "MERGED")]])}, tmp_path)
        assert s.pull_requests() == [
            {"number": 2, "title": "pr 2", "state": "OPEN", "url": "https://github.com/x/pull/2", "mergedAt": None,
             "files": [{"path": "workloads/a/unit.json"}]},
            {"number": 1, "title": "pr 1", "state": "MERGED", "url": "https://github.com/x/pull/1", "mergedAt": None,
             "files": [{"path": "workloads/a/unit.json"}]},
        ]

    def test_pages_up_to_the_limit(self, tmp_path):
        page = lambda start: [pr(n) for n in range(start, start + 100)]
        s, fake = sources({("POST", "/graphql"): graphql([page(0), page(100), page(200)])}, tmp_path)
        assert len(s.pull_requests()) == 200
        assert sum(1 for c in fake.calls if c[1].endswith("/graphql")) == 2

    def test_graphql_errors(self, tmp_path):
        s, _ = sources({("POST", "/graphql"): (200, {"errors": [{"message": "nope"}]})}, tmp_path)
        with pytest.raises(SourceUnavailable):
            s.pull_requests()

    def test_deploy_runs_have_the_gh_shape(self, tmp_path):
        run = {"id": 9, "head_sha": "abc", "status": "completed", "conclusion": "success",
               "created_at": "2026-11-09T00:00:00Z", "html_url": "https://github.com/x/actions/runs/9"}
        s, fake = sources({("GET", "/runs?branch=main&per_page=20"): (200, {"workflow_runs": [run]})}, tmp_path)
        assert list(s.deploy_runs()) == [{"databaseId": 9, "headSha": "abc", "status": "completed",
                                          "conclusion": "success", "createdAt": "2026-11-09T00:00:00Z",
                                          "url": "https://github.com/x/actions/runs/9"}]
        assert "/actions/workflows/deploy-units.yml/runs" in fake.calls[-1][1]

    def test_deploy_plan_from_the_artifact(self, tmp_path):
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w") as z:
            z.writestr("deploy-plan.json", json.dumps({"waves": []}))
        s, _ = sources({
            ("GET", "/actions/runs/9/artifacts?name=deploy-plan"):
                (200, {"artifacts": [{"expired": False, "archive_download_url": "https://api.github.com/zip/9"}]}),
            ("GET", "/zip/9"): (200, buf.getvalue()),
        }, tmp_path)
        assert s.deploy_plan(9) == {"waves": []}

    def test_expired_artifact(self, tmp_path):
        s, _ = sources({("GET", "/artifacts?name=deploy-plan"): (200, {"artifacts": [{"expired": True}]})}, tmp_path)
        assert s.deploy_plan(9) is None

    def test_run_jobs(self, tmp_path):
        jobs = {"jobs": [{"name": "plan", "conclusion": "success"}, {"name": "deploy", "conclusion": None}]}
        s, _ = sources({("GET", "/actions/runs/9/jobs?per_page=100"): (200, jobs)}, tmp_path)
        assert s.run_jobs(9) == {"plan": "success", "deploy": None}

    def test_api_failure_is_source_unavailable(self, tmp_path):
        s, _ = sources({}, tmp_path)
        with pytest.raises(SourceUnavailable):
            s.run_jobs(9)

    def test_local_uses_gh(self, tmp_path, monkeypatch):
        monkeypatch.setattr(github, "_app", None)
        assert type(github.sources(tmp_path)) is GhSources


def git(cwd, *args):
    return subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True, text=True).stdout.strip()


@pytest.fixture
def origin(tmp_path):
    """A throwaway 'pike-platform' with a main branch."""
    src = tmp_path / "origin"
    src.mkdir()
    git(src, "init", "-q", "-b", "main")
    git(src, "config", "user.email", "t@example.com")
    git(src, "config", "user.name", "t")
    (src / "domains").mkdir()
    (src / "domains/a.json").write_text("{}")
    git(src, "add", "-A")
    git(src, "commit", "-q", "-m", "one")
    return src


def commit(src, name):
    (src / name).write_text(name)
    git(src, "add", "-A")
    git(src, "commit", "-q", "-m", name)
    return git(src, "rev-parse", "HEAD")


class TestMirror:
    def mirror(self, tmp_path, origin, **kw):
        return github.RepoMirror(tmp_path / "mirror", lambda: "ghs_secret_token", url=f"file://{origin}", **kw)

    def test_first_refresh_serves_main(self, tmp_path, origin):
        m = self.mirror(tmp_path, origin)
        assert m.refresh() is True
        assert (m.current / "domains/a.json").is_file()
        assert m.commit == git(origin, "rev-parse", "HEAD")
        source = data_source(m.current)
        assert source["available"] and source["commit"] == source["main"] == m.commit and source["matchesMain"]
        assert GhSources(m.current).on_main("domains/a.json") and not GhSources(m.current).on_main("nope.json")

    def test_refresh_switches_only_when_main_moves(self, tmp_path, origin):
        refreshed = []
        m = self.mirror(tmp_path, origin, on_refresh=lambda: refreshed.append(1))
        m.refresh()
        assert m.refresh() is False and len(refreshed) == 1
        sha = commit(origin, "b.txt")
        assert m.refresh() is True and m.commit == sha and (m.current / "b.txt").is_file()
        assert len(refreshed) == 2

    def test_keeps_two_checkouts(self, tmp_path, origin):
        m = self.mirror(tmp_path, origin)
        m.refresh()
        for name in ("b", "c", "d"):
            commit(origin, name)
            m.refresh()
        assert len(list((m.dir / "trees").iterdir())) == 2

    def test_token_never_lands_in_git_config(self, tmp_path, origin):
        m = self.mirror(tmp_path, origin)
        m.refresh()
        assert "ghs_secret_token" not in (m.base / ".git/config").read_text()
        assert "extraheader" not in (m.base / ".git/config").read_text()

    def test_status_and_failure(self, tmp_path, origin):
        now = [100.0]
        m = self.mirror(tmp_path, origin, clock=lambda: now[0])
        assert m.status() == {"dataCommit": None, "dataAgeSeconds": None, "dataError": None}
        m.refresh()
        now[0] = 160.0
        assert m.status()["dataAgeSeconds"] == 60
        m.url = f"file://{tmp_path}/missing"
        git(m.base, "remote", "set-url", "origin", m.url)
        with pytest.raises(SourceUnavailable):
            m.refresh()
