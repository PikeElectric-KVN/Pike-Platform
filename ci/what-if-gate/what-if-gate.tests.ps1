#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/what-if-gate/: evaluate-what-if.sh (the rules), run-gate.sh (the
per-unit runner, driven against a stub az).

.DESCRIPTION
No Azure access needed. create-and-ignore.json is a real, sanitized capture
of the network-dev what-if, so it doubles as the "gate doesn't break the
current pipeline" check. The other fixtures are synthetic but follow the
`az deployment ... what-if --no-pretty-print` schema, which that real capture
confirms (see each fixture's _fixture_note).

Run: Invoke-Pester ci/what-if-gate/what-if-gate.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Here = $PSScriptRoot
    $script:Evaluate = Join-Path $PSScriptRoot "evaluate-what-if.sh"
    $script:RunGate = Join-Path $PSScriptRoot "run-gate.sh"
    $script:Fixtures = Join-Path $PSScriptRoot "fixtures"

    function Invoke-Evaluate {
        param([string]$Fixture, [string]$Mode = "managed", [string]$Allow = "", [string]$Noise = "", [string]$Markdown = "", [string]$Owned = "")
        $argList = @("--input", (Join-Path $script:Fixtures $Fixture), "--target", "t", "--mode", $Mode, "--allow", $Allow)
        if ($Noise) { $argList += @("--noise", $Noise) }
        if ($Owned) { $argList += @("--owned-records", $Owned) }
        if ($Markdown) { $argList += @("--markdown", $Markdown) }
        $stdout = & bash $script:Evaluate @argList 2>$null
        $code = $LASTEXITCODE
        $result = if ($stdout) { ($stdout -join "`n") | ConvertFrom-Json } else { $null }
        return [PSCustomObject]@{ ExitCode = $code; Result = $result }
    }
}

Describe "evaluate-what-if.sh" {
    Context "baseline" {
        It "passes creates and ignores (the shape iac-ci's network-dev what-if produces today)" {
            $run = Invoke-Evaluate -Fixture "create-and-ignore.json"
            $run.ExitCode | Should -Be 0
            $run.Result.verdict | Should -Be "pass"
            $run.Result.summary.create | Should -Be 4
            $run.Result.summary.ignore | Should -Be 1
            $run.Result.findings.Count | Should -Be 0
        }
    }

    Context "resource-delete" {
        It "blocks a resource deletion" {
            $run = Invoke-Evaluate -Fixture "resource-delete.json"
            $run.ExitCode | Should -Be 2
            $run.Result.verdict | Should -Be "block"
            $run.Result.findings[0].rule | Should -Be "resource-delete"
            $run.Result.findings[0].resourceId | Should -Match "vaults/kv-legacy$"
        }

        It "passes when a reviewer applied the allow-resource-delete override" {
            $run = Invoke-Evaluate -Fixture "resource-delete.json" -Allow "resource-delete"
            $run.ExitCode | Should -Be 0
            $run.Result.findings[0].severity | Should -Be "overridden"
            $run.Result.overridesApplied | Should -Be @("resource-delete")
        }
    }

    Context "noise: SQL TDE scanState" {
        It "drops TDE's read-only scanState, and still reports a real TDE state change" {
            $run = Invoke-Evaluate -Fixture "sql-tde-scanstate.json" -Mode adoption -Noise (Join-Path $script:Here "noise.json")
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noiseOnly | Should -Be 1
            $run.Result.findings.Count | Should -Be 1
            $run.Result.findings[0].resourceId | Should -Match "databases/db2/"
        }
    }

    Context "noise: storage and private endpoint defaults AVM can't state" {
        It "drops allowPermanentDelete, denyEncryptionScopeOverride and isIPv6EnabledPrivateEndpoint, and still blocks soft delete being turned off" {
            $run = Invoke-Evaluate -Fixture "storage-pe-readonly-defaults.json" -Mode managed -Noise (Join-Path $script:Here "noise.json")
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noiseOnly | Should -Be 3
            $run.Result.findings.Count | Should -Be 1
            $run.Result.findings[0].resourceId | Should -Match "/stother/"
            $run.Result.findings[0].path | Should -Be "properties.deleteRetentionPolicy.enabled"
        }
    }

    Context "noise: Service Bus queue auto-delete left at never" {
        It "drops a queue's autoDeleteOnIdle removal when it's Azure's 'never', and still blocks removing a real one" {
            $run = Invoke-Evaluate -Fixture "servicebus-queue-autodelete-default.json" -Mode managed -Noise (Join-Path $script:Here "noise.json")
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noiseOnly | Should -Be 1
            $run.Result.findings.Count | Should -Be 1
            $run.Result.findings[0].resourceId | Should -Match "/queues/q-oneday$"
        }
    }

    Context "noise: DNS record-set read-only fields" {
        It "drops areNullFieldsAllowed and isReferenceRecord on any record type, and still reports a real TTL change" {
            $run = Invoke-Evaluate -Fixture "dns-recordset-readonly.json" -Mode adoption -Noise (Join-Path $script:Here "noise.json")
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noiseOnly | Should -Be 1
            $run.Result.findings.Count | Should -Be 1
            $run.Result.findings[0].resourceId | Should -Match "/A/www$"
            $run.Result.findings[0].rule | Should -Be "adoption-drift"
            $run.Result.findings[0].paths | Should -Be @("properties.TTL")
        }
    }

    Context "property-removal" {
        It "blocks a removed array element (subnet) and a removed tag, reporting full paths" {
            $run = Invoke-Evaluate -Fixture "modify-property-removal.json"
            $run.ExitCode | Should -Be 2
            $paths = @($run.Result.findings | Where-Object rule -eq "property-removal" | ForEach-Object path)
            $paths | Should -Contain "properties.subnets.1"
            $paths | Should -Contain "tags.createdBy"
        }

        It "does not flag a plain Modify or a NoEffect read-only delta as a removal" {
            $run = Invoke-Evaluate -Fixture "modify-property-removal.json"
            $paths = @($run.Result.findings | ForEach-Object path)
            $paths | Should -Not -Contain "properties.addressSpace.addressPrefixes.0"
            $paths | Should -Not -Contain "properties.resourceGuid"
            $run.Result.findings.Count | Should -Be 2
        }

        It "a different rule's override does not unblock it" {
            $run = Invoke-Evaluate -Fixture "modify-property-removal.json" -Allow "resource-delete"
            $run.ExitCode | Should -Be 2
        }

        It "passes with the allow-property-removal override" {
            $run = Invoke-Evaluate -Fixture "modify-property-removal.json" -Allow "resource-delete, property-removal"
            $run.ExitCode | Should -Be 0
            $run.Result.overridesApplied | Should -Be @("property-removal")
        }
    }

    Context "adoption mode" {
        It "blocks a Create in adoption mode, but still allows one in managed mode" {
            # mode: adoption asserts the code describes what is already
            # running, so a Create disproves it. Found 2026-09-29: a unit
            # scaffolded from the wrong subscription's export declared
            # another subscription's Log Analytics workspace, and the gate
            # reported 41/41 zero diff while that unit would have created a
            # foreign resource.
            $adopt = Invoke-Evaluate -Fixture "create-and-ignore.json" -Mode "adoption"
            $adopt.ExitCode | Should -Be 2
            $adopt.Result.verdict | Should -Be "block"
            @($adopt.Result.findings | Where-Object { $_.rule -eq "adoption-creates-resource" }).Count | Should -Be 4

            # In managed mode a Create is ordinary: that is how new
            # infrastructure gets deployed.
            $managed = Invoke-Evaluate -Fixture "create-and-ignore.json" -Mode "managed"
            $managed.ExitCode | Should -Be 0
            $managed.Result.verdict | Should -Be "pass"
        }

        It "passes a zero-diff adoption, counting NoEffect-only Modify as noise-only" {
            $run = Invoke-Evaluate -Fixture "adoption-zero-diff.json" -Mode "adoption"
            $run.ExitCode | Should -Be 0
            $run.Result.summary.noiseOnly | Should -Be 1
            $run.Result.summary.modify | Should -Be 0
        }

        It "blocks any property drift in adoption mode" {
            $run = Invoke-Evaluate -Fixture "adoption-drift.json" -Mode "adoption"
            $run.ExitCode | Should -Be 2
            $run.Result.findings[0].rule | Should -Be "adoption-drift"
            $run.Result.findings[0].paths | Should -Be @("tags.Environment", "properties.minimumTlsVersion")
        }

        It "allows the same drift in managed mode (a normal intentional change)" {
            $run = Invoke-Evaluate -Fixture "adoption-drift.json" -Mode "managed"
            $run.ExitCode | Should -Be 0
            $run.Result.summary.modify | Should -Be 1
        }

        It "reports removals separately from drift in adoption mode" {
            $run = Invoke-Evaluate -Fixture "modify-property-removal.json" -Mode "adoption"
            @($run.Result.findings | Where-Object rule -eq "adoption-drift").paths | Should -Be @("properties.addressSpace.addressPrefixes.0")
        }
    }

    Context "unverifiable" {
        It "warns but passes in managed mode" {
            $run = Invoke-Evaluate -Fixture "unverifiable.json"
            $run.ExitCode | Should -Be 0
            @($run.Result.findings | Where-Object severity -eq "warn").Count | Should -Be 2
            ($run.Result.findings | Where-Object changeType -eq "Unsupported").detail | Should -Match "cannot be analyzed"
        }

        It "blocks in adoption mode" {
            $run = Invoke-Evaluate -Fixture "unverifiable.json" -Mode "adoption"
            $run.ExitCode | Should -Be 2
        }
    }

    Context "unverifiable: unresolved ARM expressions" {
        It "counts a Modify whose only new value is an unevaluated expression as unverifiable, and warns in managed mode" {
            $run = Invoke-Evaluate -Fixture "unresolved-expression.json"
            $run.ExitCode | Should -Be 0
            $run.Result.summary.modify | Should -Be 2 -Because "the blob service's real change and the '[[' literal still count"
            $run.Result.summary.unverifiable | Should -Be 1
            $ra = $run.Result.findings | Where-Object resourceId -Match "roleAssignments/ra-only$"
            $ra.rule | Should -Be "unverifiable"
            $ra.severity | Should -Be "warn"
            $ra.paths | Should -Be @("properties.principalId")
        }

        It "still blocks in adoption mode, as unverifiable rather than drift" {
            $run = Invoke-Evaluate -Fixture "unresolved-expression.json" -Mode adoption
            $run.ExitCode | Should -Be 2
            $ra = @($run.Result.findings | Where-Object resourceId -Match "roleAssignments/ra-only$")
            $ra.Count | Should -Be 1
            $ra[0].rule | Should -Be "unverifiable"
            $ra[0].severity | Should -Be "block"
        }

        It "keeps a real change beside an expression on the same resource as drift" {
            $run = Invoke-Evaluate -Fixture "unresolved-expression.json" -Mode adoption
            $blob = $run.Result.findings | Where-Object resourceId -Match "blobServices/default$"
            ($blob | Where-Object rule -EQ "adoption-drift").paths | Should -Be @("properties.deleteRetentionPolicy.days")
            ($blob | Where-Object rule -EQ "unverifiable").paths | Should -Be @("properties.lastAccessTimeTrackingPolicy")
        }

        It "treats a value starting with the ARM escape '[[' as a literal, so a real change" {
            $run = Invoke-Evaluate -Fixture "unresolved-expression.json" -Mode adoption
            $lit = $run.Result.findings | Where-Object resourceId -Match "sites/app-literal$"
            $lit.rule | Should -Be "adoption-drift"
            $lit.paths | Should -Be @("properties.siteConfig.appCommandLine")
        }
    }

    Context "what-if-error" {
        It "blocks and surfaces the error message" {
            $run = Invoke-Evaluate -Fixture "what-if-error.json"
            $run.ExitCode | Should -Be 2
            $run.Result.findings[0].rule | Should -Be "what-if-error"
            $run.Result.findings[0].detail | Should -Match "template validation failed"
        }

        It "cannot be overridden" {
            $run = Invoke-Evaluate -Fixture "what-if-error.json" -Allow "what-if-error"
            $run.ExitCode | Should -Be 2
            $run.Result.findings[0].overridable | Should -Be $false
        }
    }

    Context "subscription scope (ADR-0007 Phase 4)" {
        It "blocks property removals on subscription-level resources in adoption mode, and passes NoChange RGs" {
            $run = Invoke-Evaluate -Fixture "subscription-scope-adoption.json" -Mode "adoption"
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noChange | Should -Be 2
            $paths = @($run.Result.findings | Where-Object rule -eq "property-removal" | ForEach-Object path)
            $paths | Should -Contain "properties.notifications.actual_GreaterThan_80_Percent.contactEmails.1"
            $paths | Should -Contain "properties.tags.costCenter"
        }

        It "resolves subscription-level resource types for noise matching" {
            $noise = Join-Path $TestDrive "sub-noise.json"
            '{"entries": [{"resourceType": "Microsoft.Resources/tags", "pathPattern": "^properties\\.tags\\.costCenter$", "reason": "test: scoped to the subscription tags resource type"}]}' | Set-Content $noise
            $run = Invoke-Evaluate -Fixture "subscription-scope-adoption.json" -Mode "adoption" -Noise $noise
            @($run.Result.findings | ForEach-Object path) | Should -Not -Contain "properties.tags.costCenter"
            @($run.Result.findings | ForEach-Object path) | Should -Contain "properties.notifications.actual_GreaterThan_80_Percent.contactEmails.1"
        }
    }

    Context "noise suppression" {
        It "drops a matching delta only for the listed resource type" {
            $run = Invoke-Evaluate -Fixture "noise-case.json" -Noise (Join-Path $script:Fixtures "noise-case.noise.json")
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noiseOnly | Should -Be 1
            $run.Result.findings.Count | Should -Be 1
            $run.Result.findings[0].resourceId | Should -Match "storageAccounts/stlegacy001$"
        }

        It "the real noise.json drops Postgres's server-reported dataEncryption and replica, and nothing else" {
            $run = Invoke-Evaluate -Fixture "postgres-server-reported.json" -Noise (Join-Path $script:Here "noise.json")
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noiseOnly | Should -Be 1
            $run.Result.findings.Count | Should -Be 1
            $run.Result.findings[0].resourceId | Should -Match "flexibleServers/psql-fixture-2$"
        }

        It "the real noise.json drops a static site's deploy-stamped deployedSha tag, and nothing else" {
            $run = Invoke-Evaluate -Fixture "staticsite-deployed-sha.json" -Mode adoption -Noise (Join-Path $script:Here "noise.json")
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noiseOnly | Should -Be 1
            $run.Result.findings.Count | Should -Be 2
            $retagged = $run.Result.findings | Where-Object resourceId -Match "staticSites/stapp-retagged$"
            $retagged.paths | Should -Be @("tags.environment")
            $site = $run.Result.findings | Where-Object resourceId -Match "Microsoft.Web/sites/app-fixture$"
            $site.paths | Should -Be @("tags.deployedSha")
        }

        It "a wildcard resourceType matches any type, for genuinely cross-cutting patterns" {
            $noise = Join-Path $TestDrive "wild-noise.json"
            '{"entries": [{"resourceType": "*", "pathPattern": "^properties\\.tags\\.costCenter$", "reason": "test: cross-cutting"}]}' | Set-Content $noise
            $run = Invoke-Evaluate -Fixture "subscription-scope-adoption.json" -Mode "adoption" -Noise $noise
            # Matches on the subscription tags resource despite the wildcard.
            @($run.Result.findings | ForEach-Object path) | Should -Not -Contain "properties.tags.costCenter"
        }

        It "a wildcard entry still respects its path pattern" {
            $noise = Join-Path $TestDrive "wild-narrow.json"
            '{"entries": [{"resourceType": "*", "pathPattern": "^properties\\.somethingElse$", "reason": "test: should not match"}]}' | Set-Content $noise
            $run = Invoke-Evaluate -Fixture "subscription-scope-adoption.json" -Mode "adoption" -Noise $noise
            $run.ExitCode | Should -Be 2
            @($run.Result.findings | ForEach-Object path) | Should -Contain "properties.tags.costCenter"
        }

        It "an entry with 'after' drops only that exact value, so a real change to the same property is still reported" {
            $noise = Join-Path $TestDrive "after-noise.json"
            @'
{"entries": [
  {"resourceType": "Microsoft.KeyVault/vaults", "pathPattern": "^properties\\.networkAcls$", "after": {"bypass": "AzureServices", "defaultAction": "Allow"}, "reason": "test"},
  {"resourceType": "Microsoft.KeyVault/vaults", "pathPattern": "^properties\\.createMode$", "after": "default", "reason": "test"}
]}
'@ | Set-Content $noise
            $run = Invoke-Evaluate -Fixture "noise-after-value.json" -Mode adoption -Noise $noise
            $run.Result.summary.noiseOnly | Should -Be 1
            @($run.Result.findings | ForEach-Object { $_.resourceId -replace '.*/', '' }) | Should -Be @("kv-deny", "kv-recover")
        }

        It "the real noise.json drops Key Vault's stated defaults, and still reports Deny and recover" {
            $run = Invoke-Evaluate -Fixture "noise-after-value.json" -Mode adoption -Noise (Join-Path $script:Here "noise.json")
            $run.ExitCode | Should -Be 2
            $run.Result.summary.noiseOnly | Should -Be 1
            @($run.Result.findings | ForEach-Object { $_.resourceId -replace '.*/', '' }) | Should -Be @("kv-deny", "kv-recover")
        }

        It "rejects a noise entry without a reason" {
            $run = Invoke-Evaluate -Fixture "noise-case.json" -Noise (Join-Path $script:Fixtures "noise-missing-reason.json")
            $run.ExitCode | Should -Be 1
        }

        It "the checked-in noise.json is valid (every entry has a reason)" {
            $run = Invoke-Evaluate -Fixture "create-and-ignore.json" -Noise (Join-Path $script:Here "noise.json")
            $run.ExitCode | Should -Be 0
        }
    }

    Context "input validation and report" {
        It "rejects an unknown mode" {
            (Invoke-Evaluate -Fixture "create-and-ignore.json" -Mode "yolo").ExitCode | Should -Be 1
        }

        It "rejects a missing input file" {
            (Invoke-Evaluate -Fixture "does-not-exist.json").ExitCode | Should -Be 1
        }

        It "rejects invalid JSON" {
            $bad = Join-Path $TestDrive "bad.json"
            Set-Content -Path $bad -Value "{not json"
            & bash $script:Evaluate --input $bad --target t 2>$null | Out-Null
            $LASTEXITCODE | Should -Be 1
        }

        It "appends a markdown report naming the verdict, rule and override label" {
            $md = Join-Path $TestDrive "report.md"
            Invoke-Evaluate -Fixture "resource-delete.json" -Markdown $md | Out-Null
            $text = Get-Content $md -Raw
            $text | Should -Match "BLOCKED"
            $text | Should -Match "resource-delete"
            $text | Should -Match "what-if:allow-<rule>"
        }
    }

    Context "service-managed-record (private DNS A records Azure keeps up to date)" {
        # 2026-11-02: dotKonnekt's Postgres servers moved (.132 -> .133) and
        # the Postgres service rewrote their records in the hub zone, which
        # blocked every PR touching rg-dns-privatelink as adoption drift.
        It "blocks both moved records when no owner was verified" {
            $run = Invoke-Evaluate -Fixture "adoption-dns-record-ip.json" -Mode adoption
            $run.ExitCode | Should -Be 2
            @($run.Result.findings | Where-Object rule -eq "adoption-drift").Count | Should -Be 2
        }

        It "warns, not blocks, for a record whose owner was verified, and still blocks the other" {
            $run = Invoke-Evaluate -Fixture "adoption-dns-record-ip.json" -Mode adoption -Owned (Join-Path $script:Fixtures "adoption-dns-record-ip.owned.json")
            $run.ExitCode | Should -Be 2
            $owned = @($run.Result.findings | Where-Object rule -eq "service-managed-record")
            $owned.Count | Should -Be 1
            $owned[0].resourceId | Should -Match "/A/b43fd6705213$"
            $owned[0].severity | Should -Be "warn"
            $owned[0].detail | Should -Match "psql-fixture-dev"
            $owned[0].detail | Should -Match "10\.240\.56\.133"
            $drift = @($run.Result.findings | Where-Object rule -eq "adoption-drift")
            $drift.Count | Should -Be 1
            $drift[0].resourceId | Should -Match "/A/d3f2e6a81128$"
        }

        It "passes when every moved record's owner was verified, keeping them visible in the report" {
            $owned = Join-Path $TestDrive "owned-both.json"
            $first = Get-Content -Raw (Join-Path $script:Fixtures "adoption-dns-record-ip.owned.json") | ConvertFrom-Json
            $second = [PSCustomObject]@{ resourceId = ($first[0].resourceId -replace "b43fd6705213$", "d3f2e6a81128"); owner = "/x/flexibleServers/psql-fixture-uat"; ips = @("10.240.58.133") }
            ConvertTo-Json -InputObject @($first[0], $second) -Depth 4 | Set-Content $owned
            $md = Join-Path $TestDrive "dns.md"
            $run = Invoke-Evaluate -Fixture "adoption-dns-record-ip.json" -Mode adoption -Owned $owned -Markdown $md
            $run.ExitCode | Should -Be 0
            $run.Result.verdict | Should -Be "pass"
            @($run.Result.findings | Where-Object rule -eq "service-managed-record").Count | Should -Be 2
            Get-Content -Raw $md | Should -Match "service-managed-record"
        }

        It "still blocks an owned record that changed anything besides its IP (<Record>: <Why>)" -ForEach @(
            @{ Record = "aaaaaaaaaaaa"; Why = "IP and TTL changed"; Rule = "adoption-drift" }
            @{ Record = "bbbbbbbbbbbb"; Why = "an address was removed"; Rule = "property-removal" }
        ) {
            $run = Invoke-Evaluate -Fixture "adoption-dns-record-other-change.json" -Mode adoption -Owned (Join-Path $script:Fixtures "adoption-dns-record-other-change.owned.json")
            $run.ExitCode | Should -Be 2
            @($run.Result.findings | Where-Object rule -eq "service-managed-record").Count | Should -Be 0
            $record = $Record; $rule = $Rule
            @($run.Result.findings | Where-Object { $_.resourceId -match "/A/$record`$" -and $_.rule -eq $rule -and $_.severity -eq "block" }).Count | Should -Be 1
        }

        It "doesn't apply the owner list to anything but A records" {
            # An owner entry for a storage account (adoption-drift.json) must not
            # turn its drift into a warning.
            $owned = Join-Path $TestDrive "owned-wrong-type.json"
            '[{"resourceId":"/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-fixture/providers/Microsoft.Storage/storageAccounts/stlegacy001","owner":"x"}]' | Set-Content $owned
            $run = Invoke-Evaluate -Fixture "adoption-drift.json" -Mode adoption -Owned $owned
            $run.ExitCode | Should -Be 2
            $run.Result.findings[0].rule | Should -Be "adoption-drift"
        }

        It "has no effect in managed mode" {
            $run = Invoke-Evaluate -Fixture "adoption-dns-record-ip.json" -Mode managed -Owned (Join-Path $script:Fixtures "adoption-dns-record-ip.owned.json")
            $run.ExitCode | Should -Be 0
            $run.Result.findings.Count | Should -Be 0
        }

        It "rejects an owner file that isn't an array of {resourceId, owner}" {
            $bad = Join-Path $TestDrive "owned-bad.json"
            '{"resourceId":"x"}' | Set-Content $bad
            $run = Invoke-Evaluate -Fixture "adoption-dns-record-ip.json" -Mode adoption -Owned $bad
            $run.ExitCode | Should -Be 1
        }
    }
}

Describe "dns-record-owners.sh" {
    BeforeAll {
        $script:Owners = Join-Path $PSScriptRoot "dns-record-owners.sh"
        # Stub az: Resource Graph answers with WHATIF_STUB_SERVERS (or fails
        # when it is "fail"), subnet show with WHATIF_STUB_PREFIX. Every call
        # is logged so a test can prove none were made.
        $script:OwnersAz = Join-Path $TestDrive "az-owners"
        Set-Content -Path $script:OwnersAz -Value @'
#!/usr/bin/env bash
echo "$*" >> "$WHATIF_STUB_LOG"
case "$*" in
  rest*) [ "$WHATIF_STUB_SERVERS" = "fail" ] && { echo "ERROR: (AuthorizationFailed)" >&2; exit 1; }; echo "$WHATIF_STUB_SERVERS" ;;
  *"subnet show"*) echo "$WHATIF_STUB_PREFIX" ;;
  *) echo "unexpected az call: $*" >&2; exit 1 ;;
esac
'@
        $script:OwnersDig = Join-Path $TestDrive "dig-owners"
        Set-Content -Path $script:OwnersDig -Value @'
#!/usr/bin/env bash
echo "$WHATIF_STUB_CNAME"
'@
        & chmod +x $script:OwnersAz $script:OwnersDig
        $script:Zone = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com"

        function Invoke-Owners {
            param([string]$Fixture = "adoption-dns-record-ip.json", [string]$Servers = "", [string]$Cname = "", [string]$Prefix = "10.240.56.128/28")
            if (-not $Servers) {
                $Servers = ConvertTo-Json -Compress -InputObject @(@{ id = "/x/flexibleServers/dotkonnekt-pike-postgres-dev"; zoneId = $script:Zone.ToLower()
                    fqdn = "dotkonnekt-pike-postgres-dev.postgres.database.azure.com"; subnetId = "/x/virtualNetworks/v/subnets/s" })
            }
            $env:WHATIF_GATE_AZ = $script:OwnersAz; $env:WHATIF_GATE_DIG = $script:OwnersDig
            $env:WHATIF_STUB_SERVERS = $Servers; $env:WHATIF_STUB_CNAME = $Cname; $env:WHATIF_STUB_PREFIX = $Prefix
            $env:WHATIF_STUB_LOG = Join-Path $TestDrive "owners-$([guid]::NewGuid()).log"
            try {
                $out = & bash $script:Owners --input (Join-Path $script:Fixtures $Fixture) 2>$null
                $code = $LASTEXITCODE
            } finally {
                Remove-Item Env:WHATIF_GATE_AZ, Env:WHATIF_GATE_DIG, Env:WHATIF_STUB_SERVERS, Env:WHATIF_STUB_CNAME, Env:WHATIF_STUB_PREFIX -ErrorAction SilentlyContinue
            }
            $calls = if (Test-Path $env:WHATIF_STUB_LOG) { @(Get-Content $env:WHATIF_STUB_LOG) } else { @() }
            return [PSCustomObject]@{ ExitCode = $code; Result = @(($out -join "`n") | ConvertFrom-Json); Calls = $calls }
        }
    }

    It "makes no Azure call when the what-if has no A-record change" {
        $run = Invoke-Owners -Fixture "adoption-drift.json"
        $run.ExitCode | Should -Be 0
        $run.Result.Count | Should -Be 0
        $run.Calls.Count | Should -Be 0
    }

    It "verifies a record when the server's FQDN is a CNAME to it and the live IP is in the server's subnet" {
        $run = Invoke-Owners -Cname "b43fd6705213.privatelink.postgres.database.azure.com."
        $run.ExitCode | Should -Be 0
        $run.Result.Count | Should -Be 1
        $run.Result[0].resourceId | Should -Match "/A/b43fd6705213$"
        $run.Result[0].owner | Should -Match "dotkonnekt-pike-postgres-dev$"
        $run.Result[0].ips | Should -Be @("10.240.56.133")
    }

    It "doesn't verify a record the server's CNAME doesn't point at" {
        $run = Invoke-Owners -Cname "ffffffffffff.privatelink.postgres.database.azure.com."
        $run.Result.Count | Should -Be 0
    }

    It "doesn't verify a record whose live IP is outside the server's subnet" {
        $run = Invoke-Owners -Cname "b43fd6705213.privatelink.postgres.database.azure.com." -Prefix "10.240.57.0/24"
        $run.Result.Count | Should -Be 0
    }

    It "doesn't use a server integrated with a different zone" {
        $servers = ConvertTo-Json -Compress -InputObject @(@{ id = "/x/flexibleServers/other"; zoneId = "/subscriptions/1/resourcegroups/r/providers/microsoft.network/privatednszones/other.zone"
            fqdn = "other.postgres.database.azure.com"; subnetId = "/x/subnets/s" })
        $run = Invoke-Owners -Servers $servers -Cname "b43fd6705213.privatelink.postgres.database.azure.com."
        $run.Result.Count | Should -Be 0
    }

    It "fails closed, with valid JSON, when the Resource Graph lookup fails" {
        $run = Invoke-Owners -Servers "fail" -Cname "b43fd6705213.privatelink.postgres.database.azure.com."
        $run.ExitCode | Should -Be 0
        $run.Result.Count | Should -Be 0
    }
}

Describe "select-units.sh (ADR-0010 drift selection)" {
    BeforeAll {
        $script:Select = Join-Path $PSScriptRoot "select-units.sh"
        # The units fixture repo: 1 adoption/global unit and 4 managed/nonprod.
        $script:UnitFixture = (Resolve-Path (Join-Path $PSScriptRoot "../units/fixtures/repo")).Path

        # Own stub, not the one in the run-gate Describe: that block's
        # BeforeAll has not run yet when this one does.
        $script:SelStubAz = Join-Path $TestDrive "az-sel"
        Set-Content -Path $script:SelStubAz -Value @'
#!/usr/bin/env bash
echo "$*" >> "$WHATIF_STUB_LOG"
cat "$WHATIF_STUB_FIXTURE"
'@
        & chmod +x $script:SelStubAz

        function Invoke-Select {
            param([string]$Mode = "", [string]$Stage = "")
            $env:PIKE_REPO_ROOT = $script:UnitFixture
            try {
                $a = @()
                if ($Mode)  { $a += @("--mode", $Mode) }
                if ($Stage) { $a += @("--stage", $Stage) }
                $out = & bash $script:Select @a 2>$null
                $code = $LASTEXITCODE
            } finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }
            $json = if ($out) { ($out -join "`n") | ConvertFrom-Json } else { $null }
            return [PSCustomObject]@{ ExitCode = $code; Json = $json }
        }
    }

    It "emits the shape run-gate consumes, so --units needs no special casing" {
        $r = Invoke-Select
        $r.ExitCode | Should -Be 0
        $r.Json.PSObject.Properties.Name | Should -Contain "units"
        $r.Json.PSObject.Properties.Name | Should -Contain "totalUnits"
        $r.Json.PSObject.Properties.Name | Should -Contain "wideBlastRadius"
        $u = $r.Json.units[0]
        foreach ($f in @("path", "name", "scope", "mode", "status", "template", "parameters", "reasons", "previewOnly")) {
            $u.PSObject.Properties.Name | Should -Contain $f -Because "run-gate.sh reads .$f"
        }
    }

    It "selects only adoption units, which is what a drift run is about" {
        $r = Invoke-Select -Mode "adoption"
        $r.ExitCode | Should -Be 0
        @($r.Json.units).Count | Should -Be 1
        $r.Json.units[0].mode | Should -Be "adoption"
    }

    It "filters by stage, which is what makes the nightly/weekly split possible" {
        # ADR-0010: prod-stage nightly, everything else weekly. If stage
        # filtering breaks, prod silently stops being checked daily.
        $prod = Invoke-Select -Stage "prod"
        @($prod.Json.units).Count | Should -Be 0
        $nonprod = Invoke-Select -Stage "nonprod"
        @($nonprod.Json.units).Count | Should -Be 4
        foreach ($u in $nonprod.Json.units) { $u.stage | Should -Be "nonprod" }
    }

    It "combines mode and stage" {
        $r = Invoke-Select -Mode "managed" -Stage "nonprod"
        @($r.Json.units).Count | Should -Be 4
        $r.Json.selector.mode | Should -Be "managed"
        $r.Json.selector.stage | Should -Be "nonprod"
    }

    It "reports an empty selection as success, not failure" {
        # Nothing matching is a normal state (e.g. no prod units adopted yet).
        # Failing here would make the scheduled run red for no reason.
        $r = Invoke-Select -Mode "adoption" -Stage "nonprod"
        $r.ExitCode | Should -Be 0
        @($r.Json.units).Count | Should -Be 0
        $r.Json.totalUnits | Should -Be 5
    }

    It "records what it selected on, so a drift report says why a unit is in it" {
        $r = Invoke-Select -Mode "adoption"
        $r.Json.units[0].reasons -join " " | Should -Match "selected: mode=adoption"
    }

    It "rejects an unknown argument rather than silently selecting everything" {
        & bash $script:Select --nope 2>$null | Out-Null
        $LASTEXITCODE | Should -Be 1
    }

    It "hands run-gate a list it can actually preview" {
        # The two scripts are only useful composed; this proves the handoff.
        $sel = Join-Path $TestDrive "sel-$([guid]::NewGuid()).json"
        $env:PIKE_REPO_ROOT = $script:UnitFixture
        try { & bash $script:Select --mode managed --stage nonprod 2>$null | Set-Content $sel }
        finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }

        $env:WHATIF_GATE_AZ = $script:SelStubAz
        $env:WHATIF_STUB_FIXTURE = Join-Path $script:Fixtures "create-and-ignore.json"
        $env:WHATIF_STUB_LOG = Join-Path $TestDrive "az-$([guid]::NewGuid()).log"
        $env:WHATIF_STUB_FAIL = ""
        $env:PIKE_REPO_ROOT = $script:UnitFixture
        $md = Join-Path $TestDrive "sel-gate-$([guid]::NewGuid()).md"
        try {
            & bash (Join-Path $PSScriptRoot "run-gate.sh") --units $sel --concurrency 3 --markdown $md 2>$null | Out-Null
            $code = $LASTEXITCODE
        } finally {
            Remove-Item Env:WHATIF_GATE_AZ, Env:WHATIF_STUB_FIXTURE, Env:WHATIF_STUB_FAIL, Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue
        }
        $code | Should -BeIn @(0, 2)
        (Get-Content $md -Raw) | Should -Match "Affected deployment units: 4 of 5"
    }
}

Describe "run-gate.sh" {
    BeforeAll {
        # Stub az: logs its args, then emits a fixture (or fails) per env.
        $script:StubAz = Join-Path $TestDrive "az"
        Set-Content -Path $script:StubAz -Value @'
#!/usr/bin/env bash
echo "$*" >> "$WHATIF_STUB_LOG"
if [ -n "${WHATIF_STUB_FAIL:-}" ]; then
  echo "ERROR: (ResourceGroupNotFound) Resource group 'rg-missing' could not be found." >&2
  exit 1
fi
cat "$WHATIF_STUB_FIXTURE"
'@
        & chmod +x $script:StubAz

        # Same shape affected-units.sh emits (ci/units/affected-units.sh).
        function New-Units {
            param([string]$Scope = "resourceGroup", [string]$Mode = "managed", [string]$Status = "active",
                  [bool]$Wide = $false, [int]$Count = 1, [string]$Location = "eastus2", [bool]$PreviewOnly = $false)
            $path = Join-Path $TestDrive "units-$([guid]::NewGuid()).json"
            # (1..0 counts down in PowerShell, so guard the empty case explicitly.)
            $indexes = if ($Count -gt 0) { 1..$Count } else { @() }
            $units = @($indexes | ForEach-Object { @{
                path = "workloads/demo/nonprod/rg-demo-$_"; name = "demo-nonprod-rg-demo-$_"; scope = $Scope
                mode = $Mode; stage = "nonprod"; status = $Status
                subscriptionId = "22222222-2222-2222-2222-222222222222"; resourceGroup = "rg-demo-$_"; location = $Location
                template = "workloads/demo/nonprod/rg-demo-$_/main.bicep"; parameters = "workloads/demo/nonprod/rg-demo-$_/main.bicepparam"
                dependsOn = @(); reasons = @("changed: workloads/demo/nonprod/rg-demo-$_/main.bicepparam"); previewOnly = $PreviewOnly
            } })
            @{ base = "origin/main"; changedFiles = 1; totalUnits = 5; global = $false; threshold = 10; wideBlastRadius = $Wide; units = $units } |
                ConvertTo-Json -Depth 6 | Set-Content -Path $path
            return $path
        }

        function Invoke-RunGate {
            param([string]$Units = "", [string]$Fixture = "create-and-ignore.json", [switch]$Fail, [string]$Allow = "", [string]$RepoRoot = "", [int]$Concurrency = 0, [string[]]$Extra = @())
            $env:WHATIF_GATE_AZ = $script:StubAz
            $env:WHATIF_STUB_FIXTURE = Join-Path $script:Fixtures $Fixture
            $env:WHATIF_STUB_LOG = Join-Path $TestDrive "az-$([guid]::NewGuid()).log"
            $env:WHATIF_STUB_FAIL = if ($Fail) { "1" } else { "" }
            if ($RepoRoot) { $env:PIKE_REPO_ROOT = $RepoRoot }
            $md = Join-Path $TestDrive "gate-$([guid]::NewGuid()).md"
            try {
                $unitArgs = if ($Units) { @("--units", $Units) } else { @() }
                if ($Concurrency -gt 0) { $unitArgs += @("--concurrency", "$Concurrency") }
                $unitArgs += $Extra
                $stdout = & bash $script:RunGate @unitArgs --allow $Allow --markdown $md 2>$null
                $code = $LASTEXITCODE
            } finally {
                Remove-Item Env:WHATIF_GATE_AZ, Env:WHATIF_STUB_FIXTURE, Env:WHATIF_STUB_FAIL, Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue
            }
            $azArgs = if (Test-Path $env:WHATIF_STUB_LOG) { Get-Content $env:WHATIF_STUB_LOG -Raw } else { "" }
            return [PSCustomObject]@{ ExitCode = $code; Stdout = ($stdout -join "`n"); AzArgs = $azArgs; Markdown = (Get-Content $md -Raw -ErrorAction SilentlyContinue) }
        }
    }

    It "produces a byte-identical report at any concurrency (ADR-0010)" {
        # The whole safety argument for running what-if concurrently is that
        # only the waiting overlaps: results are still evaluated in index
        # order. If this ever diverges, the drift report stops being
        # comparable run to run.
        $units = New-Units -Count 6
        $serial = Invoke-RunGate -Units $units -Concurrency 1
        $parallel = Invoke-RunGate -Units $units -Concurrency 4
        $parallel.ExitCode | Should -Be $serial.ExitCode
        $parallel.Markdown | Should -BeExactly $serial.Markdown
    }

    It "still previews every unit when the count does not divide by the concurrency" {
        # 7 units at concurrency 3 leaves a remainder of 1; an off-by-one in
        # the window loop would silently skip the tail.
        $run = Invoke-RunGate -Units (New-Units -Count 7) -Concurrency 3
        $run.ExitCode | Should -Be 0
        ($run.AzArgs -split "`n" | Where-Object { $_ -match "deployment group what-if" }).Count | Should -Be 7
        foreach ($i in 1..7) { $run.Markdown | Should -Match "rg-demo-$i" }
    }

    It "starts the next call as soon as any call finishes, not when a whole batch does" {
        # 2026-10-29, PR #259: fixed batches of 8 waited for the slowest
        # call in each, ~43s per batch against ~18s per call, 55 minutes for
        # 613 units. Here unit 1 only finishes once three other units have,
        # at concurrency 2. Batches would pair it with unit 2 and wait on it
        # (it gives up after 10s and says so); a rolling window keeps unit 1
        # running while units 2, 3, 4 go through the other slot.
        $stub = Join-Path $TestDrive "az-rolling"
        $done = Join-Path $TestDrive "done-$([guid]::NewGuid())"
        New-Item -ItemType Directory -Path $done | Out-Null
        Set-Content -Path $stub -Value @"
#!/usr/bin/env bash
case "`$*" in
  *"rg-demo-1 "*)
    for _ in `$(seq 1 100); do
      [ "`$(ls '$done' | wc -l)" -ge 3 ] && { cat "`$WHATIF_STUB_FIXTURE"; exit 0; }
      sleep 0.1
    done
    echo "ERROR: (StubTimeout) unit 1 waited for a batch" >&2; exit 1 ;;
  *) n=`$(echo "`$*" | sed -E 's/.*rg-demo-([0-9]+).*/\1/'); touch "$done/`$n"; cat "`$WHATIF_STUB_FIXTURE" ;;
esac
"@
        & chmod +x $stub
        $env:WHATIF_GATE_AZ = $stub
        $env:WHATIF_STUB_FIXTURE = Join-Path $script:Fixtures "create-and-ignore.json"
        $md = Join-Path $TestDrive "roll-$([guid]::NewGuid()).md"
        try {
            & bash $script:RunGate --units (New-Units -Count 5) --concurrency 2 --markdown $md 2>$null | Out-Null
            $code = $LASTEXITCODE
        } finally { Remove-Item Env:WHATIF_GATE_AZ, Env:WHATIF_STUB_FIXTURE -ErrorAction SilentlyContinue }
        (Get-Content $md -Raw) | Should -Not -Match "StubTimeout"
        $code | Should -Be 0
    }

    It "never has more calls in flight than the concurrency" {
        $stub = Join-Path $TestDrive "az-count"
        $live = Join-Path $TestDrive "live-$([guid]::NewGuid())"
        $peak = Join-Path $TestDrive "peak-$([guid]::NewGuid()).log"
        New-Item -ItemType Directory -Path $live | Out-Null
        Set-Content -Path $stub -Value @"
#!/usr/bin/env bash
touch "$live/`$`$"
ls '$live' | wc -l >> '$peak'
sleep 0.3
rm -f "$live/`$`$"
cat "`$WHATIF_STUB_FIXTURE"
"@
        & chmod +x $stub
        $env:WHATIF_GATE_AZ = $stub
        $env:WHATIF_STUB_FIXTURE = Join-Path $script:Fixtures "create-and-ignore.json"
        $md = Join-Path $TestDrive "peak-$([guid]::NewGuid()).md"
        try {
            & bash $script:RunGate --units (New-Units -Count 9) --concurrency 3 --markdown $md 2>$null | Out-Null
            $LASTEXITCODE | Should -Be 0
        } finally { Remove-Item Env:WHATIF_GATE_AZ, Env:WHATIF_STUB_FIXTURE -ErrorAction SilentlyContinue }
        $counts = Get-Content $peak | ForEach-Object { [int]$_.Trim() }
        $counts.Count | Should -Be 9
        ($counts | Measure-Object -Maximum).Maximum | Should -BeLessOrEqual 3
    }

    It "lists static-only units (ps-rule.yaml) without previewing them" {
        # affected-units.sh marks units staticOnly when only ps-rule.yaml
        # touched them: PSRule re-checks them, what-if has nothing to find.
        $path = New-Units -Count 3
        $json = Get-Content $path -Raw | ConvertFrom-Json
        foreach ($i in 1, 2) { $json.units[$i] | Add-Member -NotePropertyName staticOnly -NotePropertyValue $true; $json.units[$i].previewOnly = $true; $json.units[$i].reasons = @("static: ps-rule.yaml") }
        $json | ConvertTo-Json -Depth 6 | Set-Content -Path $path
        $run = Invoke-RunGate -Units $path -Concurrency 2
        $run.ExitCode | Should -Be 0
        ($run.AzArgs -split "`n" | Where-Object { $_ -match "deployment group what-if" }).Count | Should -Be 1
        $run.AzArgs | Should -Match "rg-demo-1 "
        $run.Markdown | Should -Match "rg-demo-2``.*lint and PSRule only: no what-if"
        $run.Markdown | Should -Match "rg-demo-3``.*lint and PSRule only: no what-if"
    }

    It "rejects a concurrency that is not a positive integer" {
        foreach ($bad in @("0", "-2", "abc")) {
            $md = Join-Path $TestDrive "c-$([guid]::NewGuid()).md"
            & bash $script:RunGate --units (New-Units) --concurrency $bad --markdown $md 2>$null | Out-Null
            $LASTEXITCODE | Should -Be 1 -Because "'$bad' is not a usable concurrency"
        }
    }

    It "defaults to serial when no --concurrency is given" {
        # The script default stays 1 so a bare invocation is predictable.
        # CI does not rely on that default: every workflow passes the flag
        # explicitly, which the next test pins down.
        $run = Invoke-RunGate -Units (New-Units -Count 2)
        $run.ExitCode | Should -Be 0
        $run.AzArgs | Should -Match "rg-demo-1"
        $run.AzArgs | Should -Match "rg-demo-2"
    }

    It "every workflow that runs the gate passes --concurrency" {
        # Regression guard, not style. PR #126 previewed ~307 units serially
        # and took 55 minutes, because iac-ci.yml called run-gate.sh without
        # the flag while the feature had existed for days. A workflow that
        # silently falls back to serial is the failure mode worth catching,
        # and nothing else in CI would notice.
        $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
        $hits = @()
        foreach ($wf in (Get-ChildItem (Join-Path $root ".github/workflows") -Filter *.yml)) {
            $text = Get-Content $wf.FullName -Raw
            if ($text -notmatch 'run-gate\.sh') { continue }
            $hits += $wf.Name
            $text | Should -Match '--concurrency' -Because "$($wf.Name) runs the gate, so it must not fall back to serial"
        }
        $hits.Count | Should -BeGreaterThan 0 -Because "the workflows that run the gate should be discoverable"
    }

    It "recovers the real error when the az CLI discards it (--debug retry)" {
        # az 2.88.0 crashes re-reading a consumed HTTP response when ARM
        # returns a template error, so the report gets a traceback and
        # nothing about the cause. Twelve units once failed this way on a
        # plain AuthorizationFailed. This stub reproduces that exactly:
        # crash on the normal call, reveal the cause only under --debug.
        $stub = Join-Path $TestDrive "az-crash"
        Set-Content -Path $stub -Value @'
#!/usr/bin/env bash
case "$*" in
  *--debug*)
    echo "azure.core.exceptions.HttpResponseError: (AuthorizationFailed) The client 'x' does not have authorization to perform action 'Microsoft.Resources/deployments/whatIf/action' over scope '/subscriptions/s/resourcegroups/rg'." >&2
    exit 1 ;;
  *)
    echo "ERROR: The command failed with an unexpected error. Here is the traceback:" >&2
    echo "RuntimeError: The content for this response was already consumed" >&2
    exit 1 ;;
esac
'@
        & chmod +x $stub
        $env:WHATIF_GATE_AZ = $stub
        $md = Join-Path $TestDrive "crash-$([guid]::NewGuid()).md"
        try {
            & bash $script:RunGate --units (New-Units) --markdown $md 2>$null | Out-Null
            $code = $LASTEXITCODE
        } finally { Remove-Item Env:WHATIF_GATE_AZ -ErrorAction SilentlyContinue }

        $code | Should -Be 2 -Because "a what-if that could not run is a block, never a skip"
        $report = Get-Content $md -Raw
        $report | Should -Match "AuthorizationFailed" -Because "the cause must reach the report"
        $report | Should -Match "whatIf/action"
        $report | Should -Match "recovered with --debug"
    }

    It "reports a what-if-error when the --debug retry finds no HttpResponseError line" {
        # 2026-10-30, PR #259: a disabled subscription raised
        # ResourceExistsError (ReadOnlyDisabledSubscription). The recovery
        # grep for "HttpResponseError:" found nothing, pipefail + set -e
        # killed the fetch before it wrote a result, and the whole gate
        # "failed to run" instead of blocking with the cause. Run serially
        # (no --concurrency), the path that used to crash.
        $stub = Join-Path $TestDrive "az-disabled"
        Set-Content -Path $stub -Value @'
#!/usr/bin/env bash
case "$*" in
  *--debug*)
    echo "azure.core.exceptions.ResourceExistsError: (ReadOnlyDisabledSubscription) The subscription 's' is disabled and therefore marked as read only." >&2
    echo "Message: The subscription 's' is disabled and therefore marked as read only." >&2
    exit 1 ;;
  *)
    echo "ERROR: The command failed with an unexpected error. Here is the traceback:" >&2
    echo "ERROR: The content for this response was already consumed" >&2
    exit 1 ;;
esac
'@
        & chmod +x $stub
        $env:WHATIF_GATE_AZ = $stub
        $md = Join-Path $TestDrive "disabled-$([guid]::NewGuid()).md"
        try {
            & bash $script:RunGate --units (New-Units -Count 2) --markdown $md 2>$null | Out-Null
            $code = $LASTEXITCODE
        } finally { Remove-Item Env:WHATIF_GATE_AZ -ErrorAction SilentlyContinue }

        $code | Should -Be 2 -Because "a what-if that could not run is a block, not a crash of the gate"
        $report = Get-Content $md -Raw
        $report | Should -Match "disabled and therefore marked as read only"
        $report | Should -Match "rg-demo-2" -Because "the units after the failing one must still be evaluated"
    }

    It "leaves an ordinary what-if failure alone" {
        # Only the CLI-crash signature triggers the retry; a normal ARM
        # error is already legible and must not be re-run.
        $run = Invoke-RunGate -Units (New-Units) -Fail
        $run.ExitCode | Should -Be 2
        $run.Markdown | Should -Match "ResourceGroupNotFound"
        $run.Markdown | Should -Not -Match "recovered with --debug"
    }

    It "previews each unit with its RG, subscription, template and param file" {
        $run = Invoke-RunGate -Units (New-Units)
        $run.ExitCode | Should -Be 0
        $run.AzArgs | Should -Match "deployment group what-if"
        $run.AzArgs | Should -Match "--resource-group rg-demo-1"
        $run.AzArgs | Should -Match "--subscription 22222222-2222-2222-2222-222222222222"
        $run.AzArgs | Should -Match "workloads/demo/nonprod/rg-demo-1/main.bicep "
        $run.AzArgs | Should -Match "workloads/demo/nonprod/rg-demo-1/main.bicepparam"
        $run.AzArgs | Should -Match "--no-pretty-print"
        # ADR-0008 A: plan identities are read-only, so what-if must skip the
        # caller's deploy-permission check.
        $run.AzArgs | Should -Match "--validation-level providerNoRbac"
        $run.Markdown | Should -Match "Affected deployment units: 1 of 5"
        $run.Markdown | Should -Match "PASS"
    }

    It "previews every unit in the list" {
        $run = Invoke-RunGate -Units (New-Units -Count 3)
        @($run.AzArgs.Trim() -split "`n").Count | Should -Be 3
    }

    It "exits 2 when a unit is blocked" {
        (Invoke-RunGate -Units (New-Units) -Fixture "resource-delete.json").ExitCode | Should -Be 2
    }

    It "applies each unit's own mode" {
        (Invoke-RunGate -Units (New-Units -Mode "adoption") -Fixture "adoption-drift.json").ExitCode | Should -Be 2
        (Invoke-RunGate -Units (New-Units -Mode "managed") -Fixture "adoption-drift.json").ExitCode | Should -Be 0
    }

    It "passes --allow through to the evaluator" {
        (Invoke-RunGate -Units (New-Units) -Fixture "resource-delete.json" -Allow "resource-delete").ExitCode | Should -Be 0
    }

    It "never exits 0 when the az call itself crashes partway (bash 3.2 fail-open regression, 2026-09-27)" {
        # An az wrapper that dies on an unbound variable: under macOS's bash
        # 3.2, a script with an EXIT trap used to exit 0 here, so a crashed
        # gate looked like a pass.
        $units = New-Units
        $out = & bash -c "broken_az() { echo `"`$UNSET_THING_FOR_TEST`" >/dev/null; }; export -f broken_az; WHATIF_GATE_AZ=broken_az bash '$($script:RunGate)' --units '$units' >/dev/null 2>&1; echo `$?"
        [int]($out | Select-Object -Last 1) | Should -Not -Be 0
    }

    It "turns a failed az what-if call into a blocking what-if-error, never a skip" {
        $run = Invoke-RunGate -Units (New-Units) -Fail
        $run.ExitCode | Should -Be 2
        ($run.Stdout | ConvertFrom-Json).findings[0].rule | Should -Be "what-if-error"
        $run.Markdown | Should -Match "ResourceGroupNotFound"
    }

    It "skips planned units (no subscription yet) but lists them in the report" {
        $run = Invoke-RunGate -Units (New-Units -Status "planned")
        $run.ExitCode | Should -Be 0
        $run.AzArgs | Should -BeNullOrEmpty
        $run.Markdown | Should -Match "planned: no subscription yet, what-if skipped"
    }

    It "skips disabled units (read-only subscription) but lists them in the report" {
        # 2026-10-30: a disabled subscription makes ARM refuse the what-if
        # itself (ReadOnlyDisabledSubscription), a what-if-error no label can
        # override, so every full-tenant preview was blocked until the unit
        # said so in code.
        $run = Invoke-RunGate -Units (New-Units -Status "disabled")
        $run.ExitCode | Should -Be 0
        $run.AzArgs | Should -BeNullOrEmpty
        $run.Markdown | Should -Match "disabled subscription: what-if skipped"
    }

    It "calls out a wide blast radius in the report" {
        (Invoke-RunGate -Units (New-Units -Wide $true)).Markdown | Should -Match "wide blast radius"
    }

    It "reports zero affected units clearly and previews nothing" {
        $run = Invoke-RunGate -Units (New-Units -Count 0)
        $run.ExitCode | Should -Be 0
        $run.Markdown | Should -Match "No deployment units affected"
        $run.AzArgs | Should -BeNullOrEmpty
    }

    It "rejects a malformed --units file" {
        $bad = Join-Path $TestDrive "bad-units.json"
        Set-Content -Path $bad -Value '{"nope": true}'
        (Invoke-RunGate -Units $bad).ExitCode | Should -Be 1
    }

    It "previews a subscription unit with a subscription-scope what-if (ADR-0007 Phase 4)" {
        $run = Invoke-RunGate -Units (New-Units -Scope "subscription")
        $run.ExitCode | Should -Be 0
        $run.AzArgs | Should -Match "^deployment sub what-if "
        $run.AzArgs | Should -Match "--subscription 22222222-2222-2222-2222-222222222222"
        $run.AzArgs | Should -Match "--location eastus2"
        $run.AzArgs | Should -Match "--validation-level providerNoRbac"
        $run.AzArgs | Should -Not -Match "--resource-group"
    }

    It "refuses a subscription unit without a location, rather than guessing" {
        (Invoke-RunGate -Units (New-Units -Scope "subscription" -Location "")).ExitCode | Should -Be 1
    }

    It "rejects <_> scope, which it doesn't support yet, rather than skipping it" -ForEach @("managementGroup", "tenant") {
        (Invoke-RunGate -Units (New-Units -Scope $_)).ExitCode | Should -Be 1
    }

    Context "without --units: every active unit in the repo" {
        BeforeAll {
            $script:MiniRepo = Join-Path $TestDrive "mini-repo"
            $unit = Join-Path $script:MiniRepo "workloads/demo/nonprod/rg-demo-a"
            New-Item -ItemType Directory -Path (Join-Path $script:MiniRepo "modules/m"), $unit -Force | Out-Null
            "param x string" | Set-Content (Join-Path $script:MiniRepo "modules/m/main.bicep")
            "using '../../../../modules/m/main.bicep'`nparam x = 'y'" | Set-Content (Join-Path $unit "main.bicepparam")
            @{ name = "demo-nonprod-rg-demo-a"; scope = "resourceGroup"; subscriptionId = "33333333-3333-3333-3333-333333333333"
               resourceGroup = "rg-demo-a"; mode = "managed"; stage = "nonprod"
               stack = @{ actionOnUnmanage = "detachAll"; denySettingsMode = "none" } } | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $unit "unit.json")
        }

        It "discovers and previews the repo's units" {
            $run = Invoke-RunGate -RepoRoot $script:MiniRepo
            $run.ExitCode | Should -Be 0
            $run.AzArgs | Should -Match "--resource-group rg-demo-a"
            $run.AzArgs | Should -Match "--subscription 33333333-3333-3333-3333-333333333333"
            $run.Markdown | Should -Match "all units \(no --units given\)"
        }

        It "refuses to run if the repo's units are invalid" {
            $broken = Join-Path $TestDrive "broken-repo"
            Copy-Item $script:MiniRepo $broken -Recurse
            '{"name": "x"}' | Set-Content (Join-Path $broken "workloads/demo/nonprod/rg-demo-a/unit.json")
            (Invoke-RunGate -RepoRoot $broken).ExitCode | Should -Be 1
        }
    }

    Context "a new unit whose grant instance creates its resource group (onboarding-preview.sh)" {
        BeforeAll {
            # A mini repo: one unit, and a stand-in grant module with an
            # instance for it. Compiled with the real az bicep; only the
            # what-if and `group exists` calls go to the stub.
            $script:OnbRepo = Join-Path $TestDrive "onboarding-repo"
            $unit = Join-Path $script:OnbRepo "workloads/demo/nonprod/rg-demo-1"
            $grant = Join-Path $script:OnbRepo "modules/iac-deploy-workloads-nonprod-rg-grant"
            New-Item -ItemType Directory -Path (Join-Path $script:OnbRepo "modules/m"), $unit, (Join-Path $grant "instances") -Force | Out-Null
            "param x string`nresource kv 'Microsoft.KeyVault/vaults@2023-07-01' existing = { name: x }" | Set-Content (Join-Path $script:OnbRepo "modules/m/main.bicep")
            "using '../../../../modules/m/main.bicep'`nparam x = 'y'" | Set-Content (Join-Path $unit "main.bicepparam")
            @"
targetScope = 'subscription'
param appResourceGroupName string
param createAppResourceGroup bool = false
param appResourceGroupLocation string = ''
resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = if (createAppResourceGroup) {
  name: appResourceGroupName
  location: appResourceGroupLocation
}
"@ | Set-Content (Join-Path $grant "main.bicep")
            $script:OnbInstance = Join-Path $grant "instances/demo-nonprod-rg-demo-1.bicepparam"
            $script:OnbCreates = "using '../main.bicep'`nparam appResourceGroupName = 'rg-demo-1'`nparam createAppResourceGroup = true`nparam appResourceGroupLocation = 'eastus2'"
            $script:OnbUnitParams = Join-Path $unit "main.bicepparam"

            # Stub az: `group exists` answers WHATIF_STUB_RG_EXISTS ("error"
            # fails the call); everything else is the what-if fixture.
            $script:OnbAz = Join-Path $TestDrive "az-onboarding"
            Set-Content -Path $script:OnbAz -Value @'
#!/usr/bin/env bash
echo "$*" >> "$WHATIF_STUB_LOG"
case "$1 $2" in
  "group exists")
    [ "$WHATIF_STUB_RG_EXISTS" = "error" ] && { echo "ERROR: (AuthorizationFailed)" >&2; exit 1; }
    echo "$WHATIF_STUB_RG_EXISTS"; exit 0 ;;
esac
cat "$WHATIF_STUB_FIXTURE"
'@
            & chmod +x $script:OnbAz

            function Invoke-Onboarding {
                param([string]$Exists, [string]$Instance = $script:OnbCreates)
                if ($null -eq $Instance) { Remove-Item $script:OnbInstance -ErrorAction SilentlyContinue }
                else { $Instance | Set-Content $script:OnbInstance }
                $units = New-Units
                $env:WHATIF_STUB_RG_EXISTS = $Exists
                $saved = $script:StubAz
                $script:StubAz = $script:OnbAz
                try { return Invoke-RunGate -Units $units -RepoRoot $script:OnbRepo }
                finally { $script:StubAz = $saved; Remove-Item Env:WHATIF_STUB_RG_EXISTS -ErrorAction SilentlyContinue }
            }
        }

        It "previews the grant instance and the unit together at subscription scope while the RG doesn't exist" {
            $run = Invoke-Onboarding -Exists "false"
            $run.ExitCode | Should -Be 0
            $run.AzArgs | Should -Match "group exists --name rg-demo-1 --subscription 22222222-2222-2222-2222-222222222222"
            $run.AzArgs | Should -Match "deployment sub what-if --validation-level providerNoRbac --subscription 22222222-2222-2222-2222-222222222222 --location eastus2 --template-file "
            $run.AzArgs | Should -Not -Match "deployment group what-if"
            $run.AzArgs | Should -Not -Match "--parameters"
            $run.Markdown | Should -Match "its resource group doesn't exist yet, so this previews its grant instance"
        }

        It "previews the unit as usual once the RG exists" {
            $run = Invoke-Onboarding -Exists "true"
            $run.AzArgs | Should -Match "deployment group what-if .*--resource-group rg-demo-1"
            $run.AzArgs | Should -Not -Match "deployment sub what-if"
            $run.Markdown | Should -Not -Match "doesn't exist yet"
        }

        It "falls back to the plain what-if, which blocks on a missing RG, when it can't tell whether the RG exists" {
            $run = Invoke-Onboarding -Exists "error"
            $run.AzArgs | Should -Match "deployment group what-if"
            $run.AzArgs | Should -Not -Match "deployment sub what-if"
        }

        It "never looks for the RG of a unit <Case>" -ForEach @(
            @{ Case = "without a grant instance"; Instance = $null }
            @{ Case = "whose instance doesn't create its RG"; Instance = "using '../main.bicep'`nparam appResourceGroupName = 'rg-demo-1'" }
        ) {
            $run = Invoke-Onboarding -Exists "false" -Instance $Instance
            $run.AzArgs | Should -Not -Match "group exists"
            $run.AzArgs | Should -Match "deployment group what-if"
        }

        It "blocks with the reason when the instance names another RG" {
            $run = Invoke-Onboarding -Exists "false" -Instance ($script:OnbCreates.Replace("'rg-demo-1'", "'rg-other'"))
            $run.ExitCode | Should -Be 2
            ($run.Stdout | ConvertFrom-Json).findings[0].rule | Should -Be "what-if-error"
            $run.Markdown | Should -Match "grants 'rg-other', not the unit's resource group 'rg-demo-1'"
        }

        It "nests the grant instance first and the unit after it, each with inner scope and its compiled parameters" {
            $script:OnbCreates | Set-Content $script:OnbInstance
            $out = Join-Path $TestDrive "wrapper-$([guid]::NewGuid()).json"
            $loc = & bash (Join-Path $PSScriptRoot "onboarding-preview.sh") --instance $script:OnbInstance --unit-params $script:OnbUnitParams `
                --unit-name "demo-nonprod-rg-demo-1" --resource-group "rg-demo-1" --out $out 2>$null
            $LASTEXITCODE | Should -Be 0
            $loc | Should -Be "eastus2"
            $w = Get-Content $out -Raw | ConvertFrom-Json -AsHashtable
            $w['$schema'] | Should -Match "subscriptionDeploymentTemplate"
            $w.resources.Count | Should -Be 2
            $w.resources[0].name | Should -Be "onboard-demo-nonprod-rg-demo-1"
            $w.resources[0].ContainsKey("resourceGroup") | Should -BeFalse
            $w.resources[0].properties.parameters.createAppResourceGroup.value | Should -BeTrue
            $w.resources[1].name | Should -Be "unit-demo-nonprod-rg-demo-1"
            $w.resources[1].resourceGroup | Should -Be "rg-demo-1"
            $w.resources[1].dependsOn | Should -Be @("[subscriptionResourceId('Microsoft.Resources/deployments', 'onboard-demo-nonprod-rg-demo-1')]")
            $w.resources[1].properties.parameters.x.value | Should -Be "y"
            foreach ($r in $w.resources) { $r.properties.expressionEvaluationOptions.scope | Should -Be "inner" }
        }
        It "never passes a compiled template on the command line (Linux allows 128 KiB per argument; macOS doesn't check, so the next test alone can't catch it locally)" {
            $code = (Get-Content (Join-Path $PSScriptRoot "onboarding-preview.sh") | Where-Object { $_ -notmatch '^\s*#' }) -join "`n"
            $code | Should -Not -Match "--argjson"
            $code | Should -Match "--slurpfile grants"
            $code | Should -Match "--slurpfile units"
        }

        It "handles a unit whose compiled template is bigger than one command-line argument may be (rg-unittrack-*, 2026-11-10)" {
            # Over Linux's 128 KiB per-argument limit, as a real
            # app-platform-stack unit is. jq --argjson failed on it.
            $big = Join-Path $script:OnbRepo "modules/big"
            New-Item -ItemType Directory -Path $big -Force | Out-Null
            # Four 60 000-character outputs: Bicep refuses one literal over 128 KiB.
            $pads = (1..4 | ForEach-Object { "output pad$_ string = '$('p' * 60000)'" }) -join "`n"
            "param x string`n$pads`nresource kv 'Microsoft.KeyVault/vaults@2023-07-01' existing = { name: x }" | Set-Content (Join-Path $big "main.bicep")
            $bigUnit = Join-Path $script:OnbRepo "workloads/demo/nonprod/rg-demo-1/big.bicepparam"
            "using '../../../../modules/big/main.bicep'`nparam x = 'y'" | Set-Content $bigUnit
            $script:OnbCreates | Set-Content $script:OnbInstance
            $out = Join-Path $TestDrive "wrapper-big.json"
            & bash (Join-Path $PSScriptRoot "onboarding-preview.sh") --instance $script:OnbInstance --unit-params $bigUnit `
                --unit-name "demo-nonprod-rg-demo-1" --resource-group "rg-demo-1" --out $out 2>$null | Out-Null
            $LASTEXITCODE | Should -Be 0
            (Get-Item $out).Length | Should -BeGreaterThan 200000
            $w = Get-Content $out -Raw | ConvertFrom-Json -AsHashtable
            foreach ($i in 1..4) { $w.resources[1].properties.template.outputs["pad$i"].value.Length | Should -Be 60000 }
        }
    }

    Context "saved what-if results (--save-raw / --reuse-raw)" {
        It "saves each successful result under the unit's name, and never a failed one" {
            $dir = Join-Path $TestDrive "save-$([guid]::NewGuid())"; New-Item -ItemType Directory $dir | Out-Null
            $ok = Invoke-RunGate -Units (New-Units -Count 2) -Extra @("--save-raw", $dir)
            $ok.ExitCode | Should -Be 0
            (Get-ChildItem $dir -Name | Sort-Object) | Should -Be @("demo-nonprod-rg-demo-1.json", "demo-nonprod-rg-demo-2.json")
            Get-Content (Join-Path $dir "demo-nonprod-rg-demo-1.json") -Raw | Should -Be (Get-Content (Join-Path $script:Fixtures "create-and-ignore.json") -Raw)

            $dir2 = Join-Path $TestDrive "save-$([guid]::NewGuid())"; New-Item -ItemType Directory $dir2 | Out-Null
            Invoke-RunGate -Units (New-Units -Count 1) -Fail -Extra @("--save-raw", $dir2) | Out-Null
            @(Get-ChildItem $dir2).Count | Should -Be 0 -Because "a reused result must be a real plan"
        }

        It "judges a preview-only unit from its saved result without calling what-if, and says so" {
            $dir = Join-Path $TestDrive "reuse-$([guid]::NewGuid())"; New-Item -ItemType Directory $dir | Out-Null
            Copy-Item (Join-Path $script:Fixtures "resource-delete.json") (Join-Path $dir "demo-nonprod-rg-demo-1.json")
            @{ sha = "abcdef1234567"; createdAt = "2026-11-01T05:30:00Z" } | ConvertTo-Json | Set-Content (Join-Path $dir "meta.json")
            # The stub would answer a clean plan; the saved one deletes a resource.
            $run = Invoke-RunGate -Units (New-Units -Count 1 -PreviewOnly $true) -Fixture "create-and-ignore.json" -Extra @("--reuse-raw", $dir)
            $run.AzArgs | Should -Not -Match "what-if"
            $run.ExitCode | Should -Be 2 -Because "the saved plan's delete is judged with the current rules"
            $run.Markdown | Should -Match "1 of 1 previewed unit\(s\) were judged from the nightly what-if snapshot taken 2026-11-01T05:30:00Z \(commit abcdef1\)"
        }

        It "gives the same verdict and report from a saved result as from a fresh what-if" {
            $dir = Join-Path $TestDrive "reuse-$([guid]::NewGuid())"; New-Item -ItemType Directory $dir | Out-Null
            $units = New-Units -Count 3 -PreviewOnly $true
            Invoke-RunGate -Units $units -Fixture "modify-property-removal.json" -Extra @("--save-raw", $dir) | Out-Null
            $fresh = Invoke-RunGate -Units $units -Fixture "modify-property-removal.json"
            $reused = Invoke-RunGate -Units $units -Fixture "create-and-ignore.json" -Extra @("--reuse-raw", $dir)
            $reused.ExitCode | Should -Be $fresh.ExitCode
            # Identical apart from the note saying the snapshot was used.
            ($reused.Markdown -replace "(?m)^> .*nightly what-if snapshot.*\r?\n\r?\n", "") | Should -BeExactly $fresh.Markdown
        }

        It "previews fresh a unit the PR really affects, even with a saved result" {
            $dir = Join-Path $TestDrive "reuse-$([guid]::NewGuid())"; New-Item -ItemType Directory $dir | Out-Null
            Copy-Item (Join-Path $script:Fixtures "resource-delete.json") (Join-Path $dir "demo-nonprod-rg-demo-1.json")
            $run = Invoke-RunGate -Units (New-Units -Count 1 -PreviewOnly $false) -Fixture "create-and-ignore.json" -Extra @("--reuse-raw", $dir)
            $run.AzArgs | Should -Match "deployment group what-if"
            $run.ExitCode | Should -Be 0
            $run.Markdown | Should -Not -Match "nightly what-if snapshot"
        }

        It "previews fresh a preview-only unit with no saved result" {
            $dir = Join-Path $TestDrive "reuse-$([guid]::NewGuid())"; New-Item -ItemType Directory $dir | Out-Null
            $run = Invoke-RunGate -Units (New-Units -Count 1 -PreviewOnly $true) -Extra @("--reuse-raw", $dir)
            $run.AzArgs | Should -Match "deployment group what-if"
        }

        It "refuses a --reuse-raw or --save-raw that isn't a directory" {
            (Invoke-RunGate -Units (New-Units -Count 1) -Extra @("--reuse-raw", (Join-Path $TestDrive "nope"))).ExitCode | Should -Be 1
            (Invoke-RunGate -Units (New-Units -Count 1) -Extra @("--save-raw", (Join-Path $TestDrive "nope"))).ExitCode | Should -Be 1
        }
    }
}

Describe "what-if-snapshot-reuse.sh" {
    BeforeAll {
        $script:Reuse = Join-Path $PSScriptRoot "what-if-snapshot-reuse.sh"
        # 2026-11-01T12:00:00Z; the snapshot below is 6.5 hours older.
        $script:Now = 1793534400

        function Invoke-Reuse {
            param([string[]]$Pr, [string[]]$Main = @(), [string]$CreatedAt = "2026-11-01T05:30:00Z", [string[]]$Saved = @(), [switch]$NoMeta)
            $dir = Join-Path $TestDrive "reuse-$([guid]::NewGuid())"
            $raw = Join-Path $dir "raw"
            New-Item -ItemType Directory $raw -Force | Out-Null
            ($Pr -join "`n") | Set-Content (Join-Path $dir "pr.txt")
            ($Main -join "`n") | Set-Content (Join-Path $dir "main.txt")
            if (-not $NoMeta) { @{ sha = "abc"; createdAt = $CreatedAt } | ConvertTo-Json | Set-Content (Join-Path $raw "meta.json") }
            foreach ($n in $Saved) { "{}" | Set-Content (Join-Path $raw "$n.json") }
            $env:NOW_EPOCH = "$script:Now"
            try {
                $out = & bash $script:Reuse --pr-changed (Join-Path $dir "pr.txt") --main-changed (Join-Path $dir "main.txt") --raw $raw 2>&1
                $code = $LASTEXITCODE
            } finally { Remove-Item Env:NOW_EPOCH -ErrorAction SilentlyContinue }
            $left = @(Get-ChildItem $raw -Name | Where-Object { $_ -ne "meta.json" } | ForEach-Object { $_ -replace "\.json$", "" })
            return [pscustomobject]@{ ExitCode = $code; Output = ($out -join "`n"); Left = $left }
        }
    }

    It "allows reuse when the PR changes only judging files" {
        $r = Invoke-Reuse -Pr @("ci/what-if-gate/noise.json", "ci/what-if-gate/evaluate-what-if.sh", "ci/what-if-gate/fixtures/new.json")
        $r.ExitCode | Should -Be 0 -Because $r.Output
    }

    It "refuses when the PR changes no judging file" {
        (Invoke-Reuse -Pr @("workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam")).ExitCode | Should -Be 3
    }

    It "refuses when the PR also changes a global file that changes what-if output (<File>)" -ForEach @(
        @{ File = "ci/what-if-gate/run-gate.sh" }
        @{ File = "bicepconfig.json" }
        @{ File = "ci/units/affected-units.sh" }
    ) {
        $r = Invoke-Reuse -Pr @("ci/what-if-gate/noise.json", $File)
        $r.ExitCode | Should -Be 3
        $r.Output | Should -Match "global file"
    }

    It "refuses a snapshot that is too old or has no meta.json" {
        (Invoke-Reuse -Pr @("ci/what-if-gate/noise.json") -CreatedAt "2026-10-30T05:30:00Z").ExitCode | Should -Be 3
        (Invoke-Reuse -Pr @("ci/what-if-gate/noise.json") -NoMeta).ExitCode | Should -Be 3
    }

    It "refuses when a global file changed on main since the snapshot" {
        (Invoke-Reuse -Pr @("ci/what-if-gate/noise.json") -Main @("bicepconfig.json")).ExitCode | Should -Be 3
    }

    It "drops saved results for units that changed on main since the snapshot, and keeps the rest" {
        $r = Invoke-Reuse -Pr @("ci/what-if-gate/noise.json") -Main @("workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam") `
            -Saved @("mdm-nonprod-rg-mdm-dev", "mdm-nonprod-rg-mdm-shared")
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Left | Should -Be @("mdm-nonprod-rg-mdm-shared")
    }
}

Describe "run-gate.sh with dns-record-owners.sh" {
    BeforeAll {
        # One stub for all three calls run-gate can make here: the what-if,
        # the Resource Graph lookup and the subnet lookup.
        $script:E2eAz = Join-Path $TestDrive "az-e2e"
        Set-Content -Path $script:E2eAz -Value @'
#!/usr/bin/env bash
echo "$*" >> "$WHATIF_STUB_LOG"
case "$*" in
  *"what-if"*) cat "$WHATIF_STUB_FIXTURE" ;;
  rest*) echo '[{"id":"/x/flexibleServers/dotkonnekt-pike-postgres-dev","zoneId":"/subscriptions/00000000-0000-0000-0000-000000000000/resourcegroups/rg-dns-privatelink/providers/microsoft.network/privatednszones/privatelink.postgres.database.azure.com","fqdn":"dotkonnekt-pike-postgres-dev.postgres.database.azure.com","subnetId":"/x/subnets/s"},{"id":"/x/flexibleServers/dotkonnekt-pike-postgres-uat","zoneId":"/subscriptions/00000000-0000-0000-0000-000000000000/resourcegroups/rg-dns-privatelink/providers/microsoft.network/privatednszones/privatelink.postgres.database.azure.com","fqdn":"dotkonnekt-pike-postgres-uat.postgres.database.azure.com","subnetId":"/x/subnets/u"}]' ;;
  *"subnets/s"*) echo "10.240.56.128/28" ;;
  *"subnets/u"*) echo "10.240.58.128/28" ;;
  *) exit 1 ;;
esac
'@
        $script:E2eDig = Join-Path $TestDrive "dig-e2e"
        Set-Content -Path $script:E2eDig -Value @'
#!/usr/bin/env bash
case "$*" in
  *postgres-dev*) echo "b43fd6705213.privatelink.postgres.database.azure.com." ;;
  *postgres-uat*) echo "d3f2e6a81128.privatelink.postgres.database.azure.com." ;;
esac
'@
        & chmod +x $script:E2eAz $script:E2eDig

        function Invoke-E2e([string]$Mode) {
            $units = Join-Path $TestDrive "units-e2e-$Mode.json"
            @{ totalUnits = 1; wideBlastRadius = $false; units = @(@{
                path = "workloads/shared-services/prod/rg-dns-privatelink"; name = "shared-services-prod-rg-dns-privatelink"; scope = "resourceGroup"
                mode = $Mode; stage = "prod"; status = "active"; subscriptionId = "00000000-0000-0000-0000-000000000000"; resourceGroup = "rg-dns-privatelink"
                location = "eastus2"; template = "x/main.bicep"; parameters = "x/main.bicepparam"; reasons = @("test"); previewOnly = $false }) } |
                ConvertTo-Json -Depth 6 | Set-Content $units
            $env:WHATIF_GATE_AZ = $script:E2eAz; $env:WHATIF_GATE_DIG = $script:E2eDig
            $env:WHATIF_STUB_FIXTURE = Join-Path $script:Fixtures "adoption-dns-record-ip.json"
            $env:WHATIF_STUB_LOG = Join-Path $TestDrive "e2e-$([guid]::NewGuid()).log"
            $md = Join-Path $TestDrive "e2e-$([guid]::NewGuid()).md"
            try {
                & bash $script:RunGate --units $units --markdown $md 2>$null | Out-Null
                $code = $LASTEXITCODE
            } finally { Remove-Item Env:WHATIF_GATE_AZ, Env:WHATIF_GATE_DIG, Env:WHATIF_STUB_FIXTURE -ErrorAction SilentlyContinue }
            [PSCustomObject]@{ ExitCode = $code; Calls = @(Get-Content $env:WHATIF_STUB_LOG); Markdown = (Get-Content -Raw $md) }
        }
    }

    It "passes an adoption unit whose only drift is Azure moving its Postgres records, and says so in the report" {
        $run = Invoke-E2e -Mode adoption
        $run.ExitCode | Should -Be 0
        @($run.Calls | Where-Object { $_ -like "rest*" }).Count | Should -Be 1
        $run.Markdown | Should -Match "service-managed-record"
        $run.Markdown | Should -Match "dotkonnekt-pike-postgres-dev"
        $run.Markdown | Should -Match "dotkonnekt-pike-postgres-uat"
    }

    It "doesn't look up owners for a managed unit" {
        $run = Invoke-E2e -Mode managed
        $run.ExitCode | Should -Be 0
        @($run.Calls | Where-Object { $_ -like "rest*" }).Count | Should -Be 0
    }
}

# Whole-tenant previews (Joel, 2026-11-09): a unit the PR doesn't change
# is judged by main's gate and this PR's on the same what-if output, and
# blocks only when they disagree. Found 2026-11-08: gate PRs (#358, #361,
# #365) were blocked by live drift and a paused serverless database in
# units they don't touch.
Describe "run-gate.sh: unchanged units judged against main's gate" {
    BeforeAll {
        # Stub az: a what-if prints WHATIF_STUB_FIXTURE, or, when the
        # fixture is a failed what-if, prints its error and fails, as az does.
        $script:CmpAz = Join-Path $TestDrive "az-compare"
        Set-Content -Path $script:CmpAz -Value @'
#!/usr/bin/env bash
if [ "$(jq -r '.status // empty' "$WHATIF_STUB_FIXTURE")" = "Failed" ]; then
  jq -r .error.message "$WHATIF_STUB_FIXTURE" >&2; exit 1
fi
cat "$WHATIF_STUB_FIXTURE"
'@
        & chmod +x $script:CmpAz

        # A repo whose ref "main-gate" holds main's gate: this checkout's
        # evaluator and noise file, or a stand-in evaluator that always
        # passes or always blocks (a gate change that flips a verdict).
        function New-BaselineRepo([string]$Evaluator = "") {
            $root = Join-Path $TestDrive "baseline-$([guid]::NewGuid())"
            $gate = Join-Path $root "ci/what-if-gate"
            New-Item -ItemType Directory -Path $gate -Force | Out-Null
            Copy-Item (Join-Path $PSScriptRoot "noise.json") $gate
            if ($Evaluator) { Set-Content (Join-Path $gate "evaluate-what-if.sh") $Evaluator }
            else { Copy-Item (Join-Path $PSScriptRoot "evaluate-what-if.sh") $gate }
            & git -C $root init -q -b main-gate
            & git -C $root -c user.email=t@t -c user.name=t add -A
            & git -C $root -c user.email=t@t -c user.name=t commit -q -m gate
            return $root
        }

        function New-TenantUnits([bool]$PreviewOnly, [string[]]$GlobalFiles = @("ci/what-if-gate/run-gate.sh")) {
            $path = Join-Path $TestDrive "units-cmp-$([guid]::NewGuid()).json"
            @{ totalUnits = 1; global = $true; globalFiles = $GlobalFiles; wideBlastRadius = $false; units = @(@{
                path = "workloads/it/prod/rg-avd"; name = "it-prod-rg-avd"; scope = "resourceGroup"; mode = "adoption"; stage = "prod"
                status = "active"; subscriptionId = "00000000-0000-0000-0000-000000000000"; resourceGroup = "rg-avd"; location = "eastus"
                template = "x/main.bicep"; parameters = "x/main.bicepparam"; reasons = @("test"); previewOnly = $PreviewOnly }) } |
                ConvertTo-Json -Depth 6 | Set-Content $path
            return $path
        }

        function Invoke-Compare {
            param([string]$Fixture, [bool]$PreviewOnly = $true, [string]$Evaluator = "", [string[]]$GlobalFiles = @("ci/what-if-gate/run-gate.sh"))
            $env:WHATIF_GATE_AZ = $script:CmpAz
            $env:WHATIF_STUB_FIXTURE = Join-Path $script:Fixtures $Fixture
            $env:PIKE_REPO_ROOT = New-BaselineRepo $Evaluator
            $env:WHATIF_GATE_BASELINE_REF = "main-gate"
            $md = Join-Path $TestDrive "cmp-$([guid]::NewGuid()).md"
            $err = Join-Path $TestDrive "cmp-$([guid]::NewGuid()).err"
            try {
                & bash $script:RunGate --units (New-TenantUnits $PreviewOnly $GlobalFiles) --markdown $md 2>$err | Out-Null
                $code = $LASTEXITCODE
            } finally {
                Remove-Item Env:WHATIF_GATE_AZ, Env:WHATIF_STUB_FIXTURE, Env:PIKE_REPO_ROOT, Env:WHATIF_GATE_BASELINE_REF -ErrorAction SilentlyContinue
            }
            return [PSCustomObject]@{ ExitCode = $code; Markdown = (Get-Content -Raw $md); Stderr = (Get-Content -Raw $err) }
        }

        $script:AlwaysPass = "#!/usr/bin/env bash`necho '{""verdict"":""pass""}'`nexit 0"
        $script:AlwaysBlock = "#!/usr/bin/env bash`necho '{""verdict"":""block""}'`nexit 2"
    }

    It "an unchanged unit with drift under both gates: a warning, not a block" {
        $run = Invoke-Compare -Fixture "adoption-drift.json"
        $run.ExitCode | Should -Be 0
        $run.Markdown | Should -Match "Not blocking this PR"
        $run.Markdown | Should -Match "adoption-drift"
        $run.Stderr | Should -Match "::warning::it-prod-rg-avd: blocked under main's gate too"
    }

    It "a what-if error on an unchanged unit (a paused serverless database): a warning" {
        $run = Invoke-Compare -Fixture "what-if-error-paused-database.json"
        $run.ExitCode | Should -Be 0
        $run.Markdown | Should -Match "what-if-error"
        $run.Markdown | Should -Match "Not blocking this PR"
    }

    It "a gate change that flips an unchanged unit's verdict blocks (<Case>)" -ForEach @(
        @{ Case = "main passes, this PR blocks"; Fixture = "adoption-drift.json"; Main = "pass"; Pr = "block" }
        @{ Case = "main blocks, this PR passes"; Fixture = "adoption-zero-diff.json"; Main = "block"; Pr = "pass" }
    ) {
        $evaluator = if ($Main -eq "pass") { $script:AlwaysPass } else { $script:AlwaysBlock }
        $run = Invoke-Compare -Fixture $Fixture -Evaluator $evaluator
        $run.ExitCode | Should -Be 2
        $run.Markdown | Should -Match "this PR's gate changes this unit's verdict\*\* \(main: $Main, this PR: $Pr\)"
        $run.Stderr | Should -Match "::error::it-prod-rg-avd: this PR's gate changes its verdict"
    }

    It "an unchanged unit both gates pass: no note" {
        $run = Invoke-Compare -Fixture "adoption-zero-diff.json"
        $run.ExitCode | Should -Be 0
        $run.Markdown | Should -Not -Match "Not blocking|changes this unit's verdict"
    }

    It "a unit the PR changes is judged as before: <Case> blocks" -ForEach @(
        @{ Case = "drift"; Fixture = "adoption-drift.json" }
        @{ Case = "a what-if error"; Fixture = "what-if-error-paused-database.json" }
    ) {
        # Even with main's gate passing everything: a changed unit isn't compared.
        $run = Invoke-Compare -Fixture $Fixture -PreviewOnly $false -Evaluator $script:AlwaysPass
        $run.ExitCode | Should -Be 2
        $run.Markdown | Should -Not -Match "Not blocking|changes this unit's verdict"
    }

    It "doesn't compare when a global change isn't under ci/ (bicepconfig.json changes the what-if output itself)" {
        $run = Invoke-Compare -Fixture "adoption-drift.json" -GlobalFiles @("ci/what-if-gate/noise.json", "bicepconfig.json")
        $run.ExitCode | Should -Be 2
        $run.Markdown | Should -Not -Match "Not blocking"
    }

    It "judges as before, and says so, when main's gate can't be read" {
        $env:WHATIF_GATE_AZ = $script:CmpAz
        $env:WHATIF_STUB_FIXTURE = Join-Path $script:Fixtures "adoption-drift.json"
        $env:PIKE_REPO_ROOT = New-BaselineRepo
        $env:WHATIF_GATE_BASELINE_REF = "no-such-ref"
        $err = Join-Path $TestDrive "cmp-$([guid]::NewGuid()).err"
        try {
            & bash $script:RunGate --units (New-TenantUnits $true) 2>$err | Out-Null
            $code = $LASTEXITCODE
        } finally {
            Remove-Item Env:WHATIF_GATE_AZ, Env:WHATIF_STUB_FIXTURE, Env:PIKE_REPO_ROOT, Env:WHATIF_GATE_BASELINE_REF -ErrorAction SilentlyContinue
        }
        $code | Should -Be 2
        Get-Content -Raw $err | Should -Match "couldn't read main's gate at no-such-ref"
    }
}
