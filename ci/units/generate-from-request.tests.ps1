#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/units/generate-from-request.sh (ADR-0012): workload request
files expanded into ordinary deployment units.

.DESCRIPTION
The key property is equivalence: a request written for an app that already
has hand-written units (pdf-extractor, ops-request-assistant) must generate
those same units, so moving an app to a request changes nothing in Azure.
The tests compare against the real units in workloads/, and compile what the
generator writes with `az bicep build-params`. No Azure access; --resolve's
gh and az calls are stubbed on PATH.

Run: Invoke-Pester ci/units/generate-from-request.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Gen = Join-Path $PSScriptRoot "generate-from-request.sh"
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Requests = Join-Path $PSScriptRoot "fixtures/requests/field-services"

    function Invoke-Gen {
        param([string[]]$GenArgs)
        $out = & bash $script:Gen @GenArgs 2>$null
        return [PSCustomObject]@{ ExitCode = $LASTEXITCODE; Report = ($out -join "`n") | ConvertFrom-Json }
    }

    $script:GrantModule = "modules/iac-deploy-workloads-nonprod-rg-grant"
    $script:ProdGrantModule = "modules/iac-deploy-workloads-prod-rg-grant"

    # A grant module folder whose templates are the real ones and whose
    # instances/ is empty, so rendered instances compile without landing in
    # the real module's instances/. Both stages' modules get one: the
    # generator writes prod instances too (F4).
    function New-GrantModule {
        param([string]$Path, [string]$Module = $script:GrantModule)
        New-Item -ItemType Directory -Path (Join-Path $Path "instances") -Force | Out-Null
        foreach ($f in Get-ChildItem (Join-Path $script:Repo $Module) -Filter *.bicep) {
            New-Item -ItemType SymbolicLink -Path (Join-Path $Path $f.Name) -Target $f.FullName | Out-Null
        }
    }

    # A throwaway repo root with the real schemas and domain topology, and
    # each module linked in so generated params compile. The grant module
    # gets its own folder (New-GrantModule): generating writes instances.
    function New-Root {
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        New-Item -ItemType Directory -Path (Join-Path $root "workload-requests/field-services") -Force | Out-Null
        Copy-Item -Recurse (Join-Path $script:Repo "domains") (Join-Path $root "domains")
        Copy-Item (Join-Path $script:Repo "workload-requests/request.schema.json") (Join-Path $root "workload-requests/")
        New-Item -ItemType Directory -Path (Join-Path $root "modules") | Out-Null
        foreach ($m in Get-ChildItem (Join-Path $script:Repo "modules") -Directory) {
            if ($m.Name -in (Split-Path $script:GrantModule -Leaf), (Split-Path $script:ProdGrantModule -Leaf)) { continue }
            New-Item -ItemType SymbolicLink -Path (Join-Path $root "modules/$($m.Name)") -Target $m.FullName | Out-Null
        }
        New-GrantModule (Join-Path $root $script:GrantModule)
        New-GrantModule (Join-Path $root $script:ProdGrantModule) $script:ProdGrantModule
        New-Item -ItemType Directory -Path (Join-Path $root "workloads") | Out-Null
        return $root
    }

    # A .bicepparam's parameters as Bicep compiles them.
    function Get-CompiledParams {
        param([string]$Path)
        $json = & az bicep build-params --file $Path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "$Path must compile" }
        return ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    }

    function New-Request {
        param([string]$Root, [hashtable]$Changes = @{}, [string]$Name = "crewboard")
        $r = Get-Content (Join-Path $script:Requests "pdf-extractor.json") -Raw | ConvertFrom-Json -AsHashtable
        $r.workload = $Name
        $r.githubRepo = $Name
        foreach ($k in $Changes.Keys) { if ($null -eq $Changes[$k]) { $r.Remove($k) } else { $r[$k] = $Changes[$k] } }
        $path = Join-Path $Root "workload-requests/field-services/$Name.json"
        $r | ConvertTo-Json -Depth 5 | Set-Content $path
        return $path
    }

    function Get-Params {
        param([string]$Path)
        Get-Content $Path | Where-Object { $_ -match '^(param|using) ' } | ForEach-Object { ($_ -replace '\s*//.*$', '').TrimEnd() }
    }
}

Describe "generate-from-request.sh" {

    Context "equivalence with today's hand-written units" {
        It "reproduces <App>'s units exactly" -ForEach @(
            @{ App = "pdf-extractor" }
            @{ App = "ops-request-assistant" }
        ) {
            $out = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            $r = Invoke-Gen @((Join-Path $script:Requests "$App.json"), "--out", $out)
            $r.ExitCode | Should -Be 0
            $r.Report.units.Count | Should -Be 3
            foreach ($env in "dev", "qa", "uat") {
                $unit = "workloads/field-services/nonprod/rg-$App-$env"
                $live = Get-Content (Join-Path $script:Repo "$unit/unit.json") -Raw | ConvertFrom-Json -AsHashtable
                $gen = Get-Content (Join-Path $out "$unit/unit.json") -Raw | ConvertFrom-Json -AsHashtable
                ($gen | ConvertTo-Json -Depth 5 -Compress) | Should -Be ($live | ConvertTo-Json -Depth 5 -Compress) -Because "$unit/unit.json"
                $rendered = @(Get-Params (Join-Path $out "$unit/main.bicepparam"))
                $written = @(Get-Params (Join-Path $script:Repo "$unit/main.bicepparam"))
                # Some units wrap app-platform-stack in their own main.bicep beside a
                # resource a request doesn't render: ops-request-assistant's adopted
                # Postgres server (D4, 2026-11-10), pdf-extractor's non-prod session
                # share (#349 SS-5). Same params and module, plus that resource's own.
                if ($written[0] -eq "using './main.bicep'") {
                    Get-Content (Join-Path $script:Repo "$unit/main.bicep") -Raw | Should -Match ([regex]::Escape("module stack '../../../../modules/app-platform-stack/main.bicep'"))
                    $rendered = @($rendered | Select-Object -Skip 1)
                    $written = @($written | Select-Object -Skip 1 | Where-Object { $_ -notmatch '^param (adoptedServerAdminLogin|sessionShareSubnetId) ' })
                }
                $rendered | Should -Be $written -Because "$unit/main.bicepparam"
            }
        }

        It "renders the grant <App> was given by hand, apart from its adopted assignment names and creating its RG" -ForEach @(
            @{ App = "pdf-extractor" }
            @{ App = "ops-request-assistant" }
        ) {
            $out = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            $r = Invoke-Gen @((Join-Path $script:Requests "$App.json"), "--out", $out)
            $r.ExitCode | Should -Be 0
            $r.Report.onboarding.Count | Should -Be 3
            # Compile the rendered instances next to the real templates.
            $grant = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            New-GrantModule $grant
            foreach ($env in "dev", "qa", "uat") {
                $name = "field-services-nonprod-rg-$App-$env.bicepparam"
                Copy-Item (Join-Path $out "$($script:GrantModule)/instances/$name") (Join-Path $grant "instances/$name")
                $gen = Get-CompiledParams (Join-Path $grant "instances/$name")
                $live = Get-CompiledParams (Join-Path $script:Repo "$($script:GrantModule)/instances/$name")
                $live.Remove("appAssignmentNames")
                # The hand-made RGs exist; a rendered instance creates its own.
                $gen.createAppResourceGroup.value | Should -BeTrue
                $gen.appResourceGroupLocation.value | Should -Be "eastus2"
                $gen.appResourceGroupTags.value.Environment | Should -Be $env
                foreach ($k in "createAppResourceGroup", "appResourceGroupLocation", "appResourceGroupTags") { $gen.Remove($k) }
                # A unit that adopts a live Postgres server in its own main.bicep
                # (ops-request-assistant, D4, 2026-11-10): its pipeline-applied
                # grant adds the server's subnet join, which a request without a
                # database section doesn't render. Exactly these three, as pinned.
                $unitBicep = Join-Path $script:Repo "workloads/field-services/nonprod/rg-$App-$env/main.bicep"
                if ((Test-Path $unitBicep) -and (Get-Content $unitBicep -Raw) -match "'Microsoft\.DBforPostgreSQL/flexibleServers@") {
                    $live.appResourceGroupLocation.value | Should -Be "eastus2"
                    $live.networkJoinerRoleGuid.value | Should -Be "c633f96c-2bfc-5e9d-b624-624da7fa3026"
                    $joins = @($live.sharedResourceGroups.value | Where-Object { $_.ContainsKey("vnetName") })
                    $joins.Count | Should -Be 1
                    $joins[0].name | Should -Be "rg-fieldservices-shared"
                    $joins[0].vnetName | Should -Be "vnet-fieldservices-nonprod-eastus2-001"
                    $joins[0].Remove("vnetName")
                    foreach ($k in "appResourceGroupLocation", "networkJoinerRoleGuid") { $live.Remove($k) }
                }
                # A unit with a non-prod session share (pdf-extractor, #349 SS-5):
                # its hand-applied grant adds the VNet join for the share's
                # service endpoint rule and Environment Storage on its tier's
                # environment, which a request doesn't render. Exactly these, as pinned.
                if ((Test-Path $unitBicep) -and (Get-Content $unitBicep -Raw) -match "modules/app-session-share/nonprod\.bicep") {
                    $live.networkJoinerRoleGuid.value | Should -Be "c633f96c-2bfc-5e9d-b624-624da7fa3026"
                    $live.environmentStorageRoleGuid.value | Should -Be "93ca469d-0dec-553a-9d4b-e185fefef202"
                    $byName = @{}; foreach ($g in $live.sharedResourceGroups.value) { $byName[$g.name] = $g }
                    $byName["rg-fieldservices-shared"].vnetName | Should -Be "vnet-fieldservices-nonprod-eastus2-001"
                    $byName["rg-fieldservices-$env"].managedEnvironmentName | Should -Be "cae-fieldservices-$env-eastus2-001"
                    $byName["rg-fieldservices-shared"].Remove("vnetName")
                    $byName["rg-fieldservices-$env"].Remove("managedEnvironmentName")
                    foreach ($k in "networkJoinerRoleGuid", "environmentStorageRoleGuid") { $live.Remove($k) }
                }
                ($gen | ConvertTo-Json -Depth 10 -Compress) | Should -Be ($live | ConvertTo-Json -Depth 10 -Compress) -Because $name
            }
        }

        It "writes params that compile and validate as units" {
            $root = New-Root
            New-Request -Root $root -Changes @{ environments = @("dev") } | Out-Null
            (Invoke-Gen @("--all", "--root", $root)).ExitCode | Should -Be 0
            $param = Join-Path $root "workloads/field-services/nonprod/rg-crewboard-dev/main.bicepparam"
            Get-Content $param -First 1 | Should -Match "^// GENERATED by ci/units/generate-from-request.sh"
            & az bicep build-params --file $param --stdout *> $null
            $LASTEXITCODE | Should -Be 0
            $instance = Join-Path $root "$($script:GrantModule)/instances/field-services-nonprod-rg-crewboard-dev.bicepparam"
            (Get-CompiledParams $instance).appResourceGroupName.value | Should -Be "rg-crewboard-dev"
            Get-Content (Join-Path $root "ci/units/granted-nonprod-units.txt") | Should -Contain "field-services-nonprod-rg-crewboard-dev"
        }

        # F4: a prod environment renders a prod unit and its prod grant
        # instance (applied by hand, never by a pipeline), and lists the unit
        # in granted-prod-units.txt's generated block.
        It "writes a prod unit and its hand-applied prod grant, and both compile" {
            $root = New-Root
            New-Item -ItemType Directory -Path (Join-Path $root "ci/units") -Force | Out-Null
            Copy-Item (Join-Path $script:Repo "ci/units/granted-prod-units.txt") (Join-Path $root "ci/units/")
            New-Request -Root $root -Changes @{ environments = @("dev", "prod") } | Out-Null
            (Invoke-Gen @("--all", "--root", $root)).ExitCode | Should -Be 0
            $param = Join-Path $root "workloads/field-services/prod/rg-crewboard-prod/main.bicepparam"
            & az bicep build-params --file $param --stdout *> $null
            $LASTEXITCODE | Should -Be 0
            $instance = Join-Path $root "$($script:ProdGrantModule)/instances/field-services-prod-rg-crewboard-prod.bicepparam"
            Get-Content $instance | Should -Contain "// APPLIED BY HAND, NEVER BY A PIPELINE:"
            $p = Get-CompiledParams $instance
            $p.appResourceGroupName.value | Should -Be "rg-crewboard-prod"
            $p.deployPrincipalId.value | Should -Not -Be "ad0f642c-9314-4de3-a409-c43085552016"
            $p.ContainsKey("developerGroupPrincipalId") | Should -BeFalse
            Test-Path (Join-Path $script:Repo "$($script:ProdGrantModule)/instances/field-services-prod-rg-crewboard-prod.bicepparam") | Should -BeFalse
            $list = Get-Content (Join-Path $root "ci/units/granted-prod-units.txt")
            $list | Should -Contain "field-services-prod-rg-crewboard-prod"
            $list | Should -Contain "field-services-prod-rg-pdf-extractor-prod"
            (Invoke-Gen @("--check", "--root", $root)).ExitCode | Should -Be 0
        }
    }

    Context "a request with a database (plan P3)" {
        # The database is modules/app-database, deployed beside
        # app-platform-stack by a generated main.bicep, not a switch inside
        # the stack: Bicep inlines a module whatever its condition, and that
        # took rg-mdm-dev past ARM's deployment size limit (2026-11-10).
        BeforeAll {
            $script:DbRoot = New-Root
            Copy-Item -Recurse (Join-Path $script:Repo "capabilities") (Join-Path $script:DbRoot "capabilities")
            New-Request -Root $script:DbRoot -Changes @{ environments = @("dev"); database = @{ engine = "postgresql-flexible-server" } } | Out-Null
            New-Request -Root $script:DbRoot -Name "plainboard" -Changes @{ environments = @("dev") } | Out-Null
            $script:DbGen = Invoke-Gen @("--all", "--root", $script:DbRoot)
            $script:DbUnit = Join-Path $script:DbRoot "workloads/field-services/nonprod/rg-crewboard-dev"
            $script:PlainUnit = Join-Path $script:DbRoot "workloads/field-services/nonprod/rg-plainboard-dev"

            # The namespaces the provider pre-flight would require of a unit.
            function Get-RequiredProviders([string]$Unit) {
                $arm = Join-Path $TestDrive "$([guid]::NewGuid()).json"
                $template = if (Test-Path (Join-Path $Unit "main.bicep")) { Join-Path $Unit "main.bicep" } else { Join-Path $script:Repo "modules/app-platform-stack/main.bicep" }
                & az bicep build --file $template --outfile $arm 2>$null
                if ($LASTEXITCODE -ne 0) { throw "$template must compile" }
                $values = @{}
                $p = Get-CompiledParams (Join-Path $Unit "main.bicepparam")
                foreach ($k in $p.Keys) { $values[$k] = $p[$k].value }
                $r = & jq -f (Join-Path $script:Repo "ci/units/lib/required-providers.jq") --argjson params ($values | ConvertTo-Json -Depth 20 -Compress) $arm | ConvertFrom-Json
                return @($r.providers.namespace)
            }
        }

        It "generates and checks clean" {
            $script:DbGen.ExitCode | Should -Be 0
            (Invoke-Gen @("--check", "--all", "--root", $script:DbRoot)).ExitCode | Should -Be 0
        }

        It "gives the database unit a generated main.bicep that deploys both modules, and the plain unit none" {
            $wrapper = Get-Content (Join-Path $script:DbUnit "main.bicep") -Raw
            $wrapper | Should -Match "^// GENERATED by ci/units/generate-from-request.sh"
            $wrapper | Should -Match ([regex]::Escape("module stack '../../../../modules/app-platform-stack/main.bicep'"))
            $wrapper | Should -Match ([regex]::Escape("module database '../../../../modules/app-database/main.bicep'"))
            (Get-Params (Join-Path $script:DbUnit "main.bicepparam"))[0] | Should -Be "using './main.bicep'"
            Test-Path (Join-Path $script:PlainUnit "main.bicep") | Should -BeFalse
            (Get-Params (Join-Path $script:PlainUnit "main.bicepparam"))[0] | Should -Be "using '../../../../modules/app-platform-stack/main.bicep'"
        }

        It "compiles, with the outputs onboard-units.sh --outputs reads" {
            $p = Get-CompiledParams (Join-Path $script:DbUnit "main.bicepparam")
            $p.postgresDelegatedSubnetId.value | Should -Match "/subnets/snet-postgres-dev$"
            $arm = (& az bicep build --file (Join-Path $script:DbUnit "main.bicep") --stdout 2>$null) -join "`n" | ConvertFrom-Json -AsHashtable
            $LASTEXITCODE | Should -Be 0
            foreach ($o in "deployIdentityClientId", "deployIdentityId", "postgresServerName", "postgresServerFqdn", "postgresDatabaseName", "migrateIdentityClientId") {
                $arm.outputs.ContainsKey($o) | Should -BeTrue -Because $o
            }
        }

        It "makes the provider pre-flight require Postgres's provider of the database unit only" {
            Get-RequiredProviders $script:DbUnit | Should -Contain "Microsoft.DBforPostgreSQL"
            Get-RequiredProviders $script:PlainUnit | Should -Not -Contain "Microsoft.DBforPostgreSQL"
        }
    }

    Context "a request with storage (plan S-3)" {
        # The containers and their grants go in the domain tier's account
        # through modules/storage-account/containers.bicep, deployed beside
        # app-platform-stack by the generated main.bicep (never inside the
        # stack: its compiled size is capped). No real domain has a storage
        # block yet, so the root's field-services gets one for dev.
        BeforeAll {
            $script:StRoot = New-Root
            Copy-Item -Recurse (Join-Path $script:Repo "capabilities") (Join-Path $script:StRoot "capabilities")
            $domPath = Join-Path $script:StRoot "domains/field-services.json"
            $dom = Get-Content $domPath -Raw | ConvertFrom-Json -AsHashtable
            $dom.onboarding.deploymentRecordsRoleGuid = "11111111-1111-1111-1111-111111111111"
            $dom.onboarding.blobContainersRoleGuid = "22222222-2222-2222-2222-222222222222"
            $dom.tiers.dev.storage = @{ accountName = "stfieldservicesdeveastus"; resourceGroupName = "rg-fieldservices-dev" }
            $dom | ConvertTo-Json -Depth 10 | Set-Content $domPath
            $storage = @{ containers = @(@{ name = "crew-exports"; readwrite = @("crewboard") }, @{ name = "crew-photos"; read = @("crewboard") }) }
            New-Request -Root $script:StRoot -Changes @{ environments = @("dev"); storage = $storage } | Out-Null
            $script:StGen = Invoke-Gen @("--all", "--root", $script:StRoot)
            $script:StUnit = Join-Path $script:StRoot "workloads/field-services/nonprod/rg-crewboard-dev"
            $script:StGrant = Join-Path $script:StRoot "$($script:GrantModule)/instances/field-services-nonprod-rg-crewboard-dev.bicepparam"
        }

        It "generates and checks clean" {
            $script:StGen.ExitCode | Should -Be 0
            (Invoke-Gen @("--check", "--all", "--root", $script:StRoot)).ExitCode | Should -Be 0
        }

        It "deploys the containers from the generated main.bicep, into the account's resource group" {
            (Get-Params (Join-Path $script:StUnit "main.bicepparam"))[0] | Should -Be "using './main.bicep'"
            $arm = (& az bicep build --file (Join-Path $script:StUnit "main.bicep") --stdout 2>$null) -join "`n" | ConvertFrom-Json -AsHashtable
            $LASTEXITCODE | Should -Be 0
            $resources = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
            $st = @($resources | Where-Object { $_.properties.parameters.ContainsKey("accountName") })
            $st.Count | Should -Be 1
            $st[0].resourceGroup | Should -Be "[parameters('storageResourceGroupName')]"
            $arm.outputs.ContainsKey("blobEndpoint") | Should -BeTrue
            $arm.outputs.ContainsKey("deployIdentityClientId") | Should -BeTrue
            $p = Get-CompiledParams (Join-Path $script:StUnit "main.bicepparam")
            $p.storageAccountName.value | Should -Be "stfieldservicesdeveastus"
            @($p.storageGrants.value.access) | Should -Be @("readwrite", "read")
        }

        It "renders a grant that compiles and names the account" {
            $g = Get-CompiledParams $script:StGrant
            $g.storageAccounts.value[0].accountName | Should -Be "stfieldservicesdeveastus"
            $g.storageAccounts.value[0].resourceGroupName | Should -Be "rg-fieldservices-dev"
            $g.blobContainersRoleGuid.value | Should -Be "22222222-2222-2222-2222-222222222222"
            $g.deploymentRecordsRoleGuid.value | Should -Be "11111111-1111-1111-1111-111111111111"
        }

        It "is blocked for a tier with no storage block" {
            # The real Field Services tiers have one since S-1 (2026-11-11), so
            # the dev tier's is taken out here.
            $root = New-Root
            Copy-Item -Recurse (Join-Path $script:Repo "capabilities") (Join-Path $root "capabilities")
            $domPath = Join-Path $root "domains/field-services.json"
            $dom = Get-Content $domPath -Raw | ConvertFrom-Json -AsHashtable
            $dom.tiers.dev.Remove("storage")
            $dom | ConvertTo-Json -Depth 10 | Set-Content $domPath
            $req = New-Request -Root $root -Changes @{ environments = @("dev"); storage = @{ containers = @(@{ name = "crew-exports" }) } }
            ($r = Invoke-Gen @($req, "--root", $root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match 'no storage account for "dev" yet'
        }
    }

    Context "refuses what the platform can't do" {
        It "refuses <Case>" -ForEach @(
            @{ Case = "an environment the domain has no topology for"; Changes = @{ environments = @("dev", "stg") }; Match = "environment ""stg"" is not set up for field-services" }
            @{ Case = "a cost center outside the CC- format"; Changes = @{ costCenter = "1234" }; Match = "costCenter" }
            @{ Case = "a person as owner"; Changes = @{ owner = "jane.doe@pike.com" }; Match = "owner" }
            @{ Case = "unknown fields (no raw SKUs or IDs)"; Changes = @{ skuName = "P1v3" }; Match = "unknown property 'skuName'" }
            @{ Case = "a missing repo ID, pointing at --resolve"; Changes = @{ githubRepoId = $null }; Match = "--resolve" }
        ) {
            $root = New-Root
            $req = New-Request -Root $root -Changes $Changes
            $r = Invoke-Gen @($req, "--root", $root)
            $r.ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match ([regex]::Escape($Match).Replace('\"', '"'))
            Test-Path (Join-Path $root "workloads/field-services") | Should -BeFalse -Because "nothing is written when a request is invalid"
        }

        It "refuses a domain with no topology file" {
            $root = New-Root
            $req = New-Request -Root $root
            Remove-Item (Join-Path $root "domains/field-services.json")
            ($r = Invoke-Gen @($req, "--root", $root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match "cloud-team setup"
        }

        It "never overwrites a hand-written unit" {
            $root = New-Root
            $req = New-Request -Root $root -Changes @{ environments = @("dev") }
            $unit = Join-Path $root "workloads/field-services/nonprod/rg-crewboard-dev"
            New-Item -ItemType Directory -Path $unit -Force | Out-Null
            "using 'hand-written.bicep'" | Set-Content (Join-Path $unit "main.bicepparam")
            ($r = Invoke-Gen @($req, "--root", $root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match "hand-written unit"
            Get-Content (Join-Path $unit "main.bicepparam") | Should -Be "using 'hand-written.bicep'"
        }
    }

    Context "--check keeps units and requests in step" {
        BeforeEach {
            $script:Root = New-Root
            $script:Req = New-Request -Root $script:Root -Changes @{ environments = @("dev", "qa") }
            (Invoke-Gen @("--all", "--root", $script:Root)).ExitCode | Should -Be 0
            $script:Dev = Join-Path $script:Root "workloads/field-services/nonprod/rg-crewboard-dev"
        }

        It "passes when units match their requests" {
            (Invoke-Gen @("--check", "--root", $script:Root)).ExitCode | Should -Be 0
        }

        It "fails on a hand-edited generated unit" {
            Add-Content (Join-Path $script:Dev "main.bicepparam") "param owner = 'someone-else'"
            ($r = Invoke-Gen @("--check", "--root", $script:Root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match "stale or hand-edited"
        }

        It "fails when a request changes but its units weren't regenerated" {
            $j = Get-Content $script:Req -Raw | ConvertFrom-Json -AsHashtable
            $j.costCenter = "CC-OTHER"
            $j | ConvertTo-Json -Depth 5 | Set-Content $script:Req
            ($r = Invoke-Gen @("--check", "--root", $script:Root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match "rg-crewboard-dev/main.bicepparam doesn't match"
        }

        It "fails on a generated unit whose environment was removed from the request" {
            $j = Get-Content $script:Req -Raw | ConvertFrom-Json -AsHashtable
            $j.environments = @("dev")
            $j | ConvertTo-Json -Depth 5 | Set-Content $script:Req
            ($r = Invoke-Gen @("--check", "--root", $script:Root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match "rg-crewboard-qa is a generated unit with no request"
        }

        It "fails on a hand-edited grant instance" {
            $instance = Join-Path $script:Root "$($script:GrantModule)/instances/field-services-nonprod-rg-crewboard-dev.bicepparam"
            Add-Content $instance "param planPrincipalId = ''"
            ($r = Invoke-Gen @("--check", "--root", $script:Root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match "rg-crewboard-dev.bicepparam doesn't match its request"
        }

        It "fails on a hand-added line in the granted list's generated block" {
            $list = Join-Path $script:Root "ci/units/granted-nonprod-units.txt"
            (Get-Content $list -Raw).Replace("# END GENERATED", "field-services-nonprod-rg-other-dev`n# END GENERATED") | Set-Content $list -NoNewline
            ($r = Invoke-Gen @("--check", "--root", $script:Root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match "generated block doesn't match"
        }

        It "fails when a generated unit is missing" {
            Remove-Item -Recurse $script:Dev
            ($r = Invoke-Gen @("--check", "--root", $script:Root)).ExitCode | Should -Be 1
            ($r.Report.problems -join "`n") | Should -Match "unit.json is missing"
        }
    }

    Context "--resolve" {
        It "fills in the repo ID and the group's object ID, so nobody types IDs" {
            $root = New-Root
            $req = New-Request -Root $root -Changes @{
                githubRepoId    = $null
                secretsOfficers = @(@{ name = "Azure - Crewboard Secrets Officers" })
            }
            $bin = Join-Path $TestDrive "stub-bin"
            New-Item -ItemType Directory -Path $bin -Force | Out-Null
            "#!/usr/bin/env bash`n[ ""`$2"" = repos/PikeElectric/crewboard ] && echo 987654 || exit 1" | Set-Content (Join-Path $bin "gh")
            "#!/usr/bin/env bash`n[ ""`$5"" = 'Azure - Crewboard Secrets Officers' ] && echo 11111111-2222-3333-4444-555555555555 || exit 1" | Set-Content (Join-Path $bin "az")
            & chmod +x (Join-Path $bin "gh") (Join-Path $bin "az")
            $old = $env:PATH
            try {
                $env:PATH = "${bin}:$old"
                (Invoke-Gen @("--resolve", $req, "--root", $root)).ExitCode | Should -Be 0
            } finally { $env:PATH = $old }
            $j = Get-Content $req -Raw | ConvertFrom-Json
            $j.githubRepoId | Should -Be "987654"
            $j.secretsOfficers[0].objectId | Should -Be "11111111-2222-3333-4444-555555555555"
            (Invoke-Gen @($req, "--root", $root)).ExitCode | Should -Be 0
        }
    }
}
