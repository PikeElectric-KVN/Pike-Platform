#!/usr/bin/env bash
# pike-platform :: ci/units/bicep-impact.sh
#
# Moved here from ai-dev-factory/orchestrator/ (ADR-0007 Phase 1) so CI's
# affected-units.sh and the AI Development Factory share one answer to
# "who consumes this module". The old path is a thin wrapper that execs
# this file, so existing callers are unaffected.
#
# GitNexus (wired into develop.mts, GAPS.md #60) has no Bicep grammar --
# every .bicep/.bicepparam file indexes as a bare file with zero symbols,
# so it can't answer "what consumes this module/param" for the exact
# content this factory actually authors most. This script answers that
# question directly from Bicep's own real syntax instead:
#   - a .bicepparam file's `using '<path>'` line names its target module,
#     and its `import ... from '<path>'` lines name files it imports from
#   - a .bicep file's `module <alias> '<path>' = { ... params: { ... } }`
#     block composes another module as a child
#   - a .bicep file's loadJsonContent('<path>') (or loadYamlContent,
#     loadTextContent, loadFileAsBase64) compiles a data file in, so
#     editing that file changes the template (found 2026-11-05: a
#     storage catalog edit previewed and deployed no units)
# No compiler invocation needed (and so no BCP192-style network/SSL
# dependency, GAPS.md #4/#60's own recurring constraint) -- this is a
# pure static read of the same syntax `az bicep build` itself parses,
# just narrowly scoped to "who references this path" rather than full
# compilation.
#
# Deliberately bash-3.2-compatible (no associative arrays, no `mapfile`)
# -- this runs identically on a dev's Mac (default /bin/bash is 3.2) and
# the Linux sandbox image, no version assumptions either way.
#
# Usage:
#   bicep-impact.sh --module <path/to/main.bicep> [--param <name>] [--json]
#   bicep-impact.sh --list-loads
#
# --module: repo-root-relative path to the target module file, e.g.
#           modules/network/main.bicep. A data file (e.g. a catalog.json)
#           works too: its consumers are the .bicep files that load it.
# --list-loads: print every "<loaded file>\t<loading .bicep file>" pair
#           in the repo, repo-root-relative, and exit. affected-units.sh
#           uses it to find which changed files are compiled into a
#           template without scanning once per changed file.
# --param:  optional. When given, each consumer is also checked for
#           whether it explicitly sets that param (vs relying on the
#           module's own default).
# --json:   machine-readable output (for the developer agent to parse
#           reliably). Default is human-readable.
#
# Exit code: 0 always (even with zero consumers found) -- "no real
# consumers exist yet" is a valid, useful answer (e.g. a brand-new
# module), not an error condition.

set -euo pipefail

# PIKE_REPO_ROOT: point at a different tree (used by ci/units tests with a
# fixture repo). Defaults to this checkout.
REPO_ROOT="${PIKE_REPO_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
cd "$REPO_ROOT"

MODULE=""
PARAM=""
JSON_OUTPUT="false"
LIST_LOADS="false"

while [ $# -gt 0 ]; do
  case "$1" in
    --module) MODULE="$2"; shift 2 ;;
    --param) PARAM="$2"; shift 2 ;;
    --json) JSON_OUTPUT="true"; shift ;;
    --list-loads) LIST_LOADS="true"; shift ;;
    -h|--help)
      echo "Usage: bicep-impact.sh --module <path/to/main.bicep> [--param <name>] [--json]" >&2
      exit 0
      ;;
    *)
      echo "::error::Unknown argument '$1'. Usage: bicep-impact.sh --module <path> [--param <name>] [--json]" >&2
      exit 1
      ;;
  esac
done

if [ -z "$MODULE" ] && [ "$LIST_LOADS" = "false" ]; then
  echo "::error::--module is required, e.g. --module modules/network/main.bicep" >&2
  exit 1
fi
if [ -n "$MODULE" ] && [ ! -f "$MODULE" ]; then
  echo "::error::'$MODULE' does not exist under $REPO_ROOT -- pass a repo-root-relative path." >&2
  exit 1
fi

# Resolve a possibly-relative, possibly-dotted path (e.g.
# "workloads/acme-services/nonprod/rg-acme-services-dev/../../../../modules/container-apps/main.bicep") down to
# a clean repo-root-relative form, purely in bash -- no `realpath`
# dependency, since GNU/BSD realpath behave differently and we want this
# script to behave identically on a dev's Mac and the Linux sandbox.
normalize_path() {
  local input="$1"
  local -a stack
  local n=0
  local old_ifs="$IFS"
  IFS='/'
  set -- $input
  IFS="$old_ifs"
  local p
  for p in "$@"; do
    case "$p" in
      "" | ".") continue ;;
      "..")
        [ "$n" -gt 0 ] && n=$((n - 1))
        ;;
      *)
        stack[$n]="$p"
        n=$((n + 1))
        ;;
    esac
  done
  local out="" i
  for (( i = 0; i < n; i++ )); do
    out="${out}${stack[$i]}/"
  done
  echo "${out%/}"
}

# Every file a .bicep file compiles in with a load*() function, as
# "<loaded>\t<loader>" lines. Only literal paths count: Bicep requires the
# argument to be a compile-time constant, so that's all of them.
scan_loads() {
  find . -name "*.bicep" -not -path "*/node_modules/*" -not -path "*/.claude/*" -not -path "*/.sandcastle/*" -not -path "*/.git/*" | while IFS= read -r bicep_file; do
    { grep -oE "(loadJsonContent|loadYamlContent|loadTextContent|loadFileAsBase64)\([[:space:]]*'[^']+'" "$bicep_file" 2>/dev/null || true; } \
      | sed -E "s/.*'([^']+)'$/\1/" | while IFS= read -r load_path; do
        printf '%s\t%s\n' "$(normalize_path "$(dirname "$bicep_file")/$load_path")" "$(normalize_path "$bicep_file")"
      done
  done
}

if [ "$LIST_LOADS" = "true" ]; then
  scan_loads | sort -u
  exit 0
fi

TARGET_NORMALIZED="$(normalize_path "$MODULE")"

# Given a .bicep file and the line number of one of its
# `module <alias> '<path>' = {` headers, print the brace-balanced block
# (recomputed on demand rather than cached, to avoid needing associative
# arrays for bash-3.2 compatibility).
extract_module_block() {
  local file="$1" start_line="$2"
  awk -v start="$start_line" '
    NR < start { next }
    {
      for (i = 1; i <= length($0); i++) {
        c = substr($0, i, 1)
        if (c == "{") depth++
        if (c == "}") depth--
      }
      print
      if (started && depth == 0) exit
      if (depth > 0) started = 1
    }
  ' "$file"
}

param_status_bicepparam() {
  local file="$1"
  if grep -qE "^param[[:space:]]+${PARAM}[[:space:]]*=" "$file" 2>/dev/null; then
    echo "sets-explicitly"
  else
    echo "uses-default"
  fi
}

param_status_composing() {
  local file="$1" lineno="$2"
  local block
  block="$(extract_module_block "$file" "$lineno")"
  if echo "$block" | grep -qE "^[[:space:]]*${PARAM}[[:space:]]*:"; then
    echo "sets-explicitly"
  else
    echo "uses-default"
  fi
}

# --- Consumers via .bicepparam's `using '<path>'` ---
BICEPPARAM_FILE="$(mktemp)"
# Fail closed (found 2026-09-27): under bash 3.2, the default on macOS, a
# fatal error such as an unbound variable in a script with an EXIT trap
# exits 0, so a crash looks like success. COMPLETED is set only at the
# very end; exiting without it is always a failure.
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -f "$BICEPPARAM_FILE" "$COMPOSING_FILE" "${LOADS_FILE:-}"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::bicep-impact aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

# A .bicepparam depends on its `using '<path>'` target and on every file it
# imports from (`import { x } from '<path>'`, e.g. landing-zone/exports.bicep,
# GAPS #130): a change to an exported value changes the compiled parameters.
find . -name "*.bicepparam" -not -path "*/node_modules/*" -not -path "*/.claude/*" -not -path "*/.sandcastle/*" -not -path "*/.git/*" | while IFS= read -r bp_file; do
  bp_dir="$(dirname "$bp_file")"
  { grep -E "^(using[[:space:]]+'|import[[:space:]].*[[:space:]]from[[:space:]]+')" "$bp_file" 2>/dev/null || true; } \
    | sed -E "s/^using[[:space:]]+'([^']+)'.*/\1/; s/^import[[:space:]].*[[:space:]]from[[:space:]]+'([^']+)'.*/\1/" \
    | while IFS= read -r dep_path; do
      [ -z "$dep_path" ] && continue
      if [ "$(normalize_path "$bp_dir/$dep_path")" = "$TARGET_NORMALIZED" ]; then
        echo "$bp_file" >> "$BICEPPARAM_FILE"
      fi
    done
done

# --- Consumers via a .bicep file's `module <alias> '<path>' = { ... }` ---
COMPOSING_FILE="$(mktemp)"
find . -name "*.bicep" -not -path "*/node_modules/*" -not -path "*/.claude/*" -not -path "*/.sandcastle/*" -not -path "*/.git/*" | while IFS= read -r bicep_file; do
  [ "$(normalize_path "$bicep_file")" = "$TARGET_NORMALIZED" ] && continue
  grep -noE "^module[[:space:]]+[A-Za-z0-9_]+[[:space:]]+'[^']+'" "$bicep_file" 2>/dev/null | while IFS=: read -r lineno header; do
    mod_path="$(echo "$header" | sed -E "s/^module[[:space:]]+[A-Za-z0-9_]+[[:space:]]+'([^']+)'.*/\1/")"
    [ -z "$mod_path" ] && continue
    bicep_dir="$(dirname "$bicep_file")"
    resolved="$(normalize_path "$bicep_dir/$mod_path")"
    if [ "$resolved" = "$TARGET_NORMALIZED" ]; then
      echo "${bicep_file}:${lineno}" >> "$COMPOSING_FILE"
    fi
  done || true
done

# --- Consumers via a .bicep file's load*('<path>') ---
LOADS_FILE="$(mktemp)"
scan_loads | awk -F '\t' -v t="$TARGET_NORMALIZED" '$1 == t { print "./" $2 }' | sort -u > "$LOADS_FILE"

BICEPPARAM_COUNT=$(wc -l < "$BICEPPARAM_FILE" | tr -d ' ')
COMPOSING_COUNT=$(wc -l < "$COMPOSING_FILE" | tr -d ' ')
LOADS_COUNT=$(wc -l < "$LOADS_FILE" | tr -d ' ')
TOTAL=$((BICEPPARAM_COUNT + COMPOSING_COUNT + LOADS_COUNT))

if [ "$JSON_OUTPUT" = "true" ]; then
  printf '{\n  "module": %s,\n  "param": %s,\n  "consumers": [\n' \
    "$(printf '%s' "$TARGET_NORMALIZED" | jq -R .)" \
    "$([ -n "$PARAM" ] && printf '%s' "$PARAM" | jq -R . || echo null)"
  first=1
  if [ "$BICEPPARAM_COUNT" -gt 0 ]; then
    while IFS= read -r f; do
      [ -z "$f" ] && continue
      status="unknown"
      [ -n "$PARAM" ] && status="$(param_status_bicepparam "$f")"
      [ $first -eq 0 ] && printf ',\n'
      printf '    {"file": %s, "kind": "bicepparam", "param_status": %s}' \
        "$(printf '%s' "${f#./}" | jq -R .)" "$(printf '%s' "$status" | jq -R .)"
      first=0
    done < "$BICEPPARAM_FILE"
  fi
  if [ "$COMPOSING_COUNT" -gt 0 ]; then
    while IFS=: read -r f lineno; do
      [ -z "$f" ] && continue
      status="unknown"
      [ -n "$PARAM" ] && status="$(param_status_composing "$f" "$lineno")"
      [ $first -eq 0 ] && printf ',\n'
      printf '    {"file": %s, "kind": "composing-module", "param_status": %s}' \
        "$(printf '%s' "${f#./}" | jq -R .)" "$(printf '%s' "$status" | jq -R .)"
      first=0
    done < "$COMPOSING_FILE"
  fi
  if [ "$LOADS_COUNT" -gt 0 ]; then
    while IFS= read -r f; do
      [ -z "$f" ] && continue
      [ $first -eq 0 ] && printf ',\n'
      printf '    {"file": %s, "kind": "loads-file", "param_status": "unknown"}' \
        "$(printf '%s' "${f#./}" | jq -R .)"
      first=0
    done < "$LOADS_FILE"
  fi
  printf '\n  ]\n}\n'
else
  echo "Module: $TARGET_NORMALIZED"
  [ -n "$PARAM" ] && echo "Param:  $PARAM"
  echo "Real consumers found: $TOTAL"
  echo
  if [ "$BICEPPARAM_COUNT" -gt 0 ]; then
    echo "Deployed via .bicepparam:"
    while IFS= read -r f; do
      [ -z "$f" ] && continue
      if [ -n "$PARAM" ]; then
        status="$(param_status_bicepparam "$f")"
        echo "  - ${f#./}  [$PARAM: $status]"
      else
        echo "  - ${f#./}"
      fi
    done < "$BICEPPARAM_FILE"
  fi
  if [ "$COMPOSING_COUNT" -gt 0 ]; then
    echo "Composed as a child module by:"
    while IFS=: read -r f lineno; do
      [ -z "$f" ] && continue
      if [ -n "$PARAM" ]; then
        status="$(param_status_composing "$f" "$lineno")"
        echo "  - ${f#./} (line $lineno)  [$PARAM: $status]"
      else
        echo "  - ${f#./} (line $lineno)"
      fi
    done < "$COMPOSING_FILE"
  fi
  if [ "$LOADS_COUNT" -gt 0 ]; then
    echo "Compiled in (load*Content) by:"
    while IFS= read -r f; do
      [ -z "$f" ] && continue
      echo "  - ${f#./}"
    done < "$LOADS_FILE"
  fi
  if [ "$TOTAL" -eq 0 ]; then
    echo "  (none -- this module has no real consumers in this repo yet)"
  fi
fi
COMPLETED=1
