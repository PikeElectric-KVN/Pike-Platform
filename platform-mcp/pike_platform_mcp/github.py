"""Hosted GitHub reads (P5-3b, docs/plans/p5-hosted-platform-mcp.md §6.2-6.3, D4).

Locally, request_status runs gh and git as the person, against their checkout.
Hosted, there's no person's login and no checkout. Both come from one
read-only GitHub App ("pike-platform reader": Contents, Pull requests,
Actions and Metadata read), installed on pike-platform only:

  GitHubApp           installation tokens, minted from the App's key, asked
                      for read permissions on pike-platform only, cached
                      until five minutes before they expire
  GitHubAppSources    status.Sources over the GitHub API (GraphQL for PRs
                      with their files, REST for runs, jobs and artifacts);
                      on_main reads the mirror's origin/main, as GhSources does
  RepoMirror          the data: a shallow clone of main, refreshed every few
                      minutes into a new worktree, then switched to with one
                      atomic symlink swap, so a call never sees half a refresh

Rules stay pinned by the image (rulesVersion); data is read from main.
start(), from hosted.serve, wires it all up when PIKE_MCP_GITHUB_APP_ID is set.
Tokens never reach argv, logs or the clone's config: git gets its auth header
through GIT_CONFIG_* environment variables.
"""

from __future__ import annotations

import base64
import io
import json
import logging
import os
import shutil
import subprocess
import threading
import time
import urllib.error
import urllib.request
import zipfile
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path
from typing import Any, Callable, Iterable

import jwt

from pike_request_engine.status import REPO, GhSources, SourceUnavailable

API = "https://api.github.com"
PERMISSIONS = {"contents": "read", "pull_requests": "read", "actions": "read", "metadata": "read"}
TIMEOUT = 30
log = logging.getLogger("platform_mcp.github")


@dataclass(frozen=True)
class GitHubSettings:
    app_id: str
    installation_id: str
    private_key: str
    repo_dir: Path = Path("/tmp/pike-platform")
    refresh_seconds: int = 300

    @classmethod
    def from_env(cls, env: dict[str, str] | None = None) -> "GitHubSettings | None":
        """None when unset (local: gh and the checkout). Some but not all is an error."""
        env = os.environ if env is None else env
        keys = ("PIKE_MCP_GITHUB_APP_ID", "PIKE_MCP_GITHUB_INSTALLATION_ID", "PIKE_MCP_GITHUB_APP_KEY")
        values = [env.get(k, "").strip() for k in keys]
        if not any(values):
            return None
        missing = [k for k, v in zip(keys, values) if not v]
        if missing:
            raise ValueError(f"GitHub App reads are half configured: set {', '.join(missing)}.")
        return cls(*values, repo_dir=Path(env.get("PIKE_MCP_REPO_DIR", "/tmp/pike-platform")),
                   refresh_seconds=int(env.get("PIKE_MCP_REFRESH_SECONDS", "300")))


def _request(method: str, url: str, token: str | None = None, body: dict | None = None,
             auth_scheme: str = "Bearer") -> tuple[int, bytes]:
    request = urllib.request.Request(url, method=method, data=json.dumps(body).encode() if body is not None else None)
    request.add_header("Accept", "application/vnd.github+json")
    request.add_header("X-GitHub-Api-Version", "2022-11-28")
    if body is not None:
        request.add_header("Content-Type", "application/json")
    if token:
        # Unredirected: artifact downloads redirect to blob storage, which
        # must not receive the GitHub token.
        request.add_unredirected_header("Authorization", f"{auth_scheme} {token}")
    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
            return response.status, response.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()
    except urllib.error.URLError as e:
        raise SourceUnavailable(f"GitHub unreachable: {e.reason}") from None


class GitHubApp:
    """Read-only installation tokens for pike-platform."""

    def __init__(self, settings: GitHubSettings, request: Callable[..., tuple[int, bytes]] = _request,
                 clock: Callable[[], float] = time.time):
        self.settings, self.request, self.clock = settings, request, clock
        self._token: str | None = None
        self._expires = 0.0
        self._lock = threading.Lock()

    def _app_jwt(self) -> str:
        now = int(self.clock())
        return jwt.encode({"iat": now - 60, "exp": now + 540, "iss": self.settings.app_id},
                          self.settings.private_key, algorithm="RS256")

    def token(self) -> str:
        with self._lock:
            if self._token and self.clock() < self._expires - 300:
                return self._token
            status, body = self.request(
                "POST", f"{API}/app/installations/{self.settings.installation_id}/access_tokens", self._app_jwt(),
                {"repositories": [REPO.split("/")[1]], "permissions": PERMISSIONS})
            if status != 201:
                raise SourceUnavailable(f"GitHub App token request failed ({status})")
            data = json.loads(body)
            self._token = data["token"]
            self._expires = datetime.fromisoformat(data["expires_at"].replace("Z", "+00:00")).timestamp()
            return self._token


PRS_QUERY = """query($owner: String!, $name: String!, $after: String) {
  repository(owner: $owner, name: $name) {
    pullRequests(first: 100, after: $after, orderBy: {field: CREATED_AT, direction: DESC}) {
      pageInfo { hasNextPage endCursor }
      nodes { number title state url mergedAt files(first: 100) { nodes { path } } }
    }
  }
}"""


class GitHubAppSources(GhSources):
    """status.Sources through the GitHub App; on_main from the mirror (GhSources)."""

    def __init__(self, root: Path | str, app: GitHubApp, request: Callable[..., tuple[int, bytes]] = _request,
                 **kwargs: Any):
        super().__init__(root, **kwargs)
        self.app, self.request = app, request

    def _get(self, path: str) -> Any:
        status, body = self.request("GET", f"{API}/repos/{self.repo}/{path}", self.app.token())
        if status != 200:
            raise SourceUnavailable(f"GitHub API {path.split('?')[0]} returned {status}")
        return json.loads(body)

    def pull_requests(self) -> list[dict]:
        owner, name = self.repo.split("/")
        prs: list[dict] = []
        after = None
        while len(prs) < self.pr_limit:
            status, body = self.request("POST", f"{API}/graphql", self.app.token(),
                                        {"query": PRS_QUERY, "variables": {"owner": owner, "name": name, "after": after}})
            data = json.loads(body) if status == 200 else {}
            if status != 200 or data.get("errors"):
                raise SourceUnavailable(f"GitHub GraphQL pull request list failed ({status})")
            page = data["data"]["repository"]["pullRequests"]
            prs += [{**{k: n[k] for k in ("number", "title", "state", "url", "mergedAt")},
                     "files": [{"path": f["path"]} for f in (n.get("files") or {}).get("nodes") or []]}
                    for n in page["nodes"]]
            if not page["pageInfo"]["hasNextPage"]:
                break
            after = page["pageInfo"]["endCursor"]
        return prs[: self.pr_limit]

    def deploy_runs(self) -> Iterable[dict]:
        runs = self._get(f"actions/workflows/deploy-units.yml/runs?branch=main&per_page={self.run_limit}")
        for r in runs.get("workflow_runs", []):
            yield {"databaseId": r["id"], "headSha": r.get("head_sha"), "status": r.get("status"),
                   "conclusion": r.get("conclusion"), "createdAt": r.get("created_at"), "url": r.get("html_url")}

    def deploy_plan(self, run_id: int) -> dict | None:
        artifacts = self._get(f"actions/runs/{run_id}/artifacts?name=deploy-plan").get("artifacts", [])
        live = [a for a in artifacts if not a.get("expired")]
        if not live:
            return None
        status, body = self.request("GET", live[0]["archive_download_url"], self.app.token())
        if status != 200:
            return None
        try:
            with zipfile.ZipFile(io.BytesIO(body)) as z:
                return json.loads(z.read("deploy-plan.json"))
        except (zipfile.BadZipFile, KeyError, ValueError):
            return None

    def run_jobs(self, run_id: int) -> dict[str, str | None]:
        jobs = self._get(f"actions/runs/{run_id}/jobs?per_page=100").get("jobs", [])
        return {j["name"]: j.get("conclusion") or None for j in jobs}


def _git_env(token: str) -> dict[str, str]:
    basic = base64.b64encode(f"x-access-token:{token}".encode()).decode()
    return {**os.environ, "GIT_TERMINAL_PROMPT": "0", "GIT_CONFIG_COUNT": "1",
            "GIT_CONFIG_KEY_0": "http.https://github.com/.extraheader",
            "GIT_CONFIG_VALUE_0": f"AUTHORIZATION: basic {basic}"}


class RepoMirror:
    """A shallow clone of main, served from <repo_dir>/current (a symlink)."""

    KEEP = 2  # the live worktree and the one before it, for calls still reading it

    def __init__(self, repo_dir: Path, token: Callable[[], str], url: str = f"https://github.com/{REPO}.git",
                 on_refresh: Callable[[], None] | None = None, clock: Callable[[], float] = time.time):
        self.dir, self.token, self.url = Path(repo_dir), token, url
        self.on_refresh, self.clock = on_refresh, clock
        self.base, self.current = self.dir / "base", self.dir / "current"
        self.commit: str | None = None
        self.refreshed_at: float | None = None
        self.error: str | None = None

    def _git(self, *args: str, cwd: Path | None = None) -> str:
        result = subprocess.run(["git", *args], cwd=cwd or self.base, env=_git_env(self.token()),
                                capture_output=True, text=True, timeout=300)
        if result.returncode:
            raise SourceUnavailable(f"git {args[0]} failed: {result.stderr.strip()[-200:]}")
        return result.stdout.strip()

    def refresh(self) -> bool:
        """Fetch main; if it moved, check it out and switch to it. True if switched."""
        if not (self.base / ".git").exists() and not (self.base / "HEAD").exists():
            self.dir.mkdir(parents=True, exist_ok=True)
            self._git("clone", "--depth", "1", "--no-checkout", "--branch", "main", self.url, str(self.base),
                      cwd=self.dir)
        self._git("fetch", "--depth", "1", "origin", "+refs/heads/main:refs/remotes/origin/main")
        sha = self._git("rev-parse", "refs/remotes/origin/main")
        self.refreshed_at, self.error = self.clock(), None
        if sha == self.commit and self.current.exists():
            return False
        tree = self.dir / "trees" / sha
        if not tree.exists():
            self._git("worktree", "add", "--detach", str(tree), sha)
        link = self.dir / f".current-{sha[:12]}"
        if link.is_symlink():
            link.unlink()
        link.symlink_to(tree)
        os.replace(link, self.current)  # atomic switch
        self.commit = sha
        self._prune()
        if self.on_refresh:
            self.on_refresh()
        return True

    def _prune(self) -> None:
        trees = sorted((p for p in (self.dir / "trees").iterdir() if p.is_dir()), key=lambda p: p.stat().st_mtime)
        for old in trees[: -self.KEEP]:
            self._git("worktree", "remove", "--force", str(old))
            shutil.rmtree(old, ignore_errors=True)

    def status(self) -> dict[str, Any]:
        age = None if self.refreshed_at is None else round(self.clock() - self.refreshed_at)
        return {"dataCommit": self.commit, "dataAgeSeconds": age, "dataError": self.error}

    def run(self, interval: int, stop: threading.Event) -> None:
        while not stop.wait(interval):
            try:
                self.refresh()
            except (SourceUnavailable, OSError, subprocess.TimeoutExpired) as e:
                self.error = str(e)
                log.warning("repo refresh failed: %s", e)


_app: GitHubApp | None = None
_mirror: RepoMirror | None = None


def sources(root: Path | str) -> GhSources:
    """request_status's Sources: the GitHub App's when hosted, else gh."""
    return GitHubAppSources(root, _app) if _app else GhSources(root)


def mirror_status() -> dict[str, Any] | None:
    return _mirror.status() if _mirror else None


def start(settings: GitHubSettings | None, on_refresh: Callable[[], None] | None = None) -> None:
    """Hosted start-up: first clone (blocking, so readiness waits for data),
    point PIKE_PLATFORM_REPO at it, then refresh in the background."""
    global _app, _mirror
    if settings is None:
        return
    _app = GitHubApp(settings)
    _mirror = RepoMirror(settings.repo_dir, _app.token, on_refresh=on_refresh)
    _mirror.refresh()
    os.environ["PIKE_PLATFORM_REPO"] = str(_mirror.current)
    threading.Thread(target=_mirror.run, args=(settings.refresh_seconds, threading.Event()), daemon=True,
                     name="repo-mirror").start()
