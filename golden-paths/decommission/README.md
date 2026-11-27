# Golden path: decommission an app unit

Removes one app unit's resource group through the repo, with a read-only
plan first and a GitHub issue as the record. This is ADR-0009 §3 for
resource groups (issue #536). Sandboxes keep their own path,
`golden-paths/sandbox-decommission`.

## The order

1. **Remove the unit in a reviewed PR.** For a generated unit, drop the
   environment from the workload request, or delete the request, and
   re-render. For a hand-written unit, delete its folder. Deleting a unit
   folder never deletes anything in Azure: it only stops the repo managing
   the group (ADR-0009 §3). You can merge this while the group still holds
   resources (ADR-0009 decision 2, 2026-11-23).
2. **Run `plan`.** It shows what is in the group, what Azure keeps
   afterwards, and anything that would stop the teardown.
3. **Run `destroy`** with `confirm` set to exactly `destroy-<resource-group>`.

`plan` and `destroy` refuse while any `unit.json` in the checked-out repo
still declares the group. The repo is never the authority for something
being torn down.

## Running it

```bash
gh workflow run decommission.yml \
  -f subscription_id=<subscription-id> -f resource_group=rg-crewsync-dev \
  -f stage=nonprod -f action=plan -f reason="crewsync retired (ticket)"
```

Read the run summary, then:

```bash
gh workflow run decommission.yml \
  -f subscription_id=<subscription-id> -f resource_group=rg-crewsync-dev \
  -f stage=nonprod -f action=destroy -f confirm=destroy-rg-crewsync-dev \
  -f reason="crewsync retired (ticket)"
```

**Prod:** the `prod` environment accepts only `prod/*` tags and needs
Joel's approval (ADR-0009 decision 1: one approver for now, two once
cloud-engineers exist). Dispatch at the prod tag that shipped the unit's
removal, `--ref prod/<tag>`, with `-f stage=prod`. The unit check reads
that tag, so a prod group can't be torn down before its removal is
released.

## What it checks and does

| Step | Behaviour |
|---|---|
| Unit check | Refused if a `unit.json` declares this subscription and group (case-insensitive). |
| Azure-owned | Refused if the group has `managedBy` set. It goes with its owner. |
| Locks | Refused if the group or anything in it has a lock. A person removes locks on purpose. The deploy identity can't remove them anyway. |
| Stage | Refused if the group is tagged `Environment=prod` and the stage is `nonprod`. |
| Inventory | Resources by type. Key Vaults and Cognitive Services accounts that will stay soft-deleted. Groups Azure created for something in this group. |
| Confirm | `destroy` only: exactly `destroy-<resource-group>`. |
| Mark | Tags the group `PikeState=Deleting` (merged with its other tags). If that fails, nothing is deleted. |
| Delete | `az group delete`. Unit stacks and deployment history are resource-group scoped and go with it. |
| Afterwards | Reports soft-deleted vaults with their purge dates (never purged, purge protection is on) and any Azure-owned group still left. |
| Record | An issue labelled `decommission` with who, when, why, the run link and the full report. |

Results: `PLAN`, `NOTHING TO DO`, `REFUSED`, `DESTROYED`,
`CLEAN-UP NEEDED` (an Azure-owned group is still there) and `FAILED`.
One run per resource group at a time.

## Identities

| Job | Identity | Can |
|---|---|---|
| `plan` | `AZURE_PLAN_CLIENT_ID` (environment `plan`) | Read the unit's groups (plan grants). |
| `destroy`, nonprod | `AZURE_DEPLOY_CLIENT_ID` (environment `nonprod`) | Contributor on each granted non-prod app group. |
| `destroy`, prod | `AZURE_DEPLOY_PROD_CLIENT_ID` (environment `prod`) | Contributor on each granted prod app group. |

There are no new roles. A group the identities were never granted on (a
domain's shared group, an adopted group outside the grants) fails at the
delete with Azure's authorization error. That group stays a cloud-team
removal.

## Not covered

- **Cancelling a subscription.** It needs Owner and stays a named human
  step (ADR-0009 §3a). Sandboxes: `golden-paths/sandbox-decommission`.
- **Removing one resource from a group that stays.** That's ADR-0009 §1:
  a managed unit, `deleteResources`, and a reviewed removal PR.
- **Things outside the group** that pointed at it: hub peerings, alerts in
  other groups, DNS records in the hub zone, Airflow DAG entries. The
  request engine drops the repo-side pieces when the unit is removed.
  List any live leftovers in the audit issue.

## Tests

`decommission.tests.ps1` runs offline: `fixtures/fake-az.sh` answers from
a JSON description of Azure and logs every call. iac-ci's
`decommission-tests` job runs it on any change here.

```bash
Invoke-Pester golden-paths/decommission/decommission.tests.ps1 -Output Detailed
```
