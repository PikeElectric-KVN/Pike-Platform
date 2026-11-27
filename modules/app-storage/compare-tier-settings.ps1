<#
.SYNOPSIS
Proves every tier resolves to the same storage settings before and after a
catalog change. No Azure access needed.

.DESCRIPTION
Compiles modules/app-storage and takes the catalog it compiled in (the
$fxv variable loadJsonContent produced, so what would actually deploy). For
each tier the module allows, it resolves the tier's settings the way the
module does and compares them with a "before" catalog in the pre-F4 shape
(tiers.<env>), field by field.

The fields compared are the ones the compiled module reads from
tierSettings, found in the ARM, not a hand-kept list. The script fails if:
  - any tier resolves a read field differently;
  - a read field is missing on either side;
  - the module picks a tier's settings with an expression this script
    doesn't know, so it can't vouch for the resolution any more.

Written for F4 (golden-paths/storage-request/catalog.json moved to
capabilities/storage/catalog.json, into the shared capability shape).

.EXAMPLE
./modules/app-storage/compare-tier-settings.ps1 -BeforeRef origin/main
./modules/app-storage/compare-tier-settings.ps1 -BeforeCatalog old-catalog.json
#>
[CmdletBinding(DefaultParameterSetName = "Ref")]
param(
    [Parameter(ParameterSetName = "Ref", Mandatory)]
    [string]$BeforeRef,
    [Parameter(ParameterSetName = "Ref")]
    [string]$BeforePath = "golden-paths/storage-request/catalog.json",
    [Parameter(ParameterSetName = "File", Mandatory)]
    [string]$BeforeCatalog
)

$ErrorActionPreference = "Stop"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

# The expression the module uses to choose a tier's settings. If the module
# changes it, update Resolve-After to match and this constant with it.
$KnownExpression = "[variables('catalog').profiles[if(equals(parameters('environment'), 'prod'), variables('catalog').prod.default, variables('catalog').nonprod.default)].settings]"

function Resolve-After([hashtable]$Catalog, [string]$Tier) {
    $profile = if ($Tier -eq "prod") { $Catalog.prod.default } else { $Catalog.nonprod.default }
    $Catalog.profiles[$profile].settings
}

$before = if ($BeforeCatalog) {
    Get-Content $BeforeCatalog -Raw | ConvertFrom-Json -AsHashtable
} else {
    $text = & git -C $repo show "${BeforeRef}:${BeforePath}"
    if ($LASTEXITCODE -ne 0) { throw "git show ${BeforeRef}:${BeforePath} failed" }
    ($text -join "`n") | ConvertFrom-Json -AsHashtable
}

$json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/app-storage/main.bicep" }
$armText = $json -join "`n"
$arm = $armText | ConvertFrom-Json -AsHashtable

$problems = [System.Collections.Generic.List[string]]::new()
if ($arm.variables.tierSettings -ne $KnownExpression) {
    $problems.Add("tierSettings is now $($arm.variables.tierSettings); this script only knows $KnownExpression")
}
$fxv = $arm.variables.catalog -replace "^\[variables\('(.+)'\)\]$", '$1'
$after = $arm.variables[$fxv]
$fields = @([regex]::Matches($armText, "variables\('tierSettings'\)\.([A-Za-z0-9_]+)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
if ($fields.Count -eq 0) { $problems.Add("found no tierSettings reads in the compiled module") }
$tiers = @($arm.parameters.environment.allowedValues)

$rows = foreach ($tier in $tiers) {
    $old = $before.tiers[$tier]
    $new = Resolve-After $after $tier
    if ($null -eq $old) { $problems.Add("${tier}: no tier in the before catalog"); continue }
    if ($null -eq $new) { $problems.Add("${tier}: resolves to no profile in the compiled catalog"); continue }
    foreach ($f in $fields) {
        $same = $old.ContainsKey($f) -and $new.ContainsKey($f) -and ($old[$f] -eq $new[$f]) -and ($old[$f].GetType() -eq $new[$f].GetType())
        if (-not $old.ContainsKey($f)) { $problems.Add("${tier}.${f}: missing before") }
        elseif (-not $new.ContainsKey($f)) { $problems.Add("${tier}.${f}: missing after") }
        elseif (-not $same) { $problems.Add("${tier}.${f}: $($old[$f]) before, $($new[$f]) after") }
        [PSCustomObject]@{ Tier = $tier; Field = $f; Before = $old[$f]; After = $new[$f]; Same = $same }
    }
}

$rows | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
Write-Host ("Fields the module reads from tierSettings: " + ($fields -join ", "))
if ($problems.Count) {
    $problems | ForEach-Object { Write-Host "::error::$_" }
    exit 1
}
Write-Host "Every tier resolves to the same settings ($($tiers.Count) tiers x $($fields.Count) fields)."
