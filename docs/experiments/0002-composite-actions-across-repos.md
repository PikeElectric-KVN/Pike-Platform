# Experiment 0002: Can app repos use pike-platform's composite actions?

**Status:** Run 2026-11-06. Answer: **yes**, if the action is referenced
by its full name. See "Findings".
**Date:** 2026-11-06
**Owner:** Joel Schrock (cloud team)
**Plan item:** B0a (Phase 3, build-deploy core). Feeds B0b and B0c.
**Related:** `GAPS.md` #107, #115, #125

## The question

App repos call the reusable `build-deploy-*.yml@v2` workflows in private
`PikeElectric/pike-platform`. B0c wants to move the shared step logic
into tested scripts behind composite actions that live in pike-platform.
Can a reusable workflow that an app repo calls use those composite
actions?

The doubt came from GAPS #115 and #125. Inside a called workflow,
`actions/checkout` of pike-platform fails with `Repository not found`,
because the job's `GITHUB_TOKEN` belongs to the caller's repo. The
question was whether a composite action hits the same wall.

## Findings

Run: <https://github.com/PikeElectric/b0a-composite-spike-caller/actions/runs/42240505699>

| Case | Result | Job |
|---|---|---|
| Reusable workflow (called from another repo) uses `PikeElectric/pike-platform/.github/actions/<x>@<ref>` | ✅ passes | [via-reusable / remote-ref](https://github.com/PikeElectric/b0a-composite-spike-caller/actions/runs/42240505699/job/127969244803) |
| The same composite used directly by the caller's own job | ✅ passes | [direct](https://github.com/PikeElectric/b0a-composite-spike-caller/actions/runs/42240505699/job/127969244310) |
| Reusable workflow uses the composite by `./.github/actions/<x>` | ❌ fails, as expected | [via-reusable / local-ref](https://github.com/PikeElectric/b0a-composite-spike-caller/actions/runs/42240505699/job/127969244704) |

What the passing jobs showed:

1. **The runner downloads the action, not the job token.** The log has
   `Download action repository 'PikeElectric/pike-platform@b0a-composite-spike'
   (SHA:cf26685…)`. That download is allowed by pike-platform's Actions
   access setting (`organization`, set in GAPS #107). The caller's
   `GITHUB_TOKEN` isn't involved, so #115/#125's failure doesn't apply.
2. **The whole repo comes down at that ref.** A script beside the action
   (`${{ github.action_path }}/hello.sh`) ran. A file elsewhere in the
   repo (`golden-paths/containerize-service/base-images.md`, reached from
   `github.action_path` via `../../../`) was present.
3. **Composite actions can nest.** The action called a second
   pike-platform composite by its full reference, and that worked.
4. **The `github` context is the caller's.** `GITHUB_REPOSITORY` was
   `PikeElectric/b0a-composite-spike-caller`, as GitHub documents.

The failing job shows why `./` doesn't work: `Can't find 'action.yml' …
under '/home/runner/work/b0a-composite-spike-caller/…'`. A local path
resolves against the caller's workspace, not pike-platform.

## What B0c should assume

- **Reference actions by their full name, never by `./`.** Use
  `uses: PikeElectric/pike-platform/.github/actions/<name>@<ref>` in the
  reusable workflows. A test should reject `uses: ./` in any
  `build-deploy-*.yml`.
- **The ref is a literal, so releases have to set it.** `uses:` doesn't
  accept expressions, so a workflow can't say "my own ref". A workflow
  tagged `v2.1.0` whose actions point at `@v2` would run whatever `v2`
  points to later. That breaks B0b's promise that one app deploys on the
  exact tag before `v2` moves. **Recommendation:** at release time,
  `release-build-deploy.yml` rewrites the internal action refs to the
  release tag (`@vX.Y.Z`) in the commit it tags. A test checks that every
  pike-platform `uses:` in a tagged workflow matches that tag. This
  belongs in B0b's design.
- **Scripts and data can ship with the action.** Tested scripts sit
  beside each `action.yml` and run from `${{ github.action_path }}`. Repo
  files (catalogs, `base-images.md`) can be reached at that same ref with
  no checkout and no extra token.
- **`actions/checkout` of pike-platform still fails** inside a called
  workflow. Nothing here changes that, so don't reintroduce it.
- **Keep the Actions access setting at `organization`.** Turning it back
  to `none` breaks both the workflow call and the action download.
  GitHub only allows that access from **private** repos in the org. All
  current app repos checked are private (the org has 522 private repos
  and 1 internal one). An internal caller wasn't tested.

**Fallback not needed.** The plan's fallback, a deploy-tools image in
each domain registry, isn't required for B0c.

## Side observation (not in scope here)

Point 2 also gives `database-request.yml` (GAPS #125's "not fixed here"
note, plan item BF6) a way out of its private-repo checkout. A composite
action could carry the alert Bicep modules and catalog at the pinned
ref, with no checkout. That's for whoever picks up BF6 to decide.

## The spike itself

These files are temporary. The `b0a-composite-spike` branch of
pike-platform (never merged) and the private repo
`PikeElectric/b0a-composite-spike-caller` held them. Both get deleted
once this is merged. To re-run, recreate them from what's here.

`.github/actions/b0a-spike-hello/action.yml` (pike-platform):

```yaml
runs:
  using: composite
  steps:
    - shell: bash
      run: bash "${{ github.action_path }}/hello.sh"
    - shell: bash
      run: |
        f="${{ github.action_path }}/../../../golden-paths/containerize-service/base-images.md"
        test -f "$f" && echo "OK repo file present" || { echo "MISSING $f"; exit 1; }
    - uses: PikeElectric/pike-platform/.github/actions/b0a-spike-inner@b0a-composite-spike
```

`.github/workflows/b0a-spike-reusable.yml` (pike-platform):

```yaml
on:
  workflow_call:
jobs:
  remote-ref:
    runs-on: ubuntu-latest
    steps:
      - uses: PikeElectric/pike-platform/.github/actions/b0a-spike-hello@b0a-composite-spike
  local-ref:
    runs-on: ubuntu-latest
    continue-on-error: true
    steps:
      - uses: ./.github/actions/b0a-spike-inner
```

`.github/workflows/b0a-spike-caller.yml` (caller repo, `workflow_dispatch`):

```yaml
jobs:
  via-reusable:
    uses: PikeElectric/pike-platform/.github/workflows/b0a-spike-reusable.yml@b0a-composite-spike
  direct:
    runs-on: ubuntu-latest
    steps:
      - uses: PikeElectric/pike-platform/.github/actions/b0a-spike-hello@b0a-composite-spike
```
