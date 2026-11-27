# Golden Path: New Service

**Status:** Draft — this is the "what's open" item from the marching-orders doc.
Fill this in with real ticket-queue data before building the scaffold.

## What a developer gets, end to end

Requesting this golden path (eventually: through the portal; for now: by copying
this scaffold) should produce, with no further tickets:

- [ ] A repo (or repo folder, if mono-repo) with a starter application skeleton
- [ ] A CI pipeline (build, test, security scan) — inherits `.github/workflows/`
      patterns from this repo
- [ ] Infrastructure: network, and whichever of `key-vault` / `storage-account` /
      `aks` the service declares it needs, via the `modules/` wrappers — never
      AVM directly
- [ ] A dashboard, pre-wired to the central Log Analytics workspace, with zero
      manual setup
- [ ] An entry in the portal catalog with `Owner` and `Application` tags matching
      what's deployed
- [ ] A default SLO (99.9% availability, p99 latency threshold TBD per service
      type) and an empty-but-structured runbook

## Escape hatch

If a service genuinely doesn't fit this shape (e.g., a batch job with no traffic
to canary), document why in the service's own README under an `## Exceptions`
heading, and note it in the PR that onboards the service. Exceptions are allowed;
undocumented ones are not.

## Open questions (bring answers, not opinions)

1. What are the actual top 5 request types in the current ops ticket queue?
   This spec assumes "new service" is one of them — confirm before building.
2. What does a "batch job" or "scheduled task" variant of this path look like?
   Probably a second, shorter golden path, not a fork of this one.
3. Who owns the default SLO thresholds — Platform Engineering, or each team
   for their own service?
