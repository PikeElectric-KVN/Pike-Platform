#!/usr/bin/env bash
# pike-platform :: golden-paths/github-repo-request/resolve-archetype.sh
#
# Resolves a "new service" request's archetype (BACKLOG.md S19.2) to
# the real template-repo name github-repo-request-fulfillment.yml's
# "Create repository from approved template" step passes to
# `gh repo create --template`. Extracted into its own script, not
# inlined in the workflow, so it's independently testable — same
# pattern as golden-paths/app-identity-request/resolve-request.sh and
# golden-paths/database-request/resolve-request.sh.
#
# Deliberately backward-compatible with E15's original, plain
# repo-request flow: if ARCHETYPE is unset/empty, this prints nothing
# and exits 0 — the caller falls back to whatever raw `template` value
# the request already supplied, exactly as it did before this existed.
# A "new service" request is anything that sets ARCHETYPE; a plain
# repo request is anything that doesn't.
#
# Usage: ARCHETYPE=api-service ORG=my-org ./resolve-archetype.sh
# ARCHETYPE is a template name: api-service, worker, static-frontend,
# api-service-python or worker-python (golden-paths/new-service/templates/).
# Prints the resolved "org/repo" template on stdout, or nothing if
# ARCHETYPE is unset. Exits non-zero with a message on stderr for an
# unrecognized archetype — never guesses.

set -euo pipefail

ARCHETYPE="${ARCHETYPE:-}"
ORG="${ORG:?ORG must be set — the org the template repos live in}"

if [[ -z "$ARCHETYPE" ]]; then
  exit 0
fi

case "$ARCHETYPE" in
  api-service)
    echo "$ORG/pike-new-service-api-service"
    ;;
  worker)
    echo "$ORG/pike-new-service-worker"
    ;;
  static-frontend)
    echo "$ORG/pike-new-service-static-frontend"
    ;;
  # The same two archetypes in Python (Tier 1: Python or Node.js). Each is
  # its own template repo; the app deploys with the same build-deploy
  # workflow as its Node.js counterpart, so its workload request's
  # component archetype stays api-service or worker.
  api-service-python)
    echo "$ORG/pike-new-service-api-service-python"
    ;;
  worker-python)
    echo "$ORG/pike-new-service-worker-python"
    ;;
  *)
    echo "::error::Unrecognized archetype '$ARCHETYPE' — expected api-service, worker, static-frontend, api-service-python or worker-python. See golden-paths/new-service/SPEC.md." >&2
    exit 1
    ;;
esac
