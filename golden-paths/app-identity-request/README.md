# Golden path: Application Identity, Tokens & Credentials

**Status: in development** — not yet self-service. See "Launch
readiness" below.

Per `AGENTS.md` §2.4: self-service is a config-file PR requesting an
app identity, scoped to the approved permission catalog
(`docs/entra-permission-catalog.md`/`.json`) — not a freeform Graph
scope request. Provisions a workload-identity federated credential
(OIDC) by default; a long-lived secret is an explicit exception, not a
default.

## Scope — what this golden path does and doesn't do

- **Does**: create the Entra app registration, add its OIDC federated
  credential, declare any approved Tier 1/2 delegated permissions.
- **Doesn't**: assign Azure RBAC roles to the resulting app. That's
  handled per-consuming-golden-path (e.g. when the app gets wired into
  `build-deploy-api-service.yml`), not here — `AGENTS.md` §2.4 scopes
  this golden path to identity/credentials/Graph permissions
  specifically.

## Usage

1. Add a config file, e.g. `app-identity/checkout-service.json`:
   ```json
   {
     "appName": "checkout-service",
     "requestingTeam": "checkout-team",
     "environment": "prod",
     "owner": "checkout-team",
     "costCenter": "CC-1234",
     "businessJustification": "OIDC identity for CI/CD deploy",
     "githubOrg": "pike-org",
     "githubRepo": "checkout-service",
     "githubRef": "refs/heads/main",
     "delegatedPermissions": ["User.Read"],
     "applicationPermissions": []
   }
   ```
   Leave `applicationPermissions` empty — see "Tier 3 is gated for now"
   below. Add `"longLivedSecretReason"` only if OIDC federation
   genuinely isn't possible (e.g. a legacy tool with no OIDC support).
2. Call the pipeline:
   ```yaml
   jobs:
     provision:
       uses: PikeElectric/pike-platform/.github/workflows/app-identity-request.yml@v1
       with:
         config-path: app-identity/checkout-service.json
         client-id: ${{ vars.APP_IDENTITY_AUTOMATION_CLIENT_ID }}
         tenant-id: ${{ vars.AZURE_TENANT_ID }}
   ```
3. An unapproved delegated permission, or any requested Application
   permission, fails the check immediately with a pointer to
   escalation — never silently narrowed or silently granted.

## Tier 3 is gated for now — not a bug, a real prerequisite

`docs/entra-permission-catalog.md` documents Tier 3 (four narrow
Application permissions) as self-service *in principle*, backed by a
recurring automated access review rather than manual gatekeeping. That
review doesn't exist yet. Until it does, **any** requested Application
permission — including the four Tier 3 ones — is gated and routed to
capability-intake, enforced by `resolve-request.sh`, not just
documented as a should-not. This is a deliberate, temporary gap, not an
oversight: opening Tier 3 before the review exists would repeat exactly
the pattern `GAPS.md` #30 found (permissions granted with nothing ever
re-checking them).

## A real, deliberate tradeoff — not an oversight

Creating an app registration via Microsoft Graph requires
`Application.ReadWrite.All` on the calling identity — verified against
Microsoft's own docs, there's no narrower "create apps but don't manage
others' " permission. That means this pipeline's own automation
identity holds a permission `docs/entra-permission-catalog.md` lists
under "Always gated" for every other app. It's scoped no further than
that one requirement — no `Directory.ReadWrite.All`, no
`RoleManagement`, nothing else — every action is attributed via the
request PR, and this identity itself should be included in whatever
recurring access review eventually covers Tier 3.

## Escape hatch

A request needing an Application permission, a non-standard sign-in
audience, or anything else outside this catalog is explicitly **not**
self-service (`AGENTS.md` §2.4) — route it through
`docs/capability-intake.md`, not a manually-created app registration.

## Launch readiness

Not yet run through `docs/launch-readiness-checklist.md`. Real,
concrete gaps, not paperwork:

- **Not live-tested against real Microsoft Graph.** The currently
  logged-in session identity doesn't hold `Application.ReadWrite.All`
  (confirmed by attempting a real app creation and getting `Insufficient
  privileges`, as expected — this account had that role deliberately
  removed per security-team guidance earlier in this platform's build).
  `resolve-request.sh`'s validation logic is real-tested (see
  `app-identity-request.tests.ps1`); the actual Graph calls in
  `.github/workflows/app-identity-request.yml` are not yet.
- **The automation identity itself doesn't exist yet** — needs a real
  App Registration with `Application.ReadWrite.All` granted (admin
  consent required), created once, the same "code done, live proof
  needs infra that doesn't exist" gap `E10`/`E15`/`E16` all share.
- No alerting, dashboard, or runbook yet for this golden path's own
  failure modes (bad GitHub repo reference, Graph API errors, name
  collisions) — same `E9`-shaped gap as the other golden paths.
