# Runbook: GitHub repository request fulfillment failures

Every failure mode here ends the same way: the workflow fails loudly,
comments on the Jira ticket with a pointer to this runbook, and does
**not** auto-transition the ticket to Done. A human fulfills manually
from there — the same manual process that exists today (`GAPS.md`
#23), just with a documented, structured fallback instead of "someone
happens to notice."

## Diagnose

Start with the workflow run linked in the Jira comment
(`.github/workflows/github-repo-request-fulfillment.yml`), then match
the failing step to a cause below.

## Bad or missing GitHub username

**Symptom**: fails at "Validate payload," or the `gh api ... /collaborators/<username>` step returns `404`.

**Cause**: the Employee Insight object's GitHub Username attribute is
empty, misspelled, or references an account that doesn't exist (e.g.
someone typed their email instead of their GitHub handle).

**Fix**: correct the attribute on the Employee object in Jira, then
re-trigger by transitioning the ticket back to Approved (or re-running
the workflow manually via `workflow_dispatch` if that's added later —
today, re-transitioning is the only re-trigger path since the workflow
only listens for `repository_dispatch`).

## Repository name collision

**Symptom**: fails at "Create repository from approved template" with
"already exists — name collision, not fulfilling automatically."

**Cause**: the requested name is already in use — this is deliberately
**not** auto-resolved (e.g. auto-appending a suffix) because a
collision usually means the requester should pick a more specific name
on purpose, not get a repo named `my-service-2` silently.

**Fix**: work with the requester on a new name, update the ticket's
Requested Repository Name field, re-trigger.

## GitHub API error (rate limit, permission, transient failure)

**Symptom**: fails at any `gh api`/`gh repo create` step with a GitHub
API error not related to the above two causes.

**Diagnose further**:
- Check the GitHub App's installation is still active on the org and
  hasn't had its permissions revoked.
- Check the App's private key/Client ID secrets
  (`REPO_REQUEST_APP_ID`/`REPO_REQUEST_APP_PRIVATE_KEY`) haven't been
  rotated on GitHub's side without updating the stored secret here.
- Rate limiting is unlikely at this volume (repo requests, not a
  high-frequency workflow) — if it happens, it points at something
  else also consuming that App's installation token budget.

**Fix**: once the underlying GitHub-side issue is resolved, re-trigger
by transitioning the ticket.

## Jira write-back itself fails

**Symptom**: the repo *was* actually created successfully (check
GitHub directly), but the "Write back to Jira" step failed.

**Cause**: `JIRA_API_TOKEN` expired/rotated, or the hardcoded
transition ID (see README "One-time setup," step 3) is stale after a
Jira workflow change.

**Fix**: manually comment/transition the ticket — the repo itself is
fine, this is purely a notification-layer failure, not a fulfillment
failure. Fix the credential/transition ID before the next request hits
the same failure.

## Escalation

There is no on-call path for this specific golden path yet — same
open item as `E9` (`GAPS.md` #38). Until that's resolved, failures here
surface only via the Jira ticket comment; someone needs to be watching
that queue, not paged.
