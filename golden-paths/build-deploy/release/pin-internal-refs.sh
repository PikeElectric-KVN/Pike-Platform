#!/usr/bin/env bash
# pike-platform :: golden-paths/build-deploy/release/pin-internal-refs.sh
#
# Rewrites every `uses: PikeElectric/pike-platform/.github/{actions,workflows}/...@<ref>`
# in the workflows and composite actions under <root>/.github/ to
# @<version>, so a tagged workflow runs the actions from its own tag
# (see release.sh). Only `uses:` lines change; comments that show
# callers how to pin @v2 are left alone.
#
# --check makes no changes. It fails, listing each line, when:
#   - an internal `uses:` points anywhere but @<version>;
#   - a released workflow (build-deploy-*.yml, containerize-service-scan.yml)
#     or a composite action uses `./...`. Inside a workflow an app repo
#     calls, `./` resolves against the app's workspace, not pike-platform
#     (experiment 0002).
#
# Usage:
#   pin-internal-refs.sh vX.Y.Z [root]
#   pin-internal-refs.sh --check vX.Y.Z [root]

set -euo pipefail

check=false
if [ "${1:-}" = "--check" ]; then check=true; shift; fi
version="${1:?usage: pin-internal-refs.sh [--check] vX.Y.Z [root]}"
root="${2:-.}"

files=()
while IFS= read -r f; do files+=("$f"); done < <(
  find "$root/.github/workflows" "$root/.github/actions" -type f \( -name '*.yml' -o -name '*.yaml' \) 2>/dev/null | sort
)
[ "${#files[@]}" -gt 0 ] || exit 0

internal='^[[:space:]]*(-[[:space:]]*)?uses:[[:space:]]*["'\'']?PikeElectric/pike-platform/\.github/(actions|workflows)/'

if ! $check; then
  VERSION="$version" perl -pi -e \
    's{^(\s*(?:-\s*)?uses:\s*["\x27]?PikeElectric/pike-platform/\.github/(?:actions|workflows)/[^\s@"\x27#]+)@[^\s"\x27#]+}{$1\@$ENV{VERSION}}i' \
    "${files[@]}"
  exit 0
fi

problems=0
for f in "${files[@]}"; do
  while IFS= read -r hit; do
    echo "::error file=$f::not pinned to $version: $hit"; problems=$((problems + 1))
  done < <(grep -inE "$internal" "$f" | grep -vE "@${version//./\\.}[\"']?([[:space:]]|#|\$)" || true)

  case "$f" in
    */.github/actions/*|*/build-deploy-*.yml|*/containerize-service-scan.yml)
      while IFS= read -r hit; do
        echo "::error file=$f::local action ref (use PikeElectric/pike-platform/.github/actions/<name>@<ref>): $hit"; problems=$((problems + 1))
      done < <(grep -nE '^[[:space:]]*(-[[:space:]]*)?uses:[[:space:]]*["'\'']?\./' "$f" || true)
      ;;
  esac
done
[ "$problems" -eq 0 ] || { echo "$problems problem(s) with internal refs" >&2; exit 1; }
