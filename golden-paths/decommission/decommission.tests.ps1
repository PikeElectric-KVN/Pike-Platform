#Requires -Modules Pester

<#
.SYNOPSIS
Offline tests for golden-paths/decommission/teardown.sh (issue #536,
ADR-0009). az is replaced by fixtures/fake-az.sh, which answers from a JSON
description of Azure and logs every call, so each test checks both the
report and exactly what would have been run.

Run: Invoke-Pester golden-paths/decommission/decommission.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Script = Join-Path $PSScriptRoot "teardown.sh"
    $script:FakeAz = Join-Path $PSScriptRoot "fixtures/fake-az.sh"
    $script:Sub = "03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"
    $script:Rg = "rg-crewsync-dev"

    function New-Group([hashtable]$Tags = @{ Environment = "dev"; ManagedBy = "pike-platform" }, [string]$ManagedBy = $null) {
        @{ name = $script:Rg; location = "eastus2"; tags = $Tags; managedBy = $ManagedBy }
    }

    function Invoke-Teardown {
        param(
            [string]$Mode = "plan",
            [string]$Stage = "nonprod",
            [string]$Confirm = "",
            [hashtable]$State = @{},
            [string[]]$Units = @()
        )
        $dir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid())
        New-Item -ItemType Directory -Path $dir | Out-Null
        foreach ($u in $Units) {
            $ud = Join-Path $dir "workloads/field-services/nonprod/$u"
            New-Item -ItemType Directory -Path $ud -Force | Out-Null
            @{ name = "u"; scope = "resourceGroup"; resourceGroup = $u; subscriptionId = $script:Sub } |
                ConvertTo-Json | Set-Content (Join-Path $ud "unit.json")
        }
        if (-not $State.ContainsKey("group")) { $State.group = New-Group }
        $statePath = Join-Path $dir "state.json"
        $State | ConvertTo-Json -Depth 8 | Set-Content $statePath
        $log = Join-Path $dir "az.log"
        New-Item -ItemType File -Path $log | Out-Null
        $env:FAKE_AZ_STATE = $statePath
        $env:FAKE_AZ_LOG = $log
        $env:REPO_ROOT = $dir
        $env:AZ = $script:FakeAz
        try {
            $out = & bash $script:Script $Mode $script:Sub $script:Rg $Stage $Confirm 2>$null
            $code = $LASTEXITCODE
        } finally {
            Remove-Item Env:FAKE_AZ_STATE, Env:FAKE_AZ_LOG, Env:REPO_ROOT, Env:AZ -ErrorAction SilentlyContinue
        }
        [PSCustomObject]@{
            ExitCode = $code
            Report   = ($out -join "`n" | ConvertFrom-Json)
            Calls    = @(Get-Content $log)
        }
    }
}

Describe "teardown.sh plan" {
    It "inventories the group and changes nothing" {
        $r = Invoke-Teardown -State @{ resources = @(
            @{ name = "kv-crewsync-dev-abc"; type = "Microsoft.KeyVault/vaults" },
            @{ name = "ca-crewsync-dev"; type = "Microsoft.App/containerApps" }
        ) }
        $r.ExitCode | Should -Be 0
        $r.Report.result | Should -Be "PLAN"
        $r.Report.resourceCount | Should -Be 2
        $r.Report.keptByAzure[0] | Should -Match "kv-crewsync-dev-abc.*never purges"
        $r.Calls | Where-Object { $_ -match "^(tag update|group delete)" } | Should -BeNullOrEmpty
    }

    It "reports nothing to do when the group is already gone" {
        $r = Invoke-Teardown -State @{ group = $null }
        $r.ExitCode | Should -Be 0
        $r.Report.result | Should -Be "NOTHING TO DO"
    }

    It "fails when the subscription can't be read" {
        $r = Invoke-Teardown -State @{ group = $null; accountOk = $false }
        $r.ExitCode | Should -Be 1
        $r.Report.result | Should -Be "FAILED"
    }

    It "lists groups Azure created for something in it" {
        $r = Invoke-Teardown -State @{ groups = @(
            @{ name = "ME_cae_crewsync"; managedBy = "/subscriptions/$($script:Sub)/resourceGroups/$($script:Rg)/providers/Microsoft.App/managedEnvironments/cae" },
            @{ name = "rg-other"; managedBy = $null }
        ) }
        $r.Report.azureOwnedGroups | Should -Be @("ME_cae_crewsync")
    }
}

Describe "teardown.sh refusals" {
    It "refuses while a unit still declares the group, naming the unit" {
        $r = Invoke-Teardown -Units @($script:Rg)
        $r.ExitCode | Should -Be 3
        $r.Report.result | Should -Be "REFUSED"
        $r.Report.refused[0] | Should -Match "workloads/field-services/nonprod/rg-crewsync-dev/unit.json"
    }

    It "matches the unit's group and subscription regardless of case" {
        $r = Invoke-Teardown -Units @("RG-CrewSync-Dev")
        $r.Report.result | Should -Be "REFUSED"
    }

    It "ignores a unit for a different group" {
        (Invoke-Teardown -Units @("rg-crewsync-qa")).Report.result | Should -Be "PLAN"
    }

    It "refuses an Azure-owned group" {
        $r = Invoke-Teardown -State @{ group = (New-Group -ManagedBy "/subscriptions/x/resourceGroups/y/providers/Microsoft.App/managedEnvironments/z") }
        $r.Report.result | Should -Be "REFUSED"
        $r.Report.refused[0] | Should -Match "managed by"
    }

    It "refuses a locked group, and never removes the lock" {
        $r = Invoke-Teardown -Mode destroy -Confirm "destroy-rg-crewsync-dev" -State @{ locks = @(@{ name = "keep"; level = "CanNotDelete" }) }
        $r.ExitCode | Should -Be 3
        $r.Report.refused[0] | Should -Match "keep \(CanNotDelete\)"
        $r.Calls | Where-Object { $_ -match "^(lock delete|tag update|group delete)" } | Should -BeNullOrEmpty
    }

    It "refuses a prod-tagged group without the prod stage" {
        $r = Invoke-Teardown -State @{ group = (New-Group -Tags @{ environment = "Prod" }) }
        $r.Report.result | Should -Be "REFUSED"
        $r.Report.refused[0] | Should -Match "Environment=prod"
    }

    It "plans a prod-tagged group under the prod stage" {
        (Invoke-Teardown -Stage prod -State @{ group = (New-Group -Tags @{ Environment = "prod" }) }).Report.result | Should -Be "PLAN"
    }

    It "refuses destroy without the exact confirmation" {
        foreach ($c in @("", "destroy-rg-crewsync-qa", "DESTROY-rg-crewsync-dev", "rg-crewsync-dev")) {
            $r = Invoke-Teardown -Mode destroy -Confirm $c
            $r.ExitCode | Should -Be 3 -Because "confirm '$c'"
            $r.Calls | Where-Object { $_ -match "^group delete" } | Should -BeNullOrEmpty -Because "confirm '$c'"
        }
    }

    It "rejects a malformed subscription or group before calling Azure" {
        $out = & bash $script:Script plan "not-a-guid" "rg" nonprod 2>&1
        $LASTEXITCODE | Should -Be 2
    }
}

Describe "teardown.sh destroy" {
    It "tags the group, deletes it and reports what Azure kept" {
        $r = Invoke-Teardown -Mode destroy -Confirm "destroy-rg-crewsync-dev" -State @{
            resources     = @(@{ name = "kv-crewsync-dev-abc"; type = "Microsoft.KeyVault/vaults" })
            deletedVaults = @(@{ name = "kv-crewsync-dev-abc"; properties = @{ scheduledPurgeDate = "2027-02-21T00:00:00Z" } },
                              @{ name = "kv-someone-else"; properties = @{ scheduledPurgeDate = "2027-01-01T00:00:00Z" } })
        }
        $r.ExitCode | Should -Be 0
        $r.Report.result | Should -Be "DESTROYED"
        $tag = [array]::IndexOf($r.Calls, ($r.Calls | Where-Object { $_ -match "^tag update" }))
        $del = [array]::IndexOf($r.Calls, ($r.Calls | Where-Object { $_ -match "^group delete" }))
        $tag | Should -BeGreaterOrEqual 0
        $del | Should -BeGreaterThan $tag -Because "the group is marked Deleting before it is deleted"
        $r.Calls[$tag] | Should -Match "--operation Merge --tags PikeState=Deleting"
        $r.Calls[$del] | Should -Match "--name rg-crewsync-dev --yes"
        $r.Report.softDeletedVaults.name | Should -Be @("kv-crewsync-dev-abc")
        $r.Calls | Where-Object { $_ -match "purge|account subscription cancel" } | Should -BeNullOrEmpty
    }

    It "says clean-up is needed when an Azure-owned group is left behind" {
        $owned = @{ name = "ME_cae_crewsync"; managedBy = "/subscriptions/$($script:Sub)/resourceGroups/$($script:Rg)/providers/Microsoft.App/managedEnvironments/cae" }
        $r = Invoke-Teardown -Mode destroy -Confirm "destroy-rg-crewsync-dev" -State @{ groups = @($owned) }
        $r.Report.result | Should -Be "CLEAN-UP NEEDED"
        $r.Report.leftoverAzureOwnedGroups | Should -Be @("ME_cae_crewsync")
    }

    It "deletes nothing when the Deleting tag can't be written" {
        $r = Invoke-Teardown -Mode destroy -Confirm "destroy-rg-crewsync-dev" -State @{ tagFails = $true }
        $r.ExitCode | Should -Be 1
        $r.Calls | Where-Object { $_ -match "^group delete" } | Should -BeNullOrEmpty
    }

    It "reports a failed delete with Azure's error" {
        $r = Invoke-Teardown -Mode destroy -Confirm "destroy-rg-crewsync-dev" -State @{ deleteFails = $true }
        $r.ExitCode | Should -Be 1
        $r.Report.result | Should -Be "FAILED"
        $r.Report.error | Should -Match "Conflict"
    }
}
