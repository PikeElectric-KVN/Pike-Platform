#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/units/provider-preflight.sh, lib/required-providers.jq and
required-providers.json. No Azure access needed: templates compile with the
real `az bicep`, provider state comes from a stub. Runs in CI.

.DESCRIPTION
Found 2026-11-03: MDM dev's first storage deploy failed partway with
MissingSubscriptionRegistration, because Microsoft.Storage wasn't registered
on its subscription and the pipeline can't register providers. These pin
that a unit needing an unregistered provider is stopped before it deploys,
with one message naming the subscription, the providers and what to ask
for; that providers inside nested deployments are found; that the check
only ever reads; and that the catalog covers every managed unit's template.

Run: Invoke-Pester ci/units/provider-preflight.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Script = Join-Path $PSScriptRoot "provider-preflight.sh"
    $script:Lib = Join-Path $PSScriptRoot "lib/required-providers.jq"
    $script:Catalog = Join-Path $PSScriptRoot "required-providers.json"
    $script:Fixtures = Join-Path $PSScriptRoot "fixtures/providers"
    $script:RealAz = (Get-Command az -ErrorAction Stop).Source
    $script:Sub = "22222222-2222-2222-2222-222222222222"
    $script:OtherSub = "33333333-3333-3333-3333-333333333333"

    # `bicep ...` goes to the real az. `provider show` answers from
    # PREFLIGHT_STUB_STATES ("<sub> <namespace> <state>" lines; anything
    # unlisted is NotRegistered), or fails like ARM does for a subscription
    # in PREFLIGHT_STUB_DENY. Anything else is a call the script mustn't make.
    $script:StubAz = Join-Path ([IO.Path]::GetTempPath()) "az-preflight-$([guid]::NewGuid())"
    Set-Content -Path $script:StubAz -Value @'
#!/usr/bin/env bash
echo "$*" >> "$PREFLIGHT_STUB_LOG"
if [ "${1:-}" = "bicep" ]; then exec "$PREFLIGHT_REAL_AZ" "$@"; fi
if [ "${1:-} ${2:-}" = "provider show" ]; then
  ns=""; sub=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --namespace) ns="$2"; shift 2 ;;
      --subscription) sub="$2"; shift 2 ;;
      *) shift ;;
    esac
  done
  if [ -n "${PREFLIGHT_STUB_DENY:-}" ] && [ "$sub" = "$PREFLIGHT_STUB_DENY" ]; then
    echo "ERROR: (AuthorizationFailed) The client does not have authorization to perform action 'Microsoft.Resources/subscriptions/providers/read' over scope '/subscriptions/$sub'" >&2
    exit 1
  fi
  state=$(awk -v s="$sub" -v n="$ns" 'tolower($1) == tolower(s) && tolower($2) == tolower(n) { print $3 }' "$PREFLIGHT_STUB_STATES")
  echo "${state:-NotRegistered}"
  exit 0
fi
echo "stub az: unexpected call: $*" >&2
exit 99
'@
    & chmod +x $script:StubAz

    function New-Unit {
        param([string]$Fixture, [string]$Name = "", [string]$Sub = $script:Sub, [string]$Status = "active", [string]$Template = "", [string]$Parameters = "")
        if (-not $Template) { $Template = "$Fixture/main.bicep" }
        if (-not $Parameters) { $Parameters = "$Fixture/main.bicepparam" }
        if (-not $Name) { $Name = "demo-nonprod-rg-$Fixture" }
        @{ name = $Name; path = "workloads/demo/nonprod/rg-$Fixture"; scope = "resourceGroup"; mode = "managed"; stage = "nonprod"
           status = $Status; subscriptionId = $Sub; resourceGroup = "rg-$Fixture"; template = $Template
           parameters = $Parameters; previewOnly = $false }
    }

    # States: hashtable of "<namespace>" (on $script:Sub) or "<sub> <namespace>" -> state.
    function Invoke-Preflight {
        param([object[]]$Units, [hashtable]$States = @{}, [string]$Deny = "", [string[]]$Extra = @())
        $dir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid())
        New-Item -ItemType Directory -Path $dir | Out-Null
        try {
            $unitsFile = Join-Path $dir "units.json"
            @{ units = $Units } | ConvertTo-Json -Depth 6 | Set-Content $unitsFile
            $statesFile = Join-Path $dir "states.txt"
            ($States.GetEnumerator() | ForEach-Object {
                $k = if ($_.Key -match " ") { $_.Key } else { "$($script:Sub) $($_.Key)" }
                "$k $($_.Value)"
            }) -join "`n" | Set-Content $statesFile
            $log = Join-Path $dir "az.log"
            $md = Join-Path $dir "preflight.md"
            $env:PROVIDER_PREFLIGHT_AZ = $script:StubAz
            $env:PREFLIGHT_REAL_AZ = $script:RealAz
            $env:PREFLIGHT_STUB_STATES = $statesFile
            $env:PREFLIGHT_STUB_LOG = $log
            $env:PREFLIGHT_STUB_DENY = $Deny
            $env:PIKE_REPO_ROOT = $script:Fixtures
            try {
                $errFile = Join-Path $dir "stderr.txt"
                $stdout = & bash $script:Script --units $unitsFile --markdown $md @Extra 2> $errFile
                $code = $LASTEXITCODE
            } finally {
                Remove-Item Env:PROVIDER_PREFLIGHT_AZ, Env:PREFLIGHT_REAL_AZ, Env:PREFLIGHT_STUB_STATES, Env:PREFLIGHT_STUB_LOG, Env:PREFLIGHT_STUB_DENY, Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue
            }
            $calls = if (Test-Path $log) { @(Get-Content $log) } else { @() }
            return [pscustomobject]@{
                ExitCode = $code
                Report = if ($stdout) { ($stdout -join "`n") | ConvertFrom-Json } else { $null }
                Stderr = (Get-Content $errFile -Raw)
                Markdown = (Get-Content $md -Raw -ErrorAction SilentlyContinue)
                ProviderCalls = @($calls | Where-Object { $_ -like "provider *" })
                AllCalls = $calls
            }
        } finally {
            Remove-Item -Recurse -Force $dir
        }
    }
}

AfterAll {
    Remove-Item -Force $script:StubAz -ErrorAction SilentlyContinue
}

Describe "provider-preflight.sh" {
    It "fails a unit needing Microsoft.Storage on a subscription without it, saying what to ask for" {
        $r = Invoke-Preflight -Units @(New-Unit storage)
        $r.ExitCode | Should -Be 2
        $r.Stderr | Should -Match "::error::Subscription $($script:Sub) is missing resource provider registration for Microsoft\.Storage \(NotRegistered\)"
        $r.Stderr | Should -Match "demo-nonprod-rg-storage"
        $r.Stderr | Should -Match "MissingSubscriptionRegistration"
        $r.Stderr | Should -Match "Ask the cloud team"
        $r.Stderr | Should -Match "az provider register --subscription $($script:Sub) --namespace Microsoft\.Storage"
        $r.Markdown | Should -Match "❌ Subscription ``$($script:Sub)`` is missing: ``Microsoft\.Storage``"
    }

    It "passes the same unit once Microsoft.Storage is registered" {
        $r = Invoke-Preflight -Units @(New-Unit storage) -States @{ "Microsoft.Storage" = "Registered" }
        $r.ExitCode | Should -Be 0
        $r.Report.missing.Count | Should -Be 0
        $r.Markdown | Should -Match "All 1 provider registration\(s\) needed by 1 unit\(s\) are in place"
    }

    It "treats a registration still in progress as missing" {
        $r = Invoke-Preflight -Units @(New-Unit storage) -States @{ "Microsoft.Storage" = "Registering" }
        $r.ExitCode | Should -Be 2
        $r.Stderr | Should -Match "Microsoft\.Storage \(Registering: started, not finished yet\)"
    }

    It "finds providers inside nested deployments, two modules deep, and extension resources' own namespace" {
        $r = Invoke-Preflight -Units @(New-Unit nested) -States @{ "Microsoft.ServiceBus" = "Registered" }
        $r.ExitCode | Should -Be 2
        @($r.Report.units[0].check) | Should -Be @("Microsoft.Insights", "Microsoft.ServiceBus")
        $r.Stderr | Should -Match "missing resource provider registration for Microsoft\.Insights \(NotRegistered\), needed"
    }

    It "doesn't check providers that only deploy into another subscription" {
        $r = Invoke-Preflight -Units @(New-Unit cross-subscription) -States @{ "Microsoft.KeyVault" = "Registered" }
        $r.ExitCode | Should -Be 0
        @($r.ProviderCalls).Count | Should -Be 1
        $r.ProviderCalls[0] | Should -Match "--namespace Microsoft\.KeyVault"
        @($r.Report.units[0].otherSubscription) | Should -Be @("Microsoft.Network")
        $r.Stderr | Should -Match "::notice::.*Microsoft\.Network only in nested deployments into another subscription"
    }

    It "skips check: false namespaces from the catalog without calling Azure" {
        $r = Invoke-Preflight -Units @(New-Unit catalog-skip)
        $r.ExitCode | Should -Be 0
        $r.ProviderCalls.Count | Should -Be 0
        @($r.Report.units[0].skipped.namespace) | Should -Be @("Microsoft.Authorization", "Microsoft.OperationsManagement")
        $r.Report.units[0].skipped[1].why | Should -Match "gallerySolutions"
    }

    It "checks a namespace missing from the catalog anyway, and says to add it" {
        $r = Invoke-Preflight -Units @(New-Unit uncatalogued)
        $r.ExitCode | Should -Be 2
        $r.Stderr | Should -Match "::error::.*Microsoft\.Cdn \(NotRegistered\)"
        $r.Stderr | Should -Match "::notice::Unit demo-nonprod-rg-uncatalogued uses Microsoft\.Cdn, not in ci/units/required-providers\.json"
    }

    It "reads a template AVM loads from a variable, and reports a linked template it can't inspect" {
        $r = Invoke-Preflight -Units @(New-Unit linked -Template "linked/main.json") -States @{ "Microsoft.App" = "Registered" }
        $r.ExitCode | Should -Be 0
        @($r.Report.units[0].check) | Should -Be @("Microsoft.App")
        $r.Stderr | Should -Match "::notice::Unit demo-nonprod-rg-linked: nested deployment\(s\) with a linked template, not inspected: linked-spec"
    }

    It "reads each (subscription, namespace) once, and names every unit that needs it" {
        $r = Invoke-Preflight -Units @((New-Unit storage -Name unit-a), (New-Unit storage -Name unit-b))
        $r.ExitCode | Should -Be 2
        @($r.ProviderCalls).Count | Should -Be 1
        $r.Stderr | Should -Match "needed by unit\(s\) unit-a, unit-b"
    }

    It "names only the subscription that's missing a provider" {
        $r = Invoke-Preflight -Units @((New-Unit storage -Name ok-unit), (New-Unit storage -Name bad-unit -Sub $script:OtherSub)) `
            -States @{ "Microsoft.Storage" = "Registered" }
        $r.ExitCode | Should -Be 2
        @($r.Report.missing).Count | Should -Be 1
        $r.Report.missing[0].subscriptionId | Should -Be $script:OtherSub
        $r.Stderr | Should -Not -Match "Subscription $($script:Sub) is missing"
    }

    It "blocks by default when provider state can't be read" {
        $r = Invoke-Preflight -Units @(New-Unit storage) -Deny $script:Sub
        $r.ExitCode | Should -Be 2
        $r.Stderr | Should -Match "::error::Couldn't read resource provider registration on subscription $($script:Sub).*AuthorizationFailed"
    }

    It "only warns about unreadable state with --unreadable warn" {
        $r = Invoke-Preflight -Units @(New-Unit storage) -Deny $script:Sub -Extra @("--unreadable", "warn")
        $r.ExitCode | Should -Be 0
        $r.Stderr | Should -Match "::warning::Couldn't read resource provider registration"
        $r.Markdown | Should -Match "⚠️ Couldn't read provider registration"
    }

    It "skips planned and disabled units, and units with no subscription" {
        $r = Invoke-Preflight -Units @((New-Unit storage -Name p -Status planned), (New-Unit storage -Name d -Status disabled), (New-Unit storage -Name n -Sub ""))
        $r.ExitCode | Should -Be 0
        $r.AllCalls.Count | Should -Be 0
        $r.Markdown | Should -Match "No units to check"
    }

    It "never calls anything but bicep build and provider show (read-only)" {
        $r = Invoke-Preflight -Units @((New-Unit storage), (New-Unit nested), (New-Unit uncatalogued), (New-Unit switched -Parameters "switched/on.bicepparam"))
        $r.AllCalls | Should -Contain "bicep build-params --file $($script:Fixtures)/switched/on.bicepparam --stdout"
        $r.AllCalls.Count | Should -BeGreaterThan 0
        $r.AllCalls | ForEach-Object { $_ | Should -Match "^(bicep build --file \S+ --stdout|bicep build-params --file \S+ --stdout|provider show --namespace \S+ --subscription \S+ --query registrationState -o tsv)$" }
    }

    # Found 2026-11-06 (plan A4): app-platform-stack gained a messaging
    # module behind if (!empty(serviceBusNamespaceName)), and every Field
    # Services unit was blocked on Microsoft.ServiceBus it never deploys.
    It "doesn't require providers of modules the unit's parameters switch off" {
        $r = Invoke-Preflight -Units @(New-Unit switched -Parameters "switched/off.bicepparam") -States @{ "Microsoft.EventGrid" = "Registered" }
        $r.ExitCode | Should -Be 0
        @($r.Report.units[0].check) | Should -Be @("Microsoft.EventGrid")
        @($r.Report.units[0].switchedOff | Sort-Object) | Should -Be @("hub", "messaging", "relay")
        $r.ProviderCalls | Should -Not -Match "Microsoft\.(ServiceBus|Relay|EventHub)"
        $r.Stderr | Should -Match "::notice::Unit demo-nonprod-rg-switched: switched off by its parameters, so their providers are not required: hub, messaging, relay"
    }

    It "still requires them when the parameters switch the modules on" {
        $r = Invoke-Preflight -Units @(New-Unit switched -Parameters "switched/on.bicepparam") -States @{ "Microsoft.EventGrid" = "Registered" }
        $r.ExitCode | Should -Be 2
        @($r.Report.units[0].check) | Should -Be @("Microsoft.EventGrid", "Microsoft.EventHub", "Microsoft.Relay", "Microsoft.ServiceBus")
        @($r.Report.units[0].switchedOff).Count | Should -Be 0
        $r.Stderr | Should -Match "missing resource provider registration for Microsoft\.EventHub \(NotRegistered\), Microsoft\.Relay \(NotRegistered\), Microsoft\.ServiceBus \(NotRegistered\)"
    }

    It "keeps requiring a provider whose condition it can't resolve (if (length(tag) > 3))" {
        # off.bicepparam leaves tag at its default, but the condition is
        # more than a plain parameter test, so it isn't evaluated.
        $r = Invoke-Preflight -Units @(New-Unit switched -Parameters "switched/off.bicepparam")
        $r.ExitCode | Should -Be 2
        $r.Stderr | Should -Match "Microsoft\.EventGrid \(NotRegistered\)"
        @($r.Report.units[0].switchedOff) | Should -Not -Contain "guess"
    }

    It "skips nothing when the unit has no parameter file (nothing is known)" {
        $r = Invoke-Preflight -Units @(New-Unit switched -Parameters "switched/missing.bicepparam")
        $r.ExitCode | Should -Be 2
        @($r.Report.units[0].check) | Should -Be @("Microsoft.EventGrid", "Microsoft.EventHub", "Microsoft.Relay", "Microsoft.ServiceBus")
        @($r.Report.units[0].switchedOff).Count | Should -Be 0
    }

    It "fails with exit 1 when a parameter file doesn't compile" {
        $r = Invoke-Preflight -Units @(New-Unit switched -Parameters "switched/broken.bicepparam")
        $r.ExitCode | Should -Be 1
        $r.Stderr | Should -Match "couldn't compile switched/broken\.bicepparam for unit demo-nonprod-rg-switched"
    }

    It "fails with exit 1 when a template doesn't compile" {
        $r = Invoke-Preflight -Units @(New-Unit storage -Template "does-not-exist/main.bicep")
        $r.ExitCode | Should -Be 1
        $r.Stderr | Should -Match "couldn't compile does-not-exist/main\.bicep for unit demo-nonprod-rg-storage"
    }

    It "rejects a bad --unreadable value" {
        $r = Invoke-Preflight -Units @(New-Unit storage) -Extra @("--unreadable", "ignore")
        $r.ExitCode | Should -Be 1
    }
}

Describe "required-providers.json" {
    BeforeAll {
        $script:Entries = (Get-Content -Raw $script:Catalog | ConvertFrom-Json).providers.PSObject.Properties
    }

    It "gives every entry a boolean check, and says why for each one it skips" {
        foreach ($e in $script:Entries) {
            $e.Value.check | Should -BeOfType [bool] -Because $e.Name
            if ($e.Value.check) { $e.Value.usedBy | Should -Not -BeNullOrEmpty -Because $e.Name }
            else { $e.Value.why | Should -Not -BeNullOrEmpty -Because $e.Name }
        }
    }

    It "covers every namespace an active managed unit's template deploys" {
        # The units that deploy (deploy-plan.sh). A namespace showing up
        # here first is a new provider: give it a reviewed entry, which is
        # also the list to pre-register on a newly vended subscription.
        $units = (& bash (Join-Path $PSScriptRoot "validate-units.sh") --json 2>$null | ConvertFrom-Json) |
            Where-Object { $_.mode -eq "managed" -and ($_.status ?? "active") -eq "active" }
        $units.Count | Should -BeGreaterThan 0
        $known = @($script:Entries.Name | ForEach-Object { $_.ToLowerInvariant() })
        $missing = foreach ($u in $units) {
            $arm = & az bicep build --file (Join-Path $script:RepoRoot $u.template) --stdout 2>$null
            $LASTEXITCODE | Should -Be 0 -Because "$($u.template) should compile"
            $found = ($arm | jq -c -f $script:Lib | ConvertFrom-Json).providers.namespace
            $found | Where-Object { $known -notcontains $_.ToLowerInvariant() } | ForEach-Object { "$($u.name): $_" }
        }
        $missing | Should -BeNullOrEmpty
    }
}

Describe "provider pre-flight wiring" {
    BeforeAll {
        function Get-Job([string]$Workflow, [string]$Job) {
            $text = Get-Content -Raw (Join-Path $script:RepoRoot ".github/workflows/$Workflow")
            [regex]::Match($text, "(?ms)^  ${Job}:\r?\n.*?(?=^  [a-z][a-z-]*:\r?\n|\z)").Value
        }
    }

    It "runs before the pre-deploy what-if re-check in deploy-units.yml, on the units that would deploy" {
        $job = Get-Job "deploy-units.yml" "whatif-recheck"
        $job | Should -Match "provider-preflight\.sh --units deploy-units\.json"
        $job.IndexOf("provider-preflight.sh") | Should -BeLessThan $job.IndexOf("run-gate.sh")
        $job.IndexOf("azure/login") | Should -BeLessThan $job.IndexOf("provider-preflight.sh")
    }

    It "runs before the what-if gate in iac-ci.yml's PR job, on the units the PR would deploy" {
        $job = Get-Job "iac-ci.yml" "what-if"
        $job | Should -Match "deploy-plan\.sh --units affected-units\.json --units-out deploy-units\.json"
        $job | Should -Match "provider-preflight\.sh --units deploy-units\.json"
        $job.IndexOf("azure/login") | Should -BeLessThan $job.IndexOf("provider-preflight.sh")
        $job.IndexOf("provider-preflight.sh") | Should -BeLessThan $job.IndexOf("run-gate.sh")
    }

    It "is in the units-tests suite" {
        Get-Job "iac-ci.yml" "units-tests" | Should -Match "ci/units/provider-preflight\.tests\.ps1"
    }
}
