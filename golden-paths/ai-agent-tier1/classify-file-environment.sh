#!/usr/bin/env bash
# pike-platform :: golden-paths/ai-agent-tier1/classify-file-environment.sh
#
# BACKLOG.md S11.3 — the real, tested "is this file confirmably
# non-production" check the auto-merge gate needs. Not a trusted tag,
# not a branch-name convention -- it actually inspects the file's own
# real environment binding, the same way this repo's real deployments
# are scoped.
#
# The central safety rule, not glossed over: a SHARED module file
# (modules/*/main.bicep) has no fixed environment -- its `environment`
# parameter is a schema declaration (@allowed(['dev','stg','prod'])),
# not a value. The same module gets reused for dev, stg, AND prod
# deployments. Merging a change to a shared module therefore can NEVER
# be confirmed non-prod-only by inspecting the module alone -- only a
# concrete environments/<env>/*.bicepparam file (or an equivalent
# golden-path request config with a real environment value) can be.
# This script refuses to confirm on anything else, on purpose.
#
# Deployment units (ADR-0007): param files move from environments/<env>/
# to workloads/<domain>/<nonprod|prod>/<rg>/main.bicepparam, with the
# unit's stage in a sibling unit.json. Without the rules below, a prod
# unit's param file would lose the environments/prod/ path check. For a
# unit param file, the param value, the folder (nonprod|prod) and the
# unit.json stage must all agree, and a missing or unreadable unit.json
# is unconfirmable. Files under the platform-wide unit roots
# (landing-zone/, subscription-vending/, connectivity/) are never
# confirmable: they affect every domain or a whole subscription. A
# unit.json itself is only ever "prod" or unconfirmable, since manifest
# changes alter how a unit deploys.
#
# Usage: classify-file-environment.sh <path-to-file>
# Output: {environment: "dev"|"qa"|"uat"|"stg"|"non-prod"|"prod"|"unconfirmable", reason}
# "prod" is a distinct, loud result -- callers must treat it as an
# immediate hard stop, not just "not dev/stg". Always exits 0; a real
# classification (including "unconfirmable") is a valid answer, not a
# script failure. Exits non-zero only for a real usage error.

set -euo pipefail

TARGET_FILE="${1:?Usage: classify-file-environment.sh <path-to-file>}"

if [ ! -f "$TARGET_FILE" ]; then
  echo "::error::No such file: ${TARGET_FILE}" >&2
  exit 1
fi

emit() {
  jq -n --arg env "$1" --arg reason "$2" '{environment: $env, reason: $reason}'
  exit 0
}

# Platform-wide unit roots: never confirmable, whatever the file type.
if echo "$TARGET_FILE" | grep -qE '(^|/)(landing-zone|subscription-vending|connectivity)/'; then
  emit "unconfirmable" "File is under a platform-wide unit root (landing-zone/, subscription-vending/ or connectivity/); changes there affect every domain or a whole subscription and are never confirmable as non-production."
fi

# A deployment unit's own manifest.
if [ "$(basename "$TARGET_FILE")" = "unit.json" ] && echo "$TARGET_FILE" | grep -qE '(^|/)workloads/'; then
  STAGE=$(jq -r '.stage // empty' "$TARGET_FILE" 2>/dev/null || true)
  if [ "$STAGE" = "prod" ]; then
    emit "prod" "unit.json stage = \"prod\" -- this manifest controls a production deployment unit."
  fi
  emit "unconfirmable" "This is a deployment unit manifest (unit.json); changing it alters how the unit deploys (scope, mode, stack settings), so it is never auto-confirmable."
fi

case "$TARGET_FILE" in
  *.bicepparam)
    ENV_VALUE=$(grep -oE "^param environment[[:space:]]*=[[:space:]]*'[a-zA-Z-]+'" "$TARGET_FILE" \
      | sed -E "s/^param environment[[:space:]]*=[[:space:]]*'([a-zA-Z-]+)'/\1/" \
      | head -1 || true)

    if [ -z "$ENV_VALUE" ]; then
      emit "unconfirmable" "This is a .bicepparam file but no 'param environment = ...' value was found -- refusing to guess the target environment."
    fi

    # Defense in depth: if this lives under environments/<env>/, the
    # path and the param value must agree. A mismatch is treated as
    # unconfirmable, not resolved in either file's favor -- something
    # is wrong and a human should look, not the gate deciding for them.
    PATH_ENV=""
    if echo "$TARGET_FILE" | grep -qE '(^|/)environments/prod/'; then
      PATH_ENV="prod"
    elif echo "$TARGET_FILE" | grep -qE '(^|/)environments/(dev|staging|stg)/'; then
      PATH_ENV="dev-or-stg"
    fi

    # Deployment unit param files: folder and unit.json stage must agree
    # with each other and with the param value.
    if echo "$TARGET_FILE" | grep -qE '(^|/)workloads/'; then
      if echo "$TARGET_FILE" | grep -qE '(^|/)workloads/[^/]+/prod/'; then
        UNIT_FOLDER_STAGE="prod"
      elif echo "$TARGET_FILE" | grep -qE '(^|/)workloads/[^/]+/nonprod/'; then
        UNIT_FOLDER_STAGE="nonprod"
      else
        emit "unconfirmable" "File is under workloads/ but not under a <domain>/nonprod/ or <domain>/prod/ folder -- refusing to guess its stage."
      fi
      UNIT_JSON="$(dirname "$TARGET_FILE")/unit.json"
      UNIT_STAGE=$(jq -r '.stage // empty' "$UNIT_JSON" 2>/dev/null || true)
      if [ -z "$UNIT_STAGE" ]; then
        emit "unconfirmable" "Deployment unit param file, but its unit.json (with the unit's stage) could not be read -- refusing to confirm without it."
      fi
      if [ "$UNIT_STAGE" != "$UNIT_FOLDER_STAGE" ]; then
        emit "unconfirmable" "Unit folder says '${UNIT_FOLDER_STAGE}' but unit.json stage = '${UNIT_STAGE}' -- they disagree, refusing to resolve the conflict automatically."
      fi
      [ "$UNIT_STAGE" = "prod" ] && PATH_ENV="prod" || PATH_ENV="dev-or-stg"
    fi
    if [ "$PATH_ENV" = "prod" ] && [ "$ENV_VALUE" != "prod" ]; then
      emit "unconfirmable" "File path is under environments/prod/ but param environment = '${ENV_VALUE}' -- path and value disagree, refusing to resolve the conflict automatically."
    fi
    if [ "$PATH_ENV" = "dev-or-stg" ] && [ "$ENV_VALUE" = "prod" ]; then
      emit "unconfirmable" "File path is under a non-prod environments/ or unit folder but param environment = 'prod' -- path and value disagree, refusing to resolve the conflict automatically."
    fi

    case "$ENV_VALUE" in
      prod) emit "prod" "param environment = 'prod' -- this is a production target." ;;
      dev|qa|uat|staging|stg|non-prod) emit "$ENV_VALUE" "param environment = '${ENV_VALUE}', confirmed non-production." ;;
      *) emit "unconfirmable" "param environment = '${ENV_VALUE}' is not a recognized value (expected dev/qa/uat/stg/non-prod/prod)." ;;
    esac
    ;;

  *.bicep)
    emit "unconfirmable" "This is a shared Bicep module, not a deployment parameter file -- its environment parameter is a schema declaration (@allowed), not a fixed value. The same module is reused across dev/stg/prod, so a change here can never be confirmed non-prod-only by inspecting this file alone."
    ;;

  *.json)
    if ! jq -e . "$TARGET_FILE" >/dev/null 2>&1; then
      emit "unconfirmable" "Not valid JSON -- cannot inspect for an environment field."
    fi
    ENV_VALUE=$(jq -r '.environment // empty' "$TARGET_FILE")
    if [ -z "$ENV_VALUE" ]; then
      emit "unconfirmable" "No top-level .environment field found in this JSON config -- refusing to guess the target environment."
    fi
    case "$ENV_VALUE" in
      prod) emit "prod" ".environment = \"prod\" -- this is a production target." ;;
      dev|qa|uat|staging|stg|non-prod) emit "$ENV_VALUE" ".environment = \"${ENV_VALUE}\", confirmed non-production." ;;
      *) emit "unconfirmable" ".environment = \"${ENV_VALUE}\" is not a recognized value (expected dev/qa/uat/stg/non-prod/prod)." ;;
    esac
    ;;

  *)
    emit "unconfirmable" "Unrecognized file type -- no known way to determine its target environment from this file alone."
    ;;
esac
