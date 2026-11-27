#!/usr/bin/env python3
"""pike-platform :: golden-paths/containerize-service/check-base-image-majors.py

Checks whether a stack has a released version newer than the "Latest"
one golden-paths/containerize-service/base-images.md approves, for each
curated stack. Prints one "NEW_MAJOR <stack> <current> -> <latest>" line
per stack that has drifted; prints nothing for a stack that's current.
Never modifies anything itself -- adopting a new version (it becomes
Latest, the old Latest becomes Recommended) is a deliberate AGENTS.md §5
decision, not something this script should act on alone.

Each stack's "released" test is hand-specified below, not auto-detected:

- .NET needs a GA check, not just "does a bare X.0 tag exist": MCR
  floats a bare "11.0" tag on .NET 11's RC builds months before GA
  (confirmed live 2026-10-21 and again 2026-10-29). A major is released
  once a dash-free patch tag like "11.0.100" exists alongside it.
- Node.js counts only LTS lines (even majors), and only once the
  Node.js Release WG schedule says LTS has started -- a new even major
  is "Current", not LTS, for its first six months.
- Python counts a minor once Docker's official image publishes the
  final "3.N-slim" tag (release candidates are tagged "3.N-rc-slim").

Add a stack here only alongside the same entry in base-images.md, with
the same verify-against-the-registry discipline.

--fixtures <file.json> replaces every network call with canned data, so
the logic is testable offline (containerize-service.tests.ps1).
"""
import datetime
import json
import re
import subprocess
import sys

# The "Latest" version base-images.md approves for each stack. .NET 11 is
# listed there as pending GA, so 10 is still the latest approved.
APPROVED_LATEST = {"dotnet": 10, "node": 26, "python": "3.15"}


class Sources:
    """Where version facts come from: the network, or a fixtures file."""

    def __init__(self, fixtures: dict | None = None):
        self.fixtures = fixtures

    def _curl(self, url: str) -> str:
        # Shells out to curl rather than urllib: on a Pike-managed laptop
        # behind Netskope's TLS-inspecting proxy, Python's own cert store
        # doesn't trust Netskope's intercepting CA (same root cause as
        # GAPS.md #37/#39's az-CLI findings) -- curl does, both locally and
        # on an unfiltered CI runner.
        result = subprocess.run(["curl", "-s", "--fail", url], capture_output=True, text=True, timeout=30, check=True)
        return result.stdout

    def mcr_tags(self, repo: str) -> list[str]:
        if self.fixtures is not None:
            return self.fixtures["mcr"][repo]
        return json.loads(self._curl(f"https://mcr.microsoft.com/v2/{repo}/tags/list")).get("tags", [])

    def docker_tag_exists(self, repo: str, tag: str) -> bool:
        if self.fixtures is not None:
            return tag in self.fixtures["docker"][repo]
        try:
            self._curl(f"https://hub.docker.com/v2/repositories/library/{repo}/tags/{tag}")
            return True
        except subprocess.CalledProcessError:
            return False

    def node_schedule(self) -> dict:
        if self.fixtures is not None:
            return self.fixtures["nodeSchedule"]
        return json.loads(self._curl("https://raw.githubusercontent.com/nodejs/Release/main/schedule.json"))

    def today(self) -> datetime.date:
        if self.fixtures is not None:
            return datetime.date.fromisoformat(self.fixtures["today"])
        return datetime.date.today()


def latest_dotnet_major(src: Sources, current: int) -> int | None:
    tags = src.mcr_tags("dotnet/sdk")
    bare_majors = {int(m.group(1)) for t in tags if (m := re.match(r"^(\d+)\.0$", t))}
    ga_majors = {int(m.group(1)) for t in tags if (m := re.match(r"^(\d+)\.0\.\d+$", t))}
    candidates = [m for m in bare_majors if m in ga_majors and m > current]
    return max(candidates) if candidates else None


def latest_node_lts(src: Sources, current: int) -> int | None:
    today = src.today()
    lts = []
    for line, dates in src.node_schedule().items():
        m = re.match(r"^v(\d+)$", line)
        if not m or "lts" not in dates:
            continue
        major = int(m.group(1))
        if major > current and datetime.date.fromisoformat(dates["lts"]) <= today and src.docker_tag_exists("node", f"{major}-slim"):
            lts.append(major)
    return max(lts) if lts else None


def latest_python_minor(src: Sources, current: str) -> str | None:
    minor = int(current.split(".")[1])
    newest = None
    # Python ships one minor a year; probe forward until one isn't published.
    while src.docker_tag_exists("python", f"3.{minor + 1}-slim"):
        minor += 1
        newest = f"3.{minor}"
    return newest


def main(argv: list[str]) -> int:
    fixtures = None
    if len(argv) == 2 and argv[0] == "--fixtures":
        with open(argv[1]) as f:
            fixtures = json.load(f)
    elif argv:
        print("usage: check-base-image-majors.py [--fixtures <file.json>]", file=sys.stderr)
        return 2
    src = Sources(fixtures)
    checks = [
        ("dotnet", lambda: latest_dotnet_major(src, APPROVED_LATEST["dotnet"])),
        ("node", lambda: latest_node_lts(src, APPROVED_LATEST["node"])),
        ("python", lambda: latest_python_minor(src, APPROVED_LATEST["python"])),
    ]
    for name, check in checks:
        try:
            latest = check()
        except Exception as exc:
            print(f"WARN: {name}: check failed ({exc}) -- check manually", file=sys.stderr)
            continue
        if latest is not None:
            print(f"NEW_MAJOR {name} {APPROVED_LATEST[name]} -> {latest}")
    return 0  # informational only -- never fail CI on drift, see module docstring


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
