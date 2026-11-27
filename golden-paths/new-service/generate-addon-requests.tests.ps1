#Requires -Modules Pester

<#
.SYNOPSIS
Tests for generate-addon-requests.py (BACKLOG.md S19.4). Not just
"does it produce plausible-looking files" — every generated config is
also fed through the real E7/E8 resolve-request.sh scripts, the exact
same validation production uses, so this can't drift into generating
something that looks right but would actually fail downstream.

Run: Invoke-Pester golden-paths/new-service/generate-addon-requests.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $script:Script = Join-Path $PSScriptRoot "generate-addon-requests.py"
    $script:DbResolveScript = Join-Path $script:RepoRoot "golden-paths/database-request/resolve-request.sh"
    $script:DbCatalog = Join-Path $script:RepoRoot "golden-paths/database-request/catalog.json"
    $script:AppIdResolveScript = Join-Path $script:RepoRoot "golden-paths/app-identity-request/resolve-request.sh"
    $script:AppIdCatalog = Join-Path $script:RepoRoot "docs/entra-permission-catalog.json"

    function Invoke-Generator {
        param([hashtable]$Request)
        $outDir = Join-Path ([System.IO.Path]::GetTempPath()) "pike-addon-test-$PID-$(Get-Random)"
        New-Item -ItemType Directory -Path $outDir | Out-Null
        $reqPath = Join-Path $outDir "request.json"
        $Request | ConvertTo-Json -Depth 10 | Set-Content -Path $reqPath
        $stdout = & python3 $script:Script $outDir $reqPath
        return [PSCustomObject]@{
            ExitCode = $LASTEXITCODE
            Result   = ($stdout | ConvertFrom-Json)
            OutDir   = $outDir
        }
    }
}

Describe "golden-paths/new-service/generate-addon-requests" {
    It "generates a database config that E7's real resolve-request.sh accepts" {
        $run = Invoke-Generator -Request @{
            appName = "piketrack-api"; githubOrg = "sirschrockalot"; githubRepo = "piketrack-api"
            owningTeam = "field-services-team"; environment = "prod"
            needsDatabase = $true; databaseEngine = "postgresql-flexible-server"
            needsAppIdentity = $false
            domainConfig = @{ resourceGroup = "rg-fieldservices-platform-prod"; logAnalyticsWorkspaceId = "law-id" }
        }
        try {
            $run.ExitCode | Should -Be 0
            $run.Result.generated | Should -Contain "database"

            $configPath = Join-Path $run.OutDir "databases/piketrack-api.json"
            $resolved = & bash $script:DbResolveScript $configPath $script:DbCatalog 2>$null | ConvertFrom-Json
            $LASTEXITCODE | Should -Be 0
            $resolved.parameters.skuName.value | Should -Be "Standard_D4ds_v5"
            $resolved.parameters.tier.value | Should -Be "GeneralPurpose"
        } finally {
            Remove-Item -Path $run.OutDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "picks the dev-small tier for a non-prod environment, prod-standard for prod" {
        $run = Invoke-Generator -Request @{
            appName = "piketrack-api"; githubOrg = "o"; githubRepo = "r"
            owningTeam = "team"; environment = "qa"
            needsDatabase = $true; databaseEngine = "sql-database"
            needsAppIdentity = $false
            domainConfig = @{}
        }
        try {
            $config = Get-Content -Raw (Join-Path $run.OutDir "databases/piketrack-api.json") | ConvertFrom-Json
            $config.tier | Should -Be "dev-small"
        } finally {
            Remove-Item -Path $run.OutDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "generates an app-identity config that E8's real resolve-request.sh accepts, with a minimal starting permission" {
        $run = Invoke-Generator -Request @{
            appName = "piketrack-api"; githubOrg = "sirschrockalot"; githubRepo = "piketrack-api"
            owningTeam = "field-services-team"; environment = "prod"
            needsDatabase = $false; needsAppIdentity = $true
            domainConfig = @{}
        }
        try {
            $run.Result.generated | Should -Contain "app-identity"
            $configPath = Join-Path $run.OutDir "app-identity/piketrack-api.json"
            $resolved = & bash $script:AppIdResolveScript $configPath $script:AppIdCatalog 2>$null | ConvertFrom-Json
            $LASTEXITCODE | Should -Be 0
            $resolved.delegatedPermissions | Should -Be @("User.Read")
            $resolved.needsLongLivedSecret | Should -Be $false
        } finally {
            Remove-Item -Path $run.OutDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "reports a pending item when no Entra DB-admin group is configured, rather than silently shipping empty values" {
        $run = Invoke-Generator -Request @{
            appName = "x"; githubOrg = "o"; githubRepo = "r"; owningTeam = "team"; environment = "prod"
            needsDatabase = $true; databaseEngine = "sql-database"; needsAppIdentity = $false
            domainConfig = @{}
        }
        try {
            $run.Result.pending | Where-Object { $_ -match "DB-admin group" } | Should -Not -BeNullOrEmpty
        } finally {
            Remove-Item -Path $run.OutDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "generates neither add-on when neither is requested" {
        $run = Invoke-Generator -Request @{
            appName = "x"; githubOrg = "o"; githubRepo = "r"; owningTeam = "team"; environment = "dev"
            needsDatabase = $false; needsAppIdentity = $false
            domainConfig = @{}
        }
        try {
            $run.Result.generated | Should -BeNullOrEmpty
            (Join-Path $run.OutDir "databases") | Should -Not -Exist
            (Join-Path $run.OutDir "app-identity") | Should -Not -Exist
        } finally {
            Remove-Item -Path $run.OutDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "both generated workflow files pass actionlint" {
        $run = Invoke-Generator -Request @{
            appName = "piketrack-api"; githubOrg = "sirschrockalot"; githubRepo = "piketrack-api"
            owningTeam = "field-services-team"; environment = "prod"
            needsDatabase = $true; databaseEngine = "postgresql-flexible-server"
            needsAppIdentity = $true
            domainConfig = @{ resourceGroup = "rg-x"; logAnalyticsWorkspaceId = "law-id" }
        }
        try {
            $dbWorkflow = Join-Path $run.OutDir ".github/workflows/database-request.yml"
            $appIdWorkflow = Join-Path $run.OutDir ".github/workflows/app-identity-request.yml"
            & actionlint $dbWorkflow $appIdWorkflow
            $LASTEXITCODE | Should -Be 0
        } finally {
            Remove-Item -Path $run.OutDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
