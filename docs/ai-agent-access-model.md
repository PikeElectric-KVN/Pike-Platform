# AI Agent Access Model — Pike Platform

`AGENTS.md` §6 states the baseline rule: agents get scoped,
least-privilege identities, never subscription Owner, and every action
is attributed. This document is the detail behind that rule,
specifically for agents operating against **production** — monitoring,
troubleshooting, and eventually fixing both infra and app code.

The core design principle: **autonomy is earned in stages, and each
stage is a different, explicitly scoped identity — not the same
credential quietly gaining privileges over time.** An agent doesn't
"become trusted" and get more access on the same service principal;
it graduates to a new, wider-scoped identity only after the narrower
one has a track record, and that graduation is a deliberate platform-
team decision, not an emergent one.

## Tier 0 — Observe (ships first, alongside the launch-readiness gate)

- **Access**: read-only. Log Analytics, Azure Monitor metrics, traces,
  deployment state, GitHub Actions run history. No write access to
  anything, anywhere.
- **What it can do**: answer "what's happening," summarize an ongoing
  incident, correlate a spike in errors with a recent deploy, and
  surface likely root cause to a human.
- **What it cannot do**: change anything. Not a config, not a
  resource, not a PR.
- **Why it ships first**: this tier has no blast radius, and it's the
  direct answer to "we need to observe and resolve quickly" — it
  should exist before or alongside the first golden path opening to
  self-service, not after.

## Tier 1 — Diagnose & propose, non-production

- **Access**: read from Tier 0, plus write access scoped to non-
  production environments only (dev/sandbox/staging subscriptions or
  resource groups) — a distinct service principal from Tier 0, not an
  upgrade of it.
- **What it can do**: open a PR with a proposed fix for well-understood
  failure classes (missing tag, policy violation, misconfigured probe,
  a failing golden-path template), and can merge its own PR
  *only in non-production*, subject to the same tests in `AGENTS.md`
  §4.
- **What it cannot do**: touch anything tagged as a production
  environment, regardless of how confident the proposed fix is.

## Tier 2 — Diagnose & propose, production

- **Access**: read from Tier 0 across production, plus the ability to
  open (never merge) a PR proposing a fix against production infra or
  app code. Separate identity again — production write intent, even
  gated behind human merge, is a meaningfully different risk profile
  and gets its own credential and its own audit trail.
- **What it can do**: everything Tier 1 does, aimed at production, but
  every output is a PR awaiting a human reviewer. No autonomous merge,
  no exceptions, regardless of confidence score or how many times a
  similar fix has been approved before.
- **This is the tier most teams should operate at once observability
  (Tier 0) is live and golden paths are self-service** — it's where
  "AI helps us fix things fast" and "a human is still accountable for
  production" are both true at once.

## Tier 3 — Auto-remediate (narrow, explicit allow-list only)

- **Access**: a distinct, tightly scoped identity that can act
  autonomously in production, but *only* for actions on an explicit,
  human-maintained allow-list — not "anything the agent is confident
  about."
- **Allow-list starts empty.** Actions get added one at a time, only
  after the same fix has gone through Tier 2 (human-approved PR)
  successfully multiple times, and only for actions that are cheap to
  reverse: restarting a crash-looping pod, rolling back a canary
  that's already failing its own promotion gate, reverting a resource
  to its last-known-good tag set. Never: deleting data, modifying
  RBAC, changing network configuration, or anything not already proven
  safe via Tier 2.
- **Every Tier 3 action is logged with full attribution and triggers a
  notification**, the same way a human's production change would —
  this is automation with an audit trail, not a black box.
- **The allow-list is reviewed on a regular cadence** (monthly, at
  minimum) — removing anything that's caused a false positive, and
  only adding new entries deliberately, never by an agent expanding
  its own scope.

## What this model deliberately avoids

- **A single agent identity that accumulates trust and privilege over
  time.** Every tier is a separate credential with separate scope.
  Compromise or misbehavior at one tier doesn't cascade into the next.
- **Confidence-based autonomy** ("the agent is 95% sure, so let it
  act"). Tier 3 autonomy is earned by an allow-listed action having a
  proven track record via Tier 2, not by a confidence score at
  runtime.
- **Retrofitting this after an incident.** The tiers should exist
  before agents are given any production access at all — Tier 0 can
  and should ship early, since it has no write access and directly
  serves the "observe and resolve quickly" requirement.

## Sequencing relative to the rest of the platform

1. Tier 0 ships as part of, or immediately after, the observability
   work required by `docs/launch-readiness-checklist.md` — they're
   naturally the same underlying telemetry access.
2. Tier 1 ships once golden paths are self-service and generating
   enough non-production activity to be useful.
3. Tier 2 is the default target state for production — most of the
   "AI fixes prod issues" value shows up here, with a human still in
   the loop.
4. Tier 3 is deliberately slow to grow, and that's by design, not a
   gap to close quickly.
