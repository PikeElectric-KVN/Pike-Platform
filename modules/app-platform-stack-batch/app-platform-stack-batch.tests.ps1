#Requires -Modules Pester

<#
.SYNOPSIS
Static tests: modules/app-platform-stack-batch, and rg-mdm-dev deploying its
component stacks through it. No Azure access needed; runs in CI.

.DESCRIPTION
rg-mdm-dev's 22nd component failed DeploymentSizeExceeded (#462, 2026-11-16):
ARM counts a looped module once per item against its deployment size limit,
and the unit looped app-platform-stack over every component. Pinned here:
- a batch deploys each stack exactly as the unit did, under the same
  deployment name, so moving stacks into batches changes nothing in Azure;
- its `stacks` output carries what the unit reads, in the components' order;
- rg-mdm-dev calls stacks only through batches, reads them by
  [i / batchSize] and [i % batchSize], and both its expanded size and one
  batch's stay well under the limit.

The expanded size is estimated the way ARM grows a template: minified JSON
with every copy loop unrolled. It reads a little high (4.33 MB for the 21
components that deployed before batching), so the bounds below leave room.

Run: Invoke-Pester modules/app-platform-stack-batch/app-platform-stack-batch.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    function Build([string]$Path) {
        $json = & az bicep build --file (Join-Path $script:Repo $Path) --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $Path" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    function Get-MinifiedSize($Object) {
        [Text.Encoding]::UTF8.GetByteCount(($Object | ConvertTo-Json -Depth 100 -Compress))
    }

    $script:Batch = Build "modules/app-platform-stack-batch/main.bicep"
    # No user-defined types, so the batch compiles to languageVersion 1.0:
    # resources is an array.
    $script:Stacks = @($script:Batch.resources | Where-Object { $_.copy })[0]
    $script:Unit = Build "workloads/mdm/nonprod/rg-mdm-dev/main.bicep"
    $out = & az bicep build-params --file (Join-Path $script:Repo "workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-mdm-dev" }
    $script:Components = @(((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters.components.value)
}

Describe "modules/app-platform-stack-batch" {
    It "deploys one app-platform-stack per component, under the deployment name the unit gave it (app-stack-NAME)" {
        $script:Stacks.copy.count | Should -Be "[length(parameters('components'))]"
        $script:Stacks.properties.template | Should -Not -BeNullOrEmpty
        $script:Stacks.properties.templateLink | Should -BeNullOrEmpty
        $script:Stacks.name | Should -Be "[format('app-stack-{0}', parameters('components')[copyIndex()].appName)]"
    }

    It "passes each component's own settings, with the unit's repo and the tier as defaults" {
        $p = $script:Stacks.properties.parameters
        $p.appName.value | Should -Be "[parameters('components')[copyIndex()].appName]"
        $p.tier.value | Should -Be "[parameters('tier')]"
        $p.keyVaultAppToken.value | Should -Match "tryGet\(parameters\('components'\)\[copyIndex\(\)\], 'keyVaultToken'\)"
        $p.identityWritesSecrets.value | Should -Match "tryGet\(parameters\('components'\)\[copyIndex\(\)\], 'writesOwnSecrets'\)"
        $p.githubRepo.value | Should -Match "'repo'\), parameters\('githubRepo'\)"
        $p.githubRepoId.value | Should -Match "'repoId'\), parameters\('githubRepoId'\)"
        $p.githubEnvironment.value | Should -Match "'environment'\), ''\)"
        $p.secretsOfficerPrincipalIds.value | Should -Be "[parameters('components')[copyIndex()].secretsOfficerPrincipalIds]"
    }

    It "outputs, per component in order, every stack output the unit reads" {
        $o = $script:Batch.outputs.stacks
        $o.copy.count | Should -Be "[length(parameters('components'))]"
        @($o.copy.input.Keys | Sort-Object) | Should -Be @("appName", "deployIdentityClientId", "deployIdentityPrincipalId", "keyVaultName", "keyVaultUri")
    }
}

Describe "rg-mdm-dev component batches" {
    It "has no app-platform-stack loop of its own, only batches of 10" {
        @($script:Unit.resources.Keys) | Should -Not -Contain "componentStacks"
        $script:Unit.variables.componentBatchSize | Should -Be 10
        $script:Unit.resources.componentBatches.copy.count | Should -Be "[length(range(0, variables('componentBatchCount')))]"
        $script:Unit.variables.componentBatchCount | Should -Be "[div(sub(add(length(parameters('components')), variables('componentBatchSize')), 1), variables('componentBatchSize'))]"
    }

    It "gives each batch the next 10 components, in order" {
        $script:Unit.resources.componentBatches.properties.parameters.components.value | Should -Match "take\(skip\(parameters\('components'\), mul\(range\(0, variables\('componentBatchCount'\)\)\[copyIndex\(\)\], variables\('componentBatchSize'\)\)\), variables\('componentBatchSize'\)\)"
    }

    It "reads every stack output through its batch, by i / 10 and i % 10" {
        $text = $script:Unit | ConvertTo-Json -Depth 100 -Compress
        $refs = [regex]::Matches($text, "reference\(format\('componentBatches\[\{0\}\]', div\(")
        $refs.Count | Should -BeGreaterOrEqual 10
        $text | Should -Not -Match "componentStacks"
        [regex]::Matches($text, "componentBatches\[\{0\}\]', (?!div\()").Count | Should -Be 0
    }

    It "keeps the unit's expanded size under 2.5 MB with today's components" {
        # Each loop counted as often as ARM unrolls it for these parameters.
        # The alert loops still grow per alerting component (about 54 KB an
        # app, 20 KB a job); the stacks no longer do.
        $c = $script:Components
        $total = 0
        foreach ($kv in $script:Unit.resources.GetEnumerator()) {
            $count = if ($kv.Value.copy) { [string]$kv.Value.copy.count } else { "" }
            $n = switch -Regex ($count) {
                "^$" { 1 }
                "componentBatchCount" { [math]::Ceiling($c.Count / 10) }
                "equals\(lambdaVariables\('c'\)\.kind, 'app'\)" { @($c | Where-Object { $_.kind -eq "app" -and $_.alerts }).Count }
                "equals\(lambdaVariables\('c'\)\.kind, 'job'\)" { @($c | Where-Object { $_.kind -eq "job" -and $_.alerts }).Count }
                "platformBindings" { @($c | Where-Object { $_.platformBindings }).Count }
                "sharedSecrets" { 1 }
                default { throw "no count rule for $($kv.Key)'s loop: $count" }
            }
            $total += (Get-MinifiedSize $kv.Value) * $n
        }
        $total | Should -BeLessThan 2.5MB
    }

    It "keeps one full batch's expanded size under 2.5 MB" {
        $one = Get-MinifiedSize $script:Stacks
        ((Get-MinifiedSize $script:Batch) + 9 * $one) | Should -BeLessThan 2.5MB
    }

    It "deploys every component the parameters list (today <_>)" -ForEach @(1) {
        $script:Components.Count | Should -BeGreaterThan 20 -Because "rg-mdm-dev is the unit this exists for"
        [math]::Ceiling($script:Components.Count / 10) | Should -BeLessOrEqual 10 -Because "more than 100 components is a different design"
    }
}
