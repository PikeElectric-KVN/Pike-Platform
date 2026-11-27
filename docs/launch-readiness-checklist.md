# Launch Readiness Checklist — Pike Platform

A golden path does not open to self-service until every item below is
true **for the resources that golden path creates.** This exists
because self-service without the ability to see and quickly resolve
what breaks is how a platform team loses trust in week one — a
developer who hits a silent failure with no dashboard, no alert, and
no clear owner will not try self-service again.

This applies per golden path, not once for the whole platform. Shipping
the containerize-service path doesn't mean the database-provisioning
path is automatically covered — check this list again for each one.

## Required before a golden path goes self-service

- [ ] **Telemetry flows.** Every resource type the golden path creates
      ships logs and metrics into the central Log Analytics workspace
      by default — not as a manual step the consuming team has to
      remember.
- [ ] **Alerting exists for the known failure modes of this specific
      golden path** — not generic "CPU high" alerts, but the failure
      modes that actually matter for it (e.g., for containerize-
      service: image pull failure, crash-loop; for database-request:
      connection exhaustion, storage nearing capacity).
- [ ] **The alert has been proven to fire**, via a synthetic fault, not
      just validated as syntactically correct. (See `AGENTS.md` §4 —
      "any change touching alerting/SLOs" requires this.)
- [ ] **A dashboard exists** showing resources created via this golden
      path, filterable by owning team — so both the owning team and
      the platform team can see what's running without asking.
- [ ] **An on-call/escalation path is defined and reachable** for
      issues with this golden path's resources — a named rotation or
      channel, not "whoever notices."
- [ ] **A runbook exists for the top 2-3 failure modes**, written and
      reviewed *before* the golden path ships, not drafted after the
      first incident.
- [ ] **Rollback or self-remediation is possible without platform-team
      intervention** for at least the most common failure — e.g., a
      dev team can redeploy, restart, or revert their own service
      without filing a ticket.

## Explicitly not required to launch (don't over-build MVP)

- Full chaos-engineering / game-day coverage — quarterly cadence is
  fine once the golden path is live, not a prerequisite to go live.
- Cost anomaly detection — valuable, but FinOps guardrails can mature
  after the golden path ships, not before.
- SOC 2-grade evidence collection — the compliance considerations doc
  covers this separately; don't gate MVP speed on it.

## Owner

The platform team owns confirming this checklist before flipping a
golden path from "in development" to "self-service, no ticket." Mark
the golden path's status in its own `README.md` (`in development` /
`self-service`) so developers can tell at a glance what's actually
safe to rely on today.
