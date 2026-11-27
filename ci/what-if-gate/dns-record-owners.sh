#!/usr/bin/env bash
# pike-platform :: ci/what-if-gate/dns-record-owners.sh
#
# Finds which private DNS A records in a what-if result Azure itself keeps
# up to date, so evaluate-what-if.sh can report their IP changes as
# service-managed instead of blocking them as adoption drift.
#
# Found 2026-11-02: a VNet-integrated Postgres flexible server writes its
# own A record into the hub's privatelink.postgres.database.azure.com zone
# (named by a hash, not the server name) and rewrites the IP when Azure
# moves the server, for example on maintenance. rg-dns-privatelink is an
# adoption unit, so every such move blocked every PR touching it
# (dotKonnekt dev and UAT: 10.240.56.132 -> .133 and 10.240.58.132 -> .133,
# blocking #275). Nobody changed anything in the portal.
#
# A record counts as service-managed only when ALL of these hold:
#   - it is an A record in a private DNS zone, and its what-if change is a
#     Modify;
#   - a Postgres flexible server that is VNet-integrated with THIS zone
#     exists, and its public FQDN is a CNAME to THIS record
#     (<hash>.<zone>), which is how Azure links the two;
#   - every live IP on the record is inside that server's delegated subnet.
# Any lookup that fails or finds nothing leaves the record out, so the gate
# still blocks it. Fail closed.
#
# Only Postgres for now: it is the only owner seen moving IPs. Private
# endpoint IPs are static, and new records aren't in the adoption template,
# so what-if ignores them.
#
# Usage: dns-record-owners.sh --input <what-if.json>
# Stdout: JSON array of {resourceId, owner, ips}. Always valid JSON; [] when
# there is nothing to check or nothing could be verified.
# Env:
#   WHATIF_GATE_AZ   az binary to call (default: az). Tests point this at a stub.
#   WHATIF_GATE_DIG  dig binary to call (default: dig).

set -euo pipefail

INPUT_FILE=""
AZ="${WHATIF_GATE_AZ:-az}"
DIG="${WHATIF_GATE_DIG:-dig}"

while [ $# -gt 0 ]; do
  case "$1" in
    --input) INPUT_FILE="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done
[ -n "$INPUT_FILE" ] && [ -f "$INPUT_FILE" ] || { echo "::error::Usage: dns-record-owners.sh --input <what-if.json>" >&2; exit 1; }

# Candidates: Modify changes on private DNS A records, with the live IPs
# (what-if's `before` side is live, `after` is the template).
CANDIDATES=$(jq -c '
  def leaves($prefix):
    .[]? as $d
    | (if $prefix == "" then ($d.path | tostring) else $prefix + "." + ($d.path | tostring) end) as $p
    | if (($d.children // []) | length) > 0 then ($d.children | leaves($p))
      else {path: $p, before: $d.before} end;
  [ .changes[]?
    | select(.changeType == "Modify")
    | select(.resourceId | test("/providers/Microsoft\\.Network/privateDnsZones/[^/]+/A/[^/]+$"; "i"))
    | {
        resourceId,
        zoneId: (.resourceId | sub("/A/[^/]+$"; ""; "i")),
        zone: (.resourceId | capture("/privateDnsZones/(?<z>[^/]+)/A/"; "i").z),
        record: (.resourceId | split("/") | last),
        ips: [ .delta | leaves("") | select(.path | test("^properties\\.aRecords\\.[0-9]+\\.ipv4Address$")) | .before | select(. != null) ]
      }
  ]' "$INPUT_FILE")

if [ "$(jq 'length' <<<"$CANDIDATES")" -eq 0 ]; then
  echo '[]'
  exit 0
fi

# Postgres servers integrated with each candidate zone, through the Resource
# Graph REST API (no az extension needed on the runner). Reads only what the
# caller can see; a server it can't see simply isn't an owner.
ZONE_IDS=$(jq -c '[.[].zoneId | ascii_downcase] | unique' <<<"$CANDIDATES")
QUERY=$(jq -rn --argjson z "$ZONE_IDS" '
  "resources | where type =~ \"microsoft.dbforpostgresql/flexibleservers\" "
  + "| extend zoneId = tolower(tostring(properties.network.privateDnsZoneArmResourceId)) "
  + "| where zoneId in (" + ($z | map("\"" + . + "\"") | join(",")) + ") "
  + "| project id, zoneId, fqdn = tostring(properties.fullyQualifiedDomainName), subnetId = tostring(properties.network.delegatedSubnetResourceId)"')
BODY=$(jq -cn --arg q "$QUERY" '{query: $q, options: {resultFormat: "objectArray"}}')
if ! SERVERS=$("$AZ" rest --method post \
      --url "https://management.azure.com/providers/Microsoft.ResourceGraph/resources?api-version=2022-10-01" \
      --body "$BODY" --query data -o json 2>/dev/null) || ! jq -e 'type == "array"' <<<"$SERVERS" >/dev/null 2>&1; then
  echo "::warning::dns-record-owners: Resource Graph lookup failed; no DNS record treated as service-managed" >&2
  echo '[]'
  exit 0
fi

ip2int() { local IFS=.; read -r a b c d <<<"$1"; echo $(( (a << 24) + (b << 16) + (c << 8) + d )); }
in_cidr() {
  local ip="$1" net="${2%/*}" bits="${2#*/}"
  [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ && "$bits" =~ ^[0-9]+$ ]] || return 1
  local mask=$(( bits == 0 ? 0 : (0xFFFFFFFF << (32 - bits)) & 0xFFFFFFFF ))
  [ $(( $(ip2int "$ip") & mask )) -eq $(( $(ip2int "$net") & mask )) ]
}

RESULT='[]'
while IFS= read -r c; do
  rid=$(jq -r .resourceId <<<"$c"); zone=$(jq -r '.zone | ascii_downcase' <<<"$c")
  zid=$(jq -r '.zoneId | ascii_downcase' <<<"$c"); record=$(jq -r '.record | ascii_downcase' <<<"$c")
  [ "$(jq '.ips | length' <<<"$c")" -gt 0 ] || continue
  while IFS= read -r s; do
    fqdn=$(jq -r .fqdn <<<"$s"); sid=$(jq -r .id <<<"$s"); subnet=$(jq -r .subnetId <<<"$s")
    [ -n "$fqdn" ] && [ -n "$subnet" ] || continue
    target=$("$DIG" +short CNAME "$fqdn" 2>/dev/null | head -1 | tr '[:upper:]' '[:lower:]' | sed 's/\.$//') || target=""
    [ "$target" = "$record.$zone" ] || continue
    prefix=$("$AZ" network vnet subnet show --ids "$subnet" --query "addressPrefix || addressPrefixes[0]" -o tsv 2>/dev/null) || prefix=""
    [ -n "$prefix" ] || continue
    ok=true
    while IFS= read -r ip; do in_cidr "$ip" "$prefix" || ok=false; done < <(jq -r '.ips[]' <<<"$c")
    $ok || continue
    RESULT=$(jq -c --arg r "$rid" --arg o "$sid" --argjson ips "$(jq -c .ips <<<"$c")" '. + [{resourceId: $r, owner: $o, ips: $ips}]' <<<"$RESULT")
    break
  done < <(jq -c --arg z "$zid" '.[] | select((.zoneId // "" | ascii_downcase) == $z)' <<<"$SERVERS")
done < <(jq -c '.[]' <<<"$CANDIDATES")

echo "$RESULT"
