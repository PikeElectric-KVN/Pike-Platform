# AI agent access — Tier 1 (diagnose & propose, non-production)

**Status: in development — built, but its own go-live gate says not
yet, correctly.** Per `docs/ai-agent-access-model.md`, Tier 1 opens a
PR with a proposed fix for well-understood failure classes, and can
merge its own PR only in non-production. This golden path now covers
`S11.2` (`detect-failure.sh` diagnoses, `propose-fix.sh` proposes),
`S11.3` (`classify-file-environment.sh` + `check-merge-gate.sh`, the
non-prod auto-merge gate), `S11.4` (the access review below), and
`S11.5` (`check-go-live.sh`, below) — every story `E11` sized for
Tier 1 is built. It should not actually be turned on yet: `S11.5`
itself confirms real golden-path usage doesn't exist in this repo
yet, and even a real attempt to generate it fails structurally today
(no build/deploy automation identity exists — `GAPS.md` #13/#44).

## What this is

- `modules/tier1-agent-identity` — a distinct managed identity from
  Tier 0, read access identical to it, plus `Contributor` scoped only
  to subscriptions the caller explicitly lists (empty by default).
  Not deployed yet — see the module's own header comment.
- `detect-failure.sh` — classifies a real failure into one of the four
  classes `docs/ai-agent-access-model.md` scopes Tier 1 to: missing
  tag, policy violation, misconfigured probe, failing golden-path
  template. Refuses to guess ("unknown", no suggested fix) on anything
  it does not recognize — a wrong guess is worse than an honest "I
  don't know" for something about to open a PR.
- `propose-fix.sh` — takes `detect-failure.sh`'s output plus the
  specific file that produced the failure, and either opens a real PR
  with a real fix or refuses with a clear reason. Currently handles
  exactly one failure class end to end: `missing-tag`, and only the
  safe sub-case where the correct tag value already exists in the same
  file as an unwired parameter (a wiring bug, not a missing business
  input). Every other case — the other three failure classes, a tag
  with no derivable value, a tag that already looks wired — is refused
  outright, not attempted. `--dry-run` applies the edit locally and
  reports what would happen, without touching git or GitHub.
- `classify-file-environment.sh` — given a single file, determines
  whether its target environment is confirmably non-production. The
  central safety rule: a **shared Bicep module** (`modules/*/main.bicep`)
  can never be confirmed non-prod-only, because the same module is
  reused across dev/stg/prod — only a concrete
  `environments/<env>/*.bicepparam` file (or an equivalent JSON config
  with a real `environment` value) can be. Also cross-checks file path
  against param value (`environments/prod/` vs. a non-prod value) and
  refuses on disagreement rather than silently picking one.
  **Deployment units (ADR-0007):** for a unit's
  `workloads/<domain>/<nonprod|prod>/<rg>/main.bicepparam`, the param
  value, the folder, and the sibling `unit.json` `stage` must all agree,
  and a missing `unit.json` is unconfirmable. Anything under
  `landing-zone/`, `subscription-vending/` or `connectivity/` is never
  confirmable, and a `unit.json` change is only ever `prod` or
  unconfirmable. `qa` and `uat` are recognized non-production values
  (Pike's tiers are dev/qa/uat inside a Non-Prod subscription).
  `check-merge-gate.sh` fetches the sibling `unit.json` for any changed
  `main.bicepparam`, because the PR usually doesn't change it.
- `check-merge-gate.sh` — the orchestrator. Fetches a real PR, checks
  it is actually a Tier 1 PR (branch name convention + the exact
  attribution marker `propose-fix.sh` puts in every PR body — a real,
  honest limitation stated plainly below), classifies every changed
  file via `classify-file-environment.sh`, and refuses the whole PR if
  *any* file is `prod` or `unconfirmable` — deliberately all-or-nothing,
  never averaged. `--merge` actually calls `gh pr merge` if and only if
  every check passes.

## Usage

```bash
./detect-failure.sh <path-to-input-json>
```

Input is a small JSON envelope, not raw CLI text — a caller (this
script itself, or whatever wraps a real deployment/build step) parses
the real Azure/Bicep error into one of these shapes first:

- **Policy denial**: the real ARM error envelope, `{"error": {"code":
  "RequestDisallowedByPolicy", "additionalInfo": [...]}}` — exactly
  what `az deployment ... create`/`what-if` emits on a real deny.
- **Container Apps probe state**: `{"app_level_state": {
  "provisioningState", "latestRevisionName",
  "latestReadyRevisionName"}}` — the relevant fields from `az
  containerapp show`.
- **Bicep compile error**: `{"error": {"code": "BCP...", "message":
  "..."}}` — parsed from `az bicep build`'s text output.

## Built and tested against real failures only

Every fixture in `golden-paths/ai-agent-tier0/fixtures/` is a real
failure this platform actually hit or deliberately reproduced, not a
synthetic error shape invented to make the classifier look good — see
each fixture's own `_fixture_note`. `detect-failure.tests.ps1` runs the
classifier against all four and asserts the real, correct
classification, plus two refusal cases (a genuinely unrecognized
input, and a recognized-but-unfamiliar policy denial that gets a
low-confidence bucket rather than a wrong specific guess).

**Deliberately narrow, on purpose**: the two "failing golden-path
template" fixtures (`BCP139`, `BCP033`) get a specific, real suggested
fix each, because those are the two exact bugs this platform has
actually hit and fixed (`E10`, `E17`). Any other `BCP` code gets
classified correctly as the right failure *class* but a `low`
confidence with no suggested fix — this classifier does not claim to
understand Bicep errors it has never seen fixed for real.

## Real, honest limitation: Tier 1 authorship is not yet a real identity

`check-merge-gate.sh`'s "is this actually a Tier 1 PR" check is a
branch-name convention (`tier1-agent/...`) plus an exact text marker
in the PR body — not a cryptographic identity check, because no
separate GitHub bot/App identity exists yet for Tier 1 (same class of
gap as `E10`/`E15`'s not-yet-created GitHub Apps). Anyone who knows
both conventions could currently satisfy this check by hand. Revisit
once a real, distinct Tier 1 identity exists.

## Validated live, against real GitHub (2026-09-21)

`check-merge-gate.sh` was exercised against three real PRs opened
against this repo (all cleaned up immediately after):
1. A PR touching a shared module — correctly refused
   (`unconfirmable`), demonstrating the central safety rule above.
2. A plain, non-`tier1-agent` PR — correctly refused (wrong branch,
   no marker).
3. A PR touching only a real `environments/dev/*.bicepparam`-shaped
   file — correctly evaluated `mergeable: true`, and `--merge`
   actually merged it for real (confirmed via `gh pr view`).

## Access review (`S11.4`) — real findings, not assumed

Same "deploy for real and inspect the actual grants" discipline as
Tier 0's `S10.3`. Deployed `modules/tier1-agent-identity` for real
into a throwaway sandbox subscription and confirmed the real granted
roles directly:

```
Reader                 - /subscriptions/<sub>
Contributor            - /subscriptions/<sub>
Monitoring Reader       - /subscriptions/<sub>
Log Analytics Reader    - /subscriptions/<sub>
```

**The real proof, not a paper claim**: queried Azure Resource Graph
tenant-wide for every role assignment this identity's principal holds,
anywhere — got back exactly these four, all on the one throwaway
subscription, zero anywhere else. Separately confirmed zero role
assignments on a specific named real production subscription (`Field
Services - Prod`) directly. Checked `Contributor`'s real `notActions`
rather than trusting the name: it excludes
`Microsoft.Authorization/*/Write`/`/Delete` (cannot grant or modify
RBAC), `Microsoft.Authorization/elevateAccess/Action` (cannot
self-elevate), and `Microsoft.Subscription/cancel|enable/action`
(cannot even cancel or re-enable the subscription it has Contributor
on). The three read roles are identical to `S10.3`'s Tier 0 findings
(same role IDs, same `Microsoft.Support/*` caveat).

**Same honest limitation as `S10.3`**: a live proof using an actual
OIDC-authenticated write attempt from the identity itself, watched
being denied, still is not done — that needs a real GitHub Actions
run from a repo trusting this identity's federated credential, the
same "code and grants are real, live proof needs infra that doesn't
exist yet" gap as `E10`/`E15`. Zero standing access anywhere near
production, confirmed exhaustively rather than sampled, is real and
meaningful on its own — just not the complete picture.

## Go-live gate (`S11.5`) — real usage data, checked before anything else

`check-go-live.sh` queries this repo's real GitHub Actions run history
for every golden-path workflow and compares it against a real,
adjustable threshold (default: 10 real runs across at least 2 distinct
golden paths in the trailing 30 days — both a volume floor and a
breadth floor, parameters not hardcoded truth). Counts every run
regardless of conclusion — a real failed attempt is still real
evidence of demand, not something a success-only count should hide.

```bash
./check-go-live.sh --repo <owner/repo> [--min-runs N] [--min-workflows N] [--window-days N]
```

**Real baseline, checked before building anything**: every one of this
repo's nine real golden-path workflows had exactly zero runs, ever.
Ran the gate against that real data — correctly `goLive: false` —
then confirmed the comparison logic works both directions by lowering
the threshold to 0, which correctly flipped the same data to `true`.

**Then triggered this repo's actual first-ever golden-path workflow
run**: `sandbox-decommission.yml` in safe `propose` mode against
`Joel Schrock Sandbox`. It failed — for an already-known, real reason:
`vars.AZURE_CLIENT_ID` is unset, because no real build/deploy
automation identity has ever been created (`GAPS.md` #13/#44). This is
a genuinely useful finding, not a new problem: real usage is currently
*structurally impossible* here, not merely absent by choice —
strengthening the case for this gate rather than undermining it.
Re-ran the gate afterward and confirmed it counted the real run (1
total, still correctly `goLive: false`).

No Pester suite for this script, matching `check-merge-gate.sh`'s own
precedent — it's live GitHub API queries by design, validated for real
above rather than mocked.

## Not yet built

- Auto-fix logic for the other three failure classes. Misconfigured
  probe and failing-golden-path-template each have a real, understood
  fix pattern (see `detect-failure.sh`'s suggested fixes), but neither
  has a safe, generic, mechanical patcher built yet the way missing-tag
  does — both would need per-case code, not a small addition.
- A real distinct Tier 1 GitHub identity to replace the branch-name/
  marker convention above, and the live OIDC-authenticated
  write-denial proof `S11.4` couldn't do without it.
- A real Container Apps deployment to prove the probe-detection path
  end to end through an actual CI run, not just the captured fixture.
- The real build/deploy automation identity itself (`GAPS.md`
  #13/#44) — without it, no golden path can actually run for real,
  which is exactly why `S11.5`'s gate correctly says not yet.
