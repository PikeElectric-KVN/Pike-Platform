# Repository rulesets

`main` is protected by two repository rulesets, kept as code in
`.github/rulesets/` and applied with `ci/github/apply-rulesets.sh`.

| Ruleset | What it enforces | Who can bypass |
|---|---|---|
| `main-checks` | No deleting or force-pushing `main`. Every required check passes, including the what-if gate. | Nobody. |
| `main-review` | A pull request with one approval from a code owner (CODEOWNERS), given after the last push. | Repo admins, and only when merging a pull request. GitHub logs every bypass. |

They are split so a reviewer shortage can never switch off the checks. The
cloud team is small, and GitHub won't let an author approve their own pull
request, so admins can merge their own reviewed-by-machine changes. But
nobody can merge a red what-if gate.

## Release tags

Two more rulesets protect the tags that release to prod (plan PS-4, D4,
Joel 2026-11-11): `prod/*` tags start `deploy-prod.yml`
(`docs/runbooks/deploy-to-prod.md`), and `v*` tags are the reusable
workflows' releases.

| Ruleset | What it enforces | Who can bypass |
|---|---|---|
| `tags-release-create` | Creating, moving or deleting a `prod/*` or `v*` tag. | `cloud-engineers` and repo admins. |
| `tags-release-immutable` | No moving or deleting a `prod/*` or semver `v*.*.*` tag. | Nobody. |

The floating major tags (`v1`, `v2`) aren't immutable: the cloud team moves
them to each new minor release, which app repos pick up through `@v2`.
They're split for the same reason as `main`'s: a bypass in one ruleset
never bypasses another, so not even an admin can move a `prod/` tag.

## Required checks

Every required check is a job in a workflow that runs on every pull
request. Jobs that don't apply to a change skip with `if:`, and GitHub
counts a skipped job as passing, so requiring them is safe. A workflow
whose trigger is filtered by path or branch can't be required: on a pull
request it doesn't run for, its check would wait forever.

Each workflow's `paths-filter` job has its own name (`iac-ci changes` and
so on). If that job fails, every job after it skips, and skipped counts as
passing, so the filter job itself has to be a required check.

`ci/github/rulesets.tests.ps1` (iac-ci's `repo-settings-tests`) checks the
ruleset against the workflows. Rename a required job, or add a path filter
to its workflow, and that suite fails on the pull request.

iac-ci's concurrency group is per PR head commit, and runs queue instead
of cancelling. A force-push can make GitHub deliver the same
`pull_request` event twice, and with a per-PR cancelling group the
duplicate cancelled its twin's required checks. Runs for older commits
are cancelled by iac-ci's `supersede` job instead.
`ci/github/iac-ci-triggers.tests.ps1` pins that shape.

## Applying

Only a repo admin can apply the rulesets, and only by hand. A workflow
that could rewrite `main`'s rules could switch off the checks that gate
it.

```bash
ci/github/apply-rulesets.sh --dry-run
ci/github/apply-rulesets.sh
```

The script creates each ruleset, or updates the one with the same name.

The classic branch protection on `main` (checklist, lint, security-scan,
zero approvals) can be removed once both rulesets are active. Everything it
required is in `main-checks`.

## Code owners

`.github/CODEOWNERS` maps every path to `@PikeElectric/cloud-engineers`,
which has write (GAPS.md #69). So any member of that team can give the
approval `main-review` needs, and nobody else can. Owners are teams only;
`ci/github/codeowners.tests.ps1` (in `repo-settings-tests`) checks that,
that there's no second CODEOWNERS for GitHub to read instead, and that the
high-risk paths each keep their own line.

Reviewing an app team's workload-request PR:
`docs/runbooks/approving-request-prs.md`.

## Workflow lint

iac-ci's `workflow-lint` job (a required check) runs on every pull request
that touches `.github/`. It runs two tools:

- **actionlint** checks workflow syntax and expressions, and runs shellcheck on
  `run:` scripts. Its settings are in `.github/actionlint.yaml`.
  `config-variables` lists every `vars.*` the workflows read, so add a new
  variable there in the pull request that first reads it.
- **zizmor** checks workflow security: template injection, broad
  permissions, credentials left in the checkout, and unscoped App tokens. Its
  settings are in `.github/zizmor.yml`.
  - Actions stay pinned to release tags, which the `ref-pin` policy allows.
  - Its ignore lists are a baseline of the findings that already existed on
    2026-11-23. Take a file off a list when you fix it. Add a file only with
    a written reason.

`.github/dependabot.yml` opens one grouped pull request a week for new action
releases, waiting 7 days after each release first. The actionlint and zizmor
versions in `iac-ci.yml` are bumped by hand.
