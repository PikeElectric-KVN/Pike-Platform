# Naming & Tagging Convention

Every resource deployed through this repo's modules gets these automatically —
authors of new modules must wire them in, not leave them to the caller.

## Naming pattern

`<resourceTypeAbbr>-<workload>-<env>-<region>-<instance>`

Example: `vnet-checkout-prod-eastus2-001`, `kv-checkout-dev-eastus2-001`

| Resource | Abbreviation |
|---|---|
| Virtual Network | vnet |
| Key Vault | kv |
| Storage Account | st (no dashes — storage account names must be lowercase alphanumeric only) |
| AKS Cluster | aks |
| Log Analytics Workspace | log |
| Service Bus Namespace | sb |
| Load Balancer (internal) | lbi |

`env` is one of `dev`, `qa`, `uat`, `stg`, `prod` — `dev`/`qa`/`uat` are the
three tiers living as resource groups inside one domain's Non-Prod
subscription (`docs/adr/0001-subscription-and-management-group-strategy.md`);
`stg` predates that decision and is being phased out in favor of `qa`/`uat`
as domains adopt the ADR-0001 model, not a fourth tier alongside them.
`region` is the short Azure region code
(`eastus`, `eastus2`; Pike is US-only, and eastus is its primary region, decided 2026-09-28). `instance` is a zero-padded counter, `001` unless
there's a documented reason for more than one.

## Mandatory tags

Every resource must carry all five. CI fails the build if any are missing.

| Tag | Example | Notes |
|---|---|---|
| `CostCenter` | `eng-platform` | Drives FinOps chargeback reporting |
| `Environment` | `prod` | Must match the `env` token in the resource name |
| `Owner` | `team-checkout` | The team, not an individual — individuals leave |
| `Application` | `checkout-service` | Matches the service's entry in the portal catalog |
| `ManagedBy` | `pike-platform` | Marks the resource as platform-provisioned vs. manual |

## Diagnostic settings

Every module in `modules/` must route diagnostic logs to the environment's central
Log Analytics workspace by default — this is not something a consumer of the module
opts into, it's a default they'd have to explicitly opt out of, and opting out
requires a documented reason in the PR description.
