# ci/pim: PIM access files

Who may activate which Azure role, where, and under what activation
policy. One file per scope (usually a prod subscription), applied by
`reconcile.py` through `.github/workflows/pim.yml`: a read-only plan on the
PR, then apply on merge through the `pim` environment (your approval). The
apply identity is `id-iac-pim` (runbook "PIM identity" in
`docs/runbooks/pipeline-identities.md`).

Cloud-team only (ADR-0011): there is no self-service access request.

## Format

```json
{
  "scope": "/subscriptions/<id>",
  "scopeName": "Field Services - Prod",
  "approvers": [{ "objectId": "<user object id>", "displayName": "Joel Schrock" }],
  "roles": [
    {
      "role": "Contributor",
      "roleDefinitionGuid": "b24988ac-6180-42a0-ab88-20f7382dd24c",
      "eligibleGroups": [{ "objectId": "<group object id>", "displayName": "Azure - Field Services Prod Contributor" }],
      "activation": { "maximumDuration": "PT8H", "requireJustification": true, "requireMfa": true, "requireApproval": true }
    }
  ]
}
```

Unknown keys are rejected. Only groups can be made eligible; who is in a
group is reviewed on the group, which is why eligibility never expires.

## What apply does

For each role: updates the role's activation policy at the scope (allows
permanent eligibility, sets the activation limit, justification, MFA and
approvers), then makes each listed group eligible if it isn't already. A
second run with the same file changes nothing.

It never removes an eligibility. A live eligibility at the scope that
isn't in the file shows as `[drift]` in the plan: add it to the file, or
remove it in PIM by hand.

## Run locally

```bash
python3 ci/pim/reconcile.py validate
python3 ci/pim/reconcile.py plan            # read-only, needs Reader on the scope
python3 -m unittest ci/pim/test_reconcile.py
```
