# Runbook: App Identity & Tokens (`E8`)

Covers the failure modes this golden path's own launch-readiness pass
(`E9`, `BACKLOG.md`) actually found and built alerting for. Unlike
`docs/runbooks/container-apps.md`/`databases.md`, this golden path
provisions Entra ID objects, not Azure resources with Azure Monitor
telemetry — the failure modes and detection mechanisms are genuinely
different, not a copy of the same pattern.

## Long-lived secret nearing expiry

**Alert**: a GitHub issue titled "App identity secret expiring: `<app
name>` (`<N>` days)", filed by `.github/workflows/
check-expiring-app-secrets.yml` (runs daily) when a `S8.2` exception
secret is within 30 days of its 180-day expiry.

**Why this exists as a real, built check, not a TODO**: confirmed
directly (not assumed) that Entra ID's own "Renew expiring application
credentials" recommendation is dashboard-first, sends at most one
email ever (on first appearance), and is licensing-gated — not a
reliable recurring alert. `app-identity-request.yml`'s own comment
already flagged this as manual until wired into a scheduled check;
this is that check.

**Diagnose**: the filed issue names the app's display name and
`appId`. Confirm which team owns it via the original app-identity
request PR (the `longLivedSecretReason` in that PR's config file
records why OIDC federation wasn't possible).

**Mitigate**:
- If OIDC federation is now possible (a common outcome once the
  original blocking tool/library is upgraded), drop the exception
  entirely — remove `longLivedSecretReason` from the config, re-run
  the request, and delete the old password credential via `az rest
  --method DELETE .../applications/{id}/removePassword`.
- If the secret is still genuinely needed, rotate it: `POST
  /applications/{id}/addPassword` for a new one, confirm the
  consuming pipeline picks it up, then `removePassword` the old one.
  There is no automated rotation — this is deliberately manual for
  now (`BACKLOG.md` E17's rotation reasoning applies here too: getting
  the *mechanism* to notice expiry right is the v1 scope, automated
  rotation is real, separate work).

## No dashboard coverage — a real, structural gap, not an oversight

**Confirmed directly, not assumed**: `modules/platform-workbook`
(shared across every other golden path, `E9`) is backed by Azure
Resource Graph. Queried it directly — `microsoft.graph/applications`
returns zero results, and no Entra/Graph object type appears anywhere
in Resource Graph's real inventory. **Entra ID objects (app
registrations, service principals, federated credentials) are not
Azure Resource Manager resources and are structurally invisible to
Resource Graph.** Extending `modules/platform-workbook` to cover `E8`
is not possible without a fundamentally different data source (a
Microsoft Graph-backed workbook, or a periodic export into Log
Analytics) — not built here, tracked as a real gap rather than
silently left off the launch-readiness checklist.

## No RBAC assignment to watch here — by design

This golden path deliberately doesn't assign Azure RBAC to the apps it
creates (`AGENTS.md` §2.4) — that happens per-consuming-golden-path.
If a deployed app can't reach a resource it should be able to, check
the *consuming* pipeline's RBAC grant (e.g. `build-deploy-api-
service.yml`'s `AcrPull` prerequisite), not this golden path.
