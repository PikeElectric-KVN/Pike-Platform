#Requires -Modules Pester

<#
.SYNOPSIS
Tests for the new-service templates' database migrations (plan P3-4):
db/migrate.sh run against a real Postgres, and the db/ folder each
template ships. Both scripts run the same tests: the Node.js templates'
(the token with curl and node) and the Python templates' (python3).

.DESCRIPTION
migrate.sh is the entrypoint of the migrations image, run as a Container
Apps job inside the VNet. Here it runs on the host against Postgres in
Docker, with SSL on (it always asks for sslmode=require) and a stub of
Container Apps' managed identity endpoint that hands out a fake Entra
token, set as the role's password. The test checks what the endpoint was
asked for, so the token request is pinned too.

Needs docker, psql, node and python3 (all on GitHub's Ubuntu runners).

Run: Invoke-Pester golden-paths/new-service/db-migrate.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Templates = Join-Path $PSScriptRoot "templates"
    $script:Script = Join-Path $script:Templates "api-service/db/migrate.sh"
    $script:Token = "fake-entra-token"
    $script:User = "id-migrate-crewboard-dev"

    # Postgres with the Debian image's snakeoil certificate, so SSL is on.
    $script:Container = "pike-migrate-test-$PID-$(Get-Random)"
    & docker run -d --rm --name $script:Container -p "127.0.0.1::5432" -e POSTGRES_PASSWORD=postgres postgres:18 `
        -c ssl=on -c ssl_cert_file=/etc/ssl/certs/ssl-cert-snakeoil.pem -c ssl_key_file=/etc/ssl/private/ssl-cert-snakeoil.key | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "could not start Postgres" }
    $script:Port = ((& docker port $script:Container 5432/tcp) | Select-Object -First 1).Split(":")[-1]
    $env:PGPASSWORD = "postgres"
    $ready = $false
    foreach ($i in 1..60) {
        & psql -X -q -h 127.0.0.1 -p $script:Port -U postgres -d postgres -c "SELECT 1" *> $null
        if ($LASTEXITCODE -eq 0) { $ready = $true; break }
        Start-Sleep -Seconds 1
    }
    if (-not $ready) { throw "Postgres didn't start" }

    function Invoke-Admin([string]$Sql, [string]$Database = "postgres") {
        $env:PGPASSWORD = "postgres"
        $out = & psql -X -tA -v ON_ERROR_STOP=1 -h 127.0.0.1 -p $script:Port -U postgres -d $Database -c $Sql
        if ($LASTEXITCODE -ne 0) { throw "psql failed: $Sql" }
        return $out
    }
    Invoke-Admin "CREATE ROLE ""$($script:User)"" LOGIN PASSWORD '$($script:Token)'" | Out-Null
    Invoke-Admin "CREATE ROLE ""id-deploy-crewboard-dev""" | Out-Null

    # Container Apps' identity endpoint: logs each request, answers a token.
    $script:EndpointLog = Join-Path $TestDrive "endpoint.log"
    $script:PortFile = Join-Path $TestDrive "endpoint.port"
    $stub = @'
const http = require("http"), fs = require("fs");
const [log, portFile, token] = process.argv.slice(2);
http.createServer((req, res) => {
  fs.appendFileSync(log, JSON.stringify({ url: req.url, header: req.headers["x-identity-header"] }) + "\n");
  res.setHeader("Content-Type", "application/json");
  res.end(JSON.stringify({ access_token: token, token_type: "Bearer" }));
}).listen(0, "127.0.0.1", function () { fs.writeFileSync(portFile, String(this.address().port)); });
'@
    $stubFile = Join-Path $TestDrive "identity-endpoint.js"
    Set-Content -Path $stubFile -Value $stub
    $script:Endpoint = Start-Process -FilePath node -ArgumentList $stubFile, $script:EndpointLog, $script:PortFile, $script:Token -PassThru
    foreach ($i in 1..50) { if (Test-Path $script:PortFile) { break }; Start-Sleep -Milliseconds 100 }
    $script:EndpointPort = Get-Content $script:PortFile

    function New-Database {
        $name = "app_$(Get-Random)"
        Invoke-Admin "CREATE DATABASE $name OWNER ""$($script:User)""" | Out-Null
        return $name
    }

    function New-Migrations([hashtable]$Files) {
        $dir = Join-Path $TestDrive "migrations-$(Get-Random)"
        New-Item -ItemType Directory -Path $dir | Out-Null
        foreach ($kv in $Files.GetEnumerator()) { Set-Content -Path (Join-Path $dir $kv.Key) -Value $kv.Value }
        return $dir
    }

    function Invoke-Migrate([string]$Database, [string]$Dir, [hashtable]$Env = @{}) {
        $vars = @{
            PGHOST = "127.0.0.1"; PGPORT = $script:Port; PGDATABASE = $Database; PGUSER = $script:User
            AZURE_CLIENT_ID = "migrate-client-1"; APP_IDENTITY = "id-deploy-crewboard-dev"
            IDENTITY_ENDPOINT = "http://127.0.0.1:$($script:EndpointPort)/msi/token"; IDENTITY_HEADER = "header-1"
            MIGRATIONS_DIR = $Dir; PGPASSWORD = $null
        }
        foreach ($kv in $Env.GetEnumerator()) { $vars[$kv.Key] = $kv.Value }
        $saved = @{}
        foreach ($k in $vars.Keys) { $saved[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $vars[$k]) }
        try {
            $out = & sh $script:Script 2>&1
            $code = $LASTEXITCODE
        } finally {
            foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) }
        }
        return [PSCustomObject]@{ ExitCode = $code; Output = ($out -join "`n") }
    }
}

AfterAll {
    if ($script:Endpoint) { Stop-Process -Id $script:Endpoint.Id -ErrorAction SilentlyContinue }
    if ($script:Container) { & docker rm -f $script:Container *> $null }
    Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
}

Describe "<_>/db/migrate.sh" -ForEach @("api-service", "api-service-python") {
    BeforeAll {
        $script:Script = Join-Path $script:Templates "$_/db/migrate.sh"
    }

    It "applies the files in byte order, over SSL, as the migrate identity, and records each" {
        $db = New-Database
        $dir = New-Migrations @{
            "002_rows.sql"   = "INSERT INTO log (step) VALUES ('002');"
            "001_table.sql"  = "CREATE TABLE log (n serial, step text, by_user text DEFAULT current_user, ssl boolean);`nINSERT INTO log (step) VALUES ('001');"
            "010_more.sql"   = "INSERT INTO log (step, ssl) SELECT '010', ssl FROM pg_stat_ssl WHERE pid = pg_backend_pid();"
            "notes.txt"      = "not SQL"
        }
        $r = Invoke-Migrate $db $dir
        $r.ExitCode | Should -Be 0 -Because $r.Output
        Invoke-Admin "SELECT string_agg(step, ',' ORDER BY n) FROM log" $db | Should -Be "001,002,010"
        Invoke-Admin "SELECT bool_and(by_user = '$($script:User)') FROM log" $db | Should -Be "t"
        Invoke-Admin "SELECT ssl FROM log WHERE step = '010'" $db | Should -Be "t"
        Invoke-Admin "SELECT string_agg(filename, ',' ORDER BY filename) FROM schema_migrations" $db | Should -Be "001_table.sql,002_rows.sql,010_more.sql"
        $r.Output | Should -Match "Applied 3 migration"
    }

    It "asks the managed identity endpoint for a Postgres token for the migrate identity" {
        $db = New-Database
        Invoke-Migrate $db (New-Migrations @{ "001.sql" = "SELECT 1;" }) | Out-Null
        $req = Get-Content $script:EndpointLog | Select-Object -Last 1 | ConvertFrom-Json
        $req.header | Should -Be "header-1"
        $req.url | Should -Match "^/msi/token\?"
        $req.url | Should -Match "resource=https%3A%2F%2Fossrdbms-aad\.database\.windows\.net"
        $req.url | Should -Match "client_id=migrate-client-1"
        $req.url | Should -Match "api-version=2019-08-01"
    }

    It "skips files already applied and applies only new ones on the next run" {
        $db = New-Database
        $dir = New-Migrations @{ "001.sql" = "CREATE TABLE t (v int);`nINSERT INTO t VALUES (1);" }
        (Invoke-Migrate $db $dir).ExitCode | Should -Be 0
        Set-Content -Path (Join-Path $dir "002.sql") -Value "INSERT INTO t VALUES (2);"
        $r = Invoke-Migrate $db $dir
        $r.ExitCode | Should -Be 0
        $r.Output | Should -Match "already applied: 001.sql"
        $r.Output | Should -Match "Applied 1 migration"
        Invoke-Admin "SELECT string_agg(v::text, ',' ORDER BY v) FROM t" $db | Should -Be "1,2"
        (Invoke-Migrate $db $dir).Output | Should -Match "Applied 0 migration"
    }

    It "stops at the first error, rolls that file back, and resumes from it once fixed" {
        $db = New-Database
        $dir = New-Migrations @{
            "001.sql" = "CREATE TABLE t (v int);"
            "002.sql" = "INSERT INTO t VALUES (2);`nSELECT * FROM missing_table;`nINSERT INTO t VALUES (22);"
            "003.sql" = "INSERT INTO t VALUES (3);"
        }
        $r = Invoke-Migrate $db $dir
        $r.ExitCode | Should -Not -Be 0
        $r.Output | Should -Match "missing_table"
        Invoke-Admin "SELECT count(*) FROM t" $db | Should -Be "0"
        Invoke-Admin "SELECT string_agg(filename, ',') FROM schema_migrations" $db | Should -Be "001.sql"

        Set-Content -Path (Join-Path $dir "002.sql") -Value "INSERT INTO t VALUES (2);"
        (Invoke-Migrate $db $dir).ExitCode | Should -Be 0
        Invoke-Admin "SELECT string_agg(v::text, ',' ORDER BY v) FROM t" $db | Should -Be "2,3"
    }

    It "passes the app's identity as the psql variable app_identity (db/README.md's grant)" {
        $db = New-Database
        $r = Invoke-Migrate $db (New-Migrations @{
            "001.sql" = "CREATE TABLE units (id int);`nGRANT SELECT ON units TO :""app_identity"";`nCREATE TABLE seen (who text);`nINSERT INTO seen VALUES (:'app_identity');"
        })
        $r.ExitCode | Should -Be 0 -Because $r.Output
        Invoke-Admin "SELECT who FROM seen" $db | Should -Be "id-deploy-crewboard-dev"
        Invoke-Admin "SELECT has_table_privilege('id-deploy-crewboard-dev', 'units', 'SELECT')" $db | Should -Be "t"
    }

    It "creates a missing app role in the postgres database, where Azure's pgaadauth_create_principal lives, then the migrations grant to it" {
        # As on Azure: the function exists only in the `postgres` database
        # (expense-writeback, 2026-11-24: called in its app database it failed
        # UndefinedFunctionError). This stand-in creates the role and logs it.
        Invoke-Admin @'
CREATE TABLE IF NOT EXISTS pgaadauth_calls (role text);
CREATE OR REPLACE FUNCTION pgaadauth_create_principal(role text, is_admin boolean, is_mfa boolean) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER AS $f$
BEGIN
  EXECUTE format('CREATE ROLE %I LOGIN', role);
  INSERT INTO pgaadauth_calls VALUES (role);
  RETURN 'Created role for ' || role;
END $f$;
'@ | Out-Null
        $app = "id-deploy-new-$(Get-Random)"
        $db = New-Database
        $r = Invoke-Migrate $db (New-Migrations @{ "001.sql" = "CREATE TABLE units (id int);`nGRANT SELECT ON units TO :""app_identity"";" }) @{ APP_IDENTITY = $app }
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Output | Should -Match "created the app's role: $app"
        Invoke-Admin "SELECT count(*) FROM pgaadauth_calls WHERE role = '$app'" | Should -Be "1"
        Invoke-Admin "SELECT has_table_privilege('$app', 'units', 'SELECT')" $db | Should -Be "t"

        # A second run finds the role and doesn't create it again.
        (Invoke-Migrate $db (New-Migrations @{ "001.sql" = "SELECT 1;" }) @{ APP_IDENTITY = $app }).ExitCode | Should -Be 0
        Invoke-Admin "SELECT count(*) FROM pgaadauth_calls WHERE role = '$app'" | Should -Be "1"
    }

    It "never calls pgaadauth_create_principal for a role that exists, or without APP_IDENTITY" {
        Invoke-Admin "CREATE TABLE IF NOT EXISTS pgaadauth_calls (role text)" | Out-Null
        $before = Invoke-Admin "SELECT count(*) FROM pgaadauth_calls"
        (Invoke-Migrate (New-Database) (New-Migrations @{ "001.sql" = "SELECT 1;" })).ExitCode | Should -Be 0
        (Invoke-Migrate (New-Database) (New-Migrations @{ "001.sql" = "SELECT 1;" }) @{ APP_IDENTITY = $null }).ExitCode | Should -Be 0
        Invoke-Admin "SELECT count(*) FROM pgaadauth_calls" | Should -Be $before
    }

    It "succeeds with nothing to do when there are no migrations" {
        $db = New-Database
        $r = Invoke-Migrate $db (New-Migrations @{})
        $r.ExitCode | Should -Be 0
        $r.Output | Should -Match "No migrations"
    }

    It "refuses to run without the identity endpoint (outside Container Apps)" {
        $db = New-Database
        $r = Invoke-Migrate $db (New-Migrations @{ "001.sql" = "SELECT 1;" }) @{ IDENTITY_ENDPOINT = $null }
        $r.ExitCode | Should -Not -Be 0
        $r.Output | Should -Match "managed identity endpoint"
    }

    It "fails when the token is refused" {
        $db = New-Database
        $r = Invoke-Migrate $db (New-Migrations @{ "001.sql" = "SELECT 1;" }) @{ PGUSER = "id-migrate-someone-else" }
        $r.ExitCode | Should -Not -Be 0
    }
}

Describe "the templates' db/ folder" {
    It "<Archetype> ships the same db/ files as <Like>" -ForEach @(@{ Archetype = "worker"; Like = "api-service" }, @{ Archetype = "worker-python"; Like = "api-service-python" }) {
        foreach ($f in "Dockerfile", "migrate.sh", "README.md") {
            (Get-FileHash (Join-Path $script:Templates "$Archetype/db/$f")).Hash |
                Should -Be (Get-FileHash (Join-Path $script:Templates "$Like/db/$f")).Hash -Because "db/$f"
        }
    }

    It "the Python templates' migrate.sh is the Node.js one but for how it gets the token, and the same README" {
        $strip = { param($f) (Get-Content -Raw $f) -replace '(?s)^#!/bin/sh\n# Pike golden path: .*?\n(?=# The entrypoint)', '' -replace '(?s)(# python3 rather than curl[^\n]*\n)?PGPASSWORD=\$\(.*?\n(?=export PGPASSWORD)', 'TOKEN' }
        & $strip (Join-Path $script:Templates "api-service-python/db/migrate.sh") | Should -BeExactly (& $strip (Join-Path $script:Templates "api-service/db/migrate.sh"))
        (Get-FileHash (Join-Path $script:Templates "api-service-python/db/README.md")).Hash | Should -Be (Get-FileHash (Join-Path $script:Templates "api-service/db/README.md")).Hash
    }

    It "static-frontend has no database step (no server side to use one)" {
        Join-Path $script:Templates "static-frontend/db" | Should -Not -Exist
    }

    It "<_>'s image copies migrate.sh and the migrations, and runs migrate.sh as a non-root user" -ForEach @("api-service", "api-service-python") {
        $docker = Get-Content -Raw (Join-Path $script:Templates "$_/db/Dockerfile")
        $docker | Should -Match "(?m)^COPY db/migrate\.sh \./$"
        $docker | Should -Match "(?m)^COPY db/migrations/ \./migrations/$"
        $docker | Should -Match "(?m)^USER 1000:1000$"
        $docker | Should -Match '(?m)^ENTRYPOINT \["sh", "/migrate/migrate\.sh"\]$'
    }
}
