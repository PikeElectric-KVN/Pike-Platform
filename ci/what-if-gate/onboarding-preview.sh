#!/usr/bin/env bash
# pike-platform :: ci/what-if-gate/onboarding-preview.sh
#
# Builds the subscription-scope template run-gate.sh previews for a new
# unit whose resource group doesn't exist yet. A resource-group what-if
# can't run against a group that isn't there (ResourceGroupNotFound), and
# the group is created by the unit's grant instance
# (modules/iac-deploy-workloads-nonprod-rg-grant/instances/<unit>.bicepparam,
# createAppResourceGroup = true), which the request engine renders. So the
# preview is the two together, in the order deploy-units applies them:
#
#   1. onboard-<unit>  the grant instance at subscription scope: the
#                      resource group with its tags, the deploy identity's
#                      Contributor and conditioned Grantor, the plan
#                      identity's Reader and What-If Operator, and the
#                      shared groups' conditioned Grantors.
#   2. unit-<unit>     the unit itself in that resource group, after 1.
#
# Both are nested deployments with inner scope, holding the compiled
# templates and parameters exactly as Bicep produces them, so what-if
# reports every resource each one would create. Nothing is changed or
# simplified: it's what a reviewer needs to see before the first deploy.
#
# Usage: onboarding-preview.sh --instance <grant .bicepparam> --unit-params <unit .bicepparam>
#          --unit-name <name> --resource-group <rg> --out <template.json>
# Stdout: the location to pass to `az deployment sub what-if --location`
#         (the instance's appResourceGroupLocation).
# Env:
#   WHATIF_GATE_BICEP   az binary used for `bicep build-params` (default: az).
# Exit: 0 written, 1 usage or compile error.

set -euo pipefail

INSTANCE="" UNIT_PARAMS="" UNIT_NAME="" RG="" OUT=""
BICEP="${WHATIF_GATE_BICEP:-az}"

while [ $# -gt 0 ]; do
  case "$1" in
    --instance) INSTANCE="${2:-}"; shift 2 ;;
    --unit-params) UNIT_PARAMS="${2:-}"; shift 2 ;;
    --unit-name) UNIT_NAME="${2:-}"; shift 2 ;;
    --resource-group) RG="${2:-}"; shift 2 ;;
    --out) OUT="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done
for v in INSTANCE UNIT_PARAMS UNIT_NAME RG OUT; do
  [ -n "${!v}" ] || { echo "::error::onboarding-preview.sh: --$(tr '[:upper:]_' '[:lower:]-' <<<"$v") is required" >&2; exit 1; }
done

# The compiled templates go through files, never the command line: a real
# app-platform-stack unit compiles to more than the kernel's 128 KiB limit
# for one argument, and `jq --argjson` failed with "Argument list too long"
# on the first real request (rg-unittrack-*, 2026-11-10).
WORK=$(mktemp -d)
# Fail closed: an exit before the end (bash 3.2 exits 0 on a fatal error
# in a script with an EXIT trap) is always a failure (same as run-gate.sh).
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$WORK"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::onboarding-preview.sh aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

# compile <bicepparam> <out.json>
compile() {
  if ! "$BICEP" bicep build-params --file "$1" --stdout > "$2" 2>/dev/null || ! jq -e '.templateJson and .parametersJson' "$2" >/dev/null 2>&1; then
    echo "::error::onboarding-preview.sh: $1 doesn't compile (az bicep build-params)" >&2
    return 1
  fi
}

compile "$INSTANCE" "$WORK/grant.json"
compile "$UNIT_PARAMS" "$WORK/unit.json"

LOCATION=$(jq -r '.parametersJson | fromjson | .parameters.appResourceGroupLocation.value // empty' "$WORK/grant.json")
CREATES=$(jq -r '.parametersJson | fromjson | .parameters.createAppResourceGroup.value // false' "$WORK/grant.json")
NAMED=$(jq -r '.parametersJson | fromjson | .parameters.appResourceGroupName.value // empty' "$WORK/grant.json")
if [ "$CREATES" != "true" ] || [ -z "$LOCATION" ]; then
  echo "::error::onboarding-preview.sh: $INSTANCE doesn't create its resource group (createAppResourceGroup, appResourceGroupLocation)" >&2
  exit 1
fi
if [ "$NAMED" != "$RG" ]; then
  echo "::error::onboarding-preview.sh: $INSTANCE grants '$NAMED', not the unit's resource group '$RG'" >&2
  exit 1
fi

jq -n --slurpfile grants "$WORK/grant.json" --slurpfile units "$WORK/unit.json" \
  --arg onboard "$(printf 'onboard-%s' "$UNIT_NAME" | cut -c1-64)" \
  --arg deploy "$(printf 'unit-%s' "$UNIT_NAME" | cut -c1-64)" \
  --arg rg "$RG" --arg location "$LOCATION" '
  def nested($p): {mode: "Incremental", expressionEvaluationOptions: {scope: "inner"},
                   template: ($p.templateJson | fromjson), parameters: ($p.parametersJson | fromjson | .parameters)};
  $grants[0] as $grant | $units[0] as $unit |
  {
    "$schema": "https://schema.management.azure.com/schemas/2018-05-01/subscriptionDeploymentTemplate.json#",
    contentVersion: "1.0.0.0",
    resources: [
      {type: "Microsoft.Resources/deployments", apiVersion: "2022-09-01", name: $onboard, location: $location,
       properties: nested($grant)},
      {type: "Microsoft.Resources/deployments", apiVersion: "2022-09-01", name: $deploy, resourceGroup: $rg,
       dependsOn: ["[subscriptionResourceId('\''Microsoft.Resources/deployments'\'', '\''\($onboard)'\'')]"],
       properties: nested($unit)}
    ]
  }' > "$OUT"

echo "$LOCATION"
COMPLETED=1
