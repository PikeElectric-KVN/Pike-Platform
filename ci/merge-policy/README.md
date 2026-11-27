# ADR-0011 merge policy

`check-merge-policy.sh` decides what an app team's PR needs to merge
(ADR-0011 sections 2 to 4):

| Verdict | When | Needs |
|---|---|---|
| `nonprod-auto` | Every file is a `main.bicep` or `main.bicepparam` of a **managed, non-prod** unit in one switched-on domain the author's team owns | Machine checks only |
| `prod-leads` | The same, with at least one prod unit | One approval from the domain's leads team, plus every check |
| `nonprod-auto` (request PR, G2) | Workload requests (`workload-requests/<domain>/<w>.json`) in a switched-on domain the author's team owns, rendering no prod unit, plus only files the request engine renders from them, byte for byte, with the engine's `--check` passing on head | Machine checks only |
| `nonprod-onboarding` (request PR, D1) | The same request PR, but it also carries the engine's onboarding for a new non-prod unit: its grant instance (`modules/iac-deploy-workloads-nonprod-rg-grant/instances/<unit>.bicepparam`, which creates the resource group and the pipeline's role assignments) and the generated block of `ci/units/granted-nonprod-units.txt` | One approval from `onboardingApprovers` in `domains.json` (`cloud-engineers`), plus every check |
| `normal-review` | Anything else: adoption units, `unit.json`, new or deleted units, modules, role assignments written in a unit, the domain's shared network and environment groups, another team's domain, more than one domain, prod requests, hand edits to generated units, a request PR with any other file | Normal cloud-team review (CODEOWNERS) |

It decides and nothing else: it doesn't merge, approve or deploy, and
nothing calls it yet. `domains.json` lists which team owns which domain.
A domain is evaluated only when `enabled` is true, and that's set only
when ADR-0011 section 7's preconditions are met for it. Field Services,
the pilot, is off.

The output's `basis` says which rule judged the PR: `units` or `request`.

## Request PRs (G2, ADR-0011 section 4 amendment)

A PR that changes workload requests and nothing but their generated
output is judged by the request engine, `ci/units/generate-from-request.sh`
from this checkout, never the PR's. The policy extracts head with
`git archive`, renders each changed request into a scratch folder, and
requires every other changed file to be byte-identical to one of those
renders, and the engine's `--check` to pass on head. The engine reads the
PR's files as data only. Without `uv`, or if the engine fails, the PR
goes to normal review.

- Non-prod only. A request that renders any prod unit goes to normal
  review, not to the leads path.
- A generated contribution file in a host unit (G1) is judged by its
  source request; the host must already be a managed non-prod unit with
  an unchanged `unit.json`. The real engine doesn't render contribution
  files yet; `fixtures/stub-engine.sh` stands in for it in the tests.
- A request PR with any other file, delete or rename falls back to the
  unit rules, which send it to normal review.
- A generated unit's files never qualify under the unit rules: change the
  request instead.
- Onboarding files (decision D1, 2026-11-06: the cloud team approves
  rendered grants; nothing auto-merges RBAC). A grant instance must match
  the render byte for byte, must not replace a hand-written instance, and
  must not grant one of the domain's protected groups. The granted-units
  list may change only inside its generated block. With all of that, the
  verdict is `nonprod-onboarding`; if `domains.json` names no
  `onboardingApprovers`, it's `normal-review`. A changed request that
  re-tags its groups re-renders its instances, so it's `nonprod-onboarding`
  too.
- A hand-written grant instance with the `PIPELINE-APPLIED` header
  (rg-mdm-dev's, 2026-11-09) is applied by deploy-units when it changes,
  so its PRs go to normal review, the cloud team's, with a reason that
  says so.

Rollback: revert `check-merge-policy.sh`. Nothing calls it yet.

Tests: `merge-policy.tests.ps1`, one fixture per row of ADR-0011 section
2's table (precondition 5), plus the request-PR cases. It runs in iac-ci's
`merge-policy-tests`, which needs `uv` for the request engine.

## Enforcement: recommended, not built (ADR-0011 open decision 3)

Two things have to be decided before this can do anything.

1. **Running from `main`.** Run it in a workflow triggered by
   `pull_request_target`. GitHub runs that trigger from the base branch's
   workflow file, so a PR can't change the code that judges it. That gives
   ADR-0011 section 4's "runs from `main`" without an organization ruleset.
   The script only reads files with `git show`; it never runs code from the
   PR, which is what makes `pull_request_target` safe here.
2. **Who merges a non-prod PR.** `main-review` requires a code-owner
   approval on every PR, so "machine checks only" needs an actor allowed to
   skip it. Recommendation: a GitHub App (for example
   `pike-platform-merge-policy`) with these permissions:
   - Members: read, to check the author's team (`GITHUB_TOKEN` can't read
     org team membership);
   - Pull requests: write;
   - Contents: write, to merge.

   Add the App to `main-review`'s bypass list in `pull_request` mode. When
   the verdict is `nonprod-auto` and every required check is green, it
   merges the PR. `main-checks` still has no bypass, so the App can never
   merge a red gate.

   For prod, give each domain's prod path to its leads team in CODEOWNERS
   (`/workloads/<domain>/prod/ @PikeElectric/<domain>-leads`). Then
   `main-review`'s code-owner approval is the leads' approval, and the
   policy only confirms the verdict.

Creating the App and the domain teams is org-admin work (preconditions 4
and 5).
