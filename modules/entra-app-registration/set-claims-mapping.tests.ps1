#Requires -Modules Pester

<#
.SYNOPSIS
Tests for modules/entra-app-registration/set-claims-mapping.ps1. Microsoft
Graph is mocked, so no Azure or Graph access is needed; runs in CI.

.DESCRIPTION
2026-11-04: Pole Audit's API needs the employee id in its access tokens, and
Bicep's Graph extension can't declare a claims-mapping policy. These pin what
keeps the script safe to re-run against the live tenant:
- the definition keeps the basic claim set and maps each attribute to a
  claim of the same name;
- it creates, reuses or updates one named policy, never a duplicate;
- it attaches the policy once, and never replaces another policy already on
  the service principal;
- it refuses an API without acceptMappedClaims, which would stop Entra
  issuing tokens for it (AADSTS50146);
- -WhatIf writes nothing.

Run: Invoke-Pester modules/entra-app-registration/set-claims-mapping.tests.ps1 -Output Detailed
#>

BeforeAll {
    # Pester can only mock a command that exists. CI has no Graph module.
    if (-not (Get-Command Invoke-MgGraphRequest -ErrorAction SilentlyContinue)) {
        function global:Invoke-MgGraphRequest { param($Method, $Uri, $Body) }
    }
    . (Join-Path $PSScriptRoot 'set-claims-mapping.ps1')

    # Where Graph PowerShell is installed and signed in, a call no test mocks
    # would reach the real tenant. Fail it instead.
    Mock Invoke-MgGraphRequest { throw "Unmocked Graph call: $Method $Uri" }

    $script:Attributes = @('employeeid', 'givenname', 'surname')
    $script:Definition = New-ClaimsMappingDefinition -UserAttributes $script:Attributes
    $script:PolicyName = 'Pike: employee id and name in access tokens'

    function Get-Writes { Get-MockCallCount }
}

Describe "New-ClaimsMappingDefinition" {
    It "keeps the basic claim set and maps each user attribute to a claim of the same name" {
        $d = ($script:Definition | ConvertFrom-Json -AsHashtable).ClaimsMappingPolicy
        $d.Version | Should -Be 1
        $d.IncludeBasicClaimSet | Should -BeExactly 'true'
        $d.ClaimsSchema.Count | Should -Be 3
        foreach ($c in $d.ClaimsSchema) {
            $c.Source | Should -BeExactly 'user'
            $c.JwtClaimType | Should -BeExactly $c.ID
        }
        @($d.ClaimsSchema.ID) | Should -BeExactly $script:Attributes
    }

    It "never maps to the restricted OIDC names given_name and family_name" {
        $script:Definition | Should -Not -Match '"(given_name|family_name)"'
    }
}

Describe "Assert-AcceptsMappedClaims" {
    It "refuses an API without acceptMappedClaims, before writing anything" {
        Mock Invoke-MgGraphRequest { @{ displayName = 'Pole Audit API (dev)'; api = @{ acceptMappedClaims = $false } } }
        { Assert-AcceptsMappedClaims -ApiAppId 'app-1' } | Should -Throw '*acceptMappedClaims*'
        Should -Invoke Invoke-MgGraphRequest -Times 0 -ParameterFilter { $Method -ne 'GET' }
    }

    It "passes an API that accepts mapped claims" {
        Mock Invoke-MgGraphRequest { @{ displayName = 'Pole Audit API (dev)'; api = @{ acceptMappedClaims = $true } } }
        Assert-AcceptsMappedClaims -ApiAppId 'app-1' | Should -Be 'Pole Audit API (dev)'
    }
}

Describe "Set-ClaimsMappingPolicy" {
    It "creates the policy when none of that name exists" {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'GET' } { @{ value = @(@{ id = 'other'; displayName = 'Someone else'; definition = @('{}') }) } }
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'POST' } { @{ id = 'new-policy' } }
        Set-ClaimsMappingPolicy -DisplayName $script:PolicyName -Definition $script:Definition | Should -Be 'new-policy'
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'POST' -and $Uri -eq 'v1.0/policies/claimsMappingPolicies' -and
            ($Body | ConvertFrom-Json).displayName -eq $script:PolicyName
        }
    }

    It "reuses an identical policy, even when its JSON is formatted differently" {
        $reformatted = ($script:Definition | ConvertFrom-Json | ConvertTo-Json -Depth 10)  # pretty-printed
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'GET' } { @{ value = @(@{ id = 'p1'; displayName = $script:PolicyName; definition = @($reformatted) }) } }
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -ne 'GET' } { }
        Set-ClaimsMappingPolicy -DisplayName $script:PolicyName -Definition $script:Definition | Should -Be 'p1'
        Should -Invoke Invoke-MgGraphRequest -Times 0 -ParameterFilter { $Method -ne 'GET' }
    }

    It "updates the definition of an existing policy that differs" {
        $old = New-ClaimsMappingDefinition -UserAttributes @('employeeid')
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'GET' } { @{ value = @(@{ id = 'p1'; displayName = $script:PolicyName; definition = @($old) }) } }
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -ne 'GET' } { }
        Set-ClaimsMappingPolicy -DisplayName $script:PolicyName -Definition $script:Definition | Should -Be 'p1'
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter { $Method -eq 'PATCH' -and $Uri -eq 'v1.0/policies/claimsMappingPolicies/p1' }
        Should -Invoke Invoke-MgGraphRequest -Times 0 -ParameterFilter { $Method -eq 'POST' }
    }

    It "follows paging to find an existing policy" {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'GET' -and $Uri -eq 'v1.0/policies/claimsMappingPolicies' } { @{ value = @(); '@odata.nextLink' = 'next-page' } }
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'GET' -and $Uri -eq 'next-page' } { @{ value = @(@{ id = 'p2'; displayName = $script:PolicyName; definition = @($script:Definition) }) } }
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -ne 'GET' } { }
        Set-ClaimsMappingPolicy -DisplayName $script:PolicyName -Definition $script:Definition | Should -Be 'p2'
        Should -Invoke Invoke-MgGraphRequest -Times 0 -ParameterFilter { $Method -ne 'GET' }
    }

    It "refuses to pick between duplicate policies of the same name" {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'GET' } { @{ value = @(
            @{ id = 'p1'; displayName = $script:PolicyName; definition = @($script:Definition) },
            @{ id = 'p2'; displayName = $script:PolicyName; definition = @($script:Definition) }) } }
        { Set-ClaimsMappingPolicy -DisplayName $script:PolicyName -Definition $script:Definition } | Should -Throw '*More than one*'
    }

    It "writes nothing under -WhatIf" {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'GET' } { @{ value = @() } }
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -ne 'GET' } { @{ id = 'should-not-happen' } }
        Set-ClaimsMappingPolicy -DisplayName $script:PolicyName -Definition $script:Definition -WhatIf | Should -BeNullOrEmpty
        Should -Invoke Invoke-MgGraphRequest -Times 0 -ParameterFilter { $Method -ne 'GET' }
    }
}

Describe "Add-PolicyToServicePrincipal" {
    BeforeEach {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Uri -like "v1.0/servicePrincipals(appId=*" } { @{ id = 'sp-1'; displayName = 'Pole Audit API (dev)' } }
        Mock Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'POST' } { }
    }

    It "attaches the policy by reference when the service principal has none" {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Uri -eq 'v1.0/servicePrincipals/sp-1/claimsMappingPolicies' } { @{ value = @() } }
        Add-PolicyToServicePrincipal -ApiAppId 'app-1' -PolicyId 'p1'
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'POST' -and $Uri -eq 'v1.0/servicePrincipals/sp-1/claimsMappingPolicies/$ref' -and
            ($Body | ConvertFrom-Json).'@odata.id' -eq 'https://graph.microsoft.com/v1.0/policies/claimsMappingPolicies/p1'
        }
    }

    It "does nothing when the policy is already attached" {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Uri -eq 'v1.0/servicePrincipals/sp-1/claimsMappingPolicies' } { @{ value = @(@{ id = 'p1'; displayName = $script:PolicyName }) } }
        Add-PolicyToServicePrincipal -ApiAppId 'app-1' -PolicyId 'p1'
        Should -Invoke Invoke-MgGraphRequest -Times 0 -ParameterFilter { $Method -eq 'POST' }
    }

    It "never replaces a different policy already on the service principal" {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Uri -eq 'v1.0/servicePrincipals/sp-1/claimsMappingPolicies' } { @{ value = @(@{ id = 'other'; displayName = 'Another team''s policy' }) } }
        { Add-PolicyToServicePrincipal -ApiAppId 'app-1' -PolicyId 'p1' } | Should -Throw "*Another team's policy*"
        Should -Invoke Invoke-MgGraphRequest -Times 0 -ParameterFilter { $Method -eq 'POST' }
    }

    It "writes nothing under -WhatIf" {
        Mock Invoke-MgGraphRequest -ParameterFilter { $Uri -eq 'v1.0/servicePrincipals/sp-1/claimsMappingPolicies' } { @{ value = @() } }
        Add-PolicyToServicePrincipal -ApiAppId 'app-1' -PolicyId 'p1' -WhatIf
        Should -Invoke Invoke-MgGraphRequest -Times 0 -ParameterFilter { $Method -eq 'POST' }
    }
}
