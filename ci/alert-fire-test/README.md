# Alert fire test

Proves an alert against a real fault, as AGENTS.md §4 asks, instead of
assuming it works. `.github/workflows/alert-fire-test.yml` (manual, from
`main`, in the `alert-fire-test` environment with a required reviewer)
runs `run.sh` for one scenario in `scenarios.json`. The run:

1. raises one fault in a dev tier;
2. waits for a **new** alert from the rule, fired after the fault;
3. waits for that alert's `ActionsTriggered` history event naming the
   action group (the action group ran; the email itself isn't readable
   through Azure's API);
4. cleans the fault up;
5. writes the evidence to the job summary: message ID, alert ID, fired
   time, the action group event, the cleanup, and anything left behind.

It refuses to start while the rule is already firing: a stateful alert
raises nothing new for a second fault, so an old alert would be no proof.
The dead-letter rule looks back six hours (`modules/alerts-integration`), so
after a run, or once a dead-letter queue is emptied, it resolves within six
hours; wait for that before the next run.

## Scenarios

| Scenario | Fault | Left behind |
|---|---|---|
| `mdm-dev-deadletter` | One non-JSON message on `employee-changes`. concur-connector fails to parse it before calling Concur, retries 3 times, and dead-letters it (`malformed_message`). The run then takes it off the dead-letter queue by message ID and unlocks every other dead-lettered message. | One `transaction_log` row in MDM dev (status `dead_lettered`, business key = the message ID). |
| `mdm-dev-job-failure` | Starts `job-fail-drill` (`modules/job-fail-drill`: a Manual job that exits 1, no retry) with no template override, as the alert-fire-test identity holding only Pike Container Apps Job Starter on it (ADR-0013 Phase 2 gate). The execution must end Failed and `alert-jobfail-job-fail-drill-dev-eastus2-001` must fire to the action group. | One failed execution in the drill job's history, one Sev2 email. |

A run that times out before the message is dead-lettered leaves it to
expire into the dead-letter queue within its one-hour TTL. Run the workflow
again with `cleanup-message-id` set to purge it.

## Adding a scenario

Add an entry to `scenarios.json` and its name to the workflow's `scenario`
choices (the tests check they match). A scenario of an existing kind on
entities the tier's identity is already granted on needs no new grant. A
new tier needs its own identity (below). A new kind needs a branch in
`run.sh` and, if it writes somewhere new, an entity-scoped grant.

## Identity, per dev tier

`modules/alert-fire-test-identity` (`id-alert-fire-test-<domain>-dev-…`), in
the tier's own unit:

- **Monitoring Reader** on the tier's resource group, to read its alerts and
  their history. Read only. So run.sh reads every alert at resource-group
  scope (`/subscriptions/<sub>/resourceGroups/<rg>/providers/...`); a
  subscription-scope alerts call is refused.
- **Pike Container Apps Job Starter** on a drill job only (MDM:
  `job-fail-drill`), for `job-failed-execution` scenarios; granted by the
  unit once the role exists (docs/runbooks/jobs.md).
- Data-plane grants a scenario needs, declared against the entity (MDM:
  Data Sender on the `employee-changes` topic, Data Receiver on its
  `concur-connector` subscription). Never the namespace.

It trusts only the `alert-fire-test` environment. After the tier's unit
deploys, set the scenario's `clientIdVariable` (MDM:
`MDM_DEV_ALERT_FIRE_TEST_CLIENT_ID`) on that environment to the unit's
`alertFireTestClientId` output.

## One-time setup (repo admin)

The `alert-fire-test` GitHub environment: deployment branches `main` only,
and a required reviewer. Environments aren't managed from this repo.
