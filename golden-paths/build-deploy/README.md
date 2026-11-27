# Golden path: Build & Deploy

**Status: in development** — not yet self-service. See each archetype's
own README for its launch-readiness status.

Per `AGENTS.md` §2.2: three archetypes, each a reusable GitHub Actions
workflow consuming repos call via `uses:`, never copy-pasted.

| Archetype | Deploy target | Workflow |
|---|---|---|
| [`api-service/`](api-service/README.md) | Azure Container Apps (default) | `.github/workflows/build-deploy-api-service.yml` |
| [`worker/`](worker/README.md) | Azure Container Apps (default) | `.github/workflows/build-deploy-worker.yml` |
| [`static-frontend/`](static-frontend/README.md) | Azure Static Web Apps | `.github/workflows/build-deploy-static-frontend.yml` |
| [`container-apps-job/`](container-apps-job/README.md) | Azure Container Apps Jobs (cron-scheduled) | `.github/workflows/build-deploy-container-apps-job.yml` |

## GitOps model — what "reconciled via GitOps" means for each target

`AGENTS.md` §2.2 requires deploys be reconciled via GitOps — a workflow
pushing directly to a cluster is a bug, not a valid variation. What
that means differs by target, and it's worth being explicit about the
difference rather than using "GitOps" as one word covering two things:

- **Container Apps (`api-service`, `worker`) and Static Web Apps
  (`static-frontend`)**: **Git-triggered declarative apply.** The
  desired state (which image/build to run) lives in Git — a commit to
  the consuming repo's default branch — and the workflow applies
  exactly that committed state via `az containerapp create/update` or
  the Static Web Apps deploy action. This is declarative and versioned,
  and every deploy is traceable to a specific commit. What it is
  **not**: continuously, independently reconciled — there's no daemon
  watching for drift between deploys. Real Flux/ArgoCD-style
  reconciliation for these targets would require standing up a
  Kubernetes-based control plane (e.g. Crossplane+Flux) purely to
  manage non-Kubernetes Azure resources — new infrastructure, not yet
  built or scoped, and evaluated and explicitly deferred during `E6`
  (see `BACKLOG.md`'s `S6.1` completion note for the options
  considered).
- **AKS escalation path**: **actual Flux reconciliation** —
  `modules/gitops-flux` bootstraps the `microsoft.flux` AKS cluster
  extension and a `fluxConfigurations` resource that continuously pulls
  and reconciles from a Git repo, the real thing `AGENTS.md` §2.2
  describes. See `docs/adr/0003-gitops-tool-selection.md` for why Flux
  over ArgoCD. CI's job for this path is building/pushing the image and
  updating the manifest repo — not deploying directly to the cluster.

## Registry model — one per domain per environment tier (`ADR-0004`)

`api-service`/`worker` push to a domain-scoped Non-Prod registry, never
directly to Prod (`modules/container-registry`, `E18`). Promotion to
Prod is a registry-to-registry copy, not a rebuild: set
`source-acr-login-server` (and `promotion-client-id`, a distinct
identity scoped to `AcrPull` on Non-Prod / `AcrPush` on Prod only —
never the same credential used for a normal build) when calling this
workflow to promote an already-built image via `az acr import` instead
of building a new one:

```yaml
jobs:
  promote:
    uses: PikeElectric/pike-platform/.github/workflows/build-deploy-api-service.yml@v2
    with:
      dockerfile-path: dotnet/Dockerfile # unused in promotion mode, still required by the input schema
      app-name: my-service
      environment: prod
      acr-login-server: pike-fieldservices-prod.azurecr.io
      source-acr-login-server: pike-fieldservices-nonprod.azurecr.io
      source-image-tag: ${{ github.sha }} # the exact tag already built and tested in non-prod
      promotion-client-id: ${{ vars.PROMOTION_CLIENT_ID }}
      # ...remaining inputs same as a normal deploy
```

Live-validated for real 2026-09-20 (`GAPS.md` #42): deployed a real
Non-Prod/Prod registry pair, pushed a real image to Non-Prod, ran the
exact `az acr import` command this workflow uses, and confirmed the
promoted image's digest in Prod matches the Non-Prod original exactly
— the promotion is a byte-for-byte copy, not a re-build that could
drift. `static-frontend` doesn't participate in this model at all —
it has no container image to promote.

**A real constraint worth knowing**: the registry SKU is deliberately
`Standard`, not `Premium` (`ADR-0004`'s own reasoning — geo-replication
and Private Link aren't needed yet). Standard/Basic SKU ACR has **no
network isolation option at all** — no private endpoints, no firewall/
VNet rules, confirmed by an actual failed deployment during `E18`, not
assumed. Access control for these registries is RBAC/Entra-only
(`AcrPush`/`AcrPull` grants), not network-level, for as long as this
stays Standard.

## Shared steps (composite actions)

The steps the Container Apps archetypes have in common live once, in
composite actions under [`.github/actions/`](../../.github/actions/),
with the logic in scripts beside each `action.yml`. Each
`build-deploy-*.yml` is an adapter: its own inputs, its deploy step,
and calls to these.

| Action | Used by | What it does |
|---|---|---|
| `build-scan-push` | api-service, worker, container-apps-job (`build-scan-push` job) | Builds the image with the `COMMIT` and `BUILD_TIME` build-args (plus any `build-args`), scans it with Trivy (fails on fixable CRITICAL/HIGH), pushes it and attests it. In promotion mode (`source-acr-login-server`), imports it from Non-Prod with `az acr import` instead. Outputs the image's `commit`. Scripts: `image-ref.sh`, `build-args.sh`, `promote-image.sh`. |
| `runtime-config` | api-service, worker, container-apps-job (`deploy` job, when `config-file` is set) | Applies `config-file`: env vars, Key Vault references through the deploy identity, for a Container App `scale` with KEDA rules, for an api-service `ingress`, and for an Event job its trigger. Script: `apply-runtime-config.sh`. |

The workflows call them by full name,
`PikeElectric/pike-platform/.github/actions/<name>@main`, never `./`
(a `./` path resolves against the app's workspace). The release pins
`@main` to its own tag (see below), so `@vX.Y.Z` runs the actions as
they were at `vX.Y.Z`. Change an action like a workflow: it reaches
callers only through a release and a promote.

Tests: [`deploy-core.tests.ps1`](deploy-core.tests.ps1) runs the
scripts with a fake `az` on `PATH`; `build-deploy.tests.ps1` checks
each workflow passes the actions the inputs they declare.
static-frontend shares none of these steps (it deploys to Static Web
Apps), so it has no action calls yet.

### Build info: `COMMIT`, `BUILD_TIME` and `build-args`

Every build passes two Docker build-args, so an app can report what it
runs (a `/version` endpoint) and a smoke test can catch a stale image:

| Build-arg | Value |
|---|---|
| `COMMIT` | The commit built (`github.sha`) |
| `BUILD_TIME` | When the build ran, UTC ISO-8601 (`2026-11-17T14:03:00Z`) |

The convention in the Dockerfile's final stage:

```dockerfile
ARG COMMIT=unknown
ARG BUILD_TIME=unknown
ENV MyApp__Build__Commit=$COMMIT \
    MyApp__Build__BuildTime=$BUILD_TIME
```

A Dockerfile without these `ARG`s ignores them. Declare them late in
the file: `BUILD_TIME` changes every build, so every layer after it is
rebuilt. Before v2.5.0 neither was passed, and both read `unknown`.

- **Extra build-args** (api-service): `build-args`, one `KEY=VALUE` per
  line. Blank lines and `#` comments are skipped. `COMMIT` and
  `BUILD_TIME` can't be overridden.
- **Not for secrets.** Build-args stay in the image's history, readable by
  anyone who can pull it. Names that look like a secret (`…_TOKEN`,
  `…_PASSWORD`, `…_SECRET`, `…_KEY`, `…_PAT`, connection strings) are
  refused; values can't be checked, so don't pass one under another
  name. Secrets go in `config-file` as Key Vault references.
- **The build and the push use the same args**, worked out once, so the
  push reuses the scanned build instead of stamping a new `BUILD_TIME`.
- **Checking the deployed commit.** api-service outputs `commit`: the
  commit the deployed image was built from. Compare a smoke test against
  it, not `github.sha`:

  ```yaml
  jobs:
    deploy:
      uses: PikeElectric/pike-platform/.github/workflows/build-deploy-api-service.yml@v2
      # ...
    smoke-test:
      needs: deploy
      runs-on: ubuntu-latest
      steps:
        - run: test "$(curl -fsS "$APP_URL/version" | jq -r .commit)" = "${{ needs.deploy.outputs.commit }}"
  ```

  For a build it is `github.sha`. **A promotion doesn't rebuild**
  (ADR-0004): the image keeps the commit it was built from, and `commit`
  is the promoted tag (`source-image-tag`, or `github.sha` when it's
  empty). The golden path tags every build with its commit SHA, so they
  match. A canary `smoke-test-command` gets the same value in
  `$EXPECTED_COMMIT`.

### Platform bindings (`platform-bindings: true`, plan B0d)

The platform's values for an app (Service Bus namespace and entities,
App Insights connection string, the identity's client ID) come from one
place: a `platform-bindings` secret the app's unit writes into the app's
own vault ([`modules/platform-bindings`](../../modules/platform-bindings/)).
With `platform-bindings: true` (and a `config-file`), `runtime-config`
reads it and sets these env vars beside the file's:

| Variable | From the document |
|---|---|
| `AZURE_CLIENT_ID` | `identity.clientId` |
| `APPLICATIONINSIGHTS_CONNECTION_STRING` | `appInsights.connectionString` |
| `PLATFORM_SERVICEBUS_NAMESPACE` | `serviceBus.namespace` (fully qualified) |
| `PLATFORM_SERVICEBUS_QUEUE_<QUEUE>` | each queue granted |
| `PLATFORM_SERVICEBUS_TOPIC_<TOPIC>` | each topic granted |
| `PLATFORM_SERVICEBUS_SUBSCRIPTION_<TOPIC>` | the subscription it receives on |

`<QUEUE>`/`<TOPIC>` is the entity name upper-cased, other characters as
`_` (`employee-changes` → `EMPLOYEE_CHANGES`). The `config-file` can't
also set any of them: remove the hand-copied values when turning this on.
The document has a `schemaVersion`; a release reads only the versions it
knows, and these names are that release's. Values are read at deploy
time: a changed binding reaches the app on its next deploy.

Spike: only MDM dev's concur-connector has a bindings secret today.

### Scale and KEDA rules (`scale` in `config-file`, plan B1)

api-service and worker apps can set their replicas and KEDA scale rules
in `config-file`, next to `env` and `secrets`:

```yaml
scale:
  minReplicas: 0
  maxReplicas: 10
  rules:
    - type: azure-servicebus
      topic: employee-changes      # or queue: <name>
      messageCount: 20             # target active messages per replica (default 5)
    - type: http                   # api-service only
      concurrentRequests: 50
    - type: cron
      timezone: America/New_York
      start: "0 6 * * 1-5"
      end: "0 18 * * 1-5"
      desiredReplicas: 2
```

| Rule type | Keys | Notes |
|---|---|---|
| `azure-servicebus` | `queue`, or `topic` (+ `subscription`); `messageCount`, `activationMessageCount`; `name` | Needs `platform-bindings: true`. The entity must be one the component **receives** on in its bindings; a topic's subscription defaults to the bound one. The namespace comes from the bindings, and KEDA authenticates as the app's identity (`deploy-identity-resource-id`). A connection string, `namespace`, `identity` or `auth` key is refused. |
| `http` | `concurrentRequests`; `name` | api-service only (worker has no ingress). |
| `cron` | `timezone`, `start`, `end`, `desiredReplicas` (≤ `maxReplicas`); `name` | Keeps replicas up in a window. |

- **Ceiling.** `maxReplicas` is at most **30**, a constant of the
  release, not an input. Any other rule type is refused (the allow-list
  is the release's too: `azure-eventhub` comes later). Every problem is
  reported before anything changes.
- **Whole set.** `rules` is every rule the app has: a rule you delete
  from the file is removed, and `rules: []` removes them all. Without a
  `scale` key nothing about scale changes (today's behaviour): the
  `min-replicas` and `max-replicas` inputs apply as before.
- **How it's applied.** After the env vars, `template.scale` is patched
  through ARM (the CLI sets only one rule). Skipped when the app already
  matches. The deploy step still sets `min-replicas`/`max-replicas`
  first, so set those inputs to the file's values to avoid an extra
  revision on every deploy.
- **Rule names** default to `<type>-<position>` (`azure-servicebus-1`);
  give `name` to keep a rule's name when you reorder.
- **The scale-ceiling alert** (`modules/alerts-container-apps`) fires at
  the component's `maxReplicas` in its pike-platform unit. Keep that in
  step with the file's `maxReplicas`.
- **Access.** KEDA reads the message count as the app's identity, with
  the Service Bus role the workload request granted it (`listen` = Data
  Receiver on that entity). A rule on anything else fails closed. A Schedule
  or Manual job refuses `scale`; an Event job uses it as its trigger
  (below).

### Event-triggered jobs (`trigger-type: Event`, plan B2)

A container-apps-job with `trigger-type: Event` runs once per message on
a Service Bus queue or subscription. Its `config-file` names the entity
in a `scale` section, with the same rule keys as an app's scale rules
(above):

```yaml
scale:
  minExecutions: 0
  maxExecutions: 10        # at most 30
  rules:
    - type: azure-servicebus
      queue: changes-in    # or topic: <name> (+ subscription:)
      messageCount: 1      # messages per execution (default 1)
```

```yaml
# the caller
uses: PikeElectric/pike-platform/.github/workflows/build-deploy-container-apps-job.yml@v2
with:
  trigger-type: Event      # no cron-expression
  config-file: services/change-applier/deploy/dev.yaml
  platform-bindings: true
```

- **Each message starts one execution** by default (`messageCount: 1`).
  KEDA polls the entity (every 30 seconds unless the Job's
  `pollingInterval` says otherwise) and starts executions for the
  messages waiting, up to `maxExecutions` at a time. Each execution
  runs one replica (parallelism and completion count 1) and should
  receive and complete one message. A higher `messageCount` starts one
  execution per that many messages, for a Job that reads a batch.
- **Same guardrails as app scale rules.** Only `azure-servicebus` is
  allowed, and at least one rule is required. The entity must be one
  the Job **receives** on in its platform bindings, the namespace comes
  from the bindings, and KEDA authenticates as the Job's identity
  (`deploy-identity-resource-id`). A connection string, `namespace`,
  `identity` or `auth` key is refused. `maxExecutions` is at most 30.
- **How it's applied.** A new Event Job is created `Manual`, so it
  can't fire before its rules exist. After the image, identity and env
  vars, `runtime-config` sets the Event trigger through ARM and clears
  the Schedule or Manual config. It's skipped when the trigger already
  matches. An existing Schedule or Manual Job switches the same way.
- **Refused:** `cron-expression` and `run-after-deploy` with `Event`
  (it runs when messages arrive), `Event` without `config-file` or
  `platform-bindings: true`, a `scale` section on a Schedule or Manual
  Job, and an Event Job whose file has no `scale`.
- **Rollback.** Set `trigger-type` back to `Schedule` (with its cron) or
  `Manual` and deploy, with `scale` removed from the file. The trigger
  step switches the Job and clears the event trigger.
- **Access.** As for app scale rules: the Job's identity needs Data
  Receiver on the entity (`listen` in the workload request). That is
  enough for KEDA, proven live 2026-11-14 (GAPS #197).
- **Proven live by the B2 canary** (`ci/b2-canary`): a platform-owned
  Event job in MDM dev that `.github/workflows/b2-canary.yml` deploys at
  the release under test, then sends it messages and checks one
  execution each and none after. First green run 2026-11-14 at `@v2.4.0`.
  Bump its `uses:` ref after each release.

### Jobs whose unit owns the trigger (`trigger-type: Registry`, ADR-0013)

From v2.6.0 a Container Apps Job's schedule can live in pike-platform
instead of the app's deploy workflow (ADR-0013 Phase 1, decided
2026-11-16):

1. Register the job in the workload request's `jobs` section
   (`capabilities/jobs`): its name, the component it runs as if that
   isn't its own name, a trigger (`schedule` with a UTC `cron`,
   `manual`, or `event`) and `timeoutSeconds`. MDM's units are
   hand-written, so its jobs are in `workload-requests/mdm/jobs.json`.
2. The request engine renders `jobs.json` into the unit's folder. The
   what-if job previews it on the PR (`ci/units/job-triggers.sh --plan`)
   and deploy-units patches the trigger and timeout after the unit deploys
   (`--apply`), only where live differs. Nothing else on the job changes.
3. The app's workflow passes `trigger-type: Registry` and no
   `cron-expression`. Its deploys then never touch the trigger or the
   timeout (`replica-timeout` is used only when the Job is created).

A new Job is created `Manual` and runs on its schedule once the unit
deploys again, the same order its failure alert already needs (deploy the
app once, then the unit). Event jobs stay on `trigger-type: Event`: KEDA's
rules come from the job's `config-file`, which the unit doesn't see. The
registry still lists them, and the unit sets their timeout.

Moving a job over: merge its `jobs` entry first (the what-if job shows
no change when it matches live), then switch the app's workflow to
`Registry` and drop its `cron-expression`.

### Ingress (`ingress` in `config-file`, plan B3)

An api-service app can limit who reaches it:

```yaml
ingress: internal     # or external
```

| Value | Who can call the app |
|---|---|
| `internal` | Only other apps in the same Container Apps environment, at `https://<app>.internal.<environment default domain>`. Callers through the environment's private endpoint, the VNet or ExpressRoute can't. |
| `external` | Also callers through the environment's own network. `modules/container-apps` turns the environment's public network access off by default (MDM's environments have it off), so this isn't the internet there. |

- **Use `internal`** for an API only other apps in the domain call (a
  platform service's query API behind a worker, for example). An API
  that people or other networks call, such as MDM's `query-api` over
  ExpressRoute, stays `external`.
- **How it's applied.** It sets the ingress's `external` flag. A new app
  is created with the file's value (the workflow reads it before
  `az containerapp create`), so an internal app is never external, even
  briefly. On every deploy after that, `runtime-config` compares it and
  changes it only when it differs. Ingress is app configuration, so a
  change adds no revision.
- **Without an `ingress` key** nothing changes: a new app is created
  external, and an existing app keeps what it has, including a change
  made in the portal.
- **Rollback.** Set `ingress: external` and deploy. Deleting the key
  leaves the app internal.
- worker and container-apps-job refuse the key: they have no HTTP
  ingress. With `bicep-template-path`, the template owns ingress.

### Canary releases (`rollout: canary`, plan B4)

An api-service can release a new revision gradually and roll back on its
own:

```yaml
uses: PikeElectric/pike-platform/.github/workflows/build-deploy-api-service.yml@v2
with:
  rollout: canary
  canary-steps: "10,50,100"     # default
  canary-bake-minutes: 5        # default
  smoke-test-command: curl -fsS "$CANARY_URL/health"   # optional
```

1. **Before the deploy**, the app goes to multiple revision mode and all
   traffic is pinned to the revision serving now. The deploy's new
   revisions (image, runtime config, probes) start at 0%.
2. **The deploy's last revision is the canary.** It gets the `canary`
   label. If `smoke-test-command` is set, it runs on the runner against
   the label URL (`$CANARY_URL`) before any traffic moves.
3. **Traffic moves in steps.** After each step's bake time the canary's
   own Container App metrics are checked:

| Check | Fails when | Input (default) |
|---|---|---|
| Restarts | `RestartCount` above the limit | `canary-max-restarts` (0) |
| Errors | 5xx above the share, once the canary has enough requests to judge | `canary-max-error-percent` (5), `canary-min-requests` (20) |

4. **On a breach** all traffic goes back to the previous revision, every
   other revision is deactivated and the run fails. No person is needed:
   the deploy identity is Contributor on the app's resource group.
5. **On success** the canary takes all traffic and the `stable` label,
   and older revisions are deactivated. A deactivated revision can be
   reactivated to roll back by hand.

- **Defaults stay as they were.** `rollout: single` (the default) keeps
  one active revision. If a canary run left an app in multiple mode, the
  next single deploy puts it back.
- **A new app** has nothing to compare against: its first deploy takes
  all traffic, and canary starts with the next one.
- **Split traffic stops a deploy.** If a previous rollout was interrupted
  and traffic is still split, the deploy fails before changing anything;
  set traffic back (`az containerapp ingress traffic set`) and rerun.
- **Health comes from the app's own metrics**, not App Insights. The
  strategy's comparison of failure rate and p95 against the stable
  revision needs a read grant on the domain's shared App Insights; it's
  a later step.
- **Internal ingress.** The runner can't reach an app with `ingress:
  internal`, so leave `smoke-test-command` empty there; the metric checks
  still run.
- **Low traffic.** In dev a canary often gets fewer than
  `canary-min-requests`; only restarts are judged then, and the run's
  summary says so.
- Not for worker or container-apps-job (no traffic to split), and not
  with `bicep-template-path` (the template owns the revision mode).
- The prod caller template turns canary on (D-CAN, Joel 2026-11-16: on in
  prod, opt out with a written reason).

## Releases

App repos call these workflows at `@v2`, so moving `v2` changes every
app's next deploy. Releases are staged so that one app goes first
(plan item B0b). [CHANGELOG.md](CHANGELOG.md#releasing-release-canary-promote)
has the three steps (release, canary, promote) and the rollback. The
scripts are in [`release/`](release/), with tests in
`release/release.tests.ps1`.

**Run by hand, by design (Joel, 2026-11-15; GAPS #198).** A cloud-team
admin runs the scripts from a clean checkout of `origin/main` with their
own `gh` login:

```bash
git fetch --tags --force origin && git switch --detach origin/main
bash golden-paths/build-deploy/release/release.sh v2.5.0
bash golden-paths/build-deploy/release/promote.sh v2.5.0 https://github.com/PikeElectric/<repo>/actions/runs/<id>
```

| Script | Arguments | What it does | What it refuses |
|---|---|---|---|
| `release.sh` | `vX.Y.Z` | Creates the annotated tag `vX.Y.Z` and pushes only that tag. `v2` stays where it is. | A version that exists, locally or on origin. A version with no `## vX.Y.Z` heading in the CHANGELOG. A `uses: ./` in a released workflow or composite action. |
| `promote.sh` | `vX.Y.Z [canary-run-url]` | Moves `v2` to the commit `vX.Y.Z` tags. Records the canary run (or "rollback from …") in `v2`'s tag message. | A version that isn't an annotated tag on origin. A release whose internal refs aren't pinned to its own tag (one not made by `release.sh`). A forward move with no `https://github.com/PikeElectric/<repo>/actions/runs/<id>` URL. A `v2` that already points there. |

Run one at a time: nothing serializes two admins' runs.

There are no workflows for these, because no workflow identity here can push them:

- The `tags-release-create` ruleset covers `refs/tags/v*` and
  `refs/tags/prod/*`. Only admins and cloud-engineers may create, move or
  delete them.
- The release commit rewrites `uses:` refs in `.github/workflows/`
  (pinned internal refs, below). GitHub refuses workflow-file changes
  from any token without the `workflows` permission, which `GITHUB_TOKEN`
  can never have.

A dedicated release GitHub App would make workflows possible again.
Joel decided against one (2026-11-15), so the two workflows, which only
failed, were removed.

**Pinned internal refs.** A `uses:` ref is a literal, so a workflow
can't call its own composite actions "at whatever ref I was called
at" (experiment 0002). If `build-deploy-api-service.yml@v2.3.0` called
`.../actions/build-scan-push@main`, the canary would test `main`'s
action, not the release's. So the release rewrites every
`uses: PikeElectric/pike-platform/.github/{actions,workflows}/...@<ref>`
under `.github/` to `@vX.Y.Z` in a release commit on top of `main`, and
tags that commit. `main` itself is never pushed and keeps its own refs.
With no internal refs (true up to v2.2.0) the tag goes on `main`'s
commit, as before. Inside these workflows, refer to pike-platform's own
actions by full name, never by `./`: a `./` path resolves against the
app's workspace. A test rejects it.

**What promote can't check.** The canary run is in a private app repo,
and this workflow's token can't read it. Promote checks the URL's shape
and records it; the person promoting checks the run succeeded and called
the workflow at `@vX.Y.Z`.

**Break glass.** If the promote workflow itself is broken, a cloud-team
admin can move the tag by hand:

```bash
git fetch --tags --force origin
git tag -fa v2 'v2.2.0^{commit}' -m "build-deploy workflows v2 -> v2.2.0 (manual rollback)"
git push --force origin refs/tags/v2
```

### Trying the release mechanics without touching real tags

`release/release.tests.ps1` runs the real scripts against a scratch
clone whose `origin` is a bare repo in Pester's TestDrive: release,
pinning, promote, rollback and every refusal. It's the dry run, and CI
runs it on every change to these files:

```bash
pwsh -NoProfile -c 'Invoke-Pester golden-paths/build-deploy/release/release.tests.ps1 -Output Detailed'
```

To try the scripts against a real GitHub remote without touching
pike-platform's tags, use a throwaway private repo:

1. Create a private repo under PikeElectric (e.g. `b0b-release-dryrun`).
   Copy `golden-paths/build-deploy/release/` and a CHANGELOG with
   `## v0.1.0` and `## v0.2.0` headings. Add a workflow with
   `uses: PikeElectric/pike-platform/.github/actions/x@main` to see the
   pinning.
2. Run `release.sh v0.1.0`, then `promote.sh v0.1.0` with any run URL in
   that repo. `v0` appears on `v0.1.0`.
3. Run `release.sh v0.2.0`. Check that `v0` hasn't moved and that
   `v0.2.0`'s workflow says `@v0.2.0`. Promote `v0.2.0`, then promote
   `v0.1.0` with no URL (the rollback).
4. Delete the repo.

In pike-platform itself, the first real release after this change
(v2.3.0) is staged by design: until promote runs, no `@v2` caller sees
it.

## Escape hatch

If a service doesn't fit any of the four archetypes (a scheduled batch
job with no long-running process now has its own,
`container-apps-job/` — this no longer needs an exception), document
why in your own service's README under an `## Exceptions` heading,
same convention as `golden-paths/containerize-service/README.md`.

## Launch readiness (`S6.5`, updated by `E9`)

Run against `docs/launch-readiness-checklist.md`, last updated
2026-09-17:

- **Telemetry flows**: met for `api-service`/`worker` —
  `modules/container-apps` wires `appLogsConfiguration` to the central
  Log Analytics workspace by default (`E14`). Static Web Apps' own Log
  Analytics integration still isn't wired — a real, standing gap.
- **Alerting for known failure modes**: **built** (`E9`) —
  `modules/alerts-container-apps` covers image pull failure, crash-loop
  and scale-ceiling saturation. Until v1 the workflows deployed it, but
  that `alerts` job could never check out the private pike-platform
  repo from a caller's run (GAPS.md #115), so no app ever got alerts
  that way. From v2 the app's pike-platform unit creates them. Metric names and log
  schema verified against Microsoft Learn, not guessed; the module
  itself was deployed for real against a live scratch database (see
  `modules/alerts-database`'s equivalent validation — the same
  mechanism) though not specifically re-tested against a live Container
  App in this pass.
  **Not yet met**: no alert has been proven to fire against an actual
  synthetic fault (e.g. a deliberately broken image tag, watching the
  alert actually trigger) — AGENTS.md §4 requires this specifically for
  alerting changes, and it's the one piece of "built" that isn't yet
  "proven."
- **Dashboard, filterable by owning team**: **met** —
  `modules/platform-workbook`, an Azure Resource Graph-backed workbook
  filterable by the `Owner` tag across every golden path's resources
  (not just this one). Deployed and verified for real, including the
  embedded KQL query executed directly.
- **On-call/escalation path defined**: **still not met, by explicit
  decision** — alerts go to email only for now (`docs/runbooks/
  container-apps.md`); Opsgenie is the recommendation for future
  wiring once Pike confirms a tool, but nothing is wired in today.
- **Runbook for top failure modes**: **met** —
  `docs/runbooks/container-apps.md` covers all three failure modes this
  alert set watches for.
- **Rollback without platform-team intervention**: **met** — Container
  Apps keeps prior revisions; `az containerapp revision list` +
  activating an older revision is self-service. Static Web Apps
  likewise supports reverting via a new deploy from an earlier commit.

**Still marked "in development."** Two genuine gaps remain, not
paperwork: a live-fired-alert proof, and a real on-call path. Both are
tracked, neither is pretended to be done.
