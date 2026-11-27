#!/usr/bin/env bash
# pike-platform :: golden-paths/github-repo-request/new-app-repo.sh
#
# The checks and values for .github/workflows/repo-request.yml (new-app
# onboarding, O6; decision D4, 2026-11-06): a new app's repo, created from a
# Pike golden-path template by the repo-provisioning App, before its workload
# request is resolved and rendered (the request's units need the repo's
# numeric ID). No network: the workflow does the GitHub calls.
#
# Checks, all of which must pass:
#   - the repo name is a valid workload name (request.schema.json's
#     "workload" pattern), so the repo and its workload request match;
#   - it doesn't start with a reserved prefix (pike-platform, the template
#     repos' pike-new-service-, .github);
#   - if the domain's topology sets onboarding.repoNamePrefix, it starts
#     with that prefix;
#   - the domain has topology with an onboarding block (domains/<d>.json),
#     i.e. it can take a new app end to end;
#   - the archetype resolves to a template (resolve-archetype.sh);
#   - the owning team, owner and cost center are well formed.
#
# Prints JSON: {repository, template, values} where values are the template
# tokens for the app's dev environment (substitute-tokens.py's input).
#
# Usage: REPO_NAME=… DOMAIN=… ARCHETYPE=… OWNING_TEAM=… OWNER=… COST_CENTER=… ORG=…
#        new-app-repo.sh [--root <repo>]
# Exit: 0 ok, 1 a check failed (the reason on stderr as ::error::).

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
[ "${1:-}" = "--root" ] && ROOT="${2:?--root needs a path}"

die() { echo "::error::$*" >&2; exit 1; }

for v in REPO_NAME DOMAIN ARCHETYPE OWNING_TEAM OWNER COST_CENTER ORG; do
  [ -n "${!v:-}" ] || die "$v is required"
done

WORKLOAD_RE=$(jq -r '.properties.workload.pattern' "$ROOT/workload-requests/request.schema.json")
OWNER_RE=$(jq -r '.properties.owner.pattern' "$ROOT/workload-requests/request.schema.json")
COST_RE=$(jq -r '.properties.costCenter.pattern' "$ROOT/workload-requests/request.schema.json")

[[ "$REPO_NAME" =~ $WORKLOAD_RE ]] || die "Repo name '$REPO_NAME' isn't a valid workload name ($WORKLOAD_RE): the repo and its workload request share the name."
for reserved in pike-platform pike-new-service- .github; do
  [[ "$REPO_NAME" != "$reserved"* ]] || die "Repo name '$REPO_NAME' starts with the reserved prefix '$reserved'."
done
[[ "$OWNING_TEAM" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "Owning team '$OWNING_TEAM' isn't a GitHub team slug."
[[ "$OWNER" =~ $OWNER_RE ]] || die "Owner '$OWNER' doesn't match $OWNER_RE."
[[ "$COST_CENTER" =~ $COST_RE ]] || die "Cost center '$COST_CENTER' doesn't match $COST_RE."
[[ "$DOMAIN" =~ ^[a-z0-9][a-z0-9-]*[a-z0-9]$ ]] || die "Domain '$DOMAIN' isn't a domain name."

TOPOLOGY="$ROOT/domains/$DOMAIN.json"
[ -f "$TOPOLOGY" ] || die "Domain '$DOMAIN' has no topology (domains/$DOMAIN.json): it can't take new apps yet (cloud-team setup)."
jq -e '.onboarding and .tiers.dev.onboarding' "$TOPOLOGY" >/dev/null || die "Domain '$DOMAIN' isn't set up for new-app onboarding in dev (domains/$DOMAIN.json onboarding blocks)."
PREFIX=$(jq -r '.onboarding.repoNamePrefix // empty' "$TOPOLOGY")
if [ -n "$PREFIX" ] && [[ "$REPO_NAME" != "$PREFIX"* ]]; then
  die "Repo name '$REPO_NAME' must start with '$PREFIX' in domain '$DOMAIN'."
fi

TEMPLATE=$(ARCHETYPE="$ARCHETYPE" ORG="$ORG" bash "$HERE/resolve-archetype.sh") || exit 1
[ -n "$TEMPLATE" ] || die "An archetype is required (api-service, worker, static-frontend, api-service-python or worker-python)."

jq -n --arg repo "$ORG/$REPO_NAME" --arg template "$TEMPLATE" --arg name "$REPO_NAME" \
  --arg owner "$OWNER" --arg cc "$COST_CENTER" --slurpfile topo "$TOPOLOGY" '
  $topo[0].tiers.dev as $t
  | {repository: $repo, template: $template, values: {
      APP_NAME: $name,
      ENVIRONMENT: "dev",
      COST_CENTER: $cc,
      OWNER: $owner,
      ACR_LOGIN_SERVER: "\($t.sharedAcrName).azurecr.io",
      CONTAINER_APPS_ENVIRONMENT_NAME: $t.containerAppsEnvironmentName,
      RESOURCE_GROUP: "rg-\($name)-dev"
    }}'
