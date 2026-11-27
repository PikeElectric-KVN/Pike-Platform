# AI Development Factory (demo-scoped MVP)

**Status: in development, deliberately narrow.** See `BACKLOG.md` `E22`
for the full scope decision and why this gate was overridden ahead of
its original precondition (`GAPS.md`'s AI development factory entry).

## What this is

An agent that takes a structured requirement and actually delivers the
resulting capability — not just diagnosing/observing existing systems
(`golden-paths/ai-agent-tier0`/`ai-agent-tier1`). Reuses Tier 1's exact
PR-based safety model (same branch/commit/PR pattern as
`ai-agent-tier1/propose-fix.sh`) rather than inventing a new one — a
human still reviews and merges every change; this script never merges
its own work.

- `request-schema.json` (`S22.1`) — the structured requirement-intake
  format. Only `kind: "database"` is implemented today; `kind:
  "new-service"` fields are specified so the schema doesn't need
  reshaping later, but `implement-request.sh` refuses that kind
  outright rather than guessing at a fulfillment it can't actually do.
- `implement-request.sh` (`S22.2`) — takes a request, resolves it
  against `golden-paths/database-request`'s real, already-unblocked
  catalog/resolution logic (no new database logic invented here),
  runs a real `what-if` first, and only deploys + opens a PR with
  `--apply`. Defaults to dry-run, matching `propose-fix.sh`'s own
  default-safe convention.

## Structured intake (`S23.1`)

`.github/ISSUE_TEMPLATE/platform-request.yml` is the self-service
front door for this golden path: a GitHub Issue Form so a requester
fills in fields instead of writing prose, and
`ai-dev-factory/service/server.py`'s `parse_issue_form` can read the
rendered issue body deterministically (matching on each field's exact
heading text via `_FORM_LABEL_TO_FIELD`) instead of relying solely on
`extract_request_via_claude`'s free-text fallback.

This form, `request-schema.json`, and
`golden-paths/database-request/catalog.json` are three
independently-edited files describing the same shape and must be kept
in sync **deliberately**, not by accident:

- The form's field labels (`Request kind`, `Workload name`,
  `Environment`, `Application name`, `Owner (team)`, `Cost center`,
  `Database engine`, `Database tier`) must match
  `_FORM_LABEL_TO_FIELD`'s keys in `server.py` exactly, or
  `parse_issue_form` silently drops that field back to the Claude
  free-text fallback.
- The form's `environment` dropdown options must match
  `request-schema.json`'s `environment` enum.
- The form's `database.engine`/`database.tier` dropdown options must be
  real keys/tiers from `golden-paths/database-request/catalog.json` --
  not invented strings, since `resolve-request.sh` validates against
  that file, not against this form.
- The form only offers `kind: "database"` today, on purpose --
  `new-service` and `new-domain-subscription` are real entries in
  `request-schema.json`'s `kind` enum (the latter is actually
  fulfilled, via `develop.mts`; see that schema file's own
  `$comment`), but neither is wired into this particular self-service
  form yet. If any of these three files changes, check the other two
  before merging.

**Known parser gap, found while building this form:** `parse_issue_form`
reads `environment` as a single string and doesn't special-case it the
way it does `newDomainSubscription.environments` (split into a list).
That's correct for this form's `environment` dropdown (single-select,
matches `request-schema.json`'s single-string `environment` field) --
flagging it here only because it's easy to misread the regex/label map
as handling every field identically when it doesn't.

## Target-repo allow-list (`F3a`)

`target-repos.json` is a fail-closed allow-list naming which
`owner/repo` strings the developer agent (`pike-ai-dev-factory`'s
`orchestrator/develop.mts`, now generalized to accept an arbitrary
`targetRepo` rather than only ever operating against this repo) is
permitted to open PRs against. Same pattern as
`golden-paths/database-request/catalog.json`: a short, explicit,
human-edited JSON file, not an auto-discovered or org-membership-
inferred list — adding a repo means a reviewed PR to this file, not a
runtime config flip.

`pike-ai-dev-factory`'s own intake service (now a separate repo) reads
this file to validate a request's `targetRepo` field *before* ever
invoking the developer agent against it. A `targetRepo` not listed
here is refused outright, the same fail-closed posture
`resolve-request.sh` uses for an unknown `engine`/`tier` — this isn't
self-service, it's an escalation (see `docs/capability-intake.md`).

This file and `pike-ai-dev-factory`'s own targetRepo-handling code are
two independently-edited places describing the same allow-list and
must be kept in sync **deliberately**, the same "keep these in sync"
discipline the Structured intake section above documents for
`request-schema.json`/`catalog.json`/the Issue Form: if
`target-repos.json` gains or loses a repo, check that
`pike-ai-dev-factory`'s intake-side validation (and any of its own
pinned copy/cache of this file) is updated in the same change, not
assumed to pick it up automatically.

## Usage

```bash
./implement-request.sh request.json          # dry-run: what-if only
./implement-request.sh request.json --apply  # real deploy + real PR
```

## Deliberately narrow, on purpose

- **One subscription only**: every real infra value
  (subnet, private DNS zone, Log Analytics workspace, Entra admin
  group) is hardcoded to `Field Services - Non-Prod`, per `E22`'s
  stated demo scope. Widening this to other subscriptions/domains is
  real, later, deliberate work — not something this script attempts.
- **One golden path only**: `E7` (database provisioning), because it's
  the one already real and unblocked. `E19` (new-service composition)
  needs `S22.4` (a real GitHub App registration, an org-owner action)
  before its repo-creation half can run for real — until then,
  requesting `kind: "new-service"` is refused, not attempted.
- **Never merges its own PRs** — same Tier 1 discipline
  (`docs/ai-agent-access-model.md`), a human reviews and merges.

## Real network prerequisites this depends on

`modules/postgresql-flexible-server` requires private networking (no
public-access mode at all, by design). `Field Services - Non-Prod`'s
`snet-db` subnet was already delegated to
`Microsoft.DBforPostgreSQL/flexibleServers`; the private DNS zone
(`privatelink.postgres.database.azure.com`) and its VNet link were
created 2026-09-25 specifically to unblock this. That work surfaced
and fixed a real, previously-hidden bug in
`policies/allowed-locations.json` (`GAPS.md` #52) — it denied the DNS
zone outright, since private DNS zones deploy at `location: global`
and the policy had no exemption for that.

## Validated for real, not just claimed

Ran a real `az deployment group what-if` against `Field Services -
Non-Prod` for a `postgresql-flexible-server`/`dev-small` request —
clean, Create-only changes for the new server, its default database,
the Entra admin role assignment, and diagnostic settings; every
existing resource correctly showed as `Ignore`. `--apply`'s real
deploy-and-PR path is built but not yet exercised for real — that's a
genuinely cost-incurring action (a real, standing database), held for
an explicit go-ahead rather than run automatically while validating
the dry-run path.
