#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/merge-policy/check-merge-policy.sh, the ADR-0011 merge policy.
No GitHub or Azure access needed; each case builds a throwaway git repo.

.DESCRIPTION
One case per row of ADR-0011 section 2's path table, plus every way a PR can
fall back to normal review. ADR-0011 precondition 5 requires exactly this:
a fixture for every row, each producing the expected verdict.

Run: Invoke-Pester ci/merge-policy/merge-policy.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Policy = Join-Path $PSScriptRoot "check-merge-policy.sh"
    $script:RealDomains = Join-Path $PSScriptRoot "domains.json"
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Gen = Join-Path $script:Repo "ci/units/generate-from-request.sh"
    $script:StubEngine = Join-Path $PSScriptRoot "fixtures/stub-engine.sh"
    $script:RequestFixture = Join-Path $script:Repo "ci/units/fixtures/requests/field-services/pdf-extractor.json"

    # A repo with one enabled domain ("demo", owned by demo-developers /
    # demo-leads) and a disabled one ("other"), and these units:
    #   demo/nonprod/rg-app-dev     managed  nonprod
    #   demo/prod/rg-app-prod       managed  prod
    #   demo/nonprod/rg-legacy-dev  adoption nonprod
    #   demo/nonprod/rg-demo-shared managed  nonprod, protected
    #   demo/nonprod/rg-mislabel    managed  stage prod (folder says nonprod)
    #   other/nonprod/rg-x-dev      managed  nonprod (domain disabled)
    # With -Requests it also has what the request engine needs (the real
    # domain topology with a prod tier added, the request schema and the
    # capability folders), "field-services" enabled for field-services-developers,
    # a hand-written unit field-services/nonprod/rg-handmade-dev, and one
    # request, crewboard (dev, qa), with its generated units committed.
    function New-PolicyRepo {
        param([switch]$Requests, [switch]$HandInstance, [switch]$NoApprovers)
        $root = Join-Path $TestDrive "repo-$([guid]::NewGuid())"
        New-Item -ItemType Directory -Path $root | Out-Null
        $domains = @{ onboardingApprovers = "cloud-engineers"; domains = @{
            demo = @{ enabled = $true; developers = "demo-developers"; leads = "demo-leads"; protectedResourceGroups = @("rg-demo-shared") }
            other = @{ enabled = $false; developers = "other-developers"; leads = "other-leads"; protectedResourceGroups = @() }
            "field-services" = @{ enabled = $true; developers = "field-services-developers"; leads = "field-services-leads"; protectedResourceGroups = @("rg-fieldservices-shared", "rg-fieldservices-dev") }
        } }
        if ($NoApprovers) { $domains.Remove("onboardingApprovers") }
        $domains | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $root "domains.json")
        $units = @(
            @{ d = "demo"; s = "nonprod"; rg = "rg-app-dev"; mode = "managed"; stage = "nonprod"; env = "dev" }
            @{ d = "demo"; s = "prod"; rg = "rg-app-prod"; mode = "managed"; stage = "prod"; env = "prod" }
            @{ d = "demo"; s = "nonprod"; rg = "rg-legacy-dev"; mode = "adoption"; stage = "nonprod"; env = "dev" }
            @{ d = "demo"; s = "nonprod"; rg = "rg-demo-shared"; mode = "managed"; stage = "nonprod"; env = "dev" }
            @{ d = "demo"; s = "nonprod"; rg = "rg-mislabel"; mode = "managed"; stage = "prod"; env = "dev" }
            @{ d = "other"; s = "nonprod"; rg = "rg-x-dev"; mode = "managed"; stage = "nonprod"; env = "dev" }
        )
        foreach ($u in $units) {
            $dir = Join-Path $root "workloads/$($u.d)/$($u.s)/$($u.rg)"
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            @{ name = "$($u.d)-$($u.rg)"; mode = $u.mode; stage = $u.stage; resourceGroup = $u.rg; scope = "resourceGroup" } | ConvertTo-Json | Set-Content (Join-Path $dir "unit.json")
            "param location string = 'eastus2'" | Set-Content (Join-Path $dir "main.bicep")
            "using './main.bicep'`nparam environment = '$($u.env)'" | Set-Content (Join-Path $dir "main.bicepparam")
        }
        New-Item -ItemType Directory -Path (Join-Path $root "modules/x") -Force | Out-Null
        "param a string" | Set-Content (Join-Path $root "modules/x/main.bicep")
        if ($Requests) {
            Copy-Item -Recurse (Join-Path $script:Repo "domains") (Join-Path $root "domains")
            Copy-Item -Recurse (Join-Path $script:Repo "capabilities") (Join-Path $root "capabilities")
            # Field Services' real prod tier (F4) renders the prod request cases.
            New-Item -ItemType Directory -Path (Join-Path $root "workload-requests/field-services") -Force | Out-Null
            Copy-Item (Join-Path $script:Repo "workload-requests/request.schema.json") (Join-Path $root "workload-requests/")
            $hand = Join-Path $root "workloads/field-services/nonprod/rg-handmade-dev"
            New-Item -ItemType Directory -Path $hand -Force | Out-Null
            @{ mode = "managed"; stage = "nonprod"; resourceGroup = "rg-handmade-dev"; scope = "resourceGroup" } | ConvertTo-Json | Set-Content (Join-Path $hand "unit.json")
            "using './main.bicep'`nparam environment = 'dev'" | Set-Content (Join-Path $hand "main.bicepparam")
            Push-Location $root
            try { Set-Request "crewboard" @{ environments = @("dev", "qa") } -Generate } finally { Pop-Location }
            if ($HandInstance) {
                # A grant made by hand before any request: no GENERATED header.
                "using '../main.bicep'`nparam appResourceGroupName = 'rg-dispatch-dev'" |
                    Set-Content (Join-Path $root "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-dispatch-dev.bicepparam")
            }
        }
        & git -C $root init -q -b main
        & git -C $root -c user.email=t@t -c user.name=t add -A
        & git -C $root -c user.email=t@t -c user.name=t commit -q -m base
        return $root
    }

    # Apply a change (a scriptblock run in the repo), commit it as head, and
    # evaluate.
    function Invoke-Policy {
        param([scriptblock]$Change, [string]$Teams = "demo-developers", [string]$Author = "dev1",
              [switch]$Requests, [string]$Engine = "", [switch]$HandInstance, [switch]$NoApprovers)
        $root = New-PolicyRepo -Requests:$Requests -HandInstance:$HandInstance -NoApprovers:$NoApprovers
        Push-Location $root
        try { & $Change } finally { Pop-Location }
        & git -C $root -c user.email=t@t -c user.name=t add -A
        & git -C $root -c user.email=t@t -c user.name=t commit -q -m head --allow-empty
        $engineArgs = if ($Engine) { @("--engine", $Engine) } else { @() }
        $out = & bash $script:Policy --base HEAD~1 --head HEAD --author $Author --author-teams $Teams --domains (Join-Path $root "domains.json") --repo-root $root @engineArgs 2>$null
        $code = $LASTEXITCODE
        return [PSCustomObject]@{ ExitCode = $code; Result = (($out -join "`n") | ConvertFrom-Json) }
    }

    function Edit([string]$Path, [string]$Text) { Add-Content -Path $Path -Value $Text }

    # Writes workload-requests/<Domain>/<Name>.json in the current repo from
    # the pdf-extractor fixture with Changes applied, and with -Generate runs
    # the real engine on it, as an app team's PR would.
    function Set-Request {
        param([string]$Name, [hashtable]$Changes = @{}, [switch]$Generate, [switch]$CopyOver, [switch]$CopyAll, [string]$Domain = "field-services")
        $r = Get-Content -Raw $script:RequestFixture | ConvertFrom-Json -AsHashtable
        $r.Remove('$schema')
        $r.workload = $Name; $r.githubRepo = $Name
        foreach ($k in $Changes.Keys) { $r[$k] = $Changes[$k] }
        $dir = "workload-requests/$Domain"
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        $r | ConvertTo-Json -Depth 5 | Set-Content "$dir/$Name.json"
        if ($Generate) {
            & bash $script:Gen (Resolve-Path "$dir/$Name.json").Path --root (Get-Location).Path | Out-Null
            if ($LASTEXITCODE -ne 0) { throw "generate-from-request.sh failed for $Name" }
        }
        # What the generator refuses to do (overwrite a hand-written unit),
        # done by hand: render elsewhere and copy the files over.
        if ($CopyOver) {
            $out = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            & bash $script:Gen (Resolve-Path "$dir/$Name.json").Path --root (Get-Location).Path --out $out | Out-Null
            Copy-Item -Recurse -Force (Join-Path $out "workloads") .
        }
        # The same for everything it renders: units, grant instances, the list.
        if ($CopyAll) {
            $out = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            & bash $script:Gen (Resolve-Path "$dir/$Name.json").Path --root (Get-Location).Path --out $out | Out-Null
            foreach ($d in "workloads", "modules", "ci") { Copy-Item -Recurse -Force (Join-Path $out $d) . }
        }
    }
}

Describe "merge policy: what qualifies" {
    It "non-prod managed unit, param file, author's team: nonprod-auto" {
        $run = Invoke-Policy { Edit "workloads/demo/nonprod/rg-app-dev/main.bicepparam" "param sku = 'B1'" }
        $run.ExitCode | Should -Be 0
        $run.Result.verdict | Should -Be "nonprod-auto"
        $run.Result.domain | Should -Be "demo"
    }

    It "non-prod managed unit, template: nonprod-auto" {
        $run = Invoke-Policy { Edit "workloads/demo/nonprod/rg-app-dev/main.bicep" "param extra string = 'x'" }
        $run.Result.verdict | Should -Be "nonprod-auto"
    }

    It "prod managed unit: prod-leads, naming the domain's leads team" {
        $run = Invoke-Policy { Edit "workloads/demo/prod/rg-app-prod/main.bicepparam" "param sku = 'P1'" }
        $run.Result.verdict | Should -Be "prod-leads"
        $run.Result.leadsTeam | Should -Be "demo-leads"
    }

    It "non-prod and prod together in one domain: prod-leads" {
        $run = Invoke-Policy {
            Edit "workloads/demo/nonprod/rg-app-dev/main.bicepparam" "param sku = 'B1'"
            Edit "workloads/demo/prod/rg-app-prod/main.bicepparam" "param sku = 'P1'"
        }
        $run.Result.verdict | Should -Be "prod-leads"
    }
}

Describe "merge policy: what falls back to normal review" {
    It "<Case>" -ForEach @(
        @{ Case = "an adoption unit"; Expect = "adoption units stay with the cloud team"
           Change = { Edit "workloads/demo/nonprod/rg-legacy-dev/main.bicepparam" "param x = 1" } }
        @{ Case = "the domain's shared network and environment group"; Expect = "shared network and environment groups"
           Change = { Edit "workloads/demo/nonprod/rg-demo-shared/main.bicepparam" "param x = 1" } }
        @{ Case = "a unit.json change"; Expect = "never self-service"
           Change = { Edit "workloads/demo/nonprod/rg-app-dev/unit.json" " " } }
        @{ Case = "a new unit"; Expect = "new or its unit.json changed"
           Change = { New-Item -ItemType Directory -Path "workloads/demo/nonprod/rg-new-dev" | Out-Null
                      '{"mode":"managed","stage":"nonprod","resourceGroup":"rg-new-dev"}' | Set-Content "workloads/demo/nonprod/rg-new-dev/unit.json"
                      "param a string" | Set-Content "workloads/demo/nonprod/rg-new-dev/main.bicep" } }
        @{ Case = "a role assignment declared in the unit"; Expect = "Microsoft.Authorization"
           Change = { Edit "workloads/demo/nonprod/rg-app-dev/main.bicep" "resource ra 'Microsoft.Authorization/roleAssignments@2022-04-01' = {`n  name: 'x'`n}" } }
        @{ Case = "a module change"; Expect = "Not a unit's main.bicep"
           Change = { Edit "modules/x/main.bicep" "param b string" } }
        @{ Case = "a pipeline-applied grant instance (merging applies it)"; Expect = "Pipeline-applied grant instance"
           Change = { New-Item -ItemType Directory -Path "modules/iac-deploy-workloads-nonprod-rg-grant/instances" -Force | Out-Null
                      "// PIPELINE-APPLIED by deploy-units' onboard job (ci/units/onboard-units.sh)`nusing '../main.bicep'" |
                          Set-Content "modules/iac-deploy-workloads-nonprod-rg-grant/instances/demo-nonprod-rg-app-dev.bicepparam" } }
        @{ Case = "a deleted file"; Expect = "Deletes go through normal review"
           Change = { Remove-Item "workloads/demo/nonprod/rg-app-dev/main.bicepparam" } }
        @{ Case = "a disabled domain"; Expect = "isn't switched on"
           Change = { Edit "workloads/other/nonprod/rg-x-dev/main.bicepparam" "param x = 1" } }
        @{ Case = "a folder and unit.json that disagree on stage"; Expect = "refusing to resolve"
           Change = { Edit "workloads/demo/nonprod/rg-mislabel/main.bicepparam" "param x = 1" } }
        @{ Case = "param environment = 'prod' in a non-prod unit"; Expect = "param environment = 'prod'"
           Change = { "using './main.bicep'`nparam environment = 'prod'" | Set-Content "workloads/demo/nonprod/rg-app-dev/main.bicepparam" } }
        @{ Case = "one good file and one bad one (all or nothing)"; Expect = "adoption units"
           Change = { Edit "workloads/demo/nonprod/rg-app-dev/main.bicepparam" "param x = 1"
                      Edit "workloads/demo/nonprod/rg-legacy-dev/main.bicepparam" "param x = 1" } }
    ) {
        $run = Invoke-Policy -Change $Change
        $run.ExitCode | Should -Be 0
        $run.Result.verdict | Should -Be "normal-review"
        ($run.Result.reasons -join "`n") | Should -Match ([regex]::Escape($Expect))
    }

    It "an author outside the owning team" {
        $run = Invoke-Policy -Teams "someone-else" { Edit "workloads/demo/nonprod/rg-app-dev/main.bicepparam" "param x = 1" }
        $run.Result.verdict | Should -Be "normal-review"
        ($run.Result.reasons -join "`n") | Should -Match "isn't in demo-developers"
    }

    It "a PR with no changes" {
        $run = Invoke-Policy { }
        $run.Result.verdict | Should -Be "normal-review"
    }
}

Describe "merge policy: the real configuration" {
    It "has Field Services, the ADR-0011 pilot, switched off until its preconditions are met" {
        $cfg = Get-Content -Raw $script:RealDomains | ConvertFrom-Json -AsHashtable
        $cfg.domains["field-services"].enabled | Should -BeFalse
    }

    It "protects Field Services' shared network and environment groups" {
        $cfg = Get-Content -Raw $script:RealDomains | ConvertFrom-Json -AsHashtable
        foreach ($rg in @("rg-fieldservices-shared", "rg-fieldservices-dev", "rg-fieldservices-qa", "rg-fieldservices-uat")) {
            $cfg.domains["field-services"].protectedResourceGroups | Should -Contain $rg
        }
    }
}

Describe "merge policy: request PRs (G2, non-prod only)" {
    BeforeAll { $script:FS = "field-services-developers" }

    It "a changed non-prod request with exactly its regenerated units (its grants unchanged): nonprod-auto" {
        $officers = @(@{ name = "Azure - Crewboard Secrets Officers"; objectId = "11111111-2222-3333-4444-555555555555" })
        $run = Invoke-Policy -Requests -Teams $FS { Set-Request "crewboard" @{ environments = @("dev", "qa"); secretsOfficers = $officers } -Generate }
        $run.ExitCode | Should -Be 0
        $run.Result.verdict | Should -Be "nonprod-auto"
        $run.Result.basis | Should -Be "request"
        $run.Result.domain | Should -Be "field-services"
        ($run.Result.files.file -join "`n") | Should -Match "rg-crewboard-dev/main.bicepparam"
    }

    It "a new non-prod request with its new units and rendered grants: nonprod-onboarding (D1: approval, not auto)" {
        $run = Invoke-Policy -Requests -Teams $FS { Set-Request "dispatch" @{ environments = @("dev", "qa", "uat") } -Generate }
        $run.Result.verdict | Should -Be "nonprod-onboarding"
        $run.Result.approvers | Should -Be "cloud-engineers"
        $run.Result.domain | Should -Be "field-services"
        $run.Result.basis | Should -Be "request"
        @($run.Result.files | Where-Object { -not $_.ok }).Count | Should -Be 0
        ($run.Result.files | Where-Object { $_.file -like "*/unit.json" }).Count | Should -Be 3
        (@($run.Result.files | Where-Object { $_.onboarding }).file | Sort-Object) | Should -Be @(
            "ci/units/granted-nonprod-units.txt"
            "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-dispatch-dev.bicepparam"
            "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-dispatch-qa.bicepparam"
            "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-dispatch-uat.bicepparam"
        )
    }

    It "a request change that re-tags its resource groups re-renders its grants: nonprod-onboarding" {
        $run = Invoke-Policy -Requests -Teams $FS { Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-NEW" } -Generate }
        $run.Result.verdict | Should -Be "nonprod-onboarding"
        (@($run.Result.files | Where-Object { $_.onboarding }).file -join "`n") | Should -Match "instances/field-services-nonprod-rg-crewboard-dev.bicepparam"
    }

    It "onboarding with no onboardingApprovers team in the domains file: normal-review" {
        $run = Invoke-Policy -Requests -Teams $FS -NoApprovers { Set-Request "dispatch" @{ environments = @("dev") } -Generate }
        $run.Result.verdict | Should -Be "normal-review"
        ($run.Result.reasons -join "`n") | Should -Match "names no onboardingApprovers team"
    }

    It "onboarding <Case>: normal-review" -ForEach @(
        @{ Case = "with a hand-edited grant instance"; Expect = "Doesn't match what workload-requests/field-services/dispatch.json renders"
           Change = { Set-Request "dispatch" @{ environments = @("dev") } -Generate
                      Edit "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-dispatch-dev.bicepparam" "param planPrincipalId = ''" } }
        @{ Case = "with a hand-granted line added outside the generated block"; Expect = "Changes hand-granted lines outside the generated block"
           Change = { Set-Request "dispatch" @{ environments = @("dev") } -Generate
                      $l = Get-Content -Raw "ci/units/granted-nonprod-units.txt"
                      ("field-services-nonprod-rg-handmade-dev`n" + $l) | Set-Content "ci/units/granted-nonprod-units.txt" -NoNewline } }
        @{ Case = "replacing a hand-written grant instance"; Expect = "Replaces a hand-written grant instance"
           Base = $true
           Change = { Set-Request "dispatch" @{ environments = @("dev") } -CopyAll } }
        @{ Case = "for a shared environment group"; Expect = "shared network and environment groups"
           Change = { Set-Request "fieldservices" @{ environments = @("dev") } -Generate } }
    ) {
        $run = Invoke-Policy -Requests -Teams $FS -Change $Change -HandInstance:([bool]$Base)
        $run.Result.verdict | Should -Be "normal-review"
        ($run.Result.reasons -join "`n") | Should -Match ([regex]::Escape($Expect))
    }

    It "<Case>: normal-review" -ForEach @(
        @{ Case = "generated files that don't match what the request renders (request changed after generating)"; Expect = "engine --check"
           Change = { Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-NEW" } -Generate
                      Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-OTHER" } } }
        @{ Case = "a request changed without regenerating its units"; Expect = "engine --check"
           Change = { Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-NEW" } } }
        @{ Case = "a hand edit to a generated file alongside the request"; Expect = "hand-edited or stale"
           Change = { Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-NEW" } -Generate
                      Edit "workloads/field-services/nonprod/rg-crewboard-dev/main.bicepparam" "param extra = 'x'" } }
        @{ Case = "a prod request"; Expect = "G2: non-prod only"
           Change = { Set-Request "crewboard" @{ environments = @("dev", "qa", "prod") } -Generate } }
        @{ Case = "a request plus a hand-written unit's file (falls back to the unit rules)"; Expect = "Not judged as a request PR"
           Change = { Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-NEW" } -Generate
                      Edit "workloads/field-services/nonprod/rg-handmade-dev/main.bicepparam" "param x = 1" } }
        @{ Case = "a request plus a module change (falls back to the unit rules)"; Expect = "Not a unit's main.bicep"
           Change = { Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-NEW" } -Generate
                      Edit "modules/x/main.bicep" "param b string" } }
        @{ Case = "a request that overwrites a hand-written unit"; Expect = "converting it to a request"
           Change = { Set-Request "handmade" @{ environments = @("dev") } -CopyOver } }
        @{ Case = "a hand edit to a generated unit with no request change"; Expect = "generated from a workload request"
           Change = { Edit "workloads/field-services/nonprod/rg-crewboard-dev/main.bicepparam" "param extra = 'x'" } }
    ) {
        $run = Invoke-Policy -Requests -Teams $FS -Change $Change
        $run.ExitCode | Should -Be 0
        $run.Result.verdict | Should -Be "normal-review"
        ($run.Result.reasons -join "`n") | Should -Match ([regex]::Escape($Expect))
    }

    It "a request PR from outside the owning team: normal-review" {
        $run = Invoke-Policy -Requests -Teams "demo-developers" { Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-NEW" } -Generate }
        $run.Result.verdict | Should -Be "normal-review"
        ($run.Result.reasons -join "`n") | Should -Match "isn't in field-services-developers"
    }

    It "fails closed when the engine can't run: normal-review" {
        $run = Invoke-Policy -Requests -Teams $FS -Engine "/nonexistent/generate-from-request.sh" { Set-Request "crewboard" @{ environments = @("dev", "qa"); costCenter = "CC-NEW" } -Generate }
        $run.Result.verdict | Should -Be "normal-review"
        ($run.Result.reasons -join "`n") | Should -Match "can't render it"
    }
}

Describe "merge policy: contribution files are judged by their source request (G1, G2)" {
    # The real engine doesn't render contribution files yet; the stub renders
    # <host>/contrib-<workload>.bicepparam for a request naming its host unit.
    It "<Case>" -ForEach @(
        @{ Case = "matching contribution into a managed non-prod host: nonprod-auto"; HostUnit = "workloads/demo/nonprod/rg-app-dev"; Verdict = "nonprod-auto"; Expect = "machine checks alone" }
        @{ Case = "contribution into a prod host: normal-review"; HostUnit = "workloads/demo/prod/rg-app-prod"; Verdict = "normal-review"; Expect = "prod unit" }
        @{ Case = "contribution into an adoption host: normal-review"; HostUnit = "workloads/demo/nonprod/rg-legacy-dev"; Verdict = "normal-review"; Expect = "isn't a managed nonprod unit" }
        @{ Case = "contribution into a unit that doesn't exist yet: normal-review"; HostUnit = "workloads/demo/nonprod/rg-nowhere-dev"; Verdict = "normal-review"; Expect = "is new or its unit.json changed" }
        @{ Case = "hand-edited contribution: normal-review"; HostUnit = "workloads/demo/nonprod/rg-app-dev"; Verdict = "normal-review"; Expect = "hand-edited or stale"; Tamper = $true }
    ) {
        $h = $HostUnit; $t = [bool]$Tamper
        $run = Invoke-Policy -Engine $script:StubEngine -Change {
            New-Item -ItemType Directory -Path "workload-requests/demo" -Force | Out-Null
            @{ workload = "orders"; host = $h } | ConvertTo-Json | Set-Content "workload-requests/demo/orders.json"
            New-Item -ItemType Directory -Path $h -Force | Out-Null
            $text = "// GENERATED by ci/units/generate-from-request.sh from`n// contribution for orders`n"
            if ($t) { $text += "param extra = 1`n" }
            [IO.File]::WriteAllText((Join-Path (Get-Location) "$h/contrib-orders.bicepparam"), $text)
        }.GetNewClosure()
        $run.Result.verdict | Should -Be $Verdict
        ($run.Result.reasons -join "`n") | Should -Match ([regex]::Escape($Expect))
        if ($Verdict -eq "nonprod-auto") { $run.Result.domain | Should -Be "demo" }
    }
}
