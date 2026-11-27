"""CLI for the request engine; ci/units/generate-from-request.sh runs this.

Usage:
  <request.json>...  [--root <repo>] [--out <dir>]
  --all              [--root <repo>] [--out <dir>]
  --check            [--root <repo>]
      Regenerates every request and fails if any generated unit is missing,
      stale or hand-edited, or if a generated unit no longer has a request.
  --resolve <request.json>
      Fills in githubRepoId (gh api) and secretsOfficers[].objectId and
      developers.objectId (az ad) where missing, in place. Needs gh and az signed in.
  --capabilities [--write]
      Checks every capability folder (capabilities/<name>/) against the
      shared shape, and that the files derived from them still match:
      workload-requests/request.schema.json and database-request v1's catalog
      copy. --write rewrites the request schema from the folders first.
  --guard [--base <ref>]
      The creation-only guard (G4): fails if, since <ref> (default
      origin/main), a catalog, domain file or request changes a creation-only
      setting of a profile, a shared instance or a request's own resource.
Stdout: JSON report. Exit: 0 ok, 1 error or check failed.
"""

from __future__ import annotations

import sys
from pathlib import Path

from . import Engine, LookupFailed, _dumps
from . import capabilities as _caps
from .tiers import SnapshotUnavailable


def _die(message: str) -> int:
    print(f"::error::{message}", file=sys.stderr)
    return 1


def main(argv: list[str]) -> int:
    root, out, base, mode, all_, write, requests = None, None, "origin/main", "generate", False, False, []
    args = iter(argv)
    for a in args:
        if a in ("--root", "--out", "--base"):
            value = next(args, "")
            if a == "--root":
                root = value
            elif a == "--base":
                base = value
            else:
                out = value
        elif a == "--all":
            all_ = True
        elif a == "--check":
            mode, all_ = "check", True
        elif a == "--resolve":
            mode = "resolve"
        elif a == "--capabilities":
            mode = "capabilities"
        elif a == "--guard":
            mode = "guard"
        elif a == "--write":
            write = True
        elif a.startswith("-"):
            return _die(f"Unknown argument: {a}")
        else:
            requests.append(a)
    if not root:
        return _die("--root is required (the wrapper script passes it).")
    engine = Engine(root)

    if mode == "capabilities":
        wrote = _caps.write_request_schema(engine.root, engine.capabilities) if write else False
        problems = engine.capability_problems()
        sys.stdout.write(_dumps({"mode": "capabilities", "capabilities": sorted(engine.capabilities), "wroteRequestSchema": wrote, "problems": problems, "ok": not problems}))
        for p in problems:
            print(f"::error::{p}", file=sys.stderr)
        return 0 if not problems else 1

    if mode == "guard":
        try:
            refused = engine.guard(base)
        except SnapshotUnavailable as e:
            return _die(f"Can't read {base}: {e}")
        sys.stdout.write(_dumps({"mode": "guard", "base": base, "refused": refused, "ok": not refused}))
        for r in refused:
            print(f"::error::{r}", file=sys.stderr)
        return 0 if not refused else 1

    if mode == "resolve":
        if len(requests) != 1:
            return _die("--resolve takes exactly one request file.")
        try:
            engine.resolve(requests[0])
        except LookupFailed as e:
            return _die(str(e))
        sys.stdout.write(_dumps({"resolved": requests[0]}))
        return 0

    paths = [Path(r) for r in requests]
    if all_:
        paths += engine.requests() + engine.jobs_requests()
    if not paths and not all_:
        return _die("Give a request file, --all or --check.")
    report = engine.check(paths) if mode == "check" else engine.generate(paths, out)
    sys.stdout.write(report.to_json())
    for p in report.problems:
        print(f"::error::{p}", file=sys.stderr)
    return 0 if report.ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
