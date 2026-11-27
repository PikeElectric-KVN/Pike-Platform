#!/usr/bin/env bash
# pike-platform :: policies/deploy-initiative.sh
#
# Deploys a Pike policy initiative (policySetDefinition) plus its member
# policy definitions, at a given scope. Exists because a policySetDefinition
# references member definitions by full resource ID, which is scope-
# dependent (management group vs. subscription) — the *.initiative.json
# source files stay scope-agnostic (an authoring-only "_policyDefinitionName"
# field per member, not real ARM schema) and this script resolves the real
# policyDefinitionId for the scope it's deploying to, the same way
# policies.tests.ps1 already extracts policyRule/parameters from the
# individual policies/*.json files before calling az.
#
# Usage:
#   policies/deploy-initiative.sh <initiative-name> <managementGroup|subscription> <scope-id>
#
# Examples:
#   policies/deploy-initiative.sh pike-sandbox-baseline managementGroup mg-sandbox
#   policies/deploy-initiative.sh pike-domain-baseline managementGroup mg-pikeroot
#
# <initiative-name> must match a policies/<initiative-name>.initiative.json
# file. Member policy definitions are resolved from
# policies/<name-without-pike-prefix>.json (e.g. "pike-require-tags" ->
# policies/require-tags.json).

set -euo pipefail

INITIATIVE_NAME="${1:?Usage: $0 <initiative-name> <managementGroup|subscription> <scope-id>}"
SCOPE_TYPE="${2:?Usage: $0 <initiative-name> <managementGroup|subscription> <scope-id>}"
SCOPE_ID="${3:?Usage: $0 <initiative-name> <managementGroup|subscription> <scope-id>}"

if [[ "$SCOPE_TYPE" != "managementGroup" && "$SCOPE_TYPE" != "subscription" ]]; then
  echo "::error::scope type must be 'managementGroup' or 'subscription', got '$SCOPE_TYPE'" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INITIATIVE_FILE="$REPO_ROOT/policies/${INITIATIVE_NAME}.initiative.json"
if [[ ! -f "$INITIATIVE_FILE" ]]; then
  echo "::error::no such initiative file: $INITIATIVE_FILE" >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

SCOPE_FLAG="--management-group"
[[ "$SCOPE_TYPE" == "subscription" ]] && SCOPE_FLAG="--subscription"

# 1. Create/update every member policy definition at the target scope,
#    extracting policyRule/parameters the same way policies.tests.ps1 does.
MEMBER_NAMES=$(python3 -c "
import json
d = json.load(open('$INITIATIVE_FILE'))
for pd in d['properties']['policyDefinitions']:
    print(pd['_policyDefinitionName'])
")

while IFS= read -r MEMBER_NAME; do
  [[ -z "$MEMBER_NAME" ]] && continue
  MEMBER_FILE="$REPO_ROOT/policies/${MEMBER_NAME#pike-}.json"
  if [[ ! -f "$MEMBER_FILE" ]]; then
    echo "::error::no policy definition file for '$MEMBER_NAME' (expected $MEMBER_FILE)" >&2
    exit 1
  fi
  RULE_FILE="$TMP_DIR/${MEMBER_NAME}-rule.json"
  PARAMS_FILE="$TMP_DIR/${MEMBER_NAME}-params.json"
  python3 -c "
import json
d = json.load(open('$MEMBER_FILE'))['properties']
json.dump(d['policyRule'], open('$RULE_FILE', 'w'))
json.dump(d.get('parameters', {}), open('$PARAMS_FILE', 'w'))
"
  echo "Deploying member policy definition: $MEMBER_NAME ($SCOPE_TYPE $SCOPE_ID)"
  az policy definition create \
    --name "$MEMBER_NAME" \
    --rules "$RULE_FILE" \
    --params "$PARAMS_FILE" \
    --mode Indexed \
    "$SCOPE_FLAG" "$SCOPE_ID" \
    -o none
done <<< "$MEMBER_NAMES"

# 2. Resolve each member's real policyDefinitionId for this scope, and
#    build the final policySetDefinition payload.
if [[ "$SCOPE_TYPE" == "managementGroup" ]]; then
  ID_PREFIX="/providers/Microsoft.Management/managementGroups/$SCOPE_ID"
else
  ID_PREFIX="/subscriptions/$SCOPE_ID"
fi

DEFINITIONS_FILE="$TMP_DIR/definitions.json"
INITIATIVE_PARAMS_FILE="$TMP_DIR/initiative-params.json"
DISPLAY_NAME=$(python3 -c "print(__import__('json').load(open('$INITIATIVE_FILE'))['properties']['displayName'])")
DESCRIPTION=$(python3 -c "print(__import__('json').load(open('$INITIATIVE_FILE'))['properties']['description'])")

python3 -c "
import json
d = json.load(open('$INITIATIVE_FILE'))['properties']
id_prefix = '$ID_PREFIX'
out = []
for pd in d['policyDefinitions']:
    entry = dict(pd)
    name = entry.pop('_policyDefinitionName')
    entry['policyDefinitionId'] = f'{id_prefix}/providers/Microsoft.Authorization/policyDefinitions/{name}'
    out.append(entry)
json.dump(out, open('$DEFINITIONS_FILE', 'w'))
json.dump(d.get('parameters', {}), open('$INITIATIVE_PARAMS_FILE', 'w'))
"

echo "Deploying initiative: $INITIATIVE_NAME ($SCOPE_TYPE $SCOPE_ID)"
az policy set-definition create \
  --name "$INITIATIVE_NAME" \
  --display-name "$DISPLAY_NAME" \
  --description "$DESCRIPTION" \
  --definitions "$DEFINITIONS_FILE" \
  --params "$INITIATIVE_PARAMS_FILE" \
  "$SCOPE_FLAG" "$SCOPE_ID" \
  -o none

echo "Done. Verify with: az policy set-definition show --name $INITIATIVE_NAME $SCOPE_FLAG $SCOPE_ID"
