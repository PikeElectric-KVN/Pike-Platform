# Database migrations

If your workload request asked for a database, pike-platform created a
Postgres Flexible Server for each tier, and an identity that is its Entra
admin, `id-migrate-<app>-<tier>`. Nobody else is admin: schema changes go
through this folder.

Put your SQL in `db/migrations/`. On every deploy, `deploy.yml` applies
the files that haven't run yet, then deploys the app. Without
`db/migrations/*.sql`, or in an environment without a database, the
migration jobs are skipped.

## Rules for migration files

- **Name them so they sort in the order they must run**, e.g.
  `001_create_units.sql`, `002_add_unit_status.sql`. They run in
  byte order (C locale), so pad the numbers.
- **Each file runs once.** The table `schema_migrations` records each
  file that ran. A file and its record commit in one transaction, so a
  file that fails leaves nothing behind, the deploy stops, and the next
  deploy starts again from that file.
- **Never edit or rename a file that has run.** It won't run again. Add
  a new file instead.
- **No `BEGIN`/`COMMIT` in a file**, and nothing that can't run in a
  transaction (`CREATE INDEX CONCURRENTLY`, `VACUUM`, `CREATE DATABASE`).
- **Prefer statements that can run twice** (`CREATE TABLE IF NOT
  EXISTS`, `ADD COLUMN IF NOT EXISTS`). The record table makes them run
  once, but a file written this way is also safe to apply by hand to a
  database that already has part of it.
- A file stops at its first error (`ON_ERROR_STOP`).

## Giving the app access

Your app runs as its deploy identity, not as admin. `migrate.sh` creates
its Entra role before your migrations run: Azure provides
`pgaadauth_create_principal` only in the server's `postgres` database, so
don't call it in a migration, which runs in your app's database. Grant the
role what it needs in a migration. The psql variable `app_identity` holds
its name for the tier being migrated:

```sql
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO :"app_identity";
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO :"app_identity";
```

The app signs in with an Entra token for
`https://ossrdbms-aad.database.windows.net`, with its identity's name as
the user name and `sslmode=require`.

## How it runs

The server has no public access, so a GitHub runner can't reach it.
`deploy.yml` builds `db/Dockerfile` (your migrations plus `migrate.sh`)
and deploys it as a Container Apps job, `<app>-migrate`, in your
resource group, inside the network. The `migrate` job then starts it once
as the migrate identity and waits for it. The job's name is your app's
name plus `-migrate`, and Container Apps job names are at most 32
characters, so the app name can have at most 24.

If migrations fail, the job's output is in your environment's Log
Analytics workspace:

```kusto
ContainerAppConsoleLogs_CL | where ContainerJobName_s == "<app>-migrate"
```

The variables come from pike-platform, on each tier's GitHub
environment: `AZURE_MIGRATE_CLIENT_ID`, `POSTGRES_SERVER_FQDN` and
`POSTGRES_DATABASE_NAME`.
