# SLO: __APP_NAME__

**Default, set by the platform (`golden-paths/new-service/SPEC.md`'s
reconciled open questions) — override with a documented reason below,
not by silently editing the numbers.**

| Metric | Target | Source |
|---|---|---|
| Availability | 99.9% (monthly) | Azure Static Web Apps' own SLA — **not independently monitored by this platform yet**, unlike `api-service`/`worker` |
| Latency (p99, time-to-first-byte) | < 200ms | A typical CDN-backed static-site target, not measured against this service's real traffic |
| Error rate | N/A | Static content has no server-side error path to monitor the way a running service does |

## A real, honest gap, not a false claim of coverage

Unlike `api-service`/`worker`, `E9`'s alerting (`modules/alerts-
container-apps`) only covers Container Apps — `static-frontend`
deploys to Azure Static Web Apps instead, which isn't in scope there.
**There is currently no platform-provided alerting or dashboard for
this archetype.** This SLO table states targets, not monitored
guarantees, until that gap closes. If independent monitoring matters
for this specific service, that's worth raising with the platform
team rather than assuming it already exists.

## Escalation

Not yet configured — no platform runbook exists for this archetype
either (see the gap above). This service's own on-call/escalation
path is this team's to define. See `RUNBOOK.md` in this repo.
