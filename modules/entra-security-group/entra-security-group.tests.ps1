#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/entra-security-group and its instances. No Azure
or Graph access needed; runs in CI.

.DESCRIPTION
2026-11-04: MDM dev's vaults needed a group to hold Key Vault Secrets
Officer, so a person can seed credentials without granting themselves a
role by hand. These tests pin what keeps such groups safe to redeploy:
- security groups, not Microsoft 365 or mail-enabled ones;
- owners appended and members never touched, so a deploy can't add or
  remove anyone;
- a uniqueName derived from mailNickname, so a redeploy updates the same
  group instead of creating another;
- never referenced by a unit, since the pipeline can't process Graph.

Run: Invoke-Pester modules/entra-security-group/entra-security-group.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/entra-security-group/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:Group = $script:Arm.resources.securityGroups

    function Get-InstanceParameters([string]$Name) {
        $out = & az bicep build-params --file (Join-Path $PSScriptRoot "instances/$Name.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for instances/$Name.bicepparam" }
        ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    }
    $script:Mdm = Get-InstanceParameters "mdm-nonprod-secrets-officers"
    $script:FieldServices = Get-InstanceParameters "field-services-nonprod-secrets-officers"
    $script:FsProd = Get-InstanceParameters "field-services-prod-secrets-officers"
    $script:UnitTrackDevs = Get-InstanceParameters "field-services-nonprod-unittrack-developers"
}

Describe "modules/entra-security-group" {
    It "creates security groups, not Microsoft 365 or mail-enabled ones" {
        $script:Group.properties.securityEnabled | Should -BeTrue
        $script:Group.properties.mailEnabled | Should -BeFalse
        $script:Group.properties.ContainsKey("groupTypes") | Should -BeFalse
    }

    It "appends owners and never sets members" {
        $script:Group.properties.owners.relationshipSemantics | Should -Be "append"
        $script:Group.properties.ContainsKey("members") | Should -BeFalse
    }

    It "derives uniqueName from mailNickname, so a redeploy finds the same group" {
        $script:Group.properties.uniqueName | Should -Match "guid\('entra-security-group', parameters\('groups'\)\[copyIndex\(\)\]\.mailNickname\)"
    }

    It "requires at least one group and one owner" {
        $script:Arm.parameters.groups.minLength | Should -Be 1
        $script:Arm.parameters.ownerIds.minLength | Should -Be 1
    }

    It "is referenced by no deployment unit (the pipeline can't process Graph)" {
        $hits = Get-ChildItem -Path (Join-Path $script:RepoRoot "workloads") -Recurse -Include unit.json, *.bicep |
            Select-String -SimpleMatch "entra-security-group"
        @($hits).Count | Should -Be 0
    }
}

Describe "instance: mdm-nonprod-secrets-officers" {
    It "creates exactly the MDM non-prod Secrets Officers group" {
        @($script:Mdm.groups.value).Count | Should -Be 1
        $script:Mdm.groups.value[0].displayName | Should -BeExactly "Azure - MDM Non-Prod Secrets Officers"
        $script:Mdm.groups.value[0].mailNickname | Should -BeExactly "azure-mdm-nonprod-secrets-officers"
    }

    It "names owners by object ID" {
        foreach ($id in $script:Mdm.ownerIds.value) {
            $id | Should -Match "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"
        }
    }
}

Describe "instance: field-services-nonprod-secrets-officers" {
    It "creates exactly the Field Services non-prod Secrets Officers group" {
        @($script:FieldServices.groups.value).Count | Should -Be 1
        $script:FieldServices.groups.value[0].displayName | Should -BeExactly "Azure - Field Services Non-Prod Secrets Officers"
        $script:FieldServices.groups.value[0].mailNickname | Should -BeExactly "azure-field-services-nonprod-secrets-officers"
    }

    It "names owners by object ID" {
        foreach ($id in $script:FieldServices.ownerIds.value) {
            $id | Should -Match "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"
        }
    }

    It "doesn't share a mailNickname with another instance, so it can't redeploy over another group" {
        $script:FieldServices.groups.value[0].mailNickname | Should -Not -Be $script:Mdm.groups.value[0].mailNickname
    }
}

Describe "instance: field-services-prod-secrets-officers" {
    It "creates exactly the Field Services prod Secrets Officers group" {
        @($script:FsProd.groups.value).Count | Should -Be 1
        $script:FsProd.groups.value[0].displayName | Should -BeExactly "Azure - Field Services Prod Secrets Officers"
        $script:FsProd.groups.value[0].mailNickname | Should -BeExactly "azure-field-services-prod-secrets-officers"
    }

    It "names owners by object ID" {
        foreach ($id in $script:FsProd.ownerIds.value) {
            $id | Should -Match "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"
        }
    }

    It "doesn't share a mailNickname with another instance, so it can't redeploy over another group" {
        $script:FsProd.groups.value[0].mailNickname | Should -Not -BeIn @(
            $script:Mdm.groups.value[0].mailNickname
            $script:FieldServices.groups.value[0].mailNickname
        )
    }
}

Describe "instance: field-services-nonprod-unittrack-developers" {
    It "creates exactly UnitTrack's non-prod developers group" {
        @($script:UnitTrackDevs.groups.value).Count | Should -Be 1
        $script:UnitTrackDevs.groups.value[0].displayName | Should -BeExactly "Azure - UnitTrack Non-Prod Developers"
        $script:UnitTrackDevs.groups.value[0].mailNickname | Should -BeExactly "azure-unittrack-nonprod-developers"
    }

    It "names owners by object ID" {
        foreach ($id in $script:UnitTrackDevs.ownerIds.value) {
            $id | Should -Match "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"
        }
    }

    It "doesn't share a mailNickname with another instance, so it can't redeploy over another group" {
        $script:UnitTrackDevs.groups.value[0].mailNickname | Should -Not -BeIn @(
            $script:Mdm.groups.value[0].mailNickname
            $script:FieldServices.groups.value[0].mailNickname
            $script:FsProd.groups.value[0].mailNickname
        )
    }
}
