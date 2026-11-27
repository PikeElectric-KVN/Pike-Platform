<#
.SYNOPSIS
Adds user attributes (by default employee id, given name and surname) to the
access tokens Entra issues for an API registration, through a claims-mapping
policy attached to the API's service principal.

.DESCRIPTION
Bicep's Microsoft Graph extension has no claims-mapping policy resource, so
this is the one scripted step after deploying an API with
modules/entra-app-registration (docs/runbooks/entra-app-registration.md).

Idempotent: it creates the policy only if no policy of that name exists,
updates its definition if it differs, and attaches it only if the service
principal doesn't already have it. It refuses to:
  - run against an API deployed without acceptMappedClaims = true, because
    Entra then stops issuing tokens for it (AADSTS50146);
  - replace a different claims-mapping policy already on the service
    principal (a service principal can have only one).

Each attribute becomes a claim of the same name (employeeid, givenname,
surname). Custom names, not given_name/family_name, which Entra restricts.

Signs in with Microsoft Graph PowerShell, not the Azure CLI: the CLI's Graph
token doesn't carry Policy.ReadWrite.ApplicationConfiguration (checked
2026-11-04). Needs Application Administrator (or Global Administrator)
active in PIM.

.EXAMPLE
./set-claims-mapping.ps1 -ApiAppId <API client id> -WhatIf
./set-claims-mapping.ps1 -ApiAppId <API client id>
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    # The API registration's client id (appId), not its object id.
    [string]$ApiAppId,
    # One policy, shared by every API that wants the same claims.
    [string]$PolicyDisplayName = 'Pike: employee id and name in access tokens',
    [string[]]$UserAttributes = @('employeeid', 'givenname', 'surname')
)

function New-ClaimsMappingDefinition {
    param([string[]]$UserAttributes)
    $schema = @($UserAttributes | ForEach-Object { [ordered]@{ Source = 'user'; ID = $_; JwtClaimType = $_ } })
    $policy = [ordered]@{ ClaimsMappingPolicy = [ordered]@{ Version = 1; IncludeBasicClaimSet = 'true'; ClaimsSchema = $schema } }
    return ($policy | ConvertTo-Json -Depth 10 -Compress)
}

# Same JSON written differently (key order, spacing) compares equal.
function ConvertTo-CanonicalJson {
    param([string]$Json)
    return ($Json | ConvertFrom-Json -AsHashtable | ConvertTo-Json -Depth 10 -Compress)
}

function Get-AllPages {
    param([string]$Uri)
    $items = @()
    while ($Uri) {
        $page = Invoke-MgGraphRequest -Method GET -Uri $Uri
        $items += @($page.value)
        $Uri = $page.'@odata.nextLink'
    }
    # Unrolled into the pipeline; callers wrap the call in @() for a list.
    return $items
}

function Assert-AcceptsMappedClaims {
    param([string]$ApiAppId)
    $app = Invoke-MgGraphRequest -Method GET -Uri "v1.0/applications(appId='$ApiAppId')?`$select=displayName,api"
    if (-not $app.api.acceptMappedClaims) {
        throw "$($app.displayName) ($ApiAppId) doesn't accept mapped claims. Redeploy it with acceptMappedClaims = true first, or Entra stops issuing tokens for it (AADSTS50146)."
    }
    return $app.displayName
}

function Set-ClaimsMappingPolicy {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$DisplayName, [string]$Definition)
    $existing = @(Get-AllPages 'v1.0/policies/claimsMappingPolicies' | Where-Object { $_.displayName -eq $DisplayName })
    if ($existing.Count -gt 1) { throw "More than one claims-mapping policy is named '$DisplayName'. Remove the duplicates first." }

    if ($existing.Count -eq 0) {
        if ($PSCmdlet.ShouldProcess($DisplayName, 'Create claims-mapping policy')) {
            $created = Invoke-MgGraphRequest -Method POST -Uri 'v1.0/policies/claimsMappingPolicies' `
                -Body (@{ displayName = $DisplayName; definition = @($Definition) } | ConvertTo-Json -Depth 5)
            Write-Host "Created claims-mapping policy '$DisplayName' ($($created.id))."
            return $created.id
        }
        return $null
    }

    $policy = $existing[0]
    if ((ConvertTo-CanonicalJson $policy.definition[0]) -ne (ConvertTo-CanonicalJson $Definition)) {
        if ($PSCmdlet.ShouldProcess($DisplayName, 'Update claims-mapping policy definition')) {
            Invoke-MgGraphRequest -Method PATCH -Uri "v1.0/policies/claimsMappingPolicies/$($policy.id)" `
                -Body (@{ definition = @($Definition) } | ConvertTo-Json -Depth 5) | Out-Null
            Write-Host "Updated claims-mapping policy '$DisplayName' ($($policy.id)). Every API it is attached to gets the new claims."
        }
    }
    else {
        Write-Host "Claims-mapping policy '$DisplayName' ($($policy.id)) is already up to date."
    }
    return $policy.id
}

function Add-PolicyToServicePrincipal {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$ApiAppId, [string]$PolicyId)
    $sp = Invoke-MgGraphRequest -Method GET -Uri "v1.0/servicePrincipals(appId='$ApiAppId')?`$select=id,displayName"
    $attached = @(Get-AllPages "v1.0/servicePrincipals/$($sp.id)/claimsMappingPolicies")

    if ($PolicyId -and ($attached.id -contains $PolicyId)) {
        Write-Host "$($sp.displayName) already has the policy."
        return
    }
    if ($attached.Count -gt 0) {
        throw "$($sp.displayName) already has a different claims-mapping policy ($($attached.displayName -join ', ')). A service principal can have only one; remove it deliberately before attaching this one."
    }
    if ($PSCmdlet.ShouldProcess($sp.displayName, 'Attach claims-mapping policy')) {
        Invoke-MgGraphRequest -Method POST -Uri "v1.0/servicePrincipals/$($sp.id)/claimsMappingPolicies/`$ref" `
            -Body (@{ '@odata.id' = "https://graph.microsoft.com/v1.0/policies/claimsMappingPolicies/$PolicyId" } | ConvertTo-Json) | Out-Null
        Write-Host "Attached the policy to $($sp.displayName). New tokens carry the claims; existing ones keep working until they expire."
    }
}

# Dot-sourced (the tests): define the functions only.
if ($MyInvocation.InvocationName -eq '.') { return }

if (-not $ApiAppId) { throw 'Pass -ApiAppId: the API registration''s client id.' }
if (-not (Get-Command Invoke-MgGraphRequest -ErrorAction SilentlyContinue)) {
    throw 'Needs Microsoft Graph PowerShell: Install-Module Microsoft.Graph.Authentication -Scope CurrentUser'
}
$scopes = @('Policy.ReadWrite.ApplicationConfiguration', 'Application.ReadWrite.All')
$context = Get-MgContext
if (-not $context -or @($scopes | Where-Object { $context.Scopes -notcontains $_ }).Count -gt 0) {
    Connect-MgGraph -Scopes $scopes -NoWelcome
}

$name = Assert-AcceptsMappedClaims -ApiAppId $ApiAppId
Write-Host "API: $name ($ApiAppId)"
$policyId = Set-ClaimsMappingPolicy -DisplayName $PolicyDisplayName -Definition (New-ClaimsMappingDefinition -UserAttributes $UserAttributes)
Add-PolicyToServicePrincipal -ApiAppId $ApiAppId -PolicyId $policyId
