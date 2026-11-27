<!--
Test-pyramid checklist (AGENTS.md §4 / BACKLOG.md S3.4). Check off every
box under "Required checks for this PR" that applies to what you
changed, and delete the ones that don't apply — an unchecked, still-
present box means the test is missing, not "not applicable." A PR that
changes behavior without the matching test is incomplete, not "good
enough for now" (AGENTS.md §4).
-->

## What changed and why

<!-- The "why" matters more than the "what" — the diff already shows
what changed. State the reason: what gap this closes, what bug this
fixes, what story/epic this advances (see BACKLOG.md). -->

## Required checks for this PR

Keep only the section(s) that match what you touched; delete the rest.

- [ ] **Bicep module** — `bicep lint` clean, PSRule for Azure clean
      (no new unwaived findings — see `docs/psrule-waivers.md`), and a
      module-level test added/updated in the module's Pester harness
      (`modules/modules.tests.ps1`, real `az deployment group what-if`)
- [ ] **Policy definition** — a fixture set added/updated in
      `policies/policies.tests.ps1`: a sample resource that should
      pass and one that should fail, both exercised in CI. If the
      policy's effect can't be forced to `Deny` for a real `what-if`
      test (see `docs/policy-fixture-testing.md` for why that matters),
      say so explicitly and note what was validated instead
- [ ] **Golden path template** — an end-to-end run: scaffolded a
      synthetic "hello world" through the full pipeline, plus the
      compatibility check in AGENTS.md §5
- [ ] **GitHub Actions workflow template** — linted and dry-run
      validated before being usable as a golden path
- [ ] **Alerting / SLOs** — confirmed the alert actually fires against
      a synthetic fault, not just that the rule is syntactically valid

## Verification

<!-- How did you confirm the above, concretely? Paste the command(s)
you ran and the result (a passing test run, a clean what-if plan, a
PSRule summary) — not just "tests pass." If you validated against real
Azure, say which subscription/resource group and confirm any scratch
resources were cleaned up afterward. -->

## Reviewer

- [ ] Reviewed by someone other than the author (`CONTRIBUTING.md` —
      no exceptions for small changes)
- [ ] If this disagrees with a "Decided" item in
      `docs/Pike-Platform-Marching-Orders.md`, that's flagged
      explicitly and this isn't the PR to silently override it
