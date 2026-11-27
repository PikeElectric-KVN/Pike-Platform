# What-if gate

`iac-ci`'s `what-if` job runs this on every IaC PR. It previews each
[deployment unit](../units/README.md) the PR affects (from
`ci/units/affected-units.sh`) and **blocks the PR** if the deploy would do
something destructive or unverified. Before this gate existed, what-if only
printed its plan.

The gate exists because Bicep has no state file and no `ignore_changes`.
Each deploy sends the full definition of every declared resource, so a
property that's set on the live resource but missing from the template gets
removed. That matters most when bringing existing, portal-created resources
under code. Why we chose this approach over switching to Terraform:
[ADR-0006](../../docs/adr/0006-bicep-brownfield-safety-model.md).

## Rules

| Rule | Blocks when | Overridable |
|---|---|---|
| `what-if-error` | what-if failed or couldn't run (bad params, missing RG, no access) | No |
| `resource-delete` | A resource would be deleted | Yes |
| `property-removal` | A property on the live resource would be removed, including array elements (a subnet, NSG rule, app setting, tag) | Yes |
| `adoption-creates-resource` | *Adoption mode only:* the template declares a resource that isn't there | Yes |
| `adoption-drift` | *Adoption mode only:* any property change on a newly codified resource | Yes |
| `unverifiable` | what-if returned `Deploy`/`Unsupported`, or a property's new value is still an ARM expression (`[reference(...)]`) that what-if can't evaluate before the deploy. Blocks in adoption mode, warning only in managed mode | Yes |

Read-only `NoEffect` deltas are always ignored. Creates, `NoChange` and
`Ignore` never block.

## Modes (set per unit, in its `unit.json`)

- **`managed`**: the pipeline already owns this resource. Normal property
  changes are allowed; deletes and removals still block.
- **`adoption`**: an existing resource being codified for the first time.
  The code must show **zero diff** against live before merge, which is our
  equivalent of `terraform import` followed by a clean plan. After its first
  clean deploy, switch the target to `managed` in its own PR.

## Overriding a block

If a flagged change is intentional (for example, deliberately removing a
subnet), a reviewer applies the PR label `what-if:allow-<rule>`, such as
`what-if:allow-property-removal`. Adding the label re-runs the gate, and the
report marks the finding 🔓 overridden, so the approving reviewer sees
exactly what was waved through. An override covers every finding of that
rule on the PR, so check the whole report before applying it.

## Service-managed DNS records

A VNet-integrated Postgres flexible server writes its own A record into the
hub's `privatelink.postgres.database.azure.com` zone, named by a hash, and
rewrites the IP when Azure moves the server. `rg-dns-privatelink` is an
adoption unit, so each move used to block every PR touching it as
`adoption-drift`, although nobody had changed anything.

For adoption units, `run-gate.sh` runs `dns-record-owners.sh`. It checks each
changed A record live, and the record passes only when:

- the server's public FQDN is a CNAME to that exact record;
- the server is VNet-integrated with that zone;
- every live IP is inside the server's delegated subnet.

`evaluate-what-if.sh` then reports a record that passes, and whose **only**
change is its IP, as `service-managed-record`. That's a ⚠️ warning in the
report, never a block. Everything else still blocks:

- a record no owner could be verified for;
- a record with any other change (TTL, an added or removed address);
- any lookup failure.

The lookup makes no Azure call unless the what-if has an A-record change.

## Noise

If what-if reports a diff that isn't real (a known RP quirk), add an entry to
`noise.json` with `resourceType`, `pathPattern` (a regex over the dotted delta
path) and a **required** `reason` that says where it was observed. Only add
entries for noise seen on a real what-if. This folder is CODEOWNERS-protected
because suppressing a real diff is exactly what this gate exists to prevent.

When the noise is a default (the template states a value the RP doesn't echo
back, or a write-only property like `createMode`), add `after` with the exact
JSON value. The entry then drops only that value, so a real change to the same
property, such as a Key Vault's `networkAcls` going to `Deny`, is still
reported.

When the template leaves a property out and Azure reads back its own default,
which what-if reports as a removal, add `before` with that exact live value
instead. A Service Bus queue's `autoDeleteOnIdle` of "never" is dropped this
way, while removing a real auto-delete setting is still reported.

## Running locally

Run this before opening a PR (per `CLAUDE.md`). Needs `az login`, `jq`, and
what-if access to each target's RG:

```bash
bash ci/what-if-gate/run-gate.sh --markdown /dev/stdout
```

Tests (no Azure needed):

```bash
pwsh -c "Invoke-Pester ci/what-if-gate/what-if-gate.tests.ps1 -Output Detailed"
```

## Drift detection (ADR-0010)

A PR asks *"what did this change affect?"*. Adoption units need a different
question asked of them — *"do you still describe live?"* — and the answer
changes without anybody touching the repo. App pipelines ship new container
images, Azure performs managed upgrades, people change things in the portal.

`.github/workflows/drift-detect.yml` previews every `mode: adoption` unit on
a schedule: prod-stage nightly, everything else weekly. It reports into a
single open issue per stage and closes it when everything matches again. It
deploys nothing and never edits the repo — whether live or the code is right
is a human call (ADR-0006).

Select the same set locally with `select-units.sh`, which emits exactly what
`run-gate.sh --units` expects:

```bash
bash ci/what-if-gate/select-units.sh --mode adoption --stage prod > units.json
bash ci/what-if-gate/run-gate.sh --units units.json --concurrency 12 --markdown /dev/stdout
```

### Why `--concurrency`

A what-if call is almost entirely waiting on ARM. Measured 2026-09-29: a
12-resource unit and a 100-resource unit both take about 18 seconds, because
that floor is ARM's own latency, not template size (`az` startup is 0.19s).
So a single preview cannot be made faster — only run alongside others.

It defaults to `1`, so **a PR run is unchanged**: previewing a handful of
units gains nothing from concurrency. The drift run previews all 129 and is
where it matters — ~40 minutes serial versus a few minutes at 12.

Results are always evaluated in index order regardless of concurrency, so
the report is byte-for-byte identical to a serial run. There is a test that
asserts exactly that; if it ever fails, reports stop being comparable
between runs.

### When a what-if fails

A what-if that could not run is a **block, never a skip** -- a plan nobody
produced is a plan nobody reviewed.

One failure mode is worth knowing about, because the error you see is not
the error you have. On az 2.88.0, when ARM returns a template-based error
the CLI's handler tries to re-read an HTTP response body it has already
consumed and dies:

```
ERROR: The command failed with an unexpected error. Here is the traceback:
RuntimeError: The content for this response was already consumed
```

The real message is thrown away. On 2026-09-29 twelve units failed this way
and the report said only "unexpected error"; the actual cause was a plain
`AuthorizationFailed` -- the signed-in account had Reader, which does not
include `Microsoft.Resources/deployments/whatIf/action`.

`run-gate.sh` now detects that signature and re-runs the one failing unit
with `--debug`, which logs the response before the handler crashes, and
puts the recovered message in the report marked
`(recovered with --debug)`. Only that signature triggers a retry; an
ordinary ARM error is already legible and is left alone.

If you hit it interactively, the same trick works by hand:

```bash
az deployment group what-if ... --debug 2>&1 | grep -E 'HttpResponseError|^Message:'
```

## What gets previewed

There's no target list to maintain: the gate previews whichever units a PR
affects. Run locally without `--units` and it previews every active unit.
Planned units (`"status": "planned"`, no subscription yet) are listed in
the report but skipped, since there's nothing to preview against.

What-if runs with `--validation-level providerNoRbac` (ADR-0008 decision A).
Plan identities are read-only (Reader + a custom What-If Operator role), and
default validation would also check that the caller could *deploy*. The
template is still validated and Azure Policy is still evaluated.

CI's identity must be able to run what-if at a unit's scope. As of
2026-09-29 it holds Reader + Pike IaC What-If Operator at the
`mg-businessapps` management group (covering all 16 subscriptions there),
plus Engineering AVD and `rg-pike-dev-sandbox`. Anything outside those is
unreachable and will fail as a `what-if-error`, which is a block rather than
a skip. See `GAPS.md` #64 for the current grant table.

Supported scopes:
- **Resource group:** `az deployment group what-if`.
- **Subscription** (ADR-0007 Phase 4, subscription units): `az deployment
  sub what-if`, which needs the unit's `subscriptionId` and `location`. The
  gate refuses rather than fall back to the caller's default subscription.

Management-group and tenant scope are rejected on purpose until the first
real `landing-zone/` unit (Phase 5).

### A new unit whose resource group doesn't exist yet

A missing resource group is a `what-if-error`, with one exception: a new unit
whose grant instance creates its group. These instances are
`modules/iac-deploy-workloads-nonprod-rg-grant/instances/<unit>.bicepparam`
with `createAppResourceGroup = true`; the request engine renders them for each
new non-prod unit. For such a unit the gate asks `az group exists`. While the
answer is `false`, `onboarding-preview.sh` builds a subscription-scope
template with two nested deployments, in the order deploy-units applies them:
1. The grant instance: the group with its tags, then the pipeline's role
   assignments.
2. The unit, in that group.

The gate previews that template with `az deployment sub what-if`, and the
report says so above the unit's result. Once the group exists, the unit is
previewed as usual. If `az group exists` itself fails, the gate falls back to
the plain what-if, which blocks on the missing group.

## Unchanged units in a whole-tenant preview

A PR that changes the gate or the unit tooling (any global file under
`ci/`) previews every unit, and nearly all of them are units the PR
doesn't change (`previewOnly`). Their live drift and what-if errors used to
block it: on 2026-11-08 the onboarding PRs and #365 were blocked by an AVD
VM that autoscale had deallocated, a hub DNS record, and a paused
serverless database, none of which they touched. Decided with Joel on
2026-11-09:

- Each unchanged unit is judged by **main's gate** (`evaluate-what-if.sh`
  and `noise.json` read from `origin/main` with `git archive`) and by **the
  PR's**, on the same what-if output, with the same labels.
- If the verdicts differ, in either direction, the unit **blocks**: the
  report says "this PR's gate changes this unit's verdict" with both
  verdicts. That difference is the gate change itself.
- If they agree, its findings and what-if errors predate the PR. They're
  listed as **warnings** ("Not blocking this PR"), and the nightly what-if
  snapshot reports them.
- Units the PR changes are judged as always. An unchanged unit never blocks
  for drift, and a changed one always can.

It doesn't apply, and every unit is judged as always, when:
- there's no `--units` file (local runs, the nightly snapshot);
- any global file is outside `ci/`, such as `bicepconfig.json`, which
  changes the compiled templates and therefore the what-if output itself,
  something comparing gates can't see;
- main's gate can't be read (a `::warning::` says so).

Set `WHATIF_GATE_BASELINE_REF` to compare with another ref. The default is
`origin/main`.

## Re-judging the nightly snapshot

A PR that changes only how results are judged (`noise.json`,
`evaluate-what-if.sh`) is a global match: every unit is "preview only"
affected. Previewing ~600 units took 30-70 minutes (#259, #275), though
Azure's answer can't have changed. So:

- `what-if-snapshot.yml` runs nightly from `main` with the read-only plan
  identity and saves every unit's raw what-if result (`run-gate.sh
  --save-raw`) plus the commit and time (`meta.json`) as an artifact, kept
  3 days. Failed what-ifs are never saved.
- In a PR, `what-if-snapshot-reuse.sh` decides whether that snapshot may be
  used. It may only when the PR changes at least one judging file and no
  other global file, the snapshot is under 36 hours old, and nothing global
  changed on `main` since its commit. Saved results for units that changed
  on `main` since then are dropped.
- If it may, `run-gate.sh --reuse-raw` judges each **preview-only** unit from
  its saved result with the PR's rules. Units the PR really affects, and
  any without a saved result, get a fresh what-if as usual. The report says
  how many units were judged from the snapshot, and when it was taken.
- Any doubt (no snapshot, too old, the download fails, another global file
  changed) means the full preview, exactly as before.

What a reused result can't show is live drift since the snapshot was taken.
For a PR that only changes judging rules that's the right trade, and the
next nightly run (or `drift-detect`) shows it. Turn the snapshot off with
repo variable `WHATIF_SNAPSHOT_ENABLED=false`.
