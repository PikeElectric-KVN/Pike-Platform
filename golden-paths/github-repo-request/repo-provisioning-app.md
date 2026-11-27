# Repo-provisioning GitHub App: registration

New-app onboarding needs a GitHub App that can create a new app's repo.
It never touches an app repo after that: the app's own CI/CD lives in its
repo, and the app team sets the variables pike-platform's `deploy-units`
lists in its run summary (`app-outputs`; Joel, 2026-11-24, which removed
the `wire-app` job).
Joel decided this on 2026-11-06 (D4, D5): a separate App, not the requests
App (G8), used only by workflows that run from `main`.

Registering and installing it is an org-owner step. Nothing in this repo
can do it.

## What uses it

| Workflow | When | What it does with the App |
|---|---|---|
| `.github/workflows/repo-request.yml` | Someone starts it (`workflow_dispatch`, from `main` only) before resolving a new workload request | Checks the person is in the owning team, then creates the private repo from `pike-new-service-<archetype>`. Then it fills in the template's dev values, gives the owning team maintain access, and sets branch protection and secret scanning. |
| `.github/workflows/github-repo-request-fulfillment.yml` | Jira-approved plain repo requests (S15.3) | Uses the same variable and secret names, but runs in no environment, so it can't read this key. Unchanged here; giving it `environment: platform-repos` is a separate decision. |

## Register it

Go to **Organization settings → Developer settings → GitHub Apps → New
GitHub App**.

- **Name:** `pike-platform-repo-provisioning`
- **Homepage URL:** the pike-platform repo
- **Webhook:** off (uncheck **Active**)
- **Where can it be installed:** only on this account

### Permissions (least privilege for the steps above)

Repository permissions:

| Permission | Access | Why |
|---|---|---|
| Administration | Read and write | Create repos (org-wide install), set branch protection, security settings and team access |
| Contents | Read and write | Commit the filled-in template values |
| Workflows | Read and write | The template values are in `.github/workflows/deploy.yml`. GitHub refuses a push touching workflow files without this. |
| Metadata | Read | Required by GitHub |

Organization permissions:

| Permission | Access | Why |
|---|---|---|
| Members | Read | Check the person running `repo-request` is in the owning team |

Everything else stays **No access**. In particular there's no Secrets
access, no Pull requests access and no organization Administration.

### Install it

Install it on the PikeElectric org with **All repositories**. Creating a
repo needs an org-wide install. Every token the workflows mint is still
narrowed:
- `repo-request` only touches the repo it just created, which it checks
  didn't exist.

### Store its credentials, in pike-platform only

1. **Environment:** create `platform-repos` (Settings → Environments). Under
   deployment branches and tags, choose **Selected branches**, with `main`
   only. No other workflow or branch can read its secrets.
2. **Private key:** generate one, and store it in that environment as the
   secret `REPO_REQUEST_APP_PRIVATE_KEY`. Delete the downloaded file
   afterwards.
3. **App ID:** set it as the repo variable `REPO_REQUEST_APP_ID`.

## Create the template repos

`repo-request` creates repos from `PikeElectric/pike-new-service-api-service`,
`-worker` and `-static-frontend`. None of these exist yet. Their content is
`golden-paths/new-service/templates/<archetype>/`. An org owner publishes
them with a dry run first, then for real:

```bash
bash golden-paths/new-service/publish-template-repos.sh
```

```bash
bash golden-paths/new-service/publish-template-repos.sh --apply
```

Re-run the `--apply` command whenever the templates change. The folders in
this repo are the source of truth.

## Verify

```bash
gh workflow run repo-request.yml --repo PikeElectric/pike-platform --ref main \
  -f repo-name=onboarding-smoke -f domain=field-services -f archetype=api-service \
  -f owning-team=<your team> -f owner=field-services-team -f cost-center=CC-FIELDSERVICES
```

**Expected:**
- a private `PikeElectric/onboarding-smoke`, from the API template, with
  dev values filled in;
- your team with maintain access;
- `main` protected;
- the summary shows the repo ID.

Then an org owner archives or deletes the smoke repo.

## Rollback

- **Uninstall the App:** stops everything at once.
- **Revoke its private key:** stops the workflows from getting tokens.
- **Repos it created:** stay until an org owner archives them. The App
  never deletes a repo; none of its workflows calls a delete.
