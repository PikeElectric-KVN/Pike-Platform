# Requests GitHub App (G8): design and registration

ops-request-assistant checks a workload request with the platform MCP. It
can't yet open the pike-platform PR for it (its O3 work stops at `ready`).
G8 is the GitHub App that lets it do that: Joel, 2026-11-09, "Yes, design
and register". It is deliberately small. It is **not** the repo-provisioning
App (`golden-paths/github-repo-request/repo-provisioning-app.md`, decision
D4), which creates repos org-wide. Don't widen this one to Administration.

Registering and installing it is an org-owner step. Nothing in this repo
can do it, and no agent does it.

## How a request becomes a PR

1. The person fills in the assistant's form. The assistant calls
   `check_request` until it's `ready`.
2. The app's repo exists already (`.github/workflows/repo-request.yml`).
   The request's units trust it by numeric ID.
3. On Submit, the assistant mints a requests App token and sends
   `repository_dispatch` to pike-platform:

   ```http
   POST /repos/PikeElectric/pike-platform/dispatches
   {
     "event_type": "workload-request",
     "client_payload": {
       "domain": "field-services",
       "workload": "crewboard",
       "request": { ...the request file check_request returned, without IDs... },
       "requestedBy": "pat.doe@pike.com",
       "requestId": "REQ-1234"
     }
   }
   ```

4. `.github/workflows/workload-request-pr.yml` runs from `main` (GitHub
   always runs `repository_dispatch` from the default branch). It:
   - checks the payload (`ci/units/request-from-dispatch.sh`): a known
     domain, a valid workload name matching the request, no IDs supplied,
     no existing request for that workload, a sign-in and request ID;
   - reads the app repo's ID with a repo-provisioning App token scoped to
     that one repo, with metadata read only;
   - runs `generate-from-request.sh --resolve` (Entra group and user IDs),
     renders the request, and runs `--check`;
   - fails if anything outside the request's own output changed;
   - pushes `request/<domain>/<workload>` and opens the PR to `main` as the
     requests App.
5. iac-ci and the what-if gate run on the PR like any other. People review
   and merge it. The App never merges, approves or enables auto-merge.
6. The assistant finds the PR by its branch
   (`GET /repos/PikeElectric/pike-platform/pulls?head=PikeElectric:request/<domain>/<workload>`)
   and shows it. `request_status` takes over after merge.

A change to an existing request isn't this path: it's an ordinary PR.

## Register it

Go to **Organization settings → Developer settings → GitHub Apps → New
GitHub App**.

- **Name:** `pike-platform-requests`
- **Homepage URL:** the pike-platform repo
- **Webhook:** off (uncheck **Active**)
- **Where can it be installed:** only on this account

### Permissions

Repository permissions:

| Permission | Access | Why |
|---|---|---|
| Contents | Read and write | Push the request branch. `repository_dispatch` also requires it. |
| Pull requests | Read and write | Open the PR; the assistant reads it back by branch |
| Metadata | Read | Required by GitHub |

Everything else stays **No access**, and there are no organization
permissions. In particular:
- **No Workflows:** GitHub refuses a push that touches `.github/workflows/`,
  so the App can't change CI.
- **No Administration, Actions, Environments, Secrets or Members.**

### Install it on pike-platform only

Choose **Only select repositories → `PikeElectric/pike-platform`**. Every
token the workflow mints is also scoped to `pike-platform` alone.

Don't add the App to any ruleset's bypass list (`main-review`,
`main-checks`). It opens PRs; it never lands on `main` on its own.

### Who uses its key, and where the key lives

Generate **two private keys**, one per holder, so each can be revoked
without the other.

| Holder | Uses it for | Where the key lives |
|---|---|---|
| ops-request-assistant's orchestrator | Only the `repository_dispatch` call above, and reading back the PR | Its tier's Key Vault (the one pike-platform's `app-platform-stack` gives it), secret `github-requests-app-private-key`, read through the app's managed identity. The App ID is a plain app setting. Put it only in the tier people actually submit from. Other tiers leave it unset, and Submit stops at `ready` as today. |
| `workload-request-pr.yml` | Pushing the branch and opening the PR | pike-platform environment `platform-requests`, deployment branches: **Selected branches**, `main` only. Secret `REQUESTS_APP_PRIVATE_KEY`, plus variable `REQUESTS_APP_ID` (an environment or repo variable). |

Delete the downloaded key files after storing them. Nobody else uses this
App: Claude Code with the MCP, and people, keep opening request PRs as
themselves.

## The Entra read identity (open decision, not in this PR)

`--resolve` looks up `secretsOfficers` in Entra (`az ad group show`, or
`az ad user show` for users). The workflow logs in as
`vars.AZURE_REQUEST_RESOLVE_CLIENT_ID` in `platform-requests`, with no
subscription. That identity doesn't exist yet. Until it does, the
workflow's `open-pr` job fails at login, before anything is pushed.

**Recommendation:** a user-assigned managed identity,
`id-iac-request-resolve-dev-eastus2-001`, in `rg-pike-dev-sandbox`, like
the other pipeline identities. Codify it in this repo as a module like
`modules/app-secret-monitor-identity`. It would have:
- Microsoft Graph `Group.Read.All` and `User.Read.All` only. These are
  read-only, Tier 3 in `docs/entra-permission-catalog.md`.
- No Azure RBAC.
- One federated credential, `environment:platform-requests`.

That's an Entra and RBAC change, so it's Joel's call, and it's an L3 apply.

## How the PR is attributed to the requester

- **Author:** the PR's author and committer are `pike-platform-requests[bot]`.
- **Requester:** recorded three ways:
  - the PR body's **Requested by**, the requester's sign-in to the assistant
    (its Entra Easy Auth identity);
  - the commit trailers `Requested-by:` and `Request-id:`;
  - the assistant's own request record, which it links to the PR.
- **Trust:** the requester is asserted by the assistant, the only holder of
  the dispatch key. Trust it exactly as far as you trust the assistant's
  sign-in.
- **Not done:** the requester's GitHub login isn't known (Entra sign-in to
  GitHub login isn't mapped), so the PR doesn't name or assign them on GitHub.

## Merge policy

The App's PRs go through `ci/merge-policy/check-merge-policy.sh` like any
request PR. The policy requires the author to be in the domain's
developers team. The App is in no team, so the verdict is **`normal-review`**:
the cloud team reviews the request, its rendered units and, for a new
non-prod unit, its rendered grant instance (CODEOWNERS). That's stricter than
`nonprod-onboarding` (decision D1), and nothing it renders can skip a person.

Letting App-opened PRs qualify for `nonprod-onboarding`, or `nonprod-auto`,
would need the policy to judge the requester instead of the author. That
in turn needs a trusted Entra-to-GitHub mapping. It's a separate decision,
for when merge-policy enforcement (ADR-0011 open decision 3) is built.

## Verify

After registration, the two keys, `platform-requests`, and the resolve
identity, send a smoke dispatch with a requests App token. Use a repo that
`repo-request.yml` created for the smoke:

```bash
gh api repos/PikeElectric/pike-platform/dispatches --method POST --input - <<'EOF'
{"event_type":"workload-request","client_payload":{"domain":"field-services","workload":"g8smoke",
 "request":{"workload":"g8smoke","applicationName":"G8 Smoke","owner":"field-services-team",
  "costCenter":"CC-FIELDSERVICES","environments":["dev"],"githubRepo":"g8smoke",
  "secretsOfficers":[{"name":"<an Entra group>"}]},
 "requestedBy":"<your sign-in>","requestId":"G8-SMOKE-1"}}
EOF
```

**Expected:**
- one `workload-request-pr` run;
- a PR `Workload request: g8smoke (field-services)` from
  `request/field-services/g8smoke`, by `pike-platform-requests[bot]`, with
  your sign-in in its body;
- five files:
  - the request;
  - `rg-g8smoke-dev`'s `unit.json` and `main.bicepparam`;
  - its grant instance;
  - the granted-units list;
- the merge-policy verdict is `normal-review`.

Close the PR and delete its branch.

## Rollback

- **Remove the assistant's key:** its secret, or revoke the key in the
  App. This stops new dispatches; the workflow is untouched.
- **Revoke the workflow's key,** or delete `platform-requests`: this stops
  PRs being opened.
- **Uninstall the App:** stops everything at once.
- **Revert this PR:** removes the workflow and the check script. A
  dispatch then does nothing.
- **PRs it opened:** stay open until someone closes them. It never merges
  anything, so there's nothing on `main` to undo.
