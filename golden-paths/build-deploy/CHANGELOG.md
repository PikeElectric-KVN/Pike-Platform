# Build & deploy workflows: changelog

Covers the reusable workflows app repos call with
`uses: PikeElectric/pike-platform/.github/workflows/<file>@vN`:
`build-deploy-api-service.yml`, `build-deploy-worker.yml`,
`build-deploy-container-apps-job.yml`, `build-deploy-static-frontend.yml`
and `containerize-service-scan.yml`.

## How versions work

- **Pin the major tag** (`@v2`). It moves forward to each compatible
  release once one app has deployed on it, so callers get fixes without
  editing their workflows.
- **A breaking change gets a new major** (`v3`). The old major keeps
  working where it is, and its README notes when it stops being
  supported (`AGENTS.md` §5).
- **Pin a full version or a commit SHA** (`@v2.0.0`) only when you need
  to hold back; you then take fixes by hand.
- Add the entry here in the same PR as the change.

### Releasing: release, canary, promote

A release reaches `@v2` callers in three steps
([README](README.md#releases) has the detail). A cloud-team admin runs
`release/release.sh` and `release/promote.sh` by hand from a clean
checkout of `origin/main` (by design; README, "Run by hand"):

1. **Release.** Run `release.sh vX.Y.Z`. It creates the tag `vX.Y.Z` and **does not move
   `v2`**. In the tagged commit, every
   `uses: PikeElectric/pike-platform/.github/...@<ref>` is pinned to
   `@vX.Y.Z`, so the release runs its own actions.
2. **Canary.** One app (pdf-extractor by default) changes its deploy to
   `build-deploy-<archetype>.yml@vX.Y.Z` and deploys. Check the run's
   log says `Uses: PikeElectric/pike-platform/.github/workflows/build-deploy-<archetype>.yml@vX.Y.Z`.
3. **Promote.** Run `promote.sh vX.Y.Z <url>` with the URL of that
   successful run. `v2` moves to `vX.Y.Z`,
   and the tag's message records the run. Every `@v2` caller gets the
   release on its next deploy.

**Rollback** (a promoted release is bad): run `promote.sh` with the
previous version and no canary run:

```bash
bash golden-paths/build-deploy/release/promote.sh v2.2.0
```

Callers pick it up on their next deploy. Release tags are never moved
or deleted.

## v2.6.0 (2026-11-20)

**Added (opt-in)**

- **`trigger-type: Registry`** (container-apps-job; ADR-0013 Phase 1).
  The Job's trigger and timeout belong to its pike-platform unit: they
  are registered in its workload request's `jobs` section (MDM:
  `workload-requests/mdm/jobs.json`) and patched by deploy-units when the
  unit deploys. A deploy with `Registry` leaves both alone: no trigger
  switch, and `update` sends no `--cron-expression` or
  `--replica-timeout`, so a redeploy can't overwrite the schedule. A new
  Job is created `Manual` with `replica-timeout`, so it can't fire before
  the unit's next deploy applies its registered trigger. Refuses
  `cron-expression`; `run-after-deploy` still works
  ([README](README.md#jobs-whose-unit-owns-the-trigger-trigger-type-registry-adr-0013)).
  `Schedule`, `Manual` and `Event` are unchanged. An Event job stays on
  `trigger-type: Event`: its KEDA rules come from its `config-file`.

## v2.5.1 (2026-11-19)

**Fixed**

- **`rollout: canary` promotes an app that already had a revision**
  (api-service). After the last traffic step, v2.5.0 added the `stable`
  label to the canary and then removed `canary`. A Container Apps
  traffic entry holds one label, so the add had already replaced
  `canary` and the remove failed ("Please specify a label name with an
  associated traffic weight"). The job failed after traffic had fully
  moved, and the older revision was never deactivated. The canary label
  now comes off first, tolerantly, as on rollback. Only the first
  deploy of a new app (no stable revision) got through v2.5.0; every
  later canary rollout, prod included, failed this way. An app left in
  that state (all traffic on the new revision, labelled `stable`, the
  old one still active) is put right by its next canary deploy, or by
  deactivating the old revision by hand.

## v2.5.0 (2026-11-17)

**Fixed**

- **Every build passes `COMMIT` and `BUILD_TIME` as Docker build-args**
  (api-service, worker, container-apps-job, through the shared
  `build-scan-push` action). A Dockerfile's `ARG COMMIT` / `ARG
  BUILD_TIME` read `unknown` before, so a `/version` smoke test comparing
  the deployed commit to `github.sha` always failed (UnitTrack's
  `smoke-test-dev`). A Dockerfile without these `ARG`s builds as before
  ([README](README.md#build-info-commit-build_time-and-build-args)).

**Added (opt-in)**

- **`build-args`** (api-service): extra Docker build-args, one `KEY=VALUE`
  per line. Not for secrets: names that look like one are refused.
- **`commit` output** (api-service): the commit the deployed image was
  built from (the promoted tag for a promotion). Compare a post-deploy
  smoke test against it, not `github.sha`. A canary `smoke-test-command`
  gets it as `$EXPECTED_COMMIT`.

- **`rollout: canary`** (api-service; plan item B4). The new revision
  starts at 0% of traffic and takes `canary-steps` of it, each checked
  after `canary-bake-minutes` for restarts and 5xx from the app's own
  metrics; a breach rolls back to the previous revision and fails the
  run, success promotes it and labels it `stable`. An optional
  `smoke-test-command` runs against the canary's label URL first. New
  shared action `.github/actions/canary`. Default `rollout: single` is
  unchanged, except that it puts an app a canary run left in multiple
  revision mode back to single.

**Changed**

- api-service and worker refuse `max-replicas` above 30, `min-replicas`
  above `max-replicas`, or `max-replicas` below 1, before logging in (GAPS
  #197). 30 is the same ceiling `scale` in `config-file` has had since
  v2.3.0. A caller passing more fails until it lowers the value.
- api-service installs the Container Apps CLI extension on every generic
  deploy (it needed it only with `config-file` before), because the
  revision-mode step runs on every deploy.

## v2.4.0 (2026-11-13)

**Added (opt-in)**

- **`ingress` in `config-file`** (api-service; plan item B3).
  `ingress: internal` limits the app to callers in its own Container
  Apps environment (the ingress's `external` flag off), so its private
  endpoint, the VNet and ExpressRoute no longer reach it; `external`
  turns it back. A new app is created with the file's value, so an
  internal app is never external first. Applied on every deploy,
  skipped when it already matches, and adds no revision
  ([README](README.md#ingress-ingress-in-config-file-plan-b3)). No
  `ingress` key changes nothing; worker and container-apps-job refuse
  it (no HTTP ingress).
- **`trigger-type: Event`** (container-apps-job; plan item B2). The Job
  runs once per message on a Service Bus queue or subscription, named in
  `config-file`'s `scale` section (`minExecutions`, `maxExecutions` at
  most 30, `azure-servicebus` rules). It reuses B1's rule checks and
  building: the entity must be one the Job receives on, the namespace
  comes from the platform bindings, and KEDA authenticates as the Job's
  identity. `messageCount` defaults to 1. Needs `config-file` and
  `platform-bindings: true`; refuses `cron-expression` and
  `run-after-deploy`. A new Event Job is created `Manual`, then
  `runtime-config` sets its trigger through ARM, skipped when it
  matches
  ([README](README.md#event-triggered-jobs-trigger-type-event-plan-b2)).
  Switching from `Event` back to `Schedule` or `Manual` clears the event
  trigger. Schedule and Manual Jobs are unchanged, except that a
  `scale` section in their file is now refused with a message naming
  `trigger-type: Event`.

## v2.3.0 (2026-11-13)

**Added (opt-in)**

- **`platform-bindings`** (api-service, worker, container-apps-job;
  plan item B0d spike). `true` reads the `platform-bindings` secret the
  app's unit writes into its vault and sets the Service Bus namespace and
  entities, the App Insights connection string and `AZURE_CLIENT_ID` as
  env vars ([README](README.md#platform-bindings-platform-bindings-true-plan-b0d)).
  Needs `config-file`, which can't also set those variables. `false`, the
  default, changes nothing: no extra `az` call.
- **`scale` in `config-file`** (api-service, worker; plan item B1).
  `minReplicas`, `maxReplicas` (at most 30, the release's ceiling) and
  KEDA rules from an allow-list: `azure-servicebus` (queue, or topic and
  subscription), `http` (api-service) and `cron`. A Service Bus rule
  names only the entity: the namespace comes from the platform bindings,
  the entity must be one the component receives on, and KEDA
  authenticates as the app's managed identity, with no connection
  string. `rules` is the whole set. Applied with an ARM patch of
  `template.scale`, skipped when it already matches
  ([README](README.md#scale-and-keda-rules-scale-in-config-file-plan-b1)).
  No `scale` key changes nothing; container-apps-job refuses it (plan B2).

**Changed (no caller change)**

- **Shared deploy core** (plan item B0c). Build, scan and push (with
  ADR-0004 promotion), and runtime config from `config-file`, moved out
  of api-service, worker and container-apps-job into two composite
  actions, `build-scan-push` and `runtime-config`, under
  `.github/actions/`. Their logic is in scripts with behaviour tests
  (`deploy-core.tests.ps1`). Inputs, outputs, permissions and what is
  sent to Azure are unchanged. A run now downloads pike-platform's
  actions at the release's own tag (Actions access is
  `organization`, GAPS #107; experiment 0002).
- `runtime-config` now refuses an unknown resource kind before calling
  `az`; the archetypes only ever pass `containerapp` or
  `containerapp job`.

## v2.2.0 (2026-11-03)

**New**

- **`trigger-type`** (container-apps-job, `Schedule` or `Manual`,
  default `Schedule`): a Manual Job runs only when started (`az
  containerapp job start`, the ARM API, or `run-after-deploy`). Applied
  on create and on every update; an existing Job that changes type is
  switched through ARM, because `az containerapp job update` can't
  change it. For Jobs that must be deployed before they may fire, and
  for an outside scheduler starting Jobs (pike-master-data, 2026-11-03).
  `cron-expression` is now required only for `Schedule`, and rejected
  for `Manual`. Existing callers pass a cron and no trigger-type, so
  nothing changes for them.

## v2.1.0 (2026-11-02)

**New**

- **`tcp-probes`** (api-service, opt-in boolean): sets TCP startup,
  readiness and liveness probes on `target-port` on every deploy. For
  apps whose health endpoints sit behind sign-in, where an HTTP probe
  can't reach them (pike-master-data's query-api, mdm-admin and
  integration-monitor, CTE26-230). Container Apps adds its default
  probes only to apps made in the portal: apps deployed by this
  workflow had none. Off by default, so existing callers don't change.

## v2.0.0 (2026-10-29)

Breaking. Fixes everything the first real consumer (pike-master-data)
hit, and stops deploys failing at the alerts step.

**Breaking changes**

- **No `alerts` job.** It checked out the private pike-platform repo,
  which a caller's `GITHUB_TOKEN` can't read, so every api-service and
  worker run failed at that step after deploying (GAPS.md #115). Alerts
  are now created by the app's pike-platform unit.
- **Removed inputs:** `log-analytics-workspace-id`,
  `notification-emails`, `platform-ref` (api-service, worker). Passing
  them is now an error, so delete them from your caller.
- **static-frontend requires `environment`.** Its job now declares the
  GitHub environment itself, like the other three (GAPS.md #114).

**New**

- **Environment-scoped variables.** `client-id`, `tenant-id`,
  `subscription-id` and `deploy-identity-resource-id` are optional. When
  omitted, the workflow reads `<vars-prefix>AZURE_CLIENT_ID`,
  `<vars-prefix>AZURE_DEPLOY_IDENTITY_ID`, `AZURE_TENANT_ID` and
  `AZURE_SUBSCRIPTION_ID` from the GitHub environment named in
  `environment`. One caller file then works in every tier: set the same
  variable names on `dev`, `qa`, `uat` and `prod` with each tier's
  values. A missing variable fails the run with its name.
- **Runtime config (`config-file`)** for api-service, worker and
  container-apps-job: a YAML file in your repo, one per environment,
  with `env` (plain values) and `secrets` (variable name → secret name
  in the app's own Key Vault). Every deploy applies it, and the file is
  the whole set: a variable you delete from it is removed from the app.
  Secrets become Key Vault references the app's deploy identity reads at
  run time, so no secret value passes through GitHub. Bad files fail
  with every problem listed. container-apps-job's `env-vars` is
  deprecated; it can't be combined with `config-file`.
- **container-apps-job `run-after-deploy`:** start one execution right
  after deploying and wait for it; the workflow fails if it fails or
  times out (`run-timeout-minutes`, default 30). For jobs that must run
  before the rest of a release, such as database migrations.
- **Tags.** `cost-center` and `owner` (now optional) are applied as
  `CostCenter` / `Owner` tags with `Environment` and `Application`, on
  create and on every update.

**Fixes**

- **Overlapping deploys queue.** The deploy job has a `concurrency`
  group per repo, app and environment, so two pushes no longer collide
  with `ContainerAppOperationInProgress` /
  `ContainerAppsJobOperationInProgress`.
- **Updates apply every input.** api-service and worker now apply
  `cpu`, `memory`, `min-replicas`, `max-replicas` (and api-service's
  `target-port`) on update, not only on first create. container-apps-job
  applies `cron-expression`, `replica-timeout`, `replica-retry-limit`,
  `cpu` and `memory` on update.
- **The vulnerability scan can fail the build.** A second Trivy step
  fails on CRITICAL or HIGH findings that have a fix available; the full
  report still uploads to code scanning. Trivy is pinned to a commit
  (v0.36.0) instead of `@master`.

**Upgrading a v1 caller**

1. Change `@v1` (or your pinned SHA) to `@v2`.
2. Delete `log-analytics-workspace-id`, `notification-emails` and
   `platform-ref`.
3. Make sure the calling job grants `actions: read` as well as
   `contents: read`, `id-token: write`, `attestations: write` and
   `security-events: write`.
4. Optional: move the identity variables to the GitHub environment and
   replace the four identity inputs with `vars-prefix`.
5. static-frontend: add `environment`.

## v1

Tag `v1` (2026-10-02). Superseded by v2; it predates the fixes for
GAPS.md #114, #115, #118 and does not include
`build-deploy-container-apps-job.yml`.
