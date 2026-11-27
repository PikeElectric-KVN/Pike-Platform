# SLO: __APP_NAME__

**Default, set by the platform (`golden-paths/new-service/SPEC.md`'s
reconciled open questions) — override with a documented reason below,
not by silently editing the numbers.**

| Metric | Target | Source |
|---|---|---|
| Availability | 99.9% (monthly) | `modules/alerts-container-apps` (`E9`) — crash-loop and image-pull-failure alerts already wired to this repo's deploy |
| Processing latency | Not applicable as a p99 — a worker has no request/response cycle | This service should define its own lag/throughput metric below once it has one |
| Error rate | < 1% of processed items failing | Not yet instrumented — this service needs to emit its own success/failure signal; the platform can't infer it from a queue it doesn't own |

## Why no p99, and when to add your own metric

A worker has nothing analogous to HTTP p99 latency — `api-service`'s
SLO template uses that metric, this one deliberately doesn't, rather
than force a meaningless number in here. Once this service has a real
queue/processing model, replace "Processing latency" with whatever
actually matters (queue depth, processing lag, items/sec) and set a
real target — not a platform-imposed default, since the platform has
no visibility into this service's actual workload shape.

## Escalation

Not yet configured — `docs/runbooks/container-apps.md` covers
platform-level failure modes; this service's own on-call/escalation
path is this team's to define. See `RUNBOOK.md` in this repo.
