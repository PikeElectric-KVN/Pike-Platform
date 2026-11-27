# Runbook: __APP_NAME__

**Empty but structured — this is a starting skeleton for __OWNER__ to
fill in, not a finished document.** Platform-level failure modes
(image pull failure, crash-loop, scale-ceiling saturation) are already
covered by `docs/runbooks/container-apps.md` in the platform repo —
don't duplicate those here. This file is for what only this service's
owning team knows: its own dependencies, its own business-logic
failure modes, its own escalation path.

## Service overview

<!-- What does this service do, who/what depends on it, what does it depend on? -->

## Dependencies

<!-- Database, external APIs, other internal services -->

## Common failure modes (specific to this service)

<!-- Not the platform-level ones already in docs/runbooks/container-apps.md.
     e.g. "the third-party API we call has a rate limit of X" -->

## Escalation

<!-- Who gets paged, and how, when the E9 alerts fire — this repo's
     SLO.md references this section but doesn't define it; that's a
     decision for __OWNER__, not the platform. -->

## Useful queries

```kusto
ContainerAppConsoleLogs_CL
| where ContainerAppName_s == "__APP_NAME__"
| order by TimeGenerated desc
| take 50
```
