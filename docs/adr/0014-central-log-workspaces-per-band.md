# ADR-0014: Central Log Analytics Workspaces per Band

**Status:** Accepted (2026-11-18).
**Date:** 2026-11-18
**Deciders:** Joel Schrock
**Related:** ADR-0004 (registries per domain), ADR-0007 (deployment units),
ADR-0008 (pipeline identities), `docs/psrule-waivers.md`

## Context

Logs today land in many places. Each domain has a Log Analytics workspace
per environment (`log-fieldservices-dev`, `-qa`, `-uat`, `-prod`, MDM's),
and several adopted apps have their own (`log-piketrack-*`,
`log-fileauto-*`, `log-pikecademo-*`). Production support would have to
search across dozens of workspaces to follow one problem, retention is set
in every one of them, and none is large enough to reach Log Analytics'
commitment-tier pricing.

## Decision

1. **One central workspace per band:** `law-platform-nonprod` for dev, qa
   and uat, and `law-platform-prod` for prod. Not one per domain, not one
   per app.
2. **Everything in a band sends there:** container apps, jobs, databases
   and Key Vaults send their diagnostics to their band's workspace. Each
   domain keeps its own Application Insights per environment,
   workspace-based on the band's central workspace.
3. **App teams see only their own resources.** The workspaces use
   resource-context access (`enableLogAccessUsingOnlyResourcePermissions`):
   read on an app's resource group shows that app's logs, with no role on
   the workspace. Production support gets Log Analytics Reader on the prod
   workspace, through a group named in its own PR.
4. **Alerts stay per app,** routed to the owning team's distribution list.
5. **Placement:** a new resource group, `rg-platform-logs`, in Shared
   Services beside the hub, as its own managed unit
   (`workloads/platform/prod/rg-platform-logs`). `rg-monitoring` is an
   adoption unit (it never deploys) and holds the hub's own workspace
   `law-sharedservices`, which stays as it is.
6. **Retention:** 30 days in non-prod, 90 days in prod.
7. **Replication:** prod replicates to Central US (East US 2's pair), so
   prod logs and monitoring stay available through an East US 2 outage.
   Non-prod stays in a single region (Joel, 2026-11-18), with a recorded
   `Azure.Log.Replication` waiver.
8. **Existing workspaces stay as they run** (codify as-is). New apps send
   to the central workspaces from their first deploy; existing apps are
   repointed gradually, and their old data ages out where it is.

## Options considered

- **Per domain per environment (today's pattern):** each team has its own
  place, but support searches many workspaces and every one is small.
- **Per app:** the most isolation and the most sprawl; rejected.
- **Reuse `law-sharedservices` for prod:** fewer resources, but it is an
  adopted workspace in East US with live settings the platform didn't
  choose; rejected for a clean pair.

## Consequences

- The unit deploys from a `prod/` tag through `deploy-prod.yml` once its
  grant instance
  (`modules/iac-deploy-workloads-prod-rg-grant/instances/platform-prod-rg-platform-logs.bicepparam`)
  is applied by hand.
- Request-generated units point their diagnostics and Application Insights
  at the band's workspace (the Tier 1 monitoring work, next PR).
- Security should confirm whether Microsoft Sentinel, if used, reads these
  workspaces or keeps its own.
