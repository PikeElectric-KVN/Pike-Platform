#!/usr/bin/env bash
# A stand-in for az, for decommission.tests.ps1. Reads the Azure state the
# test describes from $FAKE_AZ_STATE (JSON) and logs each call to
# $FAKE_AZ_LOG. Only the calls teardown.sh makes are implemented.
set -euo pipefail
echo "$*" >> "$FAKE_AZ_LOG"
state() { jq -c "$1" "$FAKE_AZ_STATE"; }
case "$1 $2" in
  "group show")
    g=$(state '.group')
    [[ "$g" == "null" ]] && { echo "ResourceGroupNotFound" >&2; exit 3; }
    echo "$g" ;;
  "account show")
    [[ "$(state 'if .accountOk == null then true else .accountOk end')" == "true" ]] || exit 1 ;;
  "lock list") state '.locks // []' ;;
  "resource list") state '.resources // []' ;;
  "group list") state '.groups // []' ;;
  "tag update") [[ "$(state '.tagFails // false')" == "true" ]] && exit 1; : ;;
  "group delete")
    [[ "$(state '.deleteFails // false')" == "true" ]] && { echo "Conflict: something held on" >&2; exit 1; }
    : ;;
  "keyvault list-deleted") state '.deletedVaults // []' ;;
  *) echo "fake-az: unexpected call: $*" >&2; exit 99 ;;
esac
