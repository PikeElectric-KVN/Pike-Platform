# Policy fixture testing — approach and known limitation

`AGENTS.md` §4 requires a fixture set (pass/fail sample resources,
exercised in CI) for every policy definition. This documents how
`policies/policies.tests.ps1` does that, and the one place it can't.

## The mechanism: what-if evaluates live policy assignments

`az deployment group what-if` evaluates policy assignments in scope at
plan time and reports a `RequestDisallowedByPolicy` error for a `Deny`
effect — without ever creating anything. Confirmed empirically before
building the harness: a temporary assignment took effect immediately
(no propagation delay), and `what-if` against a violating fixture
failed with that error while an identical `what-if` against a
compliant fixture returned a clean `Succeeded` plan.

For each Deny-capable policy, the harness:
1. Creates a policy definition + assignment scoped to a scratch
   resource group (forcing `effect=Deny` via assignment params where
   the policy's real-world default isn't already `Deny` — only
   `sandbox-baseline` needs this, since its production default is
   `Audit`).
2. Runs `what-if` for a fixture that should violate it and one that
   shouldn't.
3. Removes the assignment and definition in `AfterAll` — nothing
   test-only is left behind in the subscription.

This covers `allowed-locations`, `require-tags`,
`deny-public-network-prod`, and `sandbox-baseline`.

## Why `audit-diagnostic-settings` is different

That policy's effect is `AuditIfNotExists`/`Disabled` only — no `Deny`
option — so the what-if trick above doesn't apply. Worse, what it
actually needs to prove (a matching `Microsoft.Insights/diagnosticSettings`
child resource exists, pointed at the right workspace) isn't something
`what-if` can observe at all: `AuditIfNotExists`/`DeployIfNotExists`
existence checks only run during Azure's asynchronous policy
compliance scan, not at plan time.

**Timed empirically** (2026-09-16, "Joel Schrock Sandbox" subscription):
assigned the policy to a scratch resource group, deployed a real VNet
fixture with no diagnostic settings, triggered an on-demand scan
(`az policy state trigger-scan`), and polled every 30s. First
compliance result (`NonCompliant`, correctly) landed at **~6.5
minutes**. Azure's own docs don't guarantee an upper bound for larger
scopes. That's unusable for a fixture set meant to run on every PR.

So `audit-diagnostic-settings` gets structural checks only — parsing
the policy JSON directly and asserting the `if` condition scopes the
right resource types, and the `existenceCondition` points at the right
field and parameter. This proves the rule is internally correct; it
does not exercise live enforcement. The empirical run above is real
evidence the policy works, just not a repeatable one.

**Revisit if/when**: a scheduled (not per-PR) compliance job exists
that can afford to wait out a real scan, or Azure Policy adds a
synchronous, what-if-evaluable equivalent for `AuditIfNotExists`.

## A real bug this caught

Building the fixture for `require-tags` surfaced a real definition
bug: it declared a `requiredTags` array parameter that the rule never
referenced (all five tag checks were hardcoded field names). Azure's
own policy engine rejects this at definition-create time
(`UnusedPolicyParameters`). The fix isn't parameterizing the rule —
Azure Policy's `current()` function isn't supported inside a `field`
accessor, so a required-tag *list* can't dynamically drive per-tag
field checks the way `allowed-locations`' `allowedLocations` can drive
a value comparison. The dead parameter was removed; the required tag
set is fixed in the rule, documented as such in the policy's own
`description`.

## Running it locally

```bash
export PIKE_POLICY_TEST_SUBSCRIPTION="<subscription-id>"
export PIKE_POLICY_TEST_RESOURCE_GROUP="<scratch-rg-name>"   # must already exist
pwsh -Command "Invoke-Pester policies/policies.tests.ps1 -Output Detailed"
```

Needs a real Azure identity with `Resource Policy Contributor` (or
broader) at the subscription scope and `Contributor` on the scratch
resource group.
