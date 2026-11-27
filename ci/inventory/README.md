# Tenant inventory snapshot

A read-only snapshot of what exists in the tenant, taken from Azure Resource
Graph by `snapshot.sh`. It exists for ADR-0007 Phase 4 (adopting existing
subscriptions into deployment units):
- adoption works from real facts rather than inferring tenant state
  (`CLAUDE.md`);
- the AI Development Factory, which has no Azure access by design, can
  scaffold units from it;
- a diff between two snapshots shows what changed outside the pipeline.

## What's in it, and what isn't

| Exported | Not exported (on purpose) |
|---|---|
| ids, names, types, locations, resource group, subscription, `kind`, `sku`, tags, `managedBy` | resource `properties` (hostnames, IPs, connection details) |
| management groups (name, display name, parent) | role assignments (principal names are personal data) |
| subscriptions (name, state, management-group ancestry, tags) | anything from Key Vault or other data planes |

The export list is the `project` clause of each query in `snapshot.sh`, and
`snapshot.tests.ps1` pins it. Widening it is a reviewed change, not a flag.

Output is deterministic (sorted by id, stable key order), so two snapshots
diff cleanly:

```
management-groups.json  subscriptions.json  resource-groups.json
resources/<subscriptionId>.json             summary.json (counts + generatedAt)
```

A failed query fails the whole run and leaves any previous snapshot
untouched. A partial inventory would look complete and be wrong.

## Running it

**In CI:** `.github/workflows/inventory-snapshot.yml` runs weekly and
publishes the snapshot as an artifact (kept 90 days). It's **off** until the
read-only plan identity exists (ADR-0008 `id-iac-plan-main`: Reader + What-If
Operator, federated to the `plan` environment). Turn it on with the repo
variables `INVENTORY_ENABLED=true` and `AZURE_PLAN_CLIENT_ID`. Optionally set
`INVENTORY_MANAGEMENT_GROUP` to limit the scope.

For a full-tenant snapshot, that identity needs Reader at `Pike Root`.
ADR-0008 already plans that widening, but it's still a reviewed grant.

**Locally:** needs `az login` with read access and the `resource-graph`
extension.

```bash
bash ci/inventory/snapshot.sh --out /tmp/inventory
```

**Tests** (no Azure needed):

```bash
pwsh -c "Invoke-Pester ci/inventory/snapshot.tests.ps1 -Output Detailed"
```

## Open decision: commit snapshots, or artifacts only?

Snapshots are artifacts today. Committing them (e.g. to `inventory/`) would
make them durable and reviewable, and easier for the factory to use. It
would also make a map of the whole tenant visible to everyone with repo read
access, for as long as the history exists. That's for Joel or platform-leads
to decide, not a default.
