#!/usr/bin/env bash
# pike-platform :: ai-dev-factory/service/test_ensure_platform_repo.sh
#
# Story A2: server.py no longer assumes it's physically checked out
# inside pike-platform -- it resolves CATALOG_FILE/RESOLVE_SCRIPT/
# SCHEMA_FILE against a pinned, versioned copy of pike-platform instead
# (ensure_platform_repo() in server.py), either by shallow-cloning a
# pinned tag or via the PLATFORM_REPO_LOCAL_PATH dev/test escape hatch.
#
# No pytest/unittest harness exists anywhere in this repo for this
# stdlib-only service (it's validated via docker-compose + curl per
# ai-dev-factory/README.md) -- this travels with the change in that
# same spirit: a real, re-runnable script exercising both resolution
# paths against a real local git repo, not a hand-wave.
#
# Run from anywhere: bash ai-dev-factory/service/test_ensure_platform_repo.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

FAKE_REMOTE="$WORK_DIR/fake-pike-platform-remote"
CACHE_DIR="$WORK_DIR/pike-platform-ref"

echo "=== Building a fake pike-platform remote (tagged v1) ==="
mkdir -p "$FAKE_REMOTE"
# Only golden-paths/ is needed -- that's the actual interface contract
# being resolved, not the rest of the repo.
cp -r "$SCRIPT_DIR/../../golden-paths" "$FAKE_REMOTE/golden-paths"
git -C "$FAKE_REMOTE" init -q
git -C "$FAKE_REMOTE" -c user.email=test@test.com -c user.name=test add -A
git -C "$FAKE_REMOTE" -c user.email=test@test.com -c user.name=test commit -q -m snapshot
git -C "$FAKE_REMOTE" tag v1

echo "=== Case 1: clone path (no PLATFORM_REPO_LOCAL_PATH) ==="
PLATFORM_REPO_URL="file://$FAKE_REMOTE" \
PLATFORM_REPO_REF=v1 \
PLATFORM_REPO_CACHE_DIR="$CACHE_DIR" \
python3 - "$SCRIPT_DIR" <<'PYEOF'
import sys
sys.path.insert(0, sys.argv[1])
import server

server.ensure_platform_repo()
assert server.CATALOG_FILE.exists(), f"CATALOG_FILE missing: {server.CATALOG_FILE}"
assert server.RESOLVE_SCRIPT.exists(), f"RESOLVE_SCRIPT missing: {server.RESOLVE_SCRIPT}"
assert server.SCHEMA_FILE.exists(), f"SCHEMA_FILE missing: {server.SCHEMA_FILE}"
print("clone path: OK --", server.PLATFORM_ROOT)

# Re-running must be safe (re-clone-on-every-startup design) -- not just
# importable, but actually callable twice without error.
server.ensure_platform_repo()
assert server.CATALOG_FILE.exists()
print("re-clone on second run: OK")
PYEOF

echo "=== Case 2: PLATFORM_REPO_LOCAL_PATH escape hatch ==="
PLATFORM_REPO_LOCAL_PATH="$FAKE_REMOTE" \
python3 - "$SCRIPT_DIR" <<'PYEOF'
import sys
sys.path.insert(0, sys.argv[1])
import server

server.ensure_platform_repo()
assert server.PLATFORM_ROOT == __import__("pathlib").Path(server.PLATFORM_REPO_LOCAL_PATH).resolve()
assert server.CATALOG_FILE.exists()
assert server.RESOLVE_SCRIPT.exists()
assert server.SCHEMA_FILE.exists()
print("local-path escape hatch: OK --", server.PLATFORM_ROOT)
PYEOF

echo "=== Case 3: PLATFORM_REPO_LOCAL_PATH pointing at a non-pike-platform dir fails loudly ==="
EMPTY_DIR="$WORK_DIR/not-pike-platform"
mkdir -p "$EMPTY_DIR"
if PLATFORM_REPO_LOCAL_PATH="$EMPTY_DIR" python3 - "$SCRIPT_DIR" <<'PYEOF'
import sys
sys.path.insert(0, sys.argv[1])
import server
server.ensure_platform_repo()
PYEOF
then
  echo "FAIL: expected ensure_platform_repo() to raise for a non-pike-platform PLATFORM_REPO_LOCAL_PATH"
  exit 1
else
  echo "invalid local path correctly rejected: OK"
fi

echo "=== All ensure_platform_repo() cases passed ==="
