# Jira Automation rule: GitHub Repository Request fulfillment

Create this in Jira (project settings → Automation → Create rule, or
the global Automation library if it should apply across projects).
Jira Automation rules aren't portable as a file the way Bicep/YAML
are — this documents the exact configuration to click through, not
something to paste in wholesale.

## Trigger

**Issue transitioned** — scoped to the "GitHub Repository Request"
issue type, transitioning **to**: `Approved` (the status confirmed
2026-09-17 as the real approval step for this ticket type).

## Conditions

- **Issue type** = GitHub Repository Request (redundant with the
  trigger's scoping, but explicit conditions survive a rule being
  copied/rescoped later more safely than trigger scoping alone).

## Actions

### 1. Send web request

- **URL**: `https://api.github.com/repos/<org>/<repo-hosting-this-workflow>/dispatches`
- **Method**: `POST`
- **Headers**:
  - `Accept: application/vnd.github+json`
  - `Authorization: Bearer {{fulfillmentPat}}` — a GitHub PAT (fine-
    grained, `contents: write` on this one repo only, scoped just to
    trigger `repository_dispatch` — **not** the same credential as
    the GitHub App used for actual fulfillment; this one only needs
    permission to fire the dispatch event, nothing else) stored as a
    Jira Automation **webhook secret**, not inline in the rule.
- **Body** (custom data, smart values pulling from the issue and its
  linked Employee Insight object — exact smart-value paths depend on
  the real Insight object schema/field names, confirm against the
  actual instance before wiring):
  ```json
  {
    "event_type": "github-repo-request",
    "client_payload": {
      "githubUsername": "{{issue.Employee.GitHub Username}}",
      "owningTeam": "{{issue.Employee.Owning Team}}",
      "repoName": "{{issue.customfield_XXXXX}}",
      "template": "<org>/<approved-template-repo>",
      "jiraIssueKey": "{{issue.key}}",
      "archetype": "{{issue.customfield_YYYYY}}",
      "domain": "{{issue.customfield_ZZZZZ}}",
      "environment": "{{issue.customfield_DDDDD}}",
      "needsDatabase": "{{issue.customfield_AAAAA}}",
      "databaseEngine": "{{issue.customfield_BBBBB}}",
      "needsAppIdentity": "{{issue.customfield_CCCCC}}"
    }
  }
  ```
  Replace `customfield_XXXXX` with the real "Requested Repository
  Name" field ID, and confirm the `Employee.GitHub Username`/
  `Employee.Owning Team` smart-value paths resolve correctly against a
  real ticket before enabling the rule — Jira smart-value syntax for
  Insight/Assets object attributes needs verifying against the live
  instance, not assumed from this doc alone.

  **New fields, `BACKLOG.md` `S19.2` (golden-paths/new-service) —
  optional, leave blank for a plain repo request**: this is
  deliberately additive to the existing "GitHub Repository Request"
  issue type, not a new issue type. `template` stays required when
  `archetype` is blank (E15's original behavior, completely
  unchanged); when `archetype` is set, the fulfillment workflow
  resolves the real template from it instead
  (`golden-paths/github-repo-request/resolve-archetype.sh`), and
  `template` can be left blank.
  - `archetype` — a Jira select list: `api-service` / `worker` /
    `static-frontend`. Anything else fails the fulfillment workflow
    loudly (see `resolve-archetype.sh`), never guesses.
  - `domain` — free text or a select list of known domains (e.g.
    `Field Services`) — not validated by this workflow yet, just
    captured for `S19.3`'s fulfillment step to use.
  - `environment` — a Jira select list: `dev` / `qa` / `uat` / `prod`.
    Used as the deployed tag value and to pick which band of the
    domain's topology file, `domains/<domain>.json`, to resolve values
    from (`golden-paths/new-service/domain-config.py`) — `prod` maps to
    the `prod` band, anything else maps to `nonprod`.
  - `needsDatabase` — a Jira checkbox, sent as the literal string
    `"true"`/`"false"`.
  - `databaseEngine` — a select list: `sql-database` /
    `postgresql-flexible-server` (matching `golden-paths/database-
    request/catalog.json`'s real engines). Required by the fulfillment
    workflow if `needsDatabase` is `"true"`.
  - `needsAppIdentity` — a Jira checkbox, same `"true"`/`"false"`
    convention as `needsDatabase`.

  These aren't acted on yet beyond being validated and committed to
  the new repo as `.pike/new-service-request.json` — `S19.3`'s
  fulfillment step (not yet built) is what actually reads that file
  and wires up the domain-specific values, database, and app identity.

### 2. If the web request fails (non-2xx)

- **Comment on issue**: "Automated repo provisioning couldn't be
  triggered — routing to manual fulfillment. See
  `golden-paths/github-repo-request/runbook.md`."
- Leave the ticket in its current status rather than auto-transitioning
  anywhere — a human needs to look at it.

## What this rule deliberately does NOT do

- It does not create the repo itself — Jira Automation has no GitHub
  App integration granular enough for the branch-protection/security-
  settings work this needs; that's why the actual fulfillment lives in
  a GitHub Actions workflow instead (see this golden path's README).
- It does not decide fulfillment success/failure — that comes back
  from the GitHub Actions workflow's own write-back
  (`github-repo-request-fulfillment.yml`'s "Write back to Jira" step),
  asynchronously, not from this rule's immediate response.
