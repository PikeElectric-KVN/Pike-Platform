# Compliance Considerations — SOC 1 & SOC 2

Pike has an active SOC 1 posture and is working toward SOC 2. This doc
exists because those two facts change *sequencing*, not just add line
items — see `docs/day-one-bootstrap.md`'s new Phase -1 for what that means
in practice.

**None of this replaces your actual compliance/audit lead.** This doc is
the engineering-side translation of what they'll need from this platform
build — loop them in before executing anything against existing
(brownfield) subscriptions, not after.

## The sequencing risk, stated plainly

SOC 1 audits controls over a defined period. If Pike's auditors are
mid-period on the existing environment, restructuring RBAC or policy
without documenting the change can create an evidence gap even when the
new state is better. **New subscriptions are low-risk to build against
this plan immediately. Existing (brownfield) subscriptions need a
coordinated change window agreed with the audit owner first.**

## What needs a decision, mapped to what we already built

| This repo already has | What SOC 1/2 additionally needs |
|---|---|
| PIM, 90-day max eligible access (`rbac-design.md`) | A documented **quarterly access review** with sign-off — the system expiring access isn't itself evidence of a review happening |
| Central Log Analytics workspace (referenced, not yet deployed) | An explicit **retention period** matched to the audit evidence window — not yet set anywhere. Common baseline: 1 year; confirm with your auditor, don't assume |
| Blameless postmortem practice (`Pike-Platform-Marching-Orders.md`) | A **formal incident response plan** — defined severity levels, notification timelines, who's accountable. Postmortems are the follow-through; auditors want the plan itself documented separately |
| PR review, CODEOWNERS, required approvals (`.github/`) | This is likely your **strongest existing control** for change management — document the mapping explicitly for auditors rather than making them infer it from the repo |
| AVM defaults (Microsoft-managed encryption keys) | Possibly **customer-managed keys** via Key Vault, depending on what your auditor/framework requires — open decision, don't assume either way |

## New vendor adoption during an active SOC 2 push

Port, Infracost, or any new SaaS tool that touches the environment likely
needs a **vendor security review** before adoption while SOC 2 work is
active. This can realistically delay the golden-path/portal work in the
roadmap (Phase 2) — check with compliance before assuming a quick sign-up,
and budget review time into that phase's timeline.

## SOC 1 scope — likely not everything

SOC 1 concerns controls over financial reporting, which usually means a
*subset* of systems are actually in scope (whatever touches financial
data/reporting), not the whole platform. Identify which workloads are
SOC-1-in-scope before assuming every subscription needs the same
stringency — over-applying controls everywhere is its own kind of waste,
and under-applying them to the wrong system is the real risk.

## Open items (also added to GAPS.md)

- Who owns the SOC 1/SOC 2 audit relationship, and when is the current
  SOC 1 period's end date — this determines how soon a coordinated
  brownfield change window is even possible.
- Log Analytics retention period — needs an explicit number, confirmed
  with the auditor.
- Which existing systems are actually SOC-1-in-scope.
- Customer-managed vs. Microsoft-managed encryption keys — decision not
  made.
- Access review cadence and who signs off — process doesn't exist yet,
  needs to before it can be evidenced.
