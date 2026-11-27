# Runbook: Container Apps (api-service / worker)

Covers the three failure modes `modules/alerts-container-apps` (`E9`)
watches for. Each alert fires to the action group configured for the
workload — see "Who gets paged" in each section below for what's
still an open decision.

## Image pull failure / revision provisioning failure

**Alert**: `alert-imagepull-<workload>` (log-based, fires on any
`ContainerAppSystemLogs_CL` entry containing `ErrImagePull` or a
revision provisioning error).

**Symptom**: new deploys don't take effect; the app keeps serving the
previous (or no) revision.

**Diagnose**:
```kusto
ContainerAppSystemLogs_CL
| where ContainerAppName_s == "<app-name>"
| where Log_s has "Error provisioning revision"
| order by TimeGenerated desc
| take 20
```
Common causes, most likely first:
1. **`ErrImagePull`**: the image tag doesn't exist, or the Container
   App's managed identity lacks `AcrPull` on the registry (see
   `golden-paths/build-deploy/api-service/README.md`'s prerequisites —
   this is a one-time grant, easy to have missed on a new app).
2. **`ContainerCrashing`**: the container starts and exits immediately
   — check `ContainerAppConsoleLogs_CL` for the app's own startup
   error, not a platform issue.
3. **`Timeout`**: the container didn't become ready within the
   configured startup probe window — check the app's own health
   endpoint / probe configuration.

**Mitigate**: roll back to the last known-good revision:
```bash
az containerapp revision list --name <app-name> --resource-group <rg> -o table
az containerapp revision activate --name <app-name> --resource-group <rg> --revision <last-good-revision>
```
This is self-service for the owning team — no platform-team
intervention required (matches the "rollback without platform-team
intervention" launch-readiness item).

## Crash-loop (restart count)

**Alert**: `alert-restarts-<workload>` (metric, fires when
`RestartCount` > 3 in a 15-minute window).

**Diagnose**: check the app's own logs around each restart:
```kusto
ContainerAppConsoleLogs_CL
| where ContainerAppName_s == "<app-name>"
| order by TimeGenerated desc
| take 100
```
Usually an unhandled exception on startup, a missing environment
variable/secret, or an OOM kill (check `MemoryPercentage` around the
same timestamps).

**Mitigate**: same rollback path as above if the crash started right
after a deploy. If it's not deploy-correlated, this needs the owning
team to fix the underlying bug — not a platform-level remediation.

## Scale-ceiling saturation

**Alert**: `alert-replicas-<workload>` (metric, fires when `Replicas`
reaches the app's configured `maxReplicas`).

**Diagnose**: check whether this is real sustained load or a spike:
```kusto
ContainerAppHTTPLogs
| where ContainerAppName == "<app-name>"
| where TimeGenerated > ago(1h)
| summarize Requests = count() by bin(TimeGenerated, 5m)
| render timechart
```

**Mitigate**: if load is real and expected to continue, raise
`maxReplicas` (a config change in the app's `build-deploy` inputs, not
a platform escalation). If it's an anomaly (retry storm, a misbehaving
client), that's worth investigating via `ContainerAppHTTPLogs`'
`XForwardedFor` distribution before just scaling past it.

## Who gets paged

**Decided 2026-09-17 (Joel)**: stays email-only for now — no on-call
rotation tool is wired into `modules/action-group`'s alerts yet.
Treat these alerts as "check email/the portal," not "will page someone
overnight," until that changes.

**Recommendation for the future wiring** (not a decision, Pike hasn't
confirmed a tool): **Opsgenie over PagerDuty** — Pike already has Jira
in its toolchain (`GAPS.md` #23's "actual Jira request form"), and
Opsgenie is Atlassian's own product with native Jira/Confluence
integration; PagerDuty would be a separate vendor relationship with no
existing synergy. Both are otherwise comparable on reliability and
escalation-policy maturity.
