# Golden Path: New Service

**Status:** Code-complete and real-validated (`BACKLOG.md` `E19`) —
corrected 2026-10-23, this line was stale and said "Sized, not built"
well after the work was actually done. Every layer this repo's own
tooling can test (templates, `generate-addon-requests.py`,
`substitute-tokens.py`, the intake schema) is built and verified
against a real `git clone`/`commit`/`push`, confirmed via GitHub's own
API. **Blocked on exactly one remaining, org-owner action**:
registering the `REPO_REQUEST_APP_ID` GitHub App per
`golden-paths/github-repo-request/README.md`'s one-time setup
(`BACKLOG.md` `S22.4`) so the archetype templates can be pushed as a
real GitHub template repo — open since 2026-09-25, still unregistered
as of this correction. Not self-service until that one action lands;
nothing else here is unfinished platform code. Un-archived and
rewritten 2026-09-20 — the original draft (`golden-paths/_archive/
new-service/SPEC.md`) predates `E5`/`E6`/`E7`/`E8`/`E14`/`E15`/`E18`,
assumed a portal that still doesn't exist, and listed `aks` as a peer
choice to `key-vault`/`storage-account` before `E14` decided Container
Apps is the default compute target. This version answers its three
original open questions against what's actually been built, not what
was guessed at the time.

## What this golden path actually is

Not a new capability — a **composition layer** over golden paths that
already exist and already work independently:

- `E15` (self-service GitHub repo provisioning) creates the repo
- `E5` (containerize) provides the Dockerfile/devcontainer scaffold
- `E6` (build & deploy) provides the three archetype workflows
  (`api-service`, `worker`, `static-frontend`)
- `templates/` has a starter for each archetype, and Python starters
  for two of them (`api-service-python`, `worker-python`, 2026-11-19):
  Tier 1 apps are Python or Node.js. A Python template deploys with
  the same workflow as its Node.js counterpart, so a workload request's
  component archetype stays `api-service` or `worker`; only the repo
  request (`repo-request.yml`'s `archetype`) names the language
- `E7` (database provisioning) and `E8` (app identity & tokens) are
  optional add-ons, triggered only if the new service needs them
- `E9` (launch readiness) is already wired *into* `E6`/`E7`'s
  pipelines (`S9.6`) — nothing new needed here, it comes along for free
- `E18` (domain-scoped container registry) supplies `acr-login-server`
  automatically, once built — no manual registry input

Today, standing up a new database-backed service means three separate,
manually-coordinated requests (repo, database, app identity), each
with its own inputs a developer has to get right by hand. This golden
path's entire job is making that **one** request instead of three, by
generating a repo that already has the other two wired in as
follow-on automation, not as things the developer assembles themselves.

## What a developer gets, end to end

Requesting this golden path (a single Jira request or `workflow_dispatch`,
same intake pattern as `E15`/`E7`/`E8` — no portal exists yet, and this
doesn't need one to stop being three separate asks) should produce,
with no further tickets:

- [ ] A repo created from the archetype's approved GitHub template
      (`api-service`, `worker`, or `static-frontend`) — the template
      itself already contains `E5`'s Dockerfile/devcontainer scaffold
      and a pre-wired deploy workflow calling `E6`'s reusable workflow
- [ ] The new repo's deploy workflow auto-populated with the
      requesting domain's real values (registry login server via
      `E18`, Log Analytics workspace ID, target subscription) — not
      placeholders the developer has to fill in by hand
- [ ] If requested: a database provisioned via `E7`, wired into the
      new service's Key Vault reference automatically
- [ ] If requested: an app registration/token setup via `E8`, same
      automatic wiring
- [ ] A dashboard, pre-wired to the central Log Analytics workspace —
      already true today via `S9.6`, nothing new required
- [ ] A default SLO (99.9% availability, p99 threshold per archetype)
      and an empty-but-structured runbook, committed to the repo
- [ ] `Owner`/`Application` tags matching what's actually deployed,
      not filled in separately after the fact

## Escape hatch

Unchanged from the original draft: if a service genuinely doesn't fit
this shape (e.g., a batch job with no traffic to canary), document why
in the service's own README under an `## Exceptions` heading, and note
it in the PR that onboards the service. Exceptions are allowed;
undocumented ones are not.

## Original open questions — answered against what's actually built

1. **"What are the actual top 5 request types in the current ops
   ticket queue?"** Still not independently confirmed — this spec
   still assumes "new service" is common enough to justify composing
   the three existing golden paths, based on `E16`'s Field Services
   pilot being exactly this kind of request. Worth a real check against
   Pike's ticket queue before committing engineering time past the
   sizing in `BACKLOG.md` `E19`, but not a blocker to sizing it.
2. **"What does a batch job / scheduled task variant look like?"**
   Answered: a separate, shorter golden path, not a fork of this one —
   the original draft's own instinct was right. Container Apps Jobs
   (not the `api-service`/`worker` revision model this path composes)
   is the natural target; scoped out of `E19` deliberately, tracked as
   a future addition once real demand shows up, matching this
   platform's "don't build ahead of real need" discipline elsewhere
   (`E11`).
3. **"Who owns the default SLO thresholds?"** Answered: the platform
   sets the default (99.9% availability, archetype-specific p99), any
   team can override with a documented reason in their own repo — same
   "platform sets a starting point, teams can deliberately diverge"
   pattern already used for sandbox budget thresholds (`GAPS.md` #14).
   Not escalated to Shannon; this is an engineering default, not a
   governance/billing decision.

## Related

- `BACKLOG.md` `E19` — sizing for this golden path
- `docs/adr/0004-container-registry-strategy.md` — the registry model
  this path's deploy-workflow auto-population depends on
- `golden-paths/_archive/new-service/SPEC.md` — the original draft this
  supersedes
