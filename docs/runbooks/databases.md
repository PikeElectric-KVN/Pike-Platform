# Runbook: Databases (sql-database / postgresql-flexible-server)

Covers the three failure modes `modules/alerts-database` (`E9`) watches
for, across both catalog engines.

## Storage nearing capacity

**Alert**: `alert-storage-<workload>` (metric, fires when
`storage_percent` > 85%).

**Diagnose**:
- SQL Database: check `Data space used` (`storage`) trend in the
  portal's Metrics blade, or query `sys.dm_db_resource_stats` for
  recent history.
- PostgreSQL Flexible Server: check `storage_used` / `storage_free`
  trend the same way.

Common causes: unbounded table growth (no archival/retention job),
a runaway transaction log (check for long-running open transactions
blocking log truncation), or genuinely outgrowing the catalog tier.

**Mitigate**:
- Short-term: identify and archive/delete unneeded data, or check for
  and resolve blocking long-running transactions preventing log
  truncation.
- If genuine growth: this is a catalog-tier change
  (`golden-paths/database-request/`) — resubmit the config-file PR with
  a larger tier, not a manual portal resize (keeps the request
  auditable and consistent with what's actually deployed).

## CPU saturation

**Alert**: `alert-cpu-<workload>` (metric, fires when `cpu_percent` >
90%).

**Diagnose**:
- SQL Database: look for expensive queries via Query Performance
  Insight, or `sys.dm_exec_query_stats` for top CPU consumers.
- PostgreSQL: check `pg_stat_statements` (if enabled) or the enhanced
  `Sessions By State` metric for a spike in active sessions correlating
  with the CPU spike.

**Mitigate**: identify and fix the expensive query pattern first —
scaling up a tier to absorb an inefficient query just defers the
problem at higher cost. If load is genuinely outgrowing the tier after
query tuning, same path as storage: a catalog-tier change via PR.

## Connection exhaustion

**Alert**: `alert-connfail-<workload>` (metric, fires when
`connection_failed` (SQL) / `connections_failed` (PostgreSQL) > 5 in a
15-minute window).

**Diagnose**:
- Check the failing application's own connection pool configuration
  first — a misconfigured pool (too many connections per instance,
  no pooling at all) is a far more common cause than the database
  itself being out of capacity.
- SQL Database: `sessions_percent` metric shows how close to the
  tier's session limit the database actually is.
- PostgreSQL: `active_connections` vs. the `max_connections` metric
  (the configured ceiling) shows the same thing.

**Mitigate**: fix the application's connection pooling first (this is
almost always the actual fix). Only escalate to a tier change if
`sessions_percent`/`active_connections` themselves show the database is
genuinely at its connection ceiling under correct pooling behavior.

## Who gets paged

Same as `docs/runbooks/container-apps.md`: email-only for now (decided
2026-09-17), with Opsgenie recommended over PagerDuty for future
wiring given Pike's existing Atlassian/Jira usage.
