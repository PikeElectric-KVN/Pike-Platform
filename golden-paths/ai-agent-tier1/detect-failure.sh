#!/usr/bin/env bash
# pike-platform :: golden-paths/ai-agent-tier1/detect-failure.sh
#
# BACKLOG.md S11.2 — Tier 1's "diagnose" half of "diagnose & propose."
# Classifies a real failure into one of the four well-understood
# classes docs/ai-agent-access-model.md scopes Tier 1 to (missing tag,
# policy violation, misconfigured probe, failing golden-path
# template), or refuses to guess if it doesn't recognize the shape.
#
# Built and tested against real, captured failures only — see
# golden-paths/ai-agent-tier0/fixtures/*.json. Deliberately narrow:
# this does NOT try to classify every possible Azure/Bicep error, only
# the specific real shapes this platform has actually hit and
# verified. An unrecognized input returns "unknown" with no suggested
# fix, on purpose — a wrong guess is worse than an honest "I don't
# know" for something that's about to open a PR.
#
# Input contract (deliberately small, so callers stay simple):
#   - Azure Policy denials: the real ARM error envelope,
#     {"error": {"code": "...", "additionalInfo": [...]}}, exactly the
#     shape `az deployment ... create/what-if` emits on a real deny.
#   - Container Apps probe state: {"app_level_state": {"provisioningState",
#     "latestRevisionName", "latestReadyRevisionName"}}, exactly what
#     `az containerapp show` returns under .properties (a caller
#     wraps it in app_level_state — see the fixtures for the shape).
#   - Bicep compile errors: {"error": {"code": "BCP...", "message": "..."}}
#     — a caller parses az bicep build's text output into this small
#     envelope before calling this script; raw CLI text isn't parsed
#     here, to keep this script's own scope narrow.
#
# Usage: detect-failure.sh <path-to-input-json>
# Always exits 0 — "unknown" is a real, valid answer, not a script
# failure. Exits non-zero only for a real usage error (bad JSON, no
# file).

set -euo pipefail

INPUT_FILE="${1:?Usage: detect-failure.sh <path-to-input-json>}"

if [ ! -f "$INPUT_FILE" ]; then
  echo "::error::No such file: ${INPUT_FILE}" >&2
  exit 1
fi

INPUT=$(cat "$INPUT_FILE")
if ! echo "$INPUT" | jq -e . >/dev/null 2>&1; then
  echo "::error::Not valid JSON: ${INPUT_FILE}" >&2
  exit 1
fi

emit_unknown() {
  jq -n --arg reason "$1" '{failureClass: "unknown", confidence: "none", reason: $reason, suggestedFix: null}'
  exit 0
}

ERROR_CODE=$(echo "$INPUT" | jq -r '.error.code // empty')

# --- Policy violation (missing tag, or an unrecognized policy deny) ---
if [ "$ERROR_CODE" = "RequestDisallowedByPolicy" ]; then
  MISSING_TAG_FIELD=$(echo "$INPUT" | jq -r '
    [.error.additionalInfo[]?.info.evaluationDetails.evaluatedExpressions[]?
      | select(.operator == "Exists" and .targetValue == "false" and (.expression // .field // "" | test("^tags\\[")))
      | (.expression // .field)
    ] | first // empty
  ')
  POLICY_ID=$(echo "$INPUT" | jq -r '.error.additionalInfo[0].info.policyDefinitionId // empty')

  if [ -n "$MISSING_TAG_FIELD" ]; then
    TAG_NAME=$(echo "$MISSING_TAG_FIELD" | sed -E "s/^tags\['(.*)'\]\$/\1/")
    jq -n \
      --arg tag "$TAG_NAME" \
      --arg policyId "$POLICY_ID" \
      '{
        failureClass: "missing-tag",
        confidence: "high",
        reason: "Denied by Azure Policy (\($policyId)) because the mandatory tag \($tag) is missing.",
        suggestedFix: {
          summary: "Add the \($tag) tag to this resource, matching the mandatory set in docs/naming-and-tagging.md.",
          action: "add-tag",
          tag: $tag
        }
      }'
    exit 0
  fi

  jq -n --arg policyId "$POLICY_ID" '{
    failureClass: "policy-violation-other",
    confidence: "low",
    reason: "Denied by Azure Policy (\($policyId)), but not the recognized mandatory-tag pattern — no real example exists yet to classify this more specifically. Flagging for human review rather than guessing.",
    suggestedFix: null
  }'
  exit 0
fi

# --- Failing golden-path template (Bicep compile error) ---
if echo "$ERROR_CODE" | grep -qE '^BCP[0-9]+$'; then
  MESSAGE=$(echo "$INPUT" | jq -r '.error.message // empty')
  case "$ERROR_CODE" in
    BCP139)
      jq -n --arg code "$ERROR_CODE" --arg msg "$MESSAGE" '{
        failureClass: "failing-golden-path-template",
        confidence: "high",
        reason: "\($code): \($msg)",
        suggestedFix: {
          summary: "Extract the cross-scope resource into its own nested submodule with its own targetScope, and invoke it with an explicit scope: argument on the module call — see modules/tier0-agent-identity/subscription-role-assignment.bicep for the working pattern this platform already uses.",
          action: "extract-nested-scoped-module"
        }
      }'
      ;;
    BCP033)
      jq -n --arg code "$ERROR_CODE" --arg msg "$MESSAGE" '{
        failureClass: "failing-golden-path-template",
        confidence: "high",
        reason: "\($code): \($msg)",
        suggestedFix: {
          summary: "A parameter is being passed as the wrong type — check the caller for a string where the module expects a bool/int/array (E17'"'"'s real bug: passwordAuth passed as a string when the module'"'"'s real parameter is passwordAuthEnabled, a bool).",
          action: "fix-parameter-type"
        }
      }'
      ;;
    *)
      jq -n --arg code "$ERROR_CODE" --arg msg "$MESSAGE" '{
        failureClass: "failing-golden-path-template",
        confidence: "low",
        reason: "\($code): \($msg) — a real Bicep compile error, but not one of the two specific patterns this classifier has a known fix for.",
        suggestedFix: null
      }'
      ;;
  esac
  exit 0
fi

# --- Misconfigured probe (Container Apps revision never becomes ready) ---
PROV_STATE=$(echo "$INPUT" | jq -r '.app_level_state.provisioningState // empty')
LATEST_REV=$(echo "$INPUT" | jq -r '.app_level_state.latestRevisionName // empty')
READY_REV=$(echo "$INPUT" | jq -r '.app_level_state.latestReadyRevisionName // empty')

if [ "$PROV_STATE" = "Succeeded" ] && [ -n "$LATEST_REV" ] && [ -n "$READY_REV" ] && [ "$LATEST_REV" != "$READY_REV" ]; then
  jq -n --arg latest "$LATEST_REV" --arg ready "$READY_REV" '{
    failureClass: "misconfigured-probe",
    confidence: "high",
    reason: "provisioningState is Succeeded, but latestReadyRevisionName (\($ready)) never advanced to latestRevisionName (\($latest)) — the new revision is running but never became ready, the real signature of a probe misconfiguration, not a crash.",
    suggestedFix: {
      summary: "Check the readiness probe'"'"'s port/path against the container'"'"'s actual listening port (ingress target-port) — a bad path alone may not reproduce this (some images 200 any path); a bad port reliably will.",
      action: "review-probe-config"
    }
  }'
  exit 0
fi

emit_unknown "No recognized failure pattern matched (not a tag/policy denial, not a known Bicep compile error, not a probe-never-ready state)."
