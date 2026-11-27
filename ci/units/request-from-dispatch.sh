#!/usr/bin/env bash
# pike-platform :: ci/units/request-from-dispatch.sh
#
# G8 (2026-11-09): checks a workload request sent by ops-request-assistant
# through the requests GitHub App (repository_dispatch "workload-request",
# .github/workflows/workload-request-pr.yml) and writes it to
# workload-requests/<domain>/<workload>.json. The rest of the workflow
# resolves its IDs, renders its units and opens the PR.
#
# Everything here comes from the dispatch payload, so it's untrusted input.
# It arrives only through env, never interpolated into a script, and it only
# ever becomes one new request file. It's refused unless:
#   - DOMAIN names an existing domains/<domain>.json;
#   - WORKLOAD matches the request schema's workload pattern and equals the
#     request's own "workload";
#   - REQUEST is a JSON object with no githubRepoId, no
#     secretsOfficers[].objectId and no developers.objectId: IDs are looked up by --resolve in the
#     workflow, never supplied by the caller;
#   - there's no request for that workload in the domain yet (a change to
#     an existing request is a normal PR, not this path);
#   - REQUESTED_BY looks like an email address (the requester's Entra UPN,
#     as the assistant's sign-in gives it) and REQUEST_ID is a short token.
# The request's schema and rules are checked afterwards by the request
# engine, when the workflow renders it.
#
# Usage: DOMAIN=... WORKLOAD=... REQUEST='{...}' REQUESTED_BY=... REQUEST_ID=... \
#          request-from-dispatch.sh [--root <repo>] [--dry-run]
# Stdout: JSON {path, branch, domain, workload, githubRepo, requestedBy, requestId}.
# Exit: 0 written (or would be, with --dry-run), 1 refused.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DRY_RUN=false
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

fail() { echo "::error::$1" >&2; exit 1; }

DOMAIN="${DOMAIN:-}" WORKLOAD="${WORKLOAD:-}" REQUEST="${REQUEST:-}"
REQUESTED_BY="${REQUESTED_BY:-}" REQUEST_ID="${REQUEST_ID:-}"

[[ "$DOMAIN" =~ ^[a-z][a-z0-9-]{0,62}$ ]] || fail "domain '$DOMAIN' isn't a domain name."
[ -f "$ROOT/domains/$DOMAIN.json" ] || fail "No domain topology at domains/$DOMAIN.json."
# The pattern in workload-requests/request.schema.json.
[[ "$WORKLOAD" =~ ^[a-z][a-z0-9-]{1,22}[a-z0-9]$ ]] || fail "workload '$WORKLOAD' doesn't match the request schema's workload pattern."
[[ "$REQUESTED_BY" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]] || fail "requestedBy must be the requester's sign-in (an email address)."
[[ "$REQUEST_ID" =~ ^[A-Za-z0-9._:-]{1,64}$ ]] || fail "requestId must be 1-64 letters, digits or ._:-"

jq -e 'type == "object"' >/dev/null 2>&1 <<<"$REQUEST" || fail "request isn't a JSON object."
[ "$(jq -r '.workload // ""' <<<"$REQUEST")" = "$WORKLOAD" ] || fail "request.workload doesn't match workload '$WORKLOAD'."
jq -e 'has("githubRepoId") | not' >/dev/null <<<"$REQUEST" \
  || fail "request sets githubRepoId; IDs are resolved by the workflow, never supplied."
jq -e '[.secretsOfficers[]? | has("objectId")] | any | not' >/dev/null <<<"$REQUEST" \
  || fail "request sets a secretsOfficers objectId; IDs are resolved by the workflow, never supplied."
jq -e '(.developers | type) != "object" or (.developers | has("objectId") | not)' >/dev/null <<<"$REQUEST" \
  || fail "request sets a developers objectId; IDs are resolved by the workflow, never supplied."
REPO=$(jq -r '.githubRepo // ""' <<<"$REQUEST")
[[ "$REPO" =~ ^[A-Za-z0-9._-]+$ ]] || fail "request.githubRepo is missing or isn't a repo name."

REL="workload-requests/$DOMAIN/$WORKLOAD.json"
[ -e "$ROOT/$REL" ] && fail "$REL already exists; change an existing request through a normal PR."

if [ "$DRY_RUN" = false ]; then
  mkdir -p "$ROOT/workload-requests/$DOMAIN"
  jq . <<<"$REQUEST" > "$ROOT/$REL"
fi

jq -n --arg path "$REL" --arg domain "$DOMAIN" --arg workload "$WORKLOAD" --arg repo "$REPO" \
  --arg by "$REQUESTED_BY" --arg id "$REQUEST_ID" \
  '{path: $path, branch: "request/\($domain)/\($workload)", domain: $domain, workload: $workload,
    githubRepo: $repo, requestedBy: $by, requestId: $id}'
