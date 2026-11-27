# Pike Platform — Status Update (2026-09-20)

**For: Srinadh/cloud team, Shannon.** This is a plain-language summary
of what's been built, what's been decided, and what needs your input
or action next. Technical detail lives in `BACKLOG.md`/`GAPS.md`
(exact story-level tracking) and `docs/adr/` (architecture decisions)
— this document is the readable version for a call or a quick read,
not a replacement for those.

## In one paragraph

We've built six self-service capabilities ("golden paths") that let
app dev teams stand up a new service, database, or identity without
filing a ticket and waiting on the platform team — matching the
ease-of-use bar we set out to hit, while staying more secure by
default than most commercial equivalents (no passwords lying around,
least-privilege access, everything tagged and auditable). Everything
listed as "built" below has been tested against real Azure, not just
written and assumed to work. What's genuinely left is a short list of
decisions and access grants that only you two can make — nothing is
waiting on more engineering time from us.

## What's built and real-tested

### Self-service for developers
- **Stand up a new service** — request once, get a repo pre-wired to
  build, deploy, and (if needed) a database and an app identity,
  automatically. No more filing three separate tickets.
- **Provision a database** — a config file in a pull request, not a
  ticket. Entra ID (single sign-on) authentication by default, no
  passwords to leak or manage. For the rare case where a legacy tool
  genuinely can't use that, we built a real, logged exception path —
  not a workaround, a deliberate, auditable option.
- **Create an application identity** — same self-service model,
  narrowest-possible permissions by default, with a scheduled check
  that now catches any exception credential before it expires (this
  used to be something Entra itself only half-solves — we closed that
  gap directly).
- **Create a GitHub repository** — approval still happens in Jira like
  today, but once approved, provisioning (branch protection, security
  scanning, access grants) happens automatically instead of by hand.

### Platform foundations
- **A domain-based subscription model** — validated against how Pike
  already actually organizes its 70+ subscriptions, not an idealized
  textbook model. New workloads join an existing domain or get a
  clean two-subscription pair (Non-Prod/Prod), not sprawl.
- **A container registry strategy** — one shared, secure registry per
  domain, with images promoted to production by copy, never rebuilt —
  proven for real with an actual test image.
- **Policy guardrails** — five policy rules bundled into two ready-to-
  assign packages, built to start in audit-only mode (a Pike/SOC
  requirement we followed deliberately, not an oversight) so nothing
  breaks existing resources on day one.
- **Monitoring and runbooks** — every golden path above alerts on its
  real failure modes and has a written runbook, not just "we'll figure
  it out when it breaks."

### A real, corrected finding worth knowing about
Earlier we believed Pike was on a Microsoft Enterprise Agreement. We
were wrong, and caught it ourselves by checking directly rather than
assuming: **Pike is actually on a Microsoft Customer Agreement.** This
matters because it changes who can grant subscription-creation rights
and how — the corrected process is simpler than we originally thought
it would be. No action needed from either of you on this specifically;
flagging it so it doesn't come up as a surprise later.

## What's outstanding — and who we need it from

### From Srinadh / cloud team

1. **Confirm the scope of the admin access already granted.** The
   `-adm` account currently holds very broad access (tenant-wide
   Global Administrator and Owner). That's more than any of the items
   below actually require — worth a quick conversation on whether
   that's the intended long-term state or should be scoped down once
   the items below are handled.
2. **Two Entra objects**, needed to make subscription/service creation
   fully self-service instead of requiring elevated personal access
   each time:
   - An app registration for automated subscription/domain
     provisioning (needs Application Administrator to create).
   - Two Entra groups for Field Services access (needs Groups
     Administrator to create).
3. **Field Services subscription placement.** The two Field Services
   subscriptions exist but aren't filed under a proper "Field
   Services" grouping yet — needs a small management-group change
   (low risk, but touches shared tenant structure, so we're asking
   rather than doing it ourselves).
4. **The GitHub App for repo provisioning** — a one-time setup step
   only an org owner can do (we've written the exact steps needed).
5. **When ready to pilot a domain's container registry or a
   database's admin-access group for real** — these are built and
   tested, just intentionally not deployed against a real domain yet,
   since that's the first real, visible use of the new access.

### From Shannon

1. **SOC 1/SOC 2 audit ownership and change window** — who owns that
   relationship and when we can safely make changes to existing
   subscriptions without stepping on the audit. This is the one
   original open item that's stayed open the whole time; everything
   else you'd previously flagged has been decided.
2. **Sandbox budget cap dollar amounts.** The alerting mechanism is
   built and tested — we just need the actual numbers to put in it.
   Recommendation already on record: start loose, tighten over time
   as more people onboard.
3. **On-call/escalation tool.** Alerts currently go to email only.
   If/when Pike picks a tool (Opsgenie was the working recommendation),
   wiring it in is a small, already-scoped follow-up, not a redesign.

## What this buys Pike, concretely

Before this work, standing up a new database-backed service meant
several manual tickets and waiting on whoever had the right access.
Now it's a pull request, reviewed and self-service, with security
defaults (no passwords, least-privilege, audit trails) built in rather
than bolted on afterward — and every piece of that claim has been
tested against real Azure, not just designed on paper.
