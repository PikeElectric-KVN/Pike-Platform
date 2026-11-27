# Curation for `az group export` ARM JSON before it becomes a draft adoption
# unit (ci/units/scaffold-adoption.sh). Exports include large amounts of
# platform-default and Azure-managed state that isn't configuration.
# Codifying it buries the real config (the first real export, Field Services
# - Non-Prod on 2026-09-27, was ~90% defaults) or is actively wrong (secrets).
#
# Every rule names a reason. Dropped resources are reported, never silently
# lost. Dropping a child resource from an adoption unit is safe: incremental
# what-if and detachAll stacks leave undeclared resources alone.
#
# Input: an ARM template. Output: {template, dropped: [{rule, type, name}]}.

def lc: ascii_downcase;
def leaf: split("/") | last;

def rule_for($r):
  ($r.type | lc) as $t
  | ($r.name | tostring) as $n
  | if $t == "microsoft.keyvault/vaults/secrets" then
      "secret: secrets never belong in code; values are managed outside Git"
    elif $t == "microsoft.keyvault/vaults/keys" then
      "key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one"
    elif $t == "microsoft.operationalinsights/workspaces/tables" and (($n | leaf) | test("_CL$") | not) then
      "log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)"
    elif $t == "microsoft.storage/storageaccounts/tableservices/tables"
         and (($n | leaf) | test("^(SchemasTable|WADDiagnosticInfrastructureLogsTable|WADPerformanceCountersTable|WADWindowsEventLogsTable|WADMetricsPT1[HM]P10DV2S[0-9]{8}|LinuxsyslogVer2v0|LinuxMemoryVer2v0|LinuxDiskVer2v0|LinuxCpuVer2v0)$")) then
      "wad-diagnostics-table: a table the classic Azure Diagnostics (WAD/IaaSDiagnostics on Windows, LinuxDiagnostic on Linux) VM extension creates automatically in its configured storage account, not created by ARM. The fixed infrastructure tables (SchemasTable, WADDiagnosticInfrastructureLogsTable, WADPerformanceCountersTable, WADWindowsEventLogsTable, and the Linux extension's four fixed counter tables) and the rolling WADMetricsPT1HP10DV2S<date>/WADMetricsPT1MP10DV2S<date> metrics tables (one per 10-day window, accumulating for as long as the extension has been enabled) are the extension's well-known, fixed table-naming convention -- same shape as log-analytics-builtin-table and azure-functions-diagnostic-table, one layer down at the classic-diagnostics storage account. Found twice independently in the same Microsoft Azure Enterprise adoption, 2026-10-06: 746 on Pike-DMZ, 794 on Pike-DevelopementServers and 1132 on Pike-Perimeter (batch 3/6), and 1296 on Pike-Servers / 908 on Pike-StagingServers (batch 4/6) -- in every case the export's own resource count alone tripped Bicep's decompiler max-resources (800) limit (and, for Pike-Servers/Pike-StagingServers, ARM's own non-configurable 800-resource deployment limit too), the same failure mode as GAPS #82's rg-migration"
    elif $t == "microsoft.storage/storageaccounts/tableservices/tables" and (($n | leaf) | test("^AzureFunctionsDiagnosticEvents[0-9]{6}$")) then
      "azure-functions-diagnostic-table: a monthly diagnostic-events table (YYYYMM suffix) the Functions host creates and retires on its own schedule, not created by ARM. Found 2026-10-05 on rwwhgsa001 (Research and Development adoption): the export captured AzureFunctionsDiagnosticEvents202606, which the host had already rotated out by the time what-if ran minutes later, so the unit reported it as a resource to create -- the same host-managed-churn shape as log-analytics-builtin-table and avd-session-host"
    elif $t == "microsoft.operationalinsights/workspaces/savedsearches" then
      "log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand"
    elif $t == "microsoft.dbforpostgresql/flexibleservers/configurations" and (($n | leaf) | test("^server_version(_num)?$")) then
      "postgres-engine-version: server_version and server_version_num report the running PostgreSQL version, which Azure changes during managed minor-version upgrades. They are read-only outputs, not settable parameters, so no template can hold them steady"
    elif $t == "microsoft.dbforpostgresql/flexibleservers/configurations" and ($r.properties.source // "") == "system-default" then
      "postgres-default-parameter: server parameter at its system default"
    elif $t == "microsoft.dbforpostgresql/flexibleservers/backups" then
      "azure-managed-backup: backups are created and expired by Azure"
    elif ($t | endswith("/raipolicies")) and (($n | leaf | lc) | startswith("microsoft.")) then
      "system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- \"This is system policy which can't be updated\" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept"
    elif $t == "microsoft.containerregistry/registries/scopemaps" and (($n | leaf) | startswith("_repositories_")) then
      "acr-system-scope-map: system-defined _repositories_* scope map"
    elif $t == "microsoft.network/privatednszones/soa" then
      "dns-soa: SOA record is created automatically with the zone"
    elif $t == "microsoft.web/sites/functions" or $t == "microsoft.web/sites/slots/functions" then
      "app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it"
    elif $t == "microsoft.web/sites/deployments" or $t == "microsoft.web/sites/slots/deployments" then
      "app-deployment-history: a record of a past deploy (Kudu), not configuration"
    elif ($t | test("^microsoft\\.storagesync/storagesyncservices/registeredservers")) then
      "storage-sync-registered-server: an on-prem file server registered by the Azure File Sync agent, not created by ARM. Its properties are agent telemetry (lastHeartBeat, agentVersion, serverOSVersion) and the agent re-registers them, so they drift constantly. Same shape as arc-machine"
    elif ($t | startswith("microsoft.hybridcompute/machines")) then
      "arc-machine: an on-prem server registered by the Connected Machine agent, not created by ARM; its properties (osInstallDate, agent version, status) are agent telemetry, and the agent re-registers them. The prefix match also covers the machine's children: extensions, licenseProfiles and runcommands. runcommands matter most -- each one is an imperative script that already ran on the server (IT Infrastructure has 151, on domain controllers, SQL, file and print servers), so a template that declared them would re-execute them on a later deploy"
    elif ($t | startswith("microsoft.azurearcdata/sqlserverinstances")) then
      "arc-sql-instance: a SQL Server instance, database or availability group discovered on an Arc-connected machine by the SQL Server extension, not created by ARM. Its properties are inventory and telemetry (edition, version, patch level, last inventory upload) and the extension re-reports them. Same shape as arc-machine, one layer up: the machine is the projection of the server, this is the projection of what is running on it"
    elif ($t | test("^microsoft\\.connectedvmwarevsphere/vcenters/inventoryitems")) then
      "vcenter-inventory-item: a VM, datastore, host or network discovered in vCenter by the Arc resource bridge, not created by ARM. These do not appear in az resource list but the export emits every one (rg-arc-vcenter reports 3 resources and exports 558, 555 of them inventory items), so without this rule a three-resource group scaffolds into an unreviewable unit that drifts on every vCenter change"
    elif ($t | test("^microsoft\\.storage/storageaccounts/(blob|queue|table|file)services$"))
         and (($r.properties // {}) == {"cors": {"corsRules": []}}) then
      "storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits"
    elif ($n | tostring | lc | test("-azurebatch-cloudservice")) then
      "azure-batch-pool-infrastructure: a load balancer, public IP or NSG that Azure Batch creates for a pool (GUID-prefixed, tagged BatchAccountName/PoolName). Batch creates and destroys them with the pool, so a unit that declares them drifts whenever the pool changes. Same shape as avd-session-host"
    elif $t == "microsoft.automation/automationaccounts/runtimeenvironments/packages"
         and ((($r.properties // {}).contentLink // {}) == {}) then
      "automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on"
    elif ($t | startswith("microsoft.compute/virtualmachinescalesets/virtualmachines")) then
      "vmss-instance: an individual VM the scale set created from its model, and that instance's extensions. The set creates, replaces and removes them as it scales, so which instances exist is runtime state, not configuration -- a unit declaring them drifts on every scale event. Same shape as avd-session-host. Found 2026-09-30 on rg-sccm-cmg, where the exported instances also stopped the template decompiling at all: each one references its own scale set (BCP062, BCP079)"
    elif $t == "microsoft.desktopvirtualization/hostpools/sessionhosts" then
      "avd-session-host: a registration created when a VM joins the host pool; its state is runtime telemetry (sessions, heartbeat, agent version) and the fleet is managed by the host pool and scaling plans, not by code"
    elif $t == "microsoft.alertsmanagement/smartdetectoralertrules" and (($n | tostring) | startswith("Failure Anomalies - ")) then
      "app-insights-smart-detector: Application Insights creates a \"Failure Anomalies - <component>\" rule automatically with every component, and recreates it. Same shape as app-insights-default. A rule somebody wrote will not carry that name prefix, so it is kept"
    elif $t == "microsoft.insights/components/proactivedetectionconfigs" then
      "app-insights-default: default smart-detection rules"
    elif $t == "microsoft.automation/automationaccounts/jobs" then
      "automation-job-history: a record of a past runbook execution, not configuration -- same shape as app-deployment-history. Found 2026-10-05 on rg-itsec-okta, where az group export also silently drops the job's actual runtime parameters (exported with no properties.parameters at all), so even a kept declaration could never match live"
    elif $t == "microsoft.compute/virtualmachines/extensions"
         and (($n | leaf) == "VMSnapshot")
         and (($r.properties.publisher // "") == "Microsoft.Azure.RecoveryServices") then
      "azure-backup-vmsnapshot: the Azure Backup VMSnapshot extension's settings are a one-shot payload for whichever backup job last ran -- commandStartTimeUTCTicks, taskId, and objectStr's embedded restore-point name (AZUREBACKUP_<timestamp>) and OperationId all change on every scheduled backup, and customSettings carries its own rotating backupTaskId. Same shape as automation-job-history and app-deployment-history: a record of a specific past/current operation, not configuration a template can hold steady. Found 2026-10-06 on Pike-SQL-Staging (Microsoft Azure Enterprise batch 4/6): DCV-DYNCLSTG2, DCV-FINCLSTAGE, DCV-SQLCLSTAGE and DCV-WEBSTGSQL all carried one, confirmed against az resource show that every churning field had already moved since the export"
    else null end;

# Network children that az group export emits twice: inline in the parent
# (vnet.properties.subnets, routeTable.properties.routes,
# nsg.properties.securityRules, ...) AND as separate child resources that
# reference each other. That's a dependency cycle Bicep can't compile (first
# seen 2026-09-27 on Field Services - Non-Prod's network RGs, and 2026-09-28
# on Prod's VNet, route table and 18 NSG rules). Keep the inline form. It's
# also the safe one: per ADR-0006, a VNet redeployed without its subnets
# tries to remove them.
def inline_children:
  { "microsoft.network/virtualnetworks/subnets": ["microsoft.network/virtualnetworks", "subnets"],
    "microsoft.network/virtualnetworks/virtualnetworkpeerings": ["microsoft.network/virtualnetworks", "virtualNetworkPeerings"],
    "microsoft.network/routetables/routes": ["microsoft.network/routetables", "routes"],
    "microsoft.network/networksecuritygroups/securityrules": ["microsoft.network/networksecuritygroups", "securityRules"],
    "microsoft.network/loadbalancers/backendaddresspools": ["microsoft.network/loadbalancers", "backendAddressPools"],
    "microsoft.network/loadbalancers/frontendipconfigurations": ["microsoft.network/loadbalancers", "frontendIPConfigurations"],
    "microsoft.network/loadbalancers/loadbalancingrules": ["microsoft.network/loadbalancers", "loadBalancingRules"],
    "microsoft.network/loadbalancers/probes": ["microsoft.network/loadbalancers", "probes"],
    "microsoft.network/loadbalancers/inboundnatrules": ["microsoft.network/loadbalancers", "inboundNatRules"],
    "microsoft.network/loadbalancers/outboundrules": ["microsoft.network/loadbalancers", "outboundRules"],
    # An ExpressRoute circuit carries its authorizations and peerings inline
    # as well, and the export writes both forms. Found 2026-09-30 on the hub
    # (rg-hub-network), where er-flex-atl3 and er-flex-clt4 each hold 5
    # authorizations and 1 peering: 12 standalone children, every one of them
    # in a cycle with its own circuit (BCP080).
    "microsoft.network/expressroutecircuits/authorizations": ["microsoft.network/expressroutecircuits", "authorizations"],
    "microsoft.network/expressroutecircuits/peerings": ["microsoft.network/expressroutecircuits", "peerings"],
    # Not a network type, and the inline copy is three levels down rather than
    # directly under properties -- hence the dotted path above. A scale set
    # carries its extensions inside the VM profile, and the export writes them
    # there AND as standalone child resources. Found 2026-09-30 on rg-sccm-cmg,
    # where the duplicate pair made what-if report a phantom change to
    # extensions[0].settings.port: the standalone children are applied in their
    # own order, so the diff lands on whichever index they shift.
    "microsoft.compute/virtualmachinescalesets/extensions": ["microsoft.compute/virtualmachinescalesets", "virtualMachineProfile.extensionProfile.extensions"] };

# Read-only back-references. Azure computes these and returns them on GET,
# so `az group export` writes them out, but they can't be set in a template.
# Worse, the export adds a matching dependsOn, so the pair reference each
# other and Bicep refuses to compile (BCP080). First seen 2026-09-28 on
# Vendor VDI: every NAT gateway's public IP carried properties.natGateway
# pointing back at the gateway, while the gateway legitimately references the
# IP. The forward reference is the real, settable one, so the back-reference
# is stripped along with any dependsOn it created.
def readonly_backrefs:
  { "microsoft.network/publicipaddresses": ["natGateway", "ipConfiguration"],
    "microsoft.network/networksecuritygroups": ["subnets", "networkInterfaces", "flowLogs"],
    "microsoft.network/routetables": ["subnets"],
    "microsoft.network/virtualnetworks/subnets": ["ipConfigurations", "privateEndpoints"],
    # Nested form "a[].b": the server-assigned id on each connection, which
    # decompiles into a reference to the endpoint's own declaration (BCP079).
    "microsoft.network/natgateways": ["subnets"],
    # Exported as the default {enabled:false}, which live never returns.
    "microsoft.storage/storageaccounts/blobservices/containers": ["immutableStorageWithVersioning"],
    # Same shape as the publicIPAddresses entry above, one type across: a NAT
    # gateway references its prefixes, and the export writes a natGateway
    # back-reference onto each prefix, so the pair cannot compile. Found
    # 2026-09-30 on the hub: pip-prefix-hub <-> ngw-hub.
    "microsoft.network/publicipprefixes": ["natGateway"],
    # An availability set's properties.virtualMachines is Azure's own
    # computed list of which VMs currently declare this set in their
    # properties.availabilitySet.id -- membership is set from the VM side
    # only; the set resource has no settable member list. The export also
    # writes a matching dependsOn from the set onto each member VM, so the
    # pair forms the same set-references-VM / VM-references-set cycle as the
    # publicIPAddresses <-> natGateway case above (BCP080). Found 2026-10-06
    # independently twice in the same Microsoft Azure Enterprise adoption:
    # on Storm_AV (members DCV-PikeStorm01/02/03, Pike-PerimeterProd, batch
    # 3/6) and on Pike-Servers (UIPath_availabilitySet <-> AZUV-DC01NEW,
    # batch 4/6).
    "microsoft.compute/availabilitysets": ["virtualMachines"] };

# Every resourceId(...) string anywhere inside a value.
def ids_in: [ .. | strings | select(test("resourceId\\(")) ];

# Rewrite "[concat(resourceId('Parent/Type','parent'), '/children/name')]" into
# "[resourceId('Parent/Type/children','parent','name')]". Identical meaning,
# but decompile renders the concat form as ${parent.id}, which is a
# self-reference when it appears inside that same parent (BCP079) - e.g. a
# load balancer rule pointing at its own frontend config or probe, or a
# private endpoint connection's own id. Rewriting keeps the reference rather
# than deleting it. Applied to every string, since the two forms are
# equivalent wherever they appear.
# az group export omits an env var's value when it is the empty string,
# leaving {"name": "X"} with neither value nor secretRef. ARM then rejects
# the whole template with ContainerAppEnvVarValueMissing, so the unit can
# never reach zero diff. Seen on Dotkonnekt Dev and UAT (2026-09-29), six
# env vars on one app. An empty string is a real, intentional value --
# restore it rather than dropping the variable, which would change the
# app's configuration.
def restore_empty_env($r):
  if ($r.type | lc) == "microsoft.app/containerapps" then
    $r | (.properties.template.containers[]?.env[]?) |=
      (if (type == "object") and has("name") and (has("value") | not) and (has("secretRef") | not)
       then . + {value: ""} else . end)
  else $r end;

# A Container App secret declared with neither value nor keyVaultUrl: the
# same shape as the Key Vault secret rule above, one layer in -- az group
# export can return the secret's name (it's metadata) but never its value,
# and a secrets entry with neither is invalid (ContainerAppSecretInvalid:
# "value or keyVaultUrl and identity should be provided"), so the unit can
# never reach zero diff. Unlike readonly_backrefs this can't just be left
# out: an env var's secretRef pointing at a secret the template no longer
# declares fails its own validation, so any env var referencing a dropped
# secret is dropped with it -- the same "goes as a whole rather than
# declared pointing nowhere" call as secret_properties above. Found
# 2026-10-05 on kiranbase-postgres (Research and Development adoption):
# postgres-password, exported as {"name": "postgres-password"} with no
# value, referenced by the POSTGRES_PASSWORD env var via secretRef.
def strip_valueless_container_secrets($r):
  if ($r.type | lc) != "microsoft.app/containerapps" then {r: $r, stripped: []}
  else
    ($r.properties.configuration.secrets // []) as $secrets
    | [ $secrets[] | select((has("value") or has("keyVaultUrl")) | not) | .name ] as $valueless
    | if ($valueless | length) == 0 then {r: $r, stripped: []}
      else
        {
          r: ($r
              | .properties.configuration.secrets |= [ .[] | select((.name as $n | $valueless | index($n)) | not) ]
              | (.properties.template.containers // []) |= map(
                  if (.env // null) == null then . else
                    .env |= [ .[] | select(((.secretRef // null) as $sr | $sr == null or ($valueless | index($sr) | not))) ]
                  end)),
          stripped: [ $valueless[] | {type: $r.type, name: $r.name,
            path: "properties.configuration.secrets (name=\(.)): value not returned by export; any env var referencing it via secretRef was dropped too"} ]
        }
      end
  end;

def rewrite_child_ids:
  walk(if type == "string"
       then (capture("^\\[concat\\(resourceId\\('(?<pt>[^']+)', ?'(?<pn>[^']+)'\\), ?'/(?<seg>[^/]+)/(?<cn>[^']+)'\\)\\]$") // null) as $m
            | if $m == null then . else "[resourceId('\($m.pt)/\($m.seg)', '\($m.pn)', '\($m.cn)')]" end
       else . end);

# Properties whose value is a credential. The export reproduces them
# faithfully, which is exactly the problem: adoption would commit a live
# secret to Git. Unlike readonly_backrefs above these are perfectly settable
# -- we strip them because they must not be in code, not because ARM rejects
# them -- so each one leaves a gap what-if will report, and that gap needs a
# noise entry with a stated reason.
#
# An ExpressRoute authorization IS its key: the key is what a peered
# subscription redeems to create a connection into the circuit. An
# authorization declared without one describes nothing, the same way an
# Automation package with an empty contentLink does. Found 2026-09-30 on the
# hub, where the export carried 10 live keys across er-flex-atl3 and
# er-flex-clt4. Decided with Joel: curate them out and keep the rest of the
# hub, rather than excluding the resource group. See GAPS #79.
def secret_properties:
  { "microsoft.network/expressroutecircuits": ["authorizations"],
    # An action group's webhook and Logic App receivers hold the target URL
    # with its signature embedded -- a Power Automate or Logic App trigger
    # URL is a bearer credential, and anyone holding it can fire the flow.
    # The signature cannot be separated from the URL, so the receiver goes as
    # a whole rather than being declared pointing nowhere. Found 2026-09-30
    # on ag-vm-start-failure-webhook in Shared Services; the same shape as
    # the three units-billing action groups already on main (GAPS #79),
    # which this rule will strip when they are re-scaffolded during that
    # remediation.
    "microsoft.insights/actiongroups": ["webhookReceivers", "logicAppReceivers"] };

# Genuine mutual reference, not an export artifact: a Log Analytics
# workspace's defaultDataCollectionRuleResourceId points at its default DCR,
# and that DCR's destinations.logAnalytics[].workspaceResourceId points back
# at the workspace. Both properties are real config and are kept. The export
# also emits a matching dependsOn on each side (dropped below -- it's
# deployment-order metadata, not a resource property, so dropping it changes
# nothing what-if compares). That alone isn't enough: `az bicep decompile`
# links any "[resourceId('type','literal-name')]" string to the matching
# declared resource as a symbolic `<symbol>.id` reference whenever it
# recognizes the target, regardless of dependsOn, and Bicep then refuses to
# compile the resulting dependency cycle (BCP080). Rewriting the DCR's
# back-reference to the explicit-scope 4-arg resourceId() form (same
# resource ID at deploy time) stops the decompiler from recognizing and
# linking it, which breaks the cycle while keeping the workspace's forward
# reference symbolic. Found 2026-10-05 on rg-itsec-sentinel
# (law-itsec-sentinel <-> DefaultWorkSpaceRule).
def break_mutual_dependson($r):
  ($r.type | lc) as $t
  | if $t == "microsoft.operationalinsights/workspaces" and ($r | has("dependsOn")) then
      $r | .dependsOn |= map(select(test("microsoft\\.insights/datacollectionrules"; "i") | not))
    elif $t == "microsoft.insights/datacollectionrules" and ($r | has("dependsOn")) then
      $r
      | .dependsOn |= map(select(test("microsoft\\.operationalinsights/workspaces"; "i") | not))
      | walk(if type == "string"
             then (capture("^\\[resourceId\\('Microsoft\\.OperationalInsights/workspaces', ?'(?<n>[^']+)'\\)\\]$") // null) as $m
                  | if $m == null then .
                    else "[resourceId(subscription().subscriptionId, resourceGroup().name, 'Microsoft.OperationalInsights/workspaces', '\($m.n)')]" end
             else . end)
    else $r end;

def strip_backrefs($r):
  ($r.type | lc) as $t
  | ((readonly_backrefs[$t] // []) + (secret_properties[$t] // [])) as $paths
  # A path is either "key" (a whole property) or "key[].child" (a field on
  # each element of an array property).
  | [ $paths[] as $p
      | ($p | split("[].")) as $parts
      | select(($r.properties // {}) | has($parts[0]))
      | select(($parts | length) == 1 or any(($r.properties[$parts[0]] // [])[]; has($parts[1])))
      | $p ] as $present
  | if ($present | length) == 0 then {r: $r, stripped: []}
    else
      ([ $present[] as $p | ($p | split("[].")) as $parts
         | if ($parts | length) == 1 then ($r.properties[$parts[0]] | ids_in[]) else empty end ] | unique) as $goneIds
      | {r: ($r
             | .properties |= (reduce $present[] as $p (.;
                 ($p | split("[].")) as $parts
                 | if ($parts | length) == 1 then del(.[$parts[0]])
                   else .[$parts[0]] |= map(del(.[$parts[1]])) end))
             | if has("dependsOn") then .dependsOn |= map(select(. as $d | $goneIds | index($d) | not)) else . end),
         stripped: [ $present[] | {type: $r.type, name: $r.name, path: ("properties." + .)} ]}
    end;

. as $tmpl
| [ $tmpl.resources[]
    | select(((.type | lc) as $t | inline_children | has($t)))
    | . as $child
    | (inline_children[($child.type | lc)]) as $spec
    | ($child.name | tostring | split("/")) as $parts
    | select(any($tmpl.resources[];
        ((.type | lc) == $spec[0]) and ((.name | tostring | lc) == ($parts[0] | lc))
        and ([ ((getpath(["properties"] + ($spec[1] | split("."))) // [])[]) | (.name // "" | lc) ] | index($parts[1] | lc))))
    | "\($child.type | lc)|\($child.name | lc)"
  ] as $inlineDup
| def rule_with_inline($r):
    if ($inlineDup | index("\($r.type | lc)|\($r.name | tostring | lc)")) then
      "inline-duplicate: also declared inline in its parent; the inline form is kept"
    else rule_for($r) end;
[ $tmpl.resources[] | {r: ., rule: rule_with_inline(.)} ] as $classified
| [ $classified[] | select(.rule != null) | {rule, type: .r.type, name: .r.name} ] as $dropped
| [ $dropped[] | {t: (.type | lc), parts: (.name | tostring | split("/") | map(lc))} ] as $refs
# dependsOn entries look like "[resourceId('Type', 'part1', 'part2')]" (literal
# names with --skip-all-params). Drop any that point at a dropped resource.
| def refs_dropped($s):
    ($s | lc) as $ls
    | any($refs[]; . as $d | ($ls | contains("'" + $d.t + "'")) and all($d.parts[]; . as $p | $ls | contains("'" + $p + "'")));
[ $classified[] | select(.rule == null) | .r
  | if has("dependsOn") then .dependsOn |= map(select(refs_dropped(.) | not)) else . end
  | restore_empty_env(.)
  | break_mutual_dependson(.)
  | rewrite_child_ids
  | strip_valueless_container_secrets(.) as $sv
  | strip_backrefs($sv.r) as $b
  | {r: $b.r, stripped: ($sv.stripped + $b.stripped)} ] as $kept
| {
  template: ($tmpl | .resources = [ $kept[].r ]),
  dropped: $dropped,
  stripped: [ $kept[].stripped[] ]
}
