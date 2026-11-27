# Input: a compiled ARM template (`az bicep build --stdout`). Output: the
# resource provider namespaces it deploys, found by walking every resource,
# including the inline templates of nested deployments (Bicep modules,
# AVM modules and their own modules, at any depth):
#   {providers: [{namespace, types, crossSubscription}], unresolved: [...]}
# crossSubscription: every resource of that namespace sits in a nested
#   deployment that names its own subscriptionId (e.g. a private DNS zone
#   link in the hub). Those deploy into another subscription, so the unit's
#   own subscription doesn't need them.
# unresolved: nested deployments with a templateLink instead of an inline
#   template (template specs, URIs). Bicep inlines local and br: modules, so
#   none exist today; they're reported, never silently skipped.
# Namespaces are grouped case-insensitively (ARM accepts Microsoft.insights
# and Microsoft.Insights alike); the first spelling seen is kept.
# switchedOff: resources (usually nested deployments) whose condition is
#   off for this unit, so nothing under them deploys and their providers
#   are not required. Found 2026-11-06: A4 added a messaging module to
#   app-platform-stack behind if (!empty(serviceBusNamespaceName)), and the
#   pre-flight wanted Microsoft.ServiceBus on Field Services Non-Prod,
#   which deploys no Service Bus at all.
#
# Conditions are resolved only when that is certain, otherwise the
# resource counts (the old behaviour). Resolved forms:
#   [not(empty(parameters('X')))]  off when X is known and empty
#   [parameters('X')]              off when X is known and false
#   false                          off
# X is known when the unit's parameter file sets it to a literal, or
# leaves it unset and the template default is a literal. A nested
# deployment passes a parameter on when it is a literal or exactly
# [parameters('Y')] of a known Y. Anything else is unknown.
# Pass the unit's parameter values with --argjson params '{name: value}'.
# Without it (null) every parameter is unknown and nothing is skipped.

# languageVersion 2.0 (symbolic names) keeps resources in an object.
# The symbolic name rides along as $symbol, for messages.
def resource_list: (.resources // []) | if type == "object" then [to_entries[] | .value + {"$symbol": .key}] else . end;

# A nested deployment that names a subscription other than its parent's.
def other_subscription:
  (.subscriptionId // null) as $s
  | $s != null and $s != "[subscription().subscriptionId]";

# A nested template is inline, or (AVM modules that loadJsonContent() a
# shared template) "[variables('$fxv#0')]" naming one of the parent's
# variables.
def nested_template($vars):
  .properties.template as $t
  | if ($t | type) == "object" then $t
    elif ($t | type) == "string" and ($t | test("^\\[variables\\('[^']+'\\)\\]$")) then
      ($vars[$t | capture("^\\[variables\\('(?<v>[^']+)'\\)\\]$").v] // null)
      | if type == "object" then . else null end
    else null end;

# An ARM expression string: starts with [ but not the [[ escape.
def is_expr: type == "string" and startswith("[") and (startswith("[[") | not);

def param_ref: capture("^\\[parameters\\('(?<p>[^']+)'\\)\\]$").p;

# Known parameter values for one template: {name: {v: value}}. A name
# missing from the result is unknown. $given is the same shape for the
# values passed in (null: nothing known, not even defaults).
def param_env($given):
  if $given == null then {}
  else
    (.parameters // {}) | with_entries(
      .key as $k
      | if $given | has($k) then .value = $given[$k]
        elif (.value | has("defaultValue")) and (.value.defaultValue | is_expr | not) then .value = {v: .value.defaultValue}
        else empty end)
  end;

# What a nested deployment passes to its template ({name: {v}}), from
# the parent env. null for an outer-scope nested template, which reads the
# parent parameters directly.
def passed($env):
  if (.properties.expressionEvaluationOptions.scope // "outer") != "inner" then null
  else
    # parameters can itself be one expression; then nothing is known.
    (.properties.parameters // {}) | if type != "object" then {} else . end
    | with_entries(
      .value as $p
      | if ($p | type) != "object" or (($p | has("value")) | not) then empty
        elif ($p.value | is_expr | not) then .value = {v: $p.value}
        elif ($p.value | test("^\\[parameters\\('[^']+'\\)\\]$")) and ($env | has($p.value | param_ref)) then .value = $env[$p.value | param_ref]
        else empty end)
  end;

def is_empty_value: . == null or . == "" or . == [] or . == {};

# true only when the condition is certainly off for this unit.
def switched_off($env):
  .condition as $c
  | if $c == false then true
    elif ($c | type) != "string" then false
    elif ($c | test("^\\[not\\(empty\\(parameters\\('[^']+'\\)\\)\\)\\]$")) then
      ($c | capture("parameters\\('(?<p>[^']+)'\\)").p) as $p
      | ($env | has($p)) and ($env[$p].v | is_empty_value)
    elif ($c | test("^\\[parameters\\('[^']+'\\)\\]$")) then
      ($c | param_ref) as $p
      | ($env | has($p)) and ($env[$p].v == false)
    else false end;

# $env: known parameter values of the template being walked; $known:
# false when nothing is known (no parameter file), so nothing is skipped.
def walk_template($cross; $env; $known):
  (.variables // {}) as $vars
  | resource_list[] as $r
  | if $known and ($r | switched_off($env)) then
      {switchedOff: ($r["$symbol"] // $r.name // "?")}
    elif (($r.type // "") | ascii_downcase) == "microsoft.resources/deployments" then
      ($cross or ($r | other_subscription)) as $c
      | ($r | nested_template($vars)) as $t
      | if $t != null then
          ($r | passed($env)) as $p
          | $t | walk_template($c; if $p == null then $env else param_env($p) end; $known)
        else
          {unresolved: ($r.name // "?")}
        end
    else
      {type: $r.type, cross: $cross},
      # Pre-symbolic-name child resources declared inline.
      ({resources: ($r.resources // []), variables: $vars} | walk_template($cross; $env; $known))
    end;

# Microsoft.Storage/storageAccounts -> Microsoft.Storage. An old-style
# extension type (.../providers/Microsoft.Insights/diagnosticSettings)
# needs its extension namespace too.
def namespaces:
  split("/") as $s
  | $s[0],
    ( range(1; $s | length) as $i
      | select(($s[$i] | ascii_downcase) == "providers" and ($s[$i + 1] // "" | contains(".")))
      | $s[$i + 1] );

($ARGS.named.params // null) as $params
| [ walk_template(false; param_env($params | if . == null then null else map_values({v: .}) end); $params != null) ] as $found
| {
    providers: [
      $found[] | select(.type) | .cross as $c | (.type | namespaces) as $ns | {ns: $ns, type: .type, cross: $c}
    ]
    | group_by(.ns | ascii_downcase)
    | map({
        namespace: .[0].ns,
        types: (map(.type) | unique),
        crossSubscription: all(.[]; .cross)
      }),
    unresolved: [ $found[] | select(.unresolved) | .unresolved ] | unique,
    switchedOff: [ $found[] | select(.switchedOff) | .switchedOff ] | unique
  }
