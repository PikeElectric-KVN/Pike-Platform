# Entra permission catalog (v1 — finalized)

**Status**: Finalized 2026-09-18 (Joel). `S4.1`'s first pass went
through `S4.2`'s review (2026-09-16) — the Tier-3 self-service
question and pattern-coverage question were resolved there. **Decided
2026-09-18: this catalog ships on Joel's authority, not gated on
Shannon's independent sign-off** — the platform's whole basis is
removing manual-approval friction for cloud/app dev teams, and holding
a self-service catalog back pending a second sign-off contradicts that.
Shannon can review and flag concerns after the fact; nothing here is
irreversible if he does. This file is authoritative now.

Tier 3 (narrow, read-only Application permissions) remains **gated in
the actual pipeline** (`golden-paths/app-identity-request/
resolve-request.sh`), independent of Shannon's sign-off — that gate is
conditioned on the recurring automated Entra access review existing
(tracked as an `E8` launch-gate prerequisite, `GAPS.md` #30), not on
leadership approval. Removing it before that review exists would
recreate the exact ungoverned-permission problem `GAPS.md` #30 found
real evidence of in this tenant.

This is the approved, narrow permission catalog `AGENTS.md` §2.4
references: the only permissions the `app-identity-request` golden path
(`E8`) can grant self-service. A request for anything not
in the self-service tiers below is gated — routed to the
platform/identity team, reviewed individually, no exceptions for how
the request is phrased.

**Enforcement**: `docs/entra-permission-catalog.json` is the
machine-parseable source of truth the `app-identity-request` pipeline
actually validates against — this file is the rationale and context;
keep both in sync.

## How to read this catalog

Every entry is classified **Self-service** or **Gated**. Two things
that are easy to conflate, kept separate on purpose:

- **Consent type** (Microsoft's OAuth model): `Application` permissions
  (app-only, no signed-in user) always require **admin consent** — that
  isn't a Pike-specific risk signal, it's true of every Application
  permission that exists, including narrow read-only ones. `Delegated`
  permissions run in a signed-in user's own context, and many of the
  common ones don't require admin consent at all.
- **Blast radius** (Pike's risk signal): whether the permission, if
  misused or compromised, can read/write broadly across the tenant
  versus a narrowly scoped resource. This is what actually drives the
  Self-service/Gated split — not the OAuth consent type by itself.

`AGENTS.md` §2.4 says "anything requiring admin-consent-level Graph
permissions... is not self-service." Read literally, that would gate
*every* Application permission, including narrow read-only ones like
`User.Read.All`.

**Decided 2026-09-16 (Joel, self-service/ease-of-use lens; Shannon's
sign-off still pending)**: a narrow allowlist of pre-approved
Application permissions is self-service (Tier 3 below) — but paired
with automated governance, not manual per-request gatekeeping. The
real lesson from `GAPS.md` #30's 99 high-risk grants isn't "permissions
are dangerous, gate everything" — it's that those grants had **no
ongoing review**: nobody re-checked whether `AdminDroid` still needed
`Directory.ReadWrite.All`, or noticed a third-party app quietly held
near-Global-Admin equivalence. Manual gating at request time doesn't
fix that; it just adds friction that pushes people toward workarounds
(plausibly part of how that sprawl happened in the first place). A
platform that's fast to say yes to narrow, low-blast-radius requests —
backed by a recurring automated access review that actually catches
drift — beats one that's slow to say yes and still has no review
afterward. See "Ongoing governance" below.

## Default posture: prefer Azure RBAC over Graph entirely

**Real evidence, not a guess**: per `GAPS.md` #24, most sampled Entra
app registrations in this tenant hold **zero** Microsoft Graph
permissions — they authenticate via OIDC federated credential and get
their actual access through Azure RBAC role assignments (scoped to a
resource group or subscription), not Graph API scopes. That's already
the established, least-privilege pattern here. The golden path should
lead with this, not with "which Graph permission do you need."

## Tier 1 — Self-service, no Graph permission at all (preferred default)

| Pattern | Description | Why self-service |
|---|---|---|
| Azure RBAC only | App registration + federated credential (OIDC), zero Graph API permissions. Access comes entirely from an Azure RBAC role assignment scoped to a specific resource group or subscription (least-privilege role — never subscription-level Owner/Contributor as a default, per `AGENTS.md` §3). | No Graph reach at all. Matches the dominant real pattern already in use tenant-wide (`GAPS.md` #24). Blast radius is exactly the RBAC scope requested, which the existing golden-path RBAC review already covers. |

This should be the golden path's default recommendation. A request
should only reach for a Graph permission below if the app genuinely
needs directory data or Graph-exposed functionality Azure RBAC can't
provide.

## Tier 2 — Self-service Delegated permissions (no admin consent required)

These run in a signed-in user's own context and are, by Microsoft's own
model, no more privileged than what that user could already do or see.
Common for interactive apps (not the headless CI/CD service-to-service
pattern Tier 1 covers) — e.g., a workflow that needs to read the
requesting user's own profile.

| Permission | API | Type | Typical use |
|---|---|---|---|
| `openid`, `profile`, `email` | Microsoft identity platform (OIDC) | Delegated, no consent | Basic sign-in; who is this user |
| `offline_access` | Microsoft identity platform | Delegated, no consent | Refresh tokens for a long-running signed-in session |
| `User.Read` | Microsoft Graph | Delegated, no consent | Read the signed-in user's own profile only — not other users |

## Tier 3 — Self-service Application permissions (narrow, pre-approved)

All Application permissions technically require admin consent (see
note above) — that's not the bar here. The bar is: read-only or
owned-scope-only, no ability to write outside what the app itself
created, and no path to privilege escalation. These four are
pre-approved for self-service on that basis:

| Permission | API | Blast radius | Notes |
|---|---|---|---|
| `Application.ReadWrite.OwnedBy` | Microsoft Graph | Scoped to apps this app registration itself owns/created — cannot touch other apps | Real existing precedent: `GitHub Actions - piketrack - non-prod` already holds this (`GAPS.md` #24). |
| `User.Read.All` | Microsoft Graph | Tenant-wide **read** of user profiles | Common ask (directory-lookup/reporting apps). Read-only — cannot modify any user. |
| `Group.Read.All` | Microsoft Graph | Tenant-wide **read** of group membership | Read-only — cannot add/remove members from any group, including access-granting groups. |
| `Application.Read.All` | Microsoft Graph | Tenant-wide **read** of app registrations | Plausible for an internal app-inventory/governance tool. Read-only — cannot modify any app's credentials or permissions. |

Every Tier 3 grant is subject to "Ongoing governance" below — being
self-service doesn't mean unmonitored.

## Always gated — never self-service, no exceptions

Not because these are exotic — because Pike has **direct, current
evidence** of what happens when tenant-wide write/role-management Graph
permissions sprawl unreviewed. `GAPS.md` #30 found 99 high-risk grants
tenant-wide, including a third-party app
(`Inscape 365`) holding `RoleManagement.ReadWrite.Directory` +
`Directory.ReadWrite.All` + `User.ReadWrite.All` + `Group.ReadWrite.All`
— functionally near-equivalent to backdoor Global Administrator — and a
reporting tool (`AdminDroid Service Application`) holding
`Directory.ReadWrite.All` it has no functional need for. That finding
was spun off as its own security review, separate from this platform's
backlog, precisely because it's tenant-wide Entra governance, not
infrastructure golden-path work — but it's the concrete reason this
catalog draws this line firmly rather than case-by-case.

| Permission | Why it's excluded |
|---|---|
| `Directory.ReadWrite.All` | Tenant-wide directory write — the exact permission behind `GAPS.md` #30's worst finding. |
| `User.ReadWrite.All` | Can modify any user in the tenant, including privileged accounts. |
| `Group.ReadWrite.All` | Can add/remove members from any group, including access-granting groups (`Azure - <scope> <Role>`, `PIM - <role>` per `GAPS.md` #25/#29). |
| `RoleManagement.ReadWrite.Directory` | Can assign Entra directory roles, including Global Administrator, to any principal. |
| `Application.ReadWrite.All` | Can modify credentials/permissions on *any* app registration, not just ones it owns (contrast with the Tier-3 `OwnedBy` variant). |
| Anything with `.All` write scope on Mail, Sites, or Files | Not yet requested by any golden path; default-gated until a real use case exists, consistent with "least privilege by default" (`AGENTS.md` §3). |

## Ongoing governance (what makes self-service safe here)

Speed at request time only works if drift gets caught afterward. Every
Tier 3 grant made through the golden path:

- Is logged in the request PR with app name, requesting team, and
  business justification (the PR itself is the audit trail — no
  separate tracking system to build for v1).
- Gets picked up by a **recurring automated Entra access review**
  (quarterly, scoped to app registrations holding any Tier 3
  permission) — not a new platform-team chore, a scheduled review with
  an owner who has to actively re-attest or the grant lapses. This is
  the concrete fix for the pattern `GAPS.md` #30 found: permissions
  that nobody ever re-checked.
- Is exactly the kind of thing `docs/launch-readiness-checklist.md`
  should gate the `app-identity-request` golden path on before it opens
  self-service (`AGENTS.md` §2, "Launch gate") — this recurring review
  needs to exist and have a named owner *before* Tier 3 goes live, not
  as a someday-follow-up.

**Not yet built**: the recurring review itself. Tracking as a
prerequisite for `E8` (the golden path this catalog feeds), not a new
item under `E4` — this file's job is the permission catalog, not the
review mechanism.

## Long-lived secrets

Independent of which permission tier a request falls into: the pipeline
provisions a workload-identity federated credential (OIDC) by default,
per `AGENTS.md` §2.4. A long-lived client secret is the exception, not
a tier of this catalog — it needs an explicit reason in the request PR
and gets a mandatory expiration and rotation reminder regardless of
which permissions are attached.

## Open items for S4.2

1. ~~Should the Tier-3 rows be self-service?~~ **Decided 2026-09-16
   (Joel)**: yes, all four, backed by the recurring access review above
   — see "Decided" note under "Default posture." **Still open**:
   Shannon's independent sign-off on this direction hasn't happened
   yet.
2. ~~Is there a real pattern this draft missed?~~ **Checked with Joel
   2026-09-16**: none identified. This catalog covers what has tenant
   evidence (`GAPS.md` #24) or what `AGENTS.md` §2.4 already names; it
   still deliberately excludes hypothetical patterns (e.g., no custom
   "expose an API" scope), and that should be revisited if a real need
   surfaces rather than spec'd in now.
3. Confirm the "always gated" list's Mail/Sites/Files row — no current
   golden path needs it, so it's default-gated on the "not yet
   requested" principle rather than a specific known misuse.
4. **New from this review**: the quarterly automated access review
   under "Ongoing governance" doesn't exist yet and needs an owner.
   `E8` shouldn't open Tier 3 to self-service until it does (see
   `AGENTS.md` §2, "Launch gate").
