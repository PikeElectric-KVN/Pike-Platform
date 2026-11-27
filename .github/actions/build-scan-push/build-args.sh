#!/usr/bin/env bash
# pike-platform :: .github/actions/build-scan-push/build-args.sh
#
# Writes the Docker build-args for this run's image to $GITHUB_OUTPUT as
# the multiline output `args`, one KEY=VALUE per line:
#   COMMIT=<GITHUB_SHA>
#   BUILD_TIME=<now, UTC ISO-8601, e.g. 2026-11-17T14:03:00Z>
#   ...then each line of EXTRA_BUILD_ARGS (the caller's `build-args`).
#
# The build step and the push step both take this one output, so the
# image pushed is the one built and scanned: BUILD_TIME is fixed here,
# once, and the push is a cache hit. A Dockerfile without `ARG COMMIT` /
# `ARG BUILD_TIME` ignores them.
#
# Build-args are not for secrets: they're kept in the image's history,
# readable by anyone who can pull it. This refuses names that look like
# a secret, but can't see what a value is, so the input says so too.
#
# Env: GITHUB_SHA, GITHUB_OUTPUT, EXTRA_BUILD_ARGS (may be empty),
# BUILD_TIME (optional; tests fix it, a run leaves it unset).

set -euo pipefail

: "${GITHUB_SHA:?}" "${GITHUB_OUTPUT:?}"
build_time="${BUILD_TIME:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}"

args=("COMMIT=${GITHUB_SHA}" "BUILD_TIME=${build_time}")
problems=()
seen=" COMMIT BUILD_TIME "

while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"
  trimmed="${line#"${line%%[![:space:]]*}"}"
  [ -z "$trimmed" ] && continue
  [ "${trimmed:0:1}" = "#" ] && continue
  if [[ "$trimmed" != *=* ]]; then
    problems+=("'$trimmed' is not KEY=VALUE")
    continue
  fi
  key="${trimmed%%=*}"
  if ! [[ "$key" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
    problems+=("'$key' is not a valid build-arg name (letters, digits and _, not starting with a digit)")
    continue
  fi
  upper="$(printf '%s' "$key" | tr '[:lower:]' '[:upper:]')"
  if [ "$upper" = "COMMIT" ] || [ "$upper" = "BUILD_TIME" ]; then
    problems+=("$key is set by the workflow (the commit built and when); leave it out of build-args")
    continue
  fi
  if [[ "_${upper}_" =~ _(SECRET|SECRETS|TOKEN|PASSWORD|PASSWD|PWD|KEY|APIKEY|PAT|CREDENTIAL|CREDENTIALS|CONNECTIONSTRING|CONNSTR)_ ]] \
    || [[ "$upper" == *CONNECTION_STRING* ]]; then
    problems+=("$key looks like a secret; build-args are kept in the image's history, so pass secrets at runtime (config-file Key Vault references) instead")
    continue
  fi
  if [[ "$seen" == *" $upper "* ]]; then
    problems+=("$key is given more than once")
    continue
  fi
  seen="$seen$upper "
  args+=("$trimmed")
done <<< "${EXTRA_BUILD_ARGS:-}"

if [ "${#problems[@]}" -gt 0 ]; then
  for p in "${problems[@]}"; do echo "::error::build-args: $p"; done
  exit 1
fi

# A random delimiter, so no value can end the multiline output early.
delimiter="BUILD_ARGS_$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')"
{
  echo "args<<${delimiter}"
  printf '%s\n' "${args[@]}"
  echo "${delimiter}"
} >> "$GITHUB_OUTPUT"

echo "Build-args: COMMIT=${GITHUB_SHA} BUILD_TIME=${build_time}$([ "${#args[@]}" -gt 2 ] && printf ' (+%d from build-args)' "$(( ${#args[@]} - 2 ))")"
