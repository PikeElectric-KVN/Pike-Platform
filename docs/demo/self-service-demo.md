# Self-service demo: one live request, from a sentence to a running app

A runbook for showing Pike Platform self-service end to end, live, on real
Field Services dev infrastructure. The request is made in the meeting,
through Claude Code with the `pike-platform` MCP (or, once it opens PRs,
ops-request-assistant). Nothing is prepared in advance for the workload:
no repo, no resource group, no grant.

**Status (2026-11-10): built, not yet rehearsed end to end.**
- The onboarding automation (O1 to O8) is merged, and its Azure side is live:
  - the onboarding identity and its two no-delete roles;
  - their assignments in Field Services and MDM Non-Prod;
  - the role-assignment alert.
- Three pieces of one-time setup are still missing (section 1.0). Until
  they're done, step 3.3 has nothing to run it.
- Then one full dry run (section 1.4) on a throwaway workload. Several
  steps have only run on fixtures so far: the new-group what-if preview,
  the `onboard` job creating a group, and `app-outputs` listing the app
  repo's variables.

Don't run the demo live until the dry run has passed every step.

---

## 0. The cast

| Thing | Value |
|---|---|
| Domain | `field-services` (`domains/field-services.json`; dev, qa and uat each have an `onboarding` block) |
| Workload, asked for live | `hello-integration`: one `api-service` component, `dev` only. Pick a fresh name per run (the dry run uses another), since names must be unique |
| Request file | `workload-requests/field-services/<workload>.json` |
| Generated unit | `workloads/field-services/nonprod/rg-<workload>-dev/` (`modules/app-platform-stack`: the app's Key Vault and GitHub OIDC deploy identity, attached to `cae-fieldservices-dev-eastus2-001`, `crfieldservicesnonprodeastus2001`, `log-fieldservices-dev-eastus2-001`) |
| Generated onboarding | `modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-<workload>-dev.bicepparam` (creates the resource group with the request's tags, then grants the pipeline on it) and its line in `ci/units/granted-nonprod-units.txt` |
| App repo | `PikeElectric/<workload>`, created at request time from `PikeElectric/pike-new-service-api-service` (source: `golden-paths/new-service/templates/api-service`) |
| Subscription | Field Services - Non-Prod (`03614ca2-2e7d-4eb7-b2ec-293e243f9dc3`) |

### Onboarding steps this runbook uses

| # | What | State |
|---|---|---|
| O1 (#357) | The engine renders each new non-prod unit's grant instance and granted-list line; `--check` covers them | Merged |
| O2 (#358) | The rendered grant creates the resource group; the what-if gate previews a unit whose group doesn't exist yet (`ci/what-if-gate/onboarding-preview.sh`) | Merged; first real run is the dry run |
| O3 (#359) | Merge-policy verdict `nonprod-onboarding`: one approval from `cloud-engineers` | Merged; the policy still runs locally (3.5) |
| O4 (#360, #374, #381) | `id-iac-onboard-nonprod`, its Resource Group Creator and Onboarding Grantor roles (assignable in Field Services and MDM Non-Prod only), the alert | Merged and **applied** (2026-11-09/10) |
| O5 (#361) | deploy-units' `onboard` job applies rendered instances before the nonprod wave; `app-outputs` lists the app repo's variables (dev only, D5); `wire-app` removed 2026-11-24 (an app's CI/CD is its own repo's) | Merged; `onboard` ran clean on main (run 42812252194, nothing to create) |
| O6 (#362) | `repo-request` workflow, template-repo publishing script, App registration doc | Merged; **the App and template repos don't exist yet** (1.0) |
| O7 (#367), O8 (#368) | Changed grant instances are re-applied by the pipeline; rg-mdm-dev's grant is pipeline-applied | Merged and applied |

## 1. Before the meeting

### 1.0 One-time setup (Joel or an org owner)

All three are in `golden-paths/github-repo-request/repo-provisioning-app.md`.

| # | What | Who | Unblocks |
|---|---|---|---|
| 1 | Register the **repo-provisioning GitHub App** and install it org-wide | Org owner | 3.3 |
| 2 | Create the `platform-repos` environment (main only); store the private key as `REPO_REQUEST_APP_PRIVATE_KEY` there; set the **repo** variable `REPO_REQUEST_APP_ID` | Joel | Same |
| 3 | Publish the template repos: `bash golden-paths/new-service/publish-template-repos.sh`, then again with `--apply` | Org owner | 3.3 |

Two GitHub facts the demo depends on (checked 2026-11-10):
- **`field-services-developers`** (named in `ci/merge-policy/domains.json`)
  was created on 2026-11-10, with Joel as its only member (maintainer).
  `repo-request` needs an `owning-team` that the person running it belongs
  to, so the demo uses this team. Add the Field Services developers before
  the domain is switched on (ADR-0011 §7). `field-services-leads` doesn't
  exist yet; nothing in the demo needs it.
- **Joel isn't in `cloud-engineers`**, the team whose one approval the
  `nonprod-onboarding` verdict asks for. Either a `cloud-engineers` member
  approves the PR live, or Joel joins the team. The `--admin` merge works
  either way, but the demo should show the approval the policy asks for.

### 1.1 Point Claude Code's MCP at `main`

The `pike-platform` MCP is registered at user scope with
`uv run --directory <main checkout>/platform-mcp`. The main checkout is on
`release/build-deploy-v2.0.0`, which predates the request-file
`check_request` (#340), `request_status` and the onboarding warning (#383).
Register it from a worktree on `main`:

```bash
git -C ~/Development/cloned_repos/pike-platform worktree add ~/Development/pike-platform-demo origin/main
```

```bash
claude mcp remove pike-platform -s user
```

```bash
claude mcp add pike-platform -s user -- uv run --directory ~/Development/pike-platform-demo/platform-mcp pike-platform-mcp
```

The morning of the meeting:

```bash
git -C ~/Development/pike-platform-demo fetch -q origin && git -C ~/Development/pike-platform-demo checkout -q --detach origin/main
```

**Check:** `/mcp` in a new Claude Code session, started in
`~/Development/pike-platform-demo`, lists `pike-platform` with
`get_capabilities`, `describe_domain`, `check_request`, `request_status`,
`whats_running` and `find_existing`. `check_request`'s description talks
about `workload` and `components`, not `workloadName` and `resources`.

### 1.2 Sign-ins

`gh auth status` and `az account show` (read-only use: `--resolve` and
`describe_domain`'s live view). The demo never runs an `az` write: the
pipelines do.

### 1.3 Fallback tabs

| Fallback for | Have open |
|---|---|
| iac-ci / what-if is slow | The dry run's request PR and its what-if comment |
| deploy-units is slow or fails | The dry run's deploy-units run (onboard, deploy, app-outputs), and the portal blade of its `rg-<workload>-dev` |
| build-deploy is slow or fails | The dry run's first deploy; or pike-master-data's `query-api` through `build-deploy-api-service.yml@v2`, run [42299301225](https://github.com/PikeElectric/pike-master-data/actions/runs/42299301225) (build-scan-push 101 s, deploy 161 s) |
| Wi-Fi is gone | This document and the dry run's screenshots |

### 1.4 The dry run (after 1.0)

Run section 3 end to end with a throwaway name (for example
`onboarding-smoke`), as the real demo would, and record each step's time and
link here. It's the first real run of four things:
- the new-group what-if preview (3.6);
- the `onboard` job creating a group and its grants (3.7);
- `app-outputs` listing the app repo's variables (3.7);
- the role-assignment alert. It should fire when `onboard` assigns roles;
  check `ag-email`.

Anything that fails is fixed in the repo, through a PR, before the meeting.
Never by hand in Azure or GitHub. Keep the dry run's workload as the
fallback, or decommission it (section 6).

## 2. Timing at a glance

| Step | Expected | Where the time goes |
|---|---|---|
| 3.1 `describe_domain` | 10–30 s | Model turns; `live=true` adds a Resource Graph query (5–15 s) |
| 3.2 `check_request` to `ready` | 2–5 s per call | Usually two calls: `needs_info`, then `ready` |
| 3.3 Create the repo | ~30 s (estimate) | The `repo-request` workflow |
| 3.4 Resolve IDs, generate, open the PR | ~1 min | Generation is ~1 s; the rest is git |
| 3.5 Merge-policy verdict | ~2 s | Local run (3.5 says why) |
| 3.6 iac-ci with what-if | 5–7 min | lint, PSRule, what-if gate in parallel; recent request PRs took 315–370 s, and the new-group preview adds a nested deployment |
| 3.7 Merge: onboard, deploy, wire | 4–11 min | `onboard` (~2.5 min on main today); one app-platform-stack unit (1–8 min); `app-outputs` (under a minute) |
| 3.8 build-deploy v2 | ~5 min | build-scan-push ~100 s, deploy ~160–200 s |
| 3.9 `request_status`, registry | 2–40 s | Before merge a few seconds; after merge it reads deploy-plan artifacts |

Plan for **about 25 minutes** with narration, or **12** if 3.6 to 3.8 come
from the dry run's links. The dry run replaces these estimates with real
times.

## 3. The demo, step by step

### 3.1 "What does the platform already give me?"

**Type** (Claude Code, in the demo worktree):

> I'm on the Field Services team. I want to stand up a small API called
> hello-integration in dev. What does the platform already give me?

**Expect:** Claude calls `describe_domain` for `field-services`. It lists
dev's shared Container Apps environment, registry and workspace, and any
drift (resources in Azure but not in the repo) labelled as cloud-team work.

**Say:** "The developer never types a subnet, registry or workspace ID. The
platform knows its own topology."

### 3.2 `check_request`: from a sentence to `ready`

**Type:**

> Check a request for hello-integration in dev, an api-service.

**Expect:** `needs_info`, with plain questions for the display name, owning
team, cost center, GitHub repo and who manages secrets.

**Type the answers:**

> Display name "Hello Integration", owner field-services-team, cost center
> CC-FIELDSERVICES, repo hello-integration, secrets managed by
> "Azure - Field Services Non-Prod Contributor".

**Expect:** `ready` (checked on main, 2026-11-10), with:
- `file`: the request JSON at `workload-requests/field-services/hello-integration.json`;
- `plan`: one dev entry naming `rg-hello-integration-dev`, the shared
  pieces it attaches to, `granted: false` and `onboarding: "in-request"`;
- `units`: the unit path (files appear once the IDs are resolved);
- one warning (#383): the request also onboards `rg-hello-integration-dev`,
  so the PR carries the group and the pipeline's access, merging needs one
  `cloud-engineers` approval, and deploy-units creates the group on merge.

**Say:** "Even the resource group and the pipeline's own access are part of
the request. Nobody files a ticket for them."

**Show the refusal (optional, 30 s):**

> Can it also have a Cosmos DB and its own VNet?

**Expect:** Claude calls `get_capabilities` and says no to both, with the
reasons (Cosmos DB isn't in the database catalog; networks are cloud-team
only), points at `docs/capability-intake.md`, and doesn't offer another
way. Caveat (rehearsal finding): in the request-file shape, an extra
`resources` section gets `needs_info` ("unknown property") from
`check_request`, not `out_of_scope`. Don't push Claude to put Cosmos DB
into the request.

### 3.3 The repo is created from the golden-path template

**Type:** "Create the repo for it."

**Expect:** Claude runs the `repo-request` workflow on pike-platform:

```bash
gh workflow run repo-request.yml --repo PikeElectric/pike-platform --ref main -f repo-name=hello-integration -f domain=field-services -f archetype=api-service -f owning-team=field-services-developers -f owner=field-services-team -f cost-center=CC-FIELDSERVICES
```

The repo-provisioning App:
- checks the person running it is in the owning team;
- creates private `PikeElectric/hello-integration` from
  `pike-new-service-api-service`;
- fills in the template's dev values from the domain topology;
- gives the owning team maintain access;
- protects `main` and turns on secret scanning.

The run summary shows the repo ID.

**Why it can't be skipped:** org members can't create repositories, and the
deploy identity's federated credential names the repo by numeric ID, so the
repo must exist before the units render.

**Needs:** 1.0, all three rows.

### 3.4 Resolve IDs, generate, open the PR

**Type:** "Write the request file, resolve the IDs, generate the units and
open a PR."

Claude runs:

```bash
bash ci/units/generate-from-request.sh --resolve workload-requests/field-services/hello-integration.json
```

```bash
bash ci/units/generate-from-request.sh workload-requests/field-services/hello-integration.json
```

**Expect:** `"ok": true`, with:
- the unit;
- its grant instance `modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-hello-integration-dev.bicepparam`
  (`createAppResourceGroup = true`, the request's tags);
- its line in the generated block of `ci/units/granted-nonprod-units.txt`.

Open the unit's `main.bicepparam`: a `GENERATED` header, the app's
decisions, and the platform's topology filled in. About 20 lines nobody
typed.

Then the PR, as the developer: a branch, a commit, `gh pr create`.

**Say:** "Adding an app used to be an infra engineer copying a folder and
editing IDs, then a ticket for the resource group and the access. Now it's a
10-line request. Everything else is generated, and CI fails if anyone
hand-edits it."

### 3.5 The merge policy decides who must approve

```bash
jq '.domains["field-services"].enabled = true' ci/merge-policy/domains.json > /tmp/domains-demo.json
```

```bash
bash ci/merge-policy/check-merge-policy.sh --base origin/main --head HEAD --author <your-login> --author-teams field-services-developers --domains /tmp/domains-demo.json | jq '{verdict, basis, reasons, files: [.files[] | {file, ok, reason}]}'
```

**Expect:**
- `verdict: "nonprod-onboarding"`: the request and its rendered unit
  qualify, but the PR also creates a resource group and the pipeline's
  access on it, so it needs one `cloud-engineers` approval;
- every file "Generated by ... matching the engine".

**Optional tamper beat (30 s):** append ` // x` to a line of the generated
`main.bicepparam`, commit, and run the command again. **Expect:**
`normal-review`, "Doesn't match what ... renders (hand-edited or stale)",
and the engine's `--check` failing. Then `git reset --hard HEAD~1`.

**Say:** "Machines decide whether this needs a human, and which human. A
request plus exactly what the platform generates from it needs one cloud
engineer to approve the new access. Edit one byte of the generated output,
or touch prod, and it goes to full review."

Why it's a local run: the policy isn't wired into a required check yet, and
Field Services isn't switched on (ADR-0011 §7: identity isolation and the
domain teams are open (the developer team has only Joel so far); the
enforcing actor is open decision 3 in `ci/merge-policy/README.md`). Without
`--domains /tmp/domains-demo.json` the verdict is `normal-review`, "Domain
'field-services' isn't switched on". Say so.

### 3.6 iac-ci shows the what-if, including the new group

On the PR's **Checks** tab: `lint` (includes the engine's `--check`),
`security-scan` (PSRule), `what-if`, `checklist`.

**Expect:** the resource group doesn't exist yet, so the gate previews the
grant instance and the unit together at subscription scope
(`onboarding-preview.sh`). The `what-if-gate` PR comment shows Creates only:
- the resource group, with its tags;
- the deploy identity's grants on it (each Grantor with its allowlist
  condition visible);
- the Key Vault, the app's identity and its federated credential;
- the vault role assignments, and AcrPull/AcrPush and Container Apps
  Contributor on the shared scopes.

No Modify or Delete anywhere. The dry run is this preview's first real run:
copy its comment here.

**Say:** "Every change, including the access the pipeline gives itself,
previews against live Azure before anyone can merge it."

### 3.7 Approve and merge: onboard, deploy, wire

A `cloud-engineers` member approves the PR (1.0). **Merging is an Azure
write. Joel does it, live:**

```bash
gh pr merge <n> --squash --admin
```

(`--admin` because `main-review` still needs a code-owner approval. The
auto-merge actor is ADR-0011's open decision 3.)

**Expect:** Actions → `deploy-units` on `main`:
1. `plan`: one unit, onboarding one;
2. `onboard`, as `id-iac-onboard-nonprod`: creates `rg-hello-integration-dev`
   and the pipeline's grants on it. The role-assignment alert emails
   `ag-email`;
3. `whatif-recheck`;
4. `deploy`, as `id-iac-deploy-workloads-nonprod`: `az stack group create`;
5. `app-outputs`: reads the unit's app identity and lists the app repo's
   variables in the run summary. The app team sets them in its repo, and
   starts its deploy; pike-platform never writes to an app repo
   (Joel, 2026-11-24, which removed `wire-app`).

**Say:** "The pipeline that creates the group can create and grant, but it
can't delete anything, and it only works in two subscriptions. Every role
it assigns raises an alert."

### 3.8 build-deploy v2 ships the app

In `PikeElectric/hello-integration` → Actions → `deploy` (started by the app
team once its variables are set):
1. build-scan-push: Trivy scan, then push to `crfieldservicesnonprodeastus2001`;
2. deploy: `az containerapp create/update` into `cae-fieldservices-dev-eastus2-001`.

**Expect:** both green in about 5 minutes. Then:

```bash
curl -s https://$(az containerapp show -n hello-integration -g rg-hello-integration-dev --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 --query properties.configuration.ingress.fqdn -o tsv)/
```

**Expect:** `{"message":"Hello from hello-integration"}` (the template app,
built and run locally in rehearsal).

### 3.9 What's running, and who owns it

**Type in Claude:**

> Where has the hello-integration request got to?

**Expect:** `request_status`:
- **before merge:** `in-review` with the open PR, and its unit under
  `onboarding`;
- **after deploy:** `deployed`, with the merged PR and the deploy-units run.

Then the registry projection:

```bash
(cd platform-mcp && uv run python -m pike_request_engine.registry --workload hello-integration) | jq '.entries[0] | {name, source, owner, costCenter, githubRepo, components, resources}'
```

**Expect:** `source: request`, owner `field-services-team`, cost center,
repo, the `api-service` component, and the dev unit.

```bash
(cd platform-mcp && uv run python -m pike_request_engine.registry --summary) | jq .summary
```

**Say:** "Same registry for the 535 resource groups we adopted: about 1 in
15 has a complete owner and cost-center tag set today. That's the
tag-remediation phase, and the platform already measures it."

## 4. What this proves, and what is gated

**Proves (once the dry run passes)**
- A developer gets a repo, a dev platform stack (Key Vault, OIDC deploy
  identity, attachment to the shared environment, registry and workspace)
  and a running app from one conversation, without knowing an ID or
  filing a ticket.
- The resource group and the pipeline's access on it are part of the
  request: rendered, previewed and approved like everything else, and
  created by an identity that can't delete.
- The assistant and CI apply the same rules from the same engine, and the
  assistant refuses out-of-scope work instead of improvising it.
- Everything generated, including the pipeline's own access, is rendered
  from cloud-team-owned code, previewed against live Azure, and can't be
  hand-edited past CI.
- Deploys use OIDC identities scoped per resource group; nobody holds a
  standing credential.
- The registry answers "what is this, and who owns it" for new and adopted
  workloads alike.

**Gated (say these plainly)**
- **Auto-merge:** the merge policy decides but doesn't enforce. Field
  Services isn't switched on (ADR-0011 §7 preconditions 1 and 4; open
  decision 3), and its developer team has only Joel so far.
- **Prod:** no prod deploy stage or prod deploy identity yet (GAPS #148);
  onboarding automation is non-prod only, in Field Services and MDM.
- **First deploy wiring:** dev only (D5); qa and uat aren't wired
  automatically yet.
- **Edge:** APIM, App Gateway and Front Door wait on the six App Gateway
  questions with Security and cloud engineering.
- **SFTP:** needs a Security decision on public endpoints.
- **Hub DNS and firewall:** L3, applied by the cloud team.
- **API Center writer (G7):** the registry is computed from the repo, not
  published yet.
- **Storage and databases in a request:** storage is `preview`; databases
  still go through the database-request golden path (P3).
- **Several components per workload:** validated, not rendered, until the
  workload-stack module exists.
- **ops-request-assistant opening PRs:** the workflow is merged (G8,
  `workload-request-pr.yml`), but the requests App isn't registered and the
  resolve identity (#376) isn't applied. The assistant validates through
  the MCP today.
- **Claude.ai with the hosted MCP (P5):** built; waits on its Entra
  registration, pilot group, read identity's Reader grants, read-only App
  and the org connector. The demo uses Claude Code with the local MCP.

## 5. If something goes wrong live

| Symptom | Likely cause | Do |
|---|---|---|
| `check_request` has no `file` or `rulesVersion`, or asks for `workloadName` | MCP is on the old checkout | 1.1 |
| `check_request` warns "the cloud team creates each resource group" | MCP is older than #383 | 1.1 |
| `repo-request`: not a member of the owning team | Wrong `owning-team`, or the runner isn't in it | Use `field-services-developers`; a team maintainer adds the runner |
| `repo-request` fails getting a token | 1.0 rows 1 and 2 not done | Dry run's repo as fallback |
| `--resolve`: "Couldn't look up GitHub repo" | The repo wasn't created (3.3), or `gh` is signed out | `gh auth status`; check the repo-request run |
| `--resolve`: "Couldn't find Entra group" | `az` signed out | `az login`; the lookup is read-only |
| Merge policy says `normal-review` | The PR has a file besides the request and its rendered output, or a hand edit | `git diff --stat origin/main`; regenerate |
| what-if: ResourceGroupNotFound | The grant instance is missing from the PR, or its group exists check failed | Check the PR has the instance; fallback tab |
| deploy-units: `onboard` fails | The onboarding identity's roles or condition | Read the job log; fix in the repo, never by hand. Fallback |
| deploy-units hangs over 15 min | Known Deployment Stacks reconciliation hang | Cancel; the next run clears stuck deployments. Fallback |
| `app-outputs` skipped | The unit isn't new in this merge, or `deploy` failed | Re-run failed jobs on that run |
| build-deploy: missing `AZURE_DEPLOY_IDENTITY_ID` | The app repo's variables aren't set yet | Set them from `app-outputs`' summary |
| `request_status` says `not-merged` | Demo worktree behind | `git fetch origin` |

## 6. After the demo

Keep the workload as a reference example, or decommission it the ADR-0009
way: delete the request and its rendered files in one PR (normal review).
The onboarding identity can't delete, so the resource group stays until
the cloud team removes it. An org owner archives the app repo.
