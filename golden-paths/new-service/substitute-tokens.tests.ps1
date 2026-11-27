#Requires -Modules Pester

<#
.SYNOPSIS
Tests for substitute-tokens.py (BACKLOG.md S19.3) — calls the exact
same script github-repo-request-fulfillment.yml would use, against
real copies of the actual archetype templates (S19.1), not synthetic
fixtures, so a template change can't silently break this without a
test noticing.

.DESCRIPTION
Pure logic test, no GitHub/Azure calls: substitute-tokens.py only
edits files on a local directory it's given — no network calls, no
side effects outside that directory. Every test operates on a fresh
temp copy of a real template, removed afterward.

Run: Invoke-Pester golden-paths/new-service/substitute-tokens.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $script:Script = Join-Path $PSScriptRoot "substitute-tokens.py"
    $script:TemplatesDir = Join-Path $PSScriptRoot "templates"

    function New-ScratchTemplateCopy {
        param([string]$Archetype)
        $dest = Join-Path ([System.IO.Path]::GetTempPath()) "pike-new-service-test-$Archetype-$PID-$(Get-Random)"
        Copy-Item -Path (Join-Path $script:TemplatesDir $Archetype) -Destination $dest -Recurse
        return $dest
    }

    function Invoke-Substitution {
        param([string]$Directory, [hashtable]$Values)
        $valuesPath = Join-Path ([System.IO.Path]::GetTempPath()) "pike-new-service-values-$PID-$(Get-Random).json"
        $Values | ConvertTo-Json | Set-Content -Path $valuesPath
        try {
            $stdout = & python3 $script:Script $Directory $valuesPath
            $exitCode = $LASTEXITCODE
        } finally {
            Remove-Item -Path $valuesPath -ErrorAction SilentlyContinue
        }
        return [PSCustomObject]@{
            ExitCode = $exitCode
            Result   = ($stdout | ConvertFrom-Json)
        }
    }
}

Describe "golden-paths/new-service/substitute-tokens" {
    It "substitutes provided values into the real api-service template" {
        $dir = New-ScratchTemplateCopy -Archetype "api-service"
        try {
            $result = Invoke-Substitution -Directory $dir -Values @{
                APP_NAME    = "piketrack-api"
                ENVIRONMENT = "prod"
                COST_CENTER = "CC-4521"
                OWNER       = "field-services-team"
                LOG_ANALYTICS_WORKSPACE_ID = "law-id"
            }
            $result.ExitCode | Should -Be 0
            $result.Result.substituted | Should -Contain "APP_NAME"
            $result.Result.substituted | Should -Contain "COST_CENTER"

            $deployYml = Get-Content -Raw (Join-Path $dir ".github/workflows/deploy.yml")
            $deployYml | Should -Match "app-name: piketrack-api"
            $deployYml | Should -Not -Match "__APP_NAME__"
        } finally {
            Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "substitutes into SLO.md and RUNBOOK.md too, not just deploy.yml (S19.5)" {
        $dir = New-ScratchTemplateCopy -Archetype "api-service"
        try {
            Invoke-Substitution -Directory $dir -Values @{
                APP_NAME = "piketrack-api"; OWNER = "field-services-team"
                ENVIRONMENT = "prod"; COST_CENTER = "CC-1"
                LOG_ANALYTICS_WORKSPACE_ID = "law-id"
            } | Out-Null

            $slo = Get-Content -Raw (Join-Path $dir "SLO.md")
            $slo | Should -Match "# SLO: piketrack-api"

            $runbook = Get-Content -Raw (Join-Path $dir "RUNBOOK.md")
            $runbook | Should -Match "# Runbook: piketrack-api"
            $runbook | Should -Match "field-services-team to"
            $runbook | Should -Match 'ContainerAppName_s == "piketrack-api"'
        } finally {
            Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "leaves genuinely-unknown values (e.g. registry, pending E18) as visible placeholders, not blanked or guessed" {
        $dir = New-ScratchTemplateCopy -Archetype "api-service"
        try {
            $result = Invoke-Substitution -Directory $dir -Values @{
                APP_NAME    = "piketrack-api"
                ENVIRONMENT = "prod"
                COST_CENTER = "CC-4521"
                OWNER       = "field-services-team"
                LOG_ANALYTICS_WORKSPACE_ID = "law-id"
            }
            $result.Result.remaining | Should -Contain "ACR_LOGIN_SERVER"
            $result.Result.remaining | Should -Contain "CONTAINER_APPS_ENVIRONMENT_NAME"

            $deployYml = Get-Content -Raw (Join-Path $dir ".github/workflows/deploy.yml")
            $deployYml | Should -Match "acr-login-server: __ACR_LOGIN_SERVER__"
        } finally {
            Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "the api-service template's own README prose ('__APP_NAME__' as an example) doesn't produce a false 'remaining' entry" {
        # Regression test for a real bug found 2026-09-20: the README
        # originally said "__TOKENS__", which the substitution regex
        # matched as a pseudo-token with no corresponding real value,
        # always showing up in 'remaining' even on a fully-successful
        # run. Fixed by using a real, always-provided token (APP_NAME)
        # as the illustrative example instead.
        $dir = New-ScratchTemplateCopy -Archetype "api-service"
        try {
            $result = Invoke-Substitution -Directory $dir -Values @{
                APP_NAME    = "piketrack-api"
                ENVIRONMENT = "prod"
                COST_CENTER = "CC-4521"
                OWNER       = "field-services-team"
                LOG_ANALYTICS_WORKSPACE_ID = "law-id"
            }
            $result.Result.remaining | Should -Not -Contain "TOKENS"
            $result.Result.remaining | Should -Not -Contain "NAME"
        } finally {
            Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "substitutes into the <_> template's code, workflows and docs, and leaves Python's own dunders alone" -ForEach @("api-service-python", "worker-python") {
        $dir = New-ScratchTemplateCopy -Archetype $_
        try {
            $result = Invoke-Substitution -Directory $dir -Values @{
                APP_NAME = "crew-sync"; ENVIRONMENT = "dev"; COST_CENTER = "CC-1"; OWNER = "field-services-team"
            }
            $result.ExitCode | Should -Be 0
            $result.Result.substituted | Should -Contain "APP_NAME"
            Get-Content -Raw (Join-Path $dir ".github/workflows/deploy.yml") | Should -Match "app-name: crew-sync"
            $main = Get-Content -Raw (Join-Path $dir "src/main.py")
            $main | Should -Match 'getLogger\("crew-sync"\)'
            $main | Should -Match 'if __name__ == "__main__":' -Because "lowercase dunders aren't tokens"
            Get-Content -Raw (Join-Path $dir "src/telemetry.py") | Should -Match "__name__"
            Get-Content -Raw (Join-Path $dir "README.md") | Should -Match "^# crew-sync"
            $result.Result.remaining | Should -Not -Contain "NAME"
            $result.Result.remaining | Should -Not -Contain "MAIN"
        } finally {
            Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "fully resolves the static-frontend template with no remaining placeholders, given every value the real pipeline always provides" {
        # OWNER isn't a deploy.yml input for this archetype (build-deploy-
        # static-frontend.yml has no owner param), but SLO.md/RUNBOOK.md
        # (S19.5) reference it for documentation purposes — and the real
        # fulfillment pipeline always supplies OWNER regardless of
        # archetype, so this is what a real run actually looks like.
        $dir = New-ScratchTemplateCopy -Archetype "static-frontend"
        try {
            $result = Invoke-Substitution -Directory $dir -Values @{
                APP_NAME       = "field-services-portal"
                ENVIRONMENT    = "prod"
                RESOURCE_GROUP = "rg-field-services-prod"
                OWNER          = "field-services-team"
            }
            $result.Result.remaining | Should -BeNullOrEmpty
        } finally {
            Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    It "errors loudly on a nonexistent directory rather than silently doing nothing" {
        $result = Invoke-Substitution -Directory "/nonexistent/path/xyz" -Values @{ APP_NAME = "x" }
        $result.ExitCode | Should -Not -Be 0
    }
}
