# Golden path: Self-service GitHub repository provisioning

**Status: in development** — not yet self-service, and **not yet added
to `AGENTS.md` §2** per this epic's own rule (only added once built and
past the launch-readiness gate). See "Launch readiness" below.

**New app repos** (new-app onboarding, 2026-11-06) don't go through Jira:
`.github/workflows/repo-request.yml` creates them from a golden-path template
before the app's workload request is resolved. See
[repo-provisioning-app.md](repo-provisioning-app.md) for the App it uses
and how to register it.

Per `GAPS.md` #23: GitHub repository creation and access grants are
both fully manual today. This automates fulfillment of the existing
Jira "GitHub Repository Request" ticket type — it does not change the
request form or the approval step itself.

## Confirmed with Joel, 2026-09-17 (`S15.1`/`S15.2`)

- **GitHub username/team**: already captured on the Jira `Employee`
  Assets/Insight object — no new required fields needed on the request
  form. The Jira Automation rule below reads them from there.
- **Approval workflow**: this ticket type has a human approval step.
  Automation triggers on the **transition to Approved**, not on ticket
  creation.

## Architecture

Jira's Automation "Send web request" action calls GitHub's REST API
directly to fire a `repository_dispatch` event — no separately-hosted
webhook receiver/server, staying entirely within GitHub Actions
infrastructure (consistent with this platform's GitHub-first pattern,
`E5`'s security-tooling decision). The fulfillment workflow
(`.github/workflows/github-repo-request-fulfillment.yml`) does the
actual work, authenticated as a narrowly-scoped GitHub App —
**org-level `Administration: write` only, nothing broader**, per this
epic's own constraint.

```
Jira ticket approved
  -> Jira Automation rule reads Employee object (GitHub username, team)
  -> POST to GitHub's /repos/{org}/{this-repo}/dispatches
  -> repository_dispatch triggers github-repo-request-fulfillment.yml
  -> workflow creates repo from template, applies branch protection +
     secret scanning + Dependabot, grants requester + team access
  -> writes back to the Jira ticket (comment + transition)
```

## One-time setup (manual — an org owner / Jira admin must do this;
not something this repo's automation can do for itself)

### 1. Create the GitHub App

In the target GitHub org's settings → Developer settings → GitHub
Apps → New GitHub App:
- **Repository permissions**: Administration: Read & write. Nothing
  else — this is the whole point of the narrow-scope constraint.
- **Organization permissions**: Members: Read & write (needed to add
  the requester/team as collaborators — repo-level Administration
  alone doesn't cover org team membership changes).
- **Webhook**: disabled — this App is only used to mint installation
  tokens for the fulfillment workflow; it doesn't need to receive
  GitHub events itself.
- Generate a private key; install the App on the org (all
  repositories, or at minimum wherever new repos should be creatable).
- Store the App's **Client ID** as the repo variable
  `REPO_REQUEST_APP_ID` and the **private key** as the repo secret
  `REPO_REQUEST_APP_PRIVATE_KEY` on this repo (`pike-platform` /
  wherever `github-repo-request-fulfillment.yml` actually lives).

### 2. Store Jira write-back credentials

- `JIRA_BASE_URL` (repo variable) — e.g. `https://pike.atlassian.net`
- `JIRA_AUTOMATION_EMAIL` (repo variable) — the account the API token
  belongs to
- `JIRA_API_TOKEN` (repo secret) — an Atlassian API token scoped to
  that account, with comment/transition permission on the GitHub
  Repository Request project

### 3. Look up the real "Done" and "Needs Manual Fulfillment" transition IDs

Jira transition IDs are per-project, not portable — the workflow logs
its intent to transition but the real API call needs the actual
transition ID hardcoded once, looked up via:
```bash
curl -s -u "$JIRA_AUTOMATION_EMAIL:$JIRA_API_TOKEN" \
  "$JIRA_BASE_URL/rest/api/3/issue/<any-existing-ticket-key>/transitions" | jq
```
Update the `Write back to Jira` step in
`.github/workflows/github-repo-request-fulfillment.yml` with the real
IDs once known — flagged there, not silently guessed.

### 4. Create the approved template repo(s)

`template` in the automation payload must reference a real, existing
template repository (`org/name`). For a plain repo request, none
exists yet — still a real prerequisite this epic surfaces but doesn't
fulfill itself.

For a "new service" request (`BACKLOG.md` `E19`, `golden-paths/
new-service/`), the *content* for five templates already exists in
this repo (`golden-paths/new-service/templates/{api-service,worker,
static-frontend}/`, built and validated for `S19.1`, and the Python
`api-service-python` and `worker-python`, 2026-11-19) — turning each
into a real GitHub template repository (create the repo, push this
content, mark it as a template in repo settings) is the one-time step
still needed here, for whoever has org-owner access in the real target
org (`golden-paths/new-service/publish-template-repos.sh --apply`). Name
them to match what `resolve-archetype.sh` expects:
`pike-new-service-api-service`, `pike-new-service-worker`,
`pike-new-service-static-frontend`,
`pike-new-service-api-service-python`, `pike-new-service-worker-python`.

### 5. Configure the Jira Automation rule

See `jira-automation-rule.md` for the exact rule configuration
(trigger, condition, and the "Send web request" action's payload
mapping) to create in Jira's Automation admin UI.

## Escape hatch

A request that doesn't fit self-service fulfillment (non-standard
visibility, no suitable template, a name collision) fails the
workflow loudly and comments back on the Jira ticket with a pointer
to manual fulfillment (see `runbook.md`) — it never silently does
something different from what was requested.

## Launch readiness

Not yet run — blocked on the manual setup steps above actually being
done (the GitHub App doesn't exist yet, no template repo exists yet).
