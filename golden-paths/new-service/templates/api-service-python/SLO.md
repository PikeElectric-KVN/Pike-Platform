# SLO: __APP_NAME__

**Default, set by the platform (`golden-paths/new-service/SPEC.md`'s
reconciled open questions) — override with a documented reason below,
not by silently editing the numbers.**

| Metric | Target | Source |
|---|---|---|
| Availability | 99.9% (monthly) | `modules/alerts-container-apps` (`E9`) — crash-loop and image-pull-failure alerts already wired to this repo's deploy |
| Latency (p99) | < 500ms | Not yet instrumented — this is a starting default for a general-purpose HTTP API, not measured against this service's real traffic yet |
| Error rate | < 1% (5xx / total requests) | Not yet instrumented |

## Why these numbers, and when to change them

99.9% availability matches what `E9`'s alerting already watches for
(image pull failure, crash-loop, scale-ceiling saturation) — the SLO
and the alerting are meant to agree, not be set independently. The
500ms p99 is a reasonable starting point for a general HTTP API with
no real traffic history yet, not a measured target.

**Override, don't silently edit**: if this service's actual
requirements differ (stricter latency for a user-facing path, looser
availability for an internal tool), change the table above and add a
line here explaining why — this file is meant to be edited, the
starting numbers are a default, not a mandate.

## Escalation

Not yet configured — `docs/runbooks/container-apps.md` covers
platform-level failure modes (image pull, crash-loop, scale-ceiling);
this service's own on-call/escalation path is this team's to define.
See `RUNBOOK.md` in this repo.
