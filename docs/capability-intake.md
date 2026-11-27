# Capability Intake — Pike Platform Engineering

This is what happens when a request doesn't fit an existing golden
path (see `AGENTS.md` §2 for the current self-service catalog). It
exists so that gaps in self-service surface as a tracked, prioritized
backlog — not as one-off manual favors that quietly become permanent
undocumented exceptions.

## Before filing anything

Check `AGENTS.md` §2. If the request is a variation on an existing
golden path (a database engine not yet in the catalog, a workflow
template for an app archetype that doesn't exist yet), that's a
**catalog gap**, not a one-off request — it should extend the golden
path, not bypass it.

If the request touches identity, RBAC scope, network topology, or
anything under `landing-zone/` / `subscription-vending/`, it's
correctly gated (`AGENTS.md` §2, "everything else is gated") — file
it here, don't work around it.

## How to file

Open an issue in this repo using the `capability-request` template.
Include:
- What you're trying to accomplish (the outcome, not your proposed
  solution)
- Which golden path it's closest to, if any
- Whether this is blocking you right now, or a "would be nice"

## What happens next

- The platform team triages weekly. A request that's genuinely
  blocking gets a same-week response — even if the response is
  "here's the manual path for now, and here's when the self-service
  version ships."
- A request that becomes a new or extended golden path goes through
  the same process any golden path change does: versioned, tested
  (`AGENTS.md` §4), and documented before it's offered as self-service.
- **Anti-pattern to avoid deliberately**: this process silently
  becoming a ticket queue for things that should be self-service. If
  the same category of request shows up more than twice, that's a
  signal to build the golden path, not to keep fulfilling it manually.

## What this is not

This is not an approval gate for using the self-service capabilities
that already exist. If it's in the catalog, use it — this process is
only for what's missing or explicitly gated.
