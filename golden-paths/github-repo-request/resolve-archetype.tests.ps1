#Requires -Modules Pester

<#
.SYNOPSIS
Tests for resolve-archetype.sh (BACKLOG.md S19.2) — calls the exact
same script github-repo-request-fulfillment.yml uses, so this can't
drift from what production actually runs.

.DESCRIPTION
Pure logic test, no GitHub/Azure calls: resolve-archetype.sh only maps
an archetype string to a template repo name (or passes through empty
for E15's original plain-repo-request flow) — no side effects, no
network calls, runs fully locally and fast.

Run: Invoke-Pester golden-paths/github-repo-request/resolve-archetype.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:ResolveScript = Join-Path $PSScriptRoot "resolve-archetype.sh"

    function Resolve-Archetype {
        param(
            [string]$Archetype,
            [string]$Org = "sirschrockalot"
        )
        $env:ARCHETYPE = $Archetype
        $env:ORG = $Org
        try {
            $stdout = & bash $script:ResolveScript 2>$null
            $exitCode = $LASTEXITCODE
        } finally {
            Remove-Item Env:\ARCHETYPE -ErrorAction SilentlyContinue
            Remove-Item Env:\ORG -ErrorAction SilentlyContinue
        }
        return [PSCustomObject]@{ ExitCode = $exitCode; Stdout = ($stdout -join "`n") }
    }
}

Describe "golden-paths/github-repo-request/resolve-archetype" {
    It "resolves api-service to the real template name" {
        $result = Resolve-Archetype -Archetype "api-service"
        $result.ExitCode | Should -Be 0
        $result.Stdout | Should -Be "sirschrockalot/pike-new-service-api-service"
    }

    It "resolves worker to the real template name" {
        $result = Resolve-Archetype -Archetype "worker"
        $result.ExitCode | Should -Be 0
        $result.Stdout | Should -Be "sirschrockalot/pike-new-service-worker"
    }

    It "resolves static-frontend to the real template name" {
        $result = Resolve-Archetype -Archetype "static-frontend"
        $result.ExitCode | Should -Be 0
        $result.Stdout | Should -Be "sirschrockalot/pike-new-service-static-frontend"
    }

    It "resolves the Python template <_> to its own template repo" -ForEach @("api-service-python", "worker-python") {
        $result = Resolve-Archetype -Archetype $_
        $result.ExitCode | Should -Be 0
        $result.Stdout | Should -Be "sirschrockalot/pike-new-service-$_"
    }

    It "resolves every template folder in golden-paths/new-service/templates, so publish-template-repos.sh can publish each" {
        $templates = Get-ChildItem (Join-Path $PSScriptRoot "../new-service/templates") -Directory | ForEach-Object Name
        foreach ($t in $templates) {
            $result = Resolve-Archetype -Archetype $t
            $result.ExitCode | Should -Be 0 -Because "$t is a template folder"
            $result.Stdout | Should -Be "sirschrockalot/pike-new-service-$t"
        }
    }

    It "passes through empty for E15's original plain-repo-request flow (backward compatible)" {
        $result = Resolve-Archetype -Archetype ""
        $result.ExitCode | Should -Be 0
        $result.Stdout | Should -Be ""
    }

    It "fails loudly, not silently, on an unrecognized archetype" {
        $result = Resolve-Archetype -Archetype "bogus"
        $result.ExitCode | Should -Not -Be 0
        $result.Stdout | Should -Be ""
    }

    It "resolves against the org actually passed, not a hardcoded one" {
        $result = Resolve-Archetype -Archetype "worker" -Org "some-other-org"
        $result.ExitCode | Should -Be 0
        $result.Stdout | Should -Be "some-other-org/pike-new-service-worker"
    }
}
