# ADR-0010: Scheduled Drift Detection for Adoption Units

**Status:** Accepted (2026-09-29) — cadence and ownership decided by Joel;
see "Decisions taken". Nothing is built yet.
**Date:** 2026-09-29
**Deciders:** Joel Schrock; platform-leads / the cloud team (CODEOWNERS)
**Related:** ADR-0006 (brownfield safety), ADR-0007 (deployment units and
change-scoped CI), ADR-0008 (pipeline identities — already names
`id-iac-plan-main` for "nightly drift"), `GAPS.md` #64, #67

## Context

With Business Applications adopted, `main` describes 133 units across 25
subscriptions in `mode: adoption` — code whose entire purpose is to match
what is already running. The what-if gate proves that match. The question
this ADR answers is **when** it should prove it.

Today there is exactly one trigger: a pull request. `ci/units/affected-units.sh`
decides which units a PR affects, and the gate previews those. A PR touching
one subscription previews its units and nothing else.

That is the right behaviour, and this ADR does not change it. Pike's actual
change pattern — confirmed by Joel, 2026-09-29 — is **one or two
subscriptions at a time**, plus occasional shared resources. For that
pattern the gate is fast and correctly scoped: one unit is about 20
seconds.

### The gap

Adopted units are *also* previewed when a PR touches a "global" file
(`bicepconfig.json`, `ps-rule.yaml`, `ci/units/*`, `ci/what-if-gate/*`),
because those can change any unit's verdict. That sweep is how drift in
already-adopted units currently gets noticed.

**That is an accident, not a design.** It only happens when someone edits
the tooling. Across the last 25 merges to `main`, 4 touched a global file —
and all 4 were adoption-phase tooling work (curation rules, noise entries),
not steady-state changes. As adoption finishes, global edits become rare,
and the accidental sweep stops happening.

So the safety net disappears exactly as the estate it protects grows.

### Drift is not hypothetical, and it is not caused by this repo

On 2026-09-28, six Field Services units — adopted days earlier at verified
zero diff — had already diverged, from three independent causes, none of
which involved anyone editing this repo:

- **App pipelines shipped new container images.** `piketrack-api` moved
  `v1.0.0` → `v1.1.0`.
- **Azure did a managed PostgreSQL minor-version upgrade**, changing
  `server_version` / `server_version_num`.
- **Someone changed configuration directly in production** —
  `PikeTrack__BoardStalenessThresholdMinutes` went from `1440` to `15`.

That last one is the case the platform exists to catch, and nothing in this
repo would have reported it until somebody happened to edit `noise.json`.

The failure mode is the unpleasant one: the next engineer to touch that
subscription opens an unrelated PR and finds **someone else's drift tangled
into their change**, on production, with their own diff buried in it.

### What one what-if actually costs

Measured 2026-09-29 against the live tenant, so the numbers below are
observations rather than estimates:

| | |
|---|---|
| Trivial unit (`rg-misc`, 12 resources), repeated | 18.3s, 19.8s |
| Median across the 130 units previewed on PR #104 | 18.7s |
| Fastest / slowest of those 130 | 17.7s / 49.3s |
| `az` CLI startup | 0.19s |
| 8 units, 8-way parallel | 19s |
| 24 units, 24-way parallel | 26s, no throttling, no 429s |

The distribution is the finding. A 12-resource unit and a 100-resource unit
both take about 18 seconds. **That floor is ARM's server-side what-if
latency** — not template size, not CLI startup, and not something this repo
can optimise. A single what-if cannot be made faster. It can only be run
alongside others, and what-if calls parallelise almost perfectly because
they are independent, read-only previews.

Serially, 130 units take 42 minutes (measured). At roughly 5.3 units per
subscription, all 77 enabled subscriptions would be ~410 units, or about
**2 hours 10 minutes** — past the 90-minute job timeout added in #108.

## Decision

### 1. The PR gate is unchanged

It stays serial and scoped to affected units. For one or two subscriptions
that is fast and correct, and parallelising it would add concurrency to a
path that does not need it.

### 2. A scheduled workflow previews every adoption unit

A new `drift-detect` workflow, on a cron, previews all `mode: adoption`
units and reports what no longer matches live. It reuses
`ci/what-if-gate/run-gate.sh` — the same evaluator, the same `noise.json`,
the same rules — so "drift" means exactly what it means on a PR.

It is **read-only and deploys nothing**, like `inventory-snapshot.yml`,
which is the precedent this follows (weekly cron, read-only, gated behind a
repo variable).

### 3. Parallelism lands here, not in the PR gate

The scheduled run is the job that previews everything, so it is the job that
needs concurrency. `run-gate.sh` already writes each result to
`$WORK/$i.json` and evaluates it separately, so the change is narrow:
**fetch concurrently, evaluate serially in index order.** The report stays
byte-for-byte deterministic; only the waiting overlaps.

Concurrency is capped and configurable, with retry on throttling responses.
24-way was clean in one measurement against one tenant at one moment —
that is not enough evidence to hard-code it.

### 4. Drift opens an issue, and never edits anything

The run reports; it does not fix. It opens (or updates) a GitHub issue
naming the units, the resources, and the properties that diverged. Deciding
whether live is right and the code should follow, or the code is right and
live should be corrected, is a human judgement — as ADR-0006 requires. An
automated "reconcile" would be a deploy, and adoption units never deploy.

### 5. It runs as `id-iac-plan-main`, not the PR identity

ADR-0008 already allocates `id-iac-plan-main` for exactly this ("nightly
drift"), bound to `environment:plan`. It matters that this is *not* the PR
identity: a `pull_request` workflow runs the PR branch's own code, so that
token is reachable by anyone with repo write access (ADR-0008 §5). A
main-branch scheduled job has no such exposure, which is what makes broad
read access acceptable here when it was not there (`GAPS.md` #64).

## Options considered

### A. Leave it as-is and rely on the global-file sweep (rejected)
Zero work, and it is what happens today. Rejected because the sweep is
incidental: it depends on someone editing tooling, which becomes rare
precisely as the adopted estate grows. It also gives no signal about *when*
drift appeared — only that it exists now.

### B. Preview everything on every PR (rejected)
Would catch drift promptly, at the cost of making every contributor wait
for a tenant-wide scan irrelevant to their change — 42 minutes today, over
two hours at full tenant. It taxes the common case (one subscription) to
serve the rare one, and pushes people toward bypassing the gate.

### C. Scheduled full sweep, PR gate stays scoped (chosen)
Each trigger does the job it is suited to. PR latency scales with the size
of the change; drift detection scales with the tenant and happens off the
critical path. Parallelism goes where the volume is.

### D. Commit a snapshot and diff it instead of running what-if (rejected)
Cheaper, but it answers a different question. A Resource Graph snapshot
shows what exists; what-if shows whether *this template* still produces
*that resource*, including property-level differences the snapshot omits.
`inventory-snapshot.yml` already covers the former and they are
complementary, not alternatives.

## Consequences

- **Drift is found when it happens**, not when someone stumbles into it,
  and it arrives as its own issue rather than as noise in an unrelated PR.
- **PR latency stays proportional to the change.** A one-subscription PR
  keeps taking about 20 seconds regardless of how much of the tenant is
  adopted.
- **A recurring signal needs an owner.** A drift issue nobody triages is
  worse than no issue, because it teaches people the alarm is ignorable.
  See open decision 2.
- **It will be noisy at first.** Every pipeline-owned or Azure-owned value
  not yet in `noise.json` shows up. That is useful — it is the backlog of
  "what does this repo not yet understand" — but it needs working down
  rather than muting.
- **Running cost is real but small**: ~40 minutes of runner time per sweep
  today at current concurrency, less once parallelised.

## Decisions taken

Decided by Joel, 2026-09-29:

1. **Cadence: nightly for `prod`-stage units, weekly for everything else.**
   Drift in production is worth knowing about within a day; elsewhere a
   week is enough and keeps the noise down.
2. **Owner: the cloud team** (`@PikeElectric/cloud-engineers`), with drift
   issues assigned to them automatically.
3. **Report only, not fail loudly** (the proposal, taken as stated). A
   scheduled run has no PR to block. The job status goes red so it is
   visible in the Actions list, and the issue carries the triage.

### A dependency this exposed

Decision 2 assumed CODEOWNERS could name the cloud team. Checking that
handle turned up `GAPS.md` #69: CODEOWNERS pointed at a non-existent
organisation, `@PikeElectric/cloud-engineers` has no access to this repo,
and `main` requires zero approving reviews. Auto-assignment will not work
until that team has write access.

That does not block building this — the run can assign explicitly — but it
does mean **"the cloud team owns it" is currently an intention rather than
a mechanism.** Worth closing #69 first so ownership is real.

## Open decisions

None blocking. Two things to revisit once it has run for a few weeks:

- **Whether nightly is too noisy for prod** in practice, or not frequent
  enough. Start where decided and adjust on evidence rather than guessing
  now.
- **Whether drift should ever auto-open a PR** proposing the code change
  (not deploying it) once the noise floor is understood. Deliberately out
  of scope today: an automated PR against 25 production subscriptions
  needs the review path in #69 working first.
