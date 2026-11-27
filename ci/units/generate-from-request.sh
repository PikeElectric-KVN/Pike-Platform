#!/usr/bin/env bash
# pike-platform :: ci/units/generate-from-request.sh
#
# ADR-0012: expands a workload request (workload-requests/<domain>/<workload>.json)
# into one deployment unit per environment, using the domain's topology
# (domains/<domain>.json). The units are ordinary ADR-0007 units:
# workloads/<domain>/<stage>/rg-<workload>-<env>/{unit.json,main.bicepparam}
# using modules/app-platform-stack. A request with a database or storage
# also gets a generated main.bicep there, deploying modules/app-database
# and/or modules/storage-account/containers.bicep beside the stack, and its
# main.bicepparam uses that. They're committed, previewed by the
# what-if gate and deployed by deploy-units exactly like hand-written ones.
# The request is the interface; the units are its output.
#
# This is a thin wrapper. The work is done by the request engine,
# platform-mcp/pike_request_engine (implementation plan F2), which the MCP
# server will share. Needs uv (https://docs.astral.sh/uv/).
#
# For a non-prod unit in a domain whose topology has an "onboarding" block,
# it also writes the unit's grant instance
# (modules/iac-deploy-workloads-nonprod-rg-grant/instances/<unit>.bicepparam)
# and rewrites the generated block of ci/units/granted-nonprod-units.txt.
# For a prod unit in a tier with a "prodGrant" block, the same for
# deploy-prod.yml: modules/iac-deploy-workloads-prod-rg-grant/instances/<unit>.bicepparam
# and the generated block of ci/units/granted-prod-units.txt. Nothing applies
# a prod instance automatically: a cloud team lead applies it by hand.
# --check covers all of them.
#
# Generated main.bicepparam files start with a GENERATED header naming their
# request. The generator only ever writes a unit folder that's new or already
# generated; it refuses to overwrite a hand-written unit (converting an
# existing app is a deliberate step: remove its units in the same PR, and the
# what-if gate shows whether anything changes).
#
# Generation is pure: no network, no Azure. IDs a request needs (the GitHub
# repo ID, the secrets officers' Entra object IDs) are looked up once by
# --resolve, which writes them into the request, so CI can --check offline.
#
# Usage:
#   generate-from-request.sh <request.json>...  [--root <repo>] [--out <dir>]
#   generate-from-request.sh --all               [--root <repo>] [--out <dir>]
#   generate-from-request.sh --check             [--root <repo>]
#       Regenerates every request and fails if any generated unit is missing,
#       stale or hand-edited, or if a generated unit no longer has a request.
#   generate-from-request.sh --resolve <request.json>
#       Fills in githubRepoId (gh api) and secretsOfficers[].objectId and
#       developers.objectId (az ad) where missing, in place. Needs gh and az signed in.
#   generate-from-request.sh --capabilities [--write]
#       Checks every capability folder (capabilities/<name>/) against the
#       shared shape, and that workload-requests/request.schema.json and
#       database-request v1's catalog copy still match the folders. --write
#       rewrites the request schema from the folders first.
#   generate-from-request.sh --guard [--base <ref>]
#       The creation-only guard (G4): fails if, since <ref> (default
#       origin/main), a catalog, domain file or request changes a
#       creation-only setting of something that already exists.
# Stdout: JSON report. Exit: 0 ok, 1 error or check failed.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"

# The engine lives in this checkout even when --root points elsewhere (tests
# generate into throwaway roots). A later --root in "$@" wins.
exec uv run --quiet --locked --no-dev --project "$ROOT/platform-mcp" \
  python -m pike_request_engine --root "$ROOT" "$@"
