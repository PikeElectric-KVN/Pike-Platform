#!/bin/sh
# Pike golden path: new-service — database migrations (plan P3-4), for the
# Python templates: the same script as the Node templates' db/migrate.sh,
# except that python3 fetches the token.
#
# The entrypoint of db/Dockerfile's image. deploy.yml's `migrate` job runs
# it as a Container Apps job inside the domain's VNet, because the
# Postgres server has no public access and a GitHub-hosted runner can't
# reach it. The job runs as the app's migrate identity
# (id-migrate-<app>-<tier>), the server's Entra admin; its Entra login
# name is the identity's name (PGUSER).
#
# Applies every migrations/*.sql in lexical (C locale) order, each once:
# a file and its row in schema_migrations commit in one transaction, so a
# failed file leaves nothing behind and the next run starts from it.
# Stops at the first error. See db/README.md for the rules.
#
# Before the migrations, it creates the app's Entra role (APP_IDENTITY) if
# it's missing. Azure provides pgaadauth_create_principal only in the
# server's `postgres` database, so this connects there; roles are
# server-wide, so the migrations then GRANT to it in the app's database
# (expense-writeback, 2026-11-24: the call in an app database fails
# UndefinedFunctionError).
#
# Env (set by the `migrate` job): PGHOST, PGDATABASE, PGUSER, AZURE_CLIENT_ID
# (the migrate identity's client ID) and APP_IDENTITY (the identity the app
# runs as, the psql variable app_identity in migrations). Container Apps
# sets IDENTITY_ENDPOINT and IDENTITY_HEADER.
set -eu
export LC_ALL=C

: "${PGHOST:?PGHOST is not set}" "${PGDATABASE:?PGDATABASE is not set}" "${PGUSER:?PGUSER is not set}"
: "${AZURE_CLIENT_ID:?AZURE_CLIENT_ID (the migrate identity) is not set}"
: "${IDENTITY_ENDPOINT:?no managed identity endpoint: run this as a Container Apps job}"
DIR="${MIGRATIONS_DIR:-$(dirname "$0")/migrations}"

# An Entra token for Azure Database for PostgreSQL, from the managed
# identity endpoint, used as the password.
# python3 rather than curl: the Python image has no curl.
PGPASSWORD=$(python3 -c '
import json, os, urllib.parse, urllib.request
query = urllib.parse.urlencode({"api-version": "2019-08-01", "resource": "https://ossrdbms-aad.database.windows.net", "client_id": os.environ["AZURE_CLIENT_ID"]})
request = urllib.request.Request(os.environ["IDENTITY_ENDPOINT"] + "?" + query, headers={"X-IDENTITY-HEADER": os.environ.get("IDENTITY_HEADER", "")})
with urllib.request.urlopen(request, timeout=30) as response:
    print(json.load(response)["access_token"], end="")
')
export PGPASSWORD PGSSLMODE=require

if [ -n "${APP_IDENTITY:-}" ]; then
  # Is the role there, and if not, create it: in `postgres`, the only
  # database with pgaadauth_create_principal (not admin, no MFA).
  if [ -z "$(psql -X -tA -v ON_ERROR_STOP=1 -d postgres -v app="$APP_IDENTITY" -c '\set QUIET on' \
        -f - <<'SQL'
SELECT 1 FROM pg_roles WHERE rolname = :'app';
SQL
  )" ]; then
    psql -X -q -v ON_ERROR_STOP=1 -d postgres -v app="$APP_IDENTITY" -f - <<'SQL'
SELECT pgaadauth_create_principal(:'app', false, false);
SQL
    echo "created the app's role: $APP_IDENTITY"
  fi
fi

psql -X -q -v ON_ERROR_STOP=1 -c 'SET client_min_messages = warning' -c 'CREATE TABLE IF NOT EXISTS schema_migrations (filename text PRIMARY KEY, applied_at timestamptz NOT NULL DEFAULT now())'
nl='
'
applied="$nl$(psql -X -tA -v ON_ERROR_STOP=1 -c 'SELECT filename FROM schema_migrations')$nl"

count=0
for f in "$DIR"/*.sql; do
  [ -e "$f" ] || { echo "No migrations in $DIR"; break; }
  name=${f##*/}
  case "$applied" in
    *"$nl$name$nl"*) echo "already applied: $name"; continue ;;
  esac
  echo "applying: $name"
  printf '%s\n' "INSERT INTO schema_migrations (filename) VALUES (:'migration');" |
    psql -X -q -v ON_ERROR_STOP=1 --single-transaction -v migration="$name" -v app_identity="${APP_IDENTITY:-}" -f "$f" -f -
  count=$((count + 1))
done
echo "Applied $count migration(s) to $PGDATABASE on $PGHOST."
