#!/usr/bin/env bash
# pike-platform :: .github/actions/runtime-config/apply-runtime-config.sh
#
# Applies an app's runtime config file (v2 `config-file`) to a Container
# App or Container Apps Job: plain env vars, and Key Vault references
# read at run time through the deploy identity. Declarative: the file is
# the whole set, so variables not in it are removed from the app.
#
# The file is YAML with two optional maps:
#   env:      VARIABLE: plain value (string, number or boolean)
#   secrets:  VARIABLE: name of a secret in the app's own Key Vault
# Every problem in the file is reported (::error) before anything is
# changed.
#
# With PLATFORM_BINDINGS=true (plan B0d), the platform-bindings secret the
# app's unit wrote into its vault (modules/platform-bindings) is read too,
# and its values are added as plain env vars:
#   AZURE_CLIENT_ID                         identity.clientId
#   APPLICATIONINSIGHTS_CONNECTION_STRING   appInsights.connectionString
#   PLATFORM_SERVICEBUS_NAMESPACE           serviceBus.namespace
#   PLATFORM_SERVICEBUS_QUEUE_<QUEUE>       each queue granted
#   PLATFORM_SERVICEBUS_TOPIC_<TOPIC>       each topic granted
#   PLATFORM_SERVICEBUS_SUBSCRIPTION_<TOPIC>  the subscription it receives on
# (<QUEUE>/<TOPIC>: the name upper-cased, other characters as _). The file
# can't also set one of these. These names and the schema versions read
# are this release's constants: a caller pinned to a tag gets that tag's.
#
# A third optional key, `scale` (plan B1, strategy 3.2), sets a Container
# App's replicas and KEDA scale rules:
#   scale:
#     minReplicas: 0
#     maxReplicas: 10            # at most SCALE_MAX_REPLICAS_CEILING
#     rules:                     # the whole set; [] removes every rule
#       - type: azure-servicebus
#         queue: orders-in       # or topic: + subscription:
#         messageCount: 20
#       - type: http             # api-service only (it has ingress)
#         concurrentRequests: 50
#       - type: cron
#         timezone: America/New_York
#         start: "0 6 * * 1-5"
#         end: "0 18 * * 1-5"
#         desiredReplicas: 2
# Rule types are allow-listed (SCALE_RULE_TYPES). A Service Bus rule names
# only an entity: the namespace comes from the platform bindings, the entity
# must be one the component's identity receives on, and KEDA authenticates
# as DEPLOY_IDENTITY_ID (the app's user-assigned identity), never with a
# connection string. Without `scale` the app's scale settings are left as
# the deploy step set them. The ceiling and allow-list are this release's
# constants, like the bindings ones.
#
# On a Container Apps Job with TRIGGER_TYPE=Event (plan B2, strategy 3.2),
# `scale` is the job's event trigger instead: KEDA starts executions for
# messages on a Service Bus queue or subscription, by default one per
# message:
#   scale:
#     minExecutions: 0
#     maxExecutions: 10          # at most SCALE_MAX_REPLICAS_CEILING
#     rules:                     # at least one; azure-servicebus only
#       - type: azure-servicebus
#         queue: orders-in       # or topic: + subscription:
#         messageCount: 1        # messages per execution (default 1)
# The rules are checked and built as for a Container App (same keys,
# bindings and identity), in the job's own rule shape. A Schedule or
# Manual job refuses `scale`; an Event job needs it.
#
# A fourth optional key, `ingress` (plan B3), sets who can reach an app
# with HTTP ingress (api-service):
#   ingress: internal   # only apps in the same Container Apps environment
#   ingress: external   # also callers through the environment's own
#                       # network (its private endpoint or VNet)
# It sets the ingress's `external` flag. Without `ingress` it's left as
# the deploy step set it (create makes it external). Skipped when it
# already matches.
#
# Env: CONFIG_FILE, APP_KIND ("containerapp" or "containerapp job"), APP,
# RG, KEY_VAULT_NAME (needed when the file has secrets or bindings are on),
# DEPLOY_IDENTITY_ID, PLATFORM_BINDINGS ("true" or "false", default
# false), HTTP_INGRESS ("true" when the app has HTTP ingress, so an http
# scale rule and `ingress` mean something; default false), VARS_PREFIX and ENVIRONMENT
# (named in the error when the vault is missing), TRIGGER_TYPE (a job's
# trigger-type: Schedule, Manual or Event; empty for a Container App),
# GITHUB_STEP_SUMMARY (optional).

set -euo pipefail

: "${CONFIG_FILE:?}" "${APP_KIND:?}" "${APP:?}" "${RG:?}"
KEY_VAULT_NAME="${KEY_VAULT_NAME:-}"
DEPLOY_IDENTITY_ID="${DEPLOY_IDENTITY_ID:-}"
PLATFORM_BINDINGS="${PLATFORM_BINDINGS:-false}"
HTTP_INGRESS="${HTTP_INGRESS:-false}"
TRIGGER_TYPE="${TRIGGER_TYPE:-}"

BINDINGS_SECRET=platform-bindings
BINDINGS_SCHEMA_VERSIONS='[1]'
SCALE_RULE_TYPES='["azure-servicebus", "http", "cron"]'
EVENT_JOB_RULE_TYPES='["azure-servicebus"]'
SCALE_MAX_REPLICAS_CEILING=30
CONTAINERAPPS_API_VERSION=2025-07-01

case "$PLATFORM_BINDINGS" in
  true|false) ;;
  *) echo "::error::PLATFORM_BINDINGS must be 'true' or 'false', not '$PLATFORM_BINDINGS'"; exit 1 ;;
esac
case "$HTTP_INGRESS" in
  true|false) ;;
  *) echo "::error::HTTP_INGRESS must be 'true' or 'false', not '$HTTP_INGRESS'"; exit 1 ;;
esac

case "$TRIGGER_TYPE" in
  ""|Schedule|Manual|Event) ;;
  *) echo "::error::TRIGGER_TYPE must be Schedule, Manual or Event, not '$TRIGGER_TYPE'"; exit 1 ;;
esac

case "$APP_KIND" in
  containerapp) kind=(containerapp); job=false; rule_types=$SCALE_RULE_TYPES ;;
  "containerapp job") kind=(containerapp job); job=true; rule_types=$EVENT_JOB_RULE_TYPES ;;
  *) echo "::error::APP_KIND must be 'containerapp' or 'containerapp job', not '$APP_KIND'"; exit 1 ;;
esac

cfg=$(ruby -ryaml -rjson -e 'd = YAML.safe_load(File.read(ARGV[0])) || {}; abort("top level must be a mapping") unless d.is_a?(Hash); puts JSON.dump(d)' "$CONFIG_FILE")

# A job's `scale` is its event trigger (plan B2): only an Event job has one,
# and an Event job can't run without it.
if [ "$job" = true ]; then
  if [ "$TRIGGER_TYPE" = Event ] && ! jq -e 'has("scale")' >/dev/null <<<"$cfg"; then
    echo "::error file=$CONFIG_FILE::trigger-type Event needs a scale section with an azure-servicebus rule: it says which messages start an execution"
    exit 1
  fi
  if [ "$TRIGGER_TYPE" != Event ] && jq -e 'has("scale")' >/dev/null <<<"$cfg"; then
    echo "::error file=$CONFIG_FILE::scale on a job needs trigger-type: Event (a ${TRIGGER_TYPE:-Schedule} job runs on its trigger)"
    exit 1
  fi
fi

problems=$(jq -r --argjson types "$rule_types" --argjson ceiling "$SCALE_MAX_REPLICAS_CEILING" --argjson job "$job" '
  def name_ok: test("^[A-Za-z_][A-Za-z0-9_]*$");
  def int: type == "number" and . == floor;
  def count($min): int and . >= $min;
  def rule_keys: {"azure-servicebus": ["type", "name", "queue", "topic", "subscription", "messageCount", "activationMessageCount"],
                  "http": ["type", "name", "concurrentRequests"],
                  "cron": ["type", "name", "timezone", "start", "end", "desiredReplicas"]}[.];
  # A Container App scales replicas; an Event job, executions (plan B2).
  def scale_problems:
    (if $job then ["minExecutions", "maxExecutions"] else ["minReplicas", "maxReplicas"] end) as [$mn, $mx] |
    if type != "object" then "scale: must be a mapping (\($mn), \($mx), rules)"
    else
      ((keys - [$mn, $mx, "rules"])[] | "scale: unknown key \(.) (allowed: \($mn), \($mx), rules)"),
      (select(.[$mn] | count(0) | not) | "scale.\($mn): must be a whole number, 0 or more"),
      (select(.[$mx] | count(1) | not) | "scale.\($mx): must be a whole number, 1 or more"),
      (select((.[$mx] | count(1)) and .[$mx] > $ceiling) | "scale.\($mx) \(.[$mx]) is above this release'"'"'s ceiling of \($ceiling)"),
      (select((.[$mn] | count(0)) and (.[$mx] | count(1)) and .[$mn] > .[$mx]) | "scale.\($mn) is above \($mx)"),
      (select($job and ((.rules // []) | type == "array" and length == 0)) | "scale.rules: an Event job needs at least one rule"),
      (.[$mx] as $max | .rules // [] |
        if type != "array" then "scale.rules: must be a list"
        else
          (to_entries[] | .key as $i | .value | "scale.rules[\($i)]" as $at |
            if type != "object" then "\($at): must be a mapping"
            elif (.type | type) != "string" or (.type as $t | $types | index($t) | not) then "\($at): type \(.type // "missing") isn'"'"'t allowed (allowed: \($types | join(", ")))"
            else
              .type as $type | ($type | rule_keys) as $allowed |
              ((keys - $allowed)[] | "\($at): unknown key \(.) for \($type)" +
                 (if test("^(connection|connectionFromEnv|namespace|identity|auth|secret)") then ": the platform supplies the namespace and the identity; no connection strings or secrets" else "" end)),
              (select(has("name") and ((.name | type) != "string" or (.name | test("^[a-z][a-z0-9-]{0,48}[a-z0-9]$") | not))) | "\($at).name: lowercase letters, digits and -, starting with a letter"),
              (if .type == "azure-servicebus" then
                 (select((has("queue") | not) and (has("topic") | not)) | "\($at): name a queue, or a topic"),
                 (select(has("queue") and has("topic")) | "\($at): name a queue or a topic, not both"),
                 (select(has("queue") and has("subscription")) | "\($at): subscription goes with topic, not queue"),
                 ((.queue, .topic, .subscription) // empty | select(type != "string" or test("^[A-Za-z0-9][A-Za-z0-9._/-]*$") | not) | "\($at): \(.) isn'"'"'t a Service Bus entity name"),
                 (select(has("messageCount") and (.messageCount | count(1) | not)) | "\($at).messageCount: must be a whole number, 1 or more"),
                 (select(has("activationMessageCount") and (.activationMessageCount | count(0) | not)) | "\($at).activationMessageCount: must be a whole number, 0 or more")
               elif .type == "http" then
                 (select(.concurrentRequests | count(1) | not) | "\($at).concurrentRequests: must be a whole number, 1 or more")
               else
                 ((["timezone", "start", "end"] - (to_entries | map(select(.value | type == "string" and length > 0)) | map(.key)))[] | "\($at).\(.): required (a string)"),
                 (select(.desiredReplicas | count(1) | not) | "\($at).desiredReplicas: must be a whole number, 1 or more"),
                 (select(($max | count(1)) and (.desiredReplicas | count(1)) and .desiredReplicas > $max) | "\($at).desiredReplicas is above maxReplicas")
               end)
            end),
          ([to_entries[] | .key as $i | .value | select(type == "object") | (.name // "\(.type)-\($i + 1)")] | group_by(.) | map(select(length > 1) | .[0])[] | "scale.rules: rule name \(.) is used twice")
        end)
    end;
  [ ((keys - ["env", "secrets", "scale", "ingress"])[] | "unknown key \(.) (allowed: env, secrets, scale, ingress)"),
    (select(has("scale")) | .scale | scale_problems),
    (select(has("ingress") and (.ingress | IN("internal", "external") | not)) | "ingress: must be internal or external, not \(.ingress | tojson)"),
    (.env // {} | to_entries[] | select(.key | name_ok | not) | "env: \(.key) is not a valid variable name"),
    (.env // {} | to_entries[] | select((.value | type) as $t | ["string", "number", "boolean"] | index($t) | not) | "env.\(.key): value must be a string, number or boolean"),
    (.env // {} | to_entries[] | select(.value | tostring | test("\n")) | "env.\(.key): value can'"'"'t contain a newline"),
    (.secrets // {} | to_entries[] | select(.key | name_ok | not) | "secrets: \(.key) is not a valid variable name"),
    (.secrets // {} | to_entries[] | select((.value | type) != "string" or (.value | test("^[0-9A-Za-z-]{1,127}$") | not)) | "secrets.\(.key): must name a Key Vault secret (letters, digits and -)"),
    ((.env // {} | keys) as $e | (.secrets // {} | keys[]) | select(. as $k | $e | index($k)) | "\(.) is in both env and secrets")
  ] | join("\n")' <<<"$cfg")
if [ -n "$problems" ]; then
  while IFS= read -r p; do echo "::error file=$CONFIG_FILE::$p"; done <<<"$problems"
  exit 1
fi

# Platform bindings: read, check and turn into VARIABLE=value lines before
# anything is changed.
BINDING_LINES=""
if [ "$PLATFORM_BINDINGS" = true ]; then
  if [ -z "$KEY_VAULT_NAME" ]; then
    echo "::error::platform-bindings needs the app's Key Vault: set ${VARS_PREFIX:-}AZURE_KEY_VAULT_NAME on the '${ENVIRONMENT:-}' GitHub environment (or pass key-vault-name)"
    exit 1
  fi
  if ! doc=$(az keyvault secret show --vault-name "$KEY_VAULT_NAME" --name "$BINDINGS_SECRET" --query value --output tsv); then
    echo "::error::could not read secret $BINDINGS_SECRET from $KEY_VAULT_NAME: the app's unit writes it once the component has platformBindings on (modules/platform-bindings)"
    exit 1
  fi
  if ! jq -e 'type == "object"' >/dev/null 2>&1 <<<"$doc"; then
    echo "::error::secret $BINDINGS_SECRET in $KEY_VAULT_NAME isn't a JSON object"
    exit 1
  fi
  version=$(jq -r '.schemaVersion // "missing"' <<<"$doc")
  if ! jq -e --argjson known "$BINDINGS_SCHEMA_VERSIONS" '.schemaVersion as $v | $known | index($v)' >/dev/null <<<"$doc"; then
    echo "::error::$BINDINGS_SECRET schemaVersion $version isn't one this build-deploy release reads ($BINDINGS_SCHEMA_VERSIONS): move to a newer release"
    exit 1
  fi
  component=$(jq -r '.component // ""' <<<"$doc")
  if [ "$component" != "$APP" ]; then
    echo "::warning::$BINDINGS_SECRET in $KEY_VAULT_NAME is for component '$component', not '$APP': check the Key Vault variable"
  fi
  if jq -e 'any(.. | strings; explode | any(. < 32 or . == 127))' >/dev/null <<<"$doc"; then
    echo "::error::$BINDINGS_SECRET in $KEY_VAULT_NAME has a value with a newline or control character"
    exit 1
  fi
  BINDING_LINES=$(jq -r '
    def envname: ascii_upcase | gsub("[^A-Z0-9]"; "_");
    [ (.identity.clientId // empty | "AZURE_CLIENT_ID=\(.)"),
      (.appInsights.connectionString // empty | "APPLICATIONINSIGHTS_CONNECTION_STRING=\(.)"),
      (.serviceBus.namespace // empty | "PLATFORM_SERVICEBUS_NAMESPACE=\(.)"),
      (.serviceBus.entities // [] | .[] |
        if .queue then "PLATFORM_SERVICEBUS_QUEUE_\(.queue | envname)=\(.queue)"
        else "PLATFORM_SERVICEBUS_TOPIC_\(.topic | envname)=\(.topic)",
             (select(.subscription) | "PLATFORM_SERVICEBUS_SUBSCRIPTION_\(.topic | envname)=\(.subscription)")
        end)
    ] | unique | .[]' <<<"$doc")
  clash=$(jq -r --arg names "$(cut -d= -f1 <<<"$BINDING_LINES")" '
    ($names | split("\n")) as $b | [(.env // {} | keys[]), (.secrets // {} | keys[])] | map(select(. as $k | $b | index($k))) | unique | join(", ")' <<<"$cfg")
  if [ -n "$clash" ]; then
    echo "::error file=$CONFIG_FILE::platform bindings set $clash: remove them from the file"
    exit 1
  fi
fi

# Ingress (plan B3): only an app with HTTP ingress has one to set.
INGRESS=$(jq -r '.ingress // ""' <<<"$cfg")
if [ -n "$INGRESS" ] && { [ "$HTTP_INGRESS" != true ] || [ "$APP_KIND" != containerapp ]; }; then
  echo "::error file=$CONFIG_FILE::ingress is for an app with HTTP ingress: use build-deploy-api-service (a worker or job has no ingress)"
  exit 1
fi

# Scale (plan B1): check the rules against where the app runs and what the
# platform granted, and build template.scale, before anything is changed.
SCALE=""
if jq -e 'has("scale")' >/dev/null <<<"$cfg"; then
  if [ "$HTTP_INGRESS" != true ] && jq -e '.scale.rules // [] | any(.type == "http")' >/dev/null <<<"$cfg"; then
    echo "::error file=$CONFIG_FILE::an http scale rule needs HTTP ingress: use build-deploy-api-service, or another rule type"
    exit 1
  fi
  if jq -e '.scale.rules // [] | any(.type == "azure-servicebus")' >/dev/null <<<"$cfg"; then
    if [ "$PLATFORM_BINDINGS" != true ]; then
      echo "::error file=$CONFIG_FILE::azure-servicebus scale rules take the namespace from the platform bindings: set platform-bindings: true"
      exit 1
    fi
    if [ -z "$DEPLOY_IDENTITY_ID" ]; then
      echo "::error::azure-servicebus scale rules authenticate as the app's identity: set ${VARS_PREFIX:-}AZURE_DEPLOY_IDENTITY_ID on the '${ENVIRONMENT:-}' GitHub environment (or pass deploy-identity-resource-id)"
      exit 1
    fi
    # Only entities the identity receives on: KEDA reads the count as that
    # identity, and the app would read the messages as it too.
    unbound=$(jq -r --argjson doc "$doc" '
      ($doc.serviceBus.entities // [] | map(select(.access == "receive"))) as $bound |
      .scale.rules | to_entries[] | .key as $i | .value | select(.type == "azure-servicebus") |
      select(. as $r | $bound | any(if $r.queue then .queue == $r.queue
                                    else .topic == $r.topic and (($r.subscription // .subscription) == .subscription) end) | not) |
      "scale.rules[\($i)]: \(.queue // "\(.topic)/\(.subscription // "?")") isn'"'"'t an entity this component receives on in its platform bindings"' <<<"$cfg")
    if [ -n "$unbound" ]; then
      while IFS= read -r p; do echo "::error file=$CONFIG_FILE::$p"; done <<<"$unbound"
      exit 1
    fi
  fi
  # A job's rule is flat ({name, type, identity, metadata}) where an app's
  # is under custom, and defaults to one execution per message.
  SCALE=$(jq -c --argjson doc "${doc:-null}" --arg identity "$DEPLOY_IDENTITY_ID" --argjson job "$job" '
    ($doc.serviceBus.namespace // "" | split(".")[0]) as $ns |
    ($doc.serviceBus.entities // [] | map(select(.access == "receive" and .topic))) as $subs |
    def sb_metadata($default):
      {namespace: $ns}
      + (if .queue then {queueName: .queue}
         else . as $r | {topicName: .topic, subscriptionName: ($r.subscription // ($subs | map(select(.topic == $r.topic)) | .[0].subscription))} end)
      + {messageCount: (.messageCount // $default | tostring)}
      + (if has("activationMessageCount") then {activationMessageCount: (.activationMessageCount | tostring)} else {} end);
    def rule_name($i): .name // "\(.type)-\($i + 1)";
    .scale |
    if $job then {
      minExecutions, maxExecutions,
      rules: [.rules | to_entries[] | .key as $i | .value |
        {name: rule_name($i), type: "azure-servicebus", identity: $identity, metadata: sb_metadata(1)}]
    } else {
      minReplicas, maxReplicas,
      rules: [(.rules // []) | to_entries[] | .key as $i | .value | rule_name($i) as $name |
        if .type == "azure-servicebus" then
          {name: $name, custom: {type: "azure-servicebus", identity: $identity, metadata: sb_metadata(5)}}
        elif .type == "http" then
          {name: $name, http: {metadata: {concurrentRequests: (.concurrentRequests | tostring)}}}
        else
          {name: $name, custom: {type: "cron", metadata: {timezone, start, end, desiredReplicas: (.desiredReplicas | tostring)}}}
        end]
    } end' <<<"$cfg")
fi

# Container Apps secret names: lowercase, at most 20 characters.
ref_name() {
  local n
  n=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  if [ "${#n}" -gt 20 ]; then
    n="${n:0:13}-$(printf '%s' "$1" | { sha256sum 2>/dev/null || shasum -a 256; } | cut -c1-6)"
  fi
  printf '%s' "$n"
}

ENV_ARGS=()
while IFS= read -r kv; do ENV_ARGS+=("$kv"); done < <(jq -r '.env // {} | to_entries[] | "\(.key)=\(.value | tostring)"' <<<"$cfg")
while IFS= read -r kv; do [ -n "$kv" ] && ENV_ARGS+=("$kv"); done <<<"$BINDING_LINES"
SECRET_ARGS=()
while IFS=$'\t' read -r var secret; do
  [ -n "$var" ] || continue
  if [ -z "$KEY_VAULT_NAME" ]; then
    echo "::error file=$CONFIG_FILE::secrets need the app's Key Vault: set ${VARS_PREFIX:-}AZURE_KEY_VAULT_NAME on the '${ENVIRONMENT:-}' GitHub environment (or pass key-vault-name)"
    exit 1
  fi
  ref=$(ref_name "$secret")
  SECRET_ARGS+=("$ref=keyvaultref:https://${KEY_VAULT_NAME}.vault.azure.net/secrets/${secret},identityref:${DEPLOY_IDENTITY_ID}")
  ENV_ARGS+=("$var=secretref:$ref")
done < <(jq -r '.secrets // {} | to_entries[] | [.key, .value] | @tsv' <<<"$cfg")

if [ "${#SECRET_ARGS[@]}" -gt 0 ]; then
  az "${kind[@]}" secret set --name "$APP" --resource-group "$RG" --secrets "${SECRET_ARGS[@]}" --output none
fi
if [ "${#ENV_ARGS[@]}" -gt 0 ]; then
  az "${kind[@]}" update --name "$APP" --resource-group "$RG" --replace-env-vars "${ENV_ARGS[@]}" --output none
else
  az "${kind[@]}" update --name "$APP" --resource-group "$RG" --remove-all-env-vars --output none
fi
# Ingress is app configuration, not revision scope, so changing it adds no
# revision; still skipped when it already matches.
if [ -n "$INGRESS" ]; then
  want=false
  [ "$INGRESS" = external ] && want=true
  current=$(az containerapp ingress show --name "$APP" --resource-group "$RG" --query external --output tsv)
  if [ "$current" = "$want" ]; then
    echo "Ingress already $INGRESS."
  else
    az containerapp ingress update --name "$APP" --resource-group "$RG" --type "$INGRESS" --output none
  fi
fi
# Scale goes through ARM: the CLI sets at most one rule and can't give it
# an identity on every rule. Only template.scale (an app) or the trigger
# (a job) changes; skipped when it already matches, so it doesn't add a
# revision every deploy.
wait_succeeded() {
  local state=""
  for _ in $(seq 1 60); do
    state=$(az rest --method get --url "$1" --query properties.provisioningState --output tsv)
    case "$state" in
      Succeeded) return 0 ;;
      Failed|Canceled) echo "::error::setting $2 left $APP $state"; exit 1 ;;
    esac
    sleep 5
  done
  echo "::error::$APP still provisioning 5 minutes after setting $2"
  exit 1
}
# Compare what this file sets; Azure returns nulls, empty lists and
# identity IDs in its own case.
NORM='def norm: walk(if type == "object" then with_entries(select(.value != null and .value != [])) | (if has("identity") then .identity |= ascii_downcase else . end) else . end);'
if [ -n "$SCALE" ] && [ "$job" = false ]; then
  sub=$(az account show --query id --output tsv)
  url="https://management.azure.com/subscriptions/${sub}/resourceGroups/${RG}/providers/Microsoft.App/containerApps/${APP}?api-version=${CONTAINERAPPS_API_VERSION}"
  tmpl=$(az rest --method get --url "$url" --query properties.template --output json)
  if jq -e --argjson want "$SCALE" "$NORM"'
      (.scale // {} | {minReplicas, maxReplicas, rules: (.rules // [])} | norm) == ($want | norm)' >/dev/null <<<"$tmpl"; then
    echo "Scale already as in $CONFIG_FILE."
  else
    # Drop nulls: in a merge patch, null means delete. Keeps any scale
    # setting the file doesn't name (polling interval, cooldown).
    body=$(jq -c --argjson want "$SCALE" '{properties: {template: (.scale = ((.scale // {}) + $want) | del(.revisionSuffix) | with_entries(select(.value != null)))}}' <<<"$tmpl")
    az rest --method patch --url "$url" --body "$body" --output none
    wait_succeeded "$url" scale
  fi
fi
# An Event job (plan B2): the workflow creates it Manual, and this sets the
# Event trigger with its rules, clearing the other triggers' config (the
# same switch the workflow's trigger-type step makes between Schedule and
# Manual). One message at a time per execution: parallelism and
# completion count 1.
if [ -n "$SCALE" ] && [ "$job" = true ]; then
  sub=$(az account show --query id --output tsv)
  url="https://management.azure.com/subscriptions/${sub}/resourceGroups/${RG}/providers/Microsoft.App/jobs/${APP}?api-version=${CONTAINERAPPS_API_VERSION}"
  conf=$(az rest --method get --url "$url" --query properties.configuration --output json)
  if jq -e --argjson want "$SCALE" "$NORM"'
      .triggerType == "Event" and .eventTriggerConfig.parallelism == 1 and .eventTriggerConfig.replicaCompletionCount == 1 and
      (.eventTriggerConfig.scale // {} | {minExecutions, maxExecutions, rules: (.rules // [])} | norm) == ($want | norm)' >/dev/null <<<"$conf"; then
    echo "Event trigger already as in $CONFIG_FILE."
  else
    # Keeps any trigger setting the file doesn't name (polling interval).
    body=$(jq -c --argjson want "$SCALE" '{properties: {configuration: {
      triggerType: "Event",
      eventTriggerConfig: {parallelism: 1, replicaCompletionCount: 1, scale: ((.eventTriggerConfig.scale // {}) + $want | with_entries(select(.value != null)))},
      manualTriggerConfig: null, scheduleTriggerConfig: null}}}' <<<"$conf")
    az rest --method patch --url "$url" --body "$body" --output none
    wait_succeeded "$url" "the event trigger"
  fi
fi
{
  echo "### Runtime config applied from \`$CONFIG_FILE\`"
  echo "Env vars (names only): $(jq -r '.env // {} | keys | join(", ")' <<<"$cfg")"
  echo "Key Vault references: $(jq -r '.secrets // {} | keys | join(", ")' <<<"$cfg")"
  if [ "$PLATFORM_BINDINGS" = true ]; then
    echo "Platform bindings from \`$BINDINGS_SECRET\` (names only): $(cut -d= -f1 <<<"$BINDING_LINES" | paste -sd, - | sed 's/,/, /g')"
  fi
  if [ -n "$INGRESS" ]; then
    echo "Ingress: $INGRESS"
  fi
  if [ -n "$SCALE" ] && [ "$job" = false ]; then
    echo "Scale: $(jq -r '"\(.minReplicas) to \(.maxReplicas) replicas; rules: " + ([.rules[] | "\(.name) (\(.custom.type // "http"))"] | if length == 0 then "none" else join(", ") end)' <<<"$SCALE")"
  fi
  if [ -n "$SCALE" ] && [ "$job" = true ]; then
    echo "Event trigger: $(jq -r '"\(.minExecutions) to \(.maxExecutions) executions; rules: " + ([.rules[] | "\(.name) (\(.metadata.queueName // "\(.metadata.topicName)/\(.metadata.subscriptionName)"))"] | join(", "))' <<<"$SCALE")"
  fi
} >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
