#Requires -Modules Pester

<#
.SYNOPSIS
Behaviour tests for staged build & deploy releases (plan item B0b):
release.sh, promote.sh and pin-internal-refs.sh, which a cloud-team admin
runs by hand (manual by design, GAPS #198).

.DESCRIPTION
Each test runs the real scripts in a scratch clone whose `origin` is a
bare repo in TestDrive, so pushes land there and nothing reaches GitHub.
Pinned here:
- a release creates vX.Y.Z and leaves the major tag (v2) where it was;
- internal `uses: PikeElectric/pike-platform/.github/...@<ref>` lines are
  pinned to vX.Y.Z in the tagged commit, and main isn't pushed;
- `uses: ./` in a released workflow or composite action stops a release;
- promote moves v2 only to an existing, annotated, correctly pinned
  release, needs a canary run URL to move forward, and rolls back
  without one;
- release.sh never moves a major tag itself, and no workflow runs either
  script (none can push v* tags).

Run: Invoke-Pester golden-paths/build-deploy/release/release.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
    $script:Scripts = $PSScriptRoot
    $script:Canary = "https://github.com/PikeElectric/pdf-extractor/actions/runs/123456789"

    function Invoke-Git {
        param([string]$Dir)
        $out = & git -C $Dir @args 2>&1
        if ($LASTEXITCODE -ne 0) { throw "git $args failed: $out" }
        return $out
    }

    # A scratch pike-platform. v2.2.0 (with v2 on it) has no internal
    # refs, like the real v2.0.0-v2.2.0. main then adds a build-deploy
    # workflow calling a composite action that calls another, both at
    # @main, plus a comment showing callers how to pin @v2 (what B0c will
    # look like). -Workflow replaces that workflow; -NoActions drops the
    # composite action.
    function New-Fixture {
        param([string]$Workflow, [switch]$NoActions)
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        $origin = Join-Path $root "origin.git"
        $work = Join-Path $root "work"
        & git init -q --bare -b main $origin
        & git init -q -b main $work
        Invoke-Git $work remote add origin $origin | Out-Null

        New-Item -ItemType Directory -Force -Path (Join-Path $work ".github/workflows"), (Join-Path $work "golden-paths/build-deploy") | Out-Null
        $plain = "on:`n  workflow_call:`njobs:`n  a:`n    runs-on: ubuntu-latest`n    steps:`n      - run: true"
        $plain | Set-Content (Join-Path $work ".github/workflows/build-deploy-api-service.yml")
        "# changelog`n`n## v2.2.0 (2026-11-03)" | Set-Content (Join-Path $work "golden-paths/build-deploy/CHANGELOG.md")
        Invoke-Git $work add -A | Out-Null
        Invoke-Git $work commit -qm "v2.2.0 content" | Out-Null
        Invoke-Git $work tag -a v2.2.0 -m "build-deploy workflows v2.2.0" | Out-Null
        Invoke-Git $work tag -a v2 -m "build-deploy workflows v2 -> v2.2.0" | Out-Null

        if (-not $Workflow) {
            $Workflow = @"
on:
  workflow_call:
# Callers:
#   uses: PikeElectric/pike-platform/.github/workflows/build-deploy-api-service.yml@v2
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: PikeElectric/pike-platform/.github/actions/build-scan-push@main
      - name: quoted
        uses: "PikeElectric/pike-platform/.github/actions/build-scan-push@main"  # trailing comment
"@
        }
        $Workflow | Set-Content (Join-Path $work ".github/workflows/build-deploy-api-service.yml")
        if (-not $NoActions) {
            New-Item -ItemType Directory -Force -Path (Join-Path $work ".github/actions/build-scan-push") | Out-Null
            @"
runs:
  using: composite
  steps:
    - uses: PikeElectric/pike-platform/.github/actions/inner@main
"@ | Set-Content (Join-Path $work ".github/actions/build-scan-push/action.yml")
        }
        "# changelog`n`n## v2.3.0 (2026-11-06)`n`n## v2.2.0 (2026-11-03)" | Set-Content (Join-Path $work "golden-paths/build-deploy/CHANGELOG.md")
        Invoke-Git $work add -A | Out-Null
        Invoke-Git $work commit -qm "main moves on" | Out-Null
        Invoke-Git $work push -q origin main --tags | Out-Null
        return [pscustomobject]@{ Work = $work; Origin = $origin }
    }

    function Invoke-Script {
        param([string]$Dir, [string]$Name, [string[]]$Arguments)
        Push-Location $Dir
        try { $out = & bash (Join-Path $script:Scripts $Name) @Arguments 2>&1; $code = $LASTEXITCODE }
        finally { Pop-Location }
        return [pscustomobject]@{ Code = $code; Output = ($out -join "`n") }
    }

    function Get-OriginTag {
        param($Fixture, [string]$Tag)
        $sha = & git -C $Fixture.Origin rev-parse -q --verify "refs/tags/$Tag^{commit}" 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        return $sha
    }

    # Scratch git config: no signing, no hooks, no user settings.
    $script:OldEnv = @{}
    $gitEnv = @{
        GIT_CONFIG_GLOBAL = (Join-Path $TestDrive "gitconfig"); GIT_CONFIG_NOSYSTEM = "1"
        GIT_AUTHOR_NAME = "test"; GIT_AUTHOR_EMAIL = "test@example.invalid"
        GIT_COMMITTER_NAME = "test"; GIT_COMMITTER_EMAIL = "test@example.invalid"
        GITHUB_STEP_SUMMARY = (Join-Path $TestDrive "summary.md")
    }
    "" | Set-Content $gitEnv.GIT_CONFIG_GLOBAL
    foreach ($k in $gitEnv.Keys) { $script:OldEnv[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $gitEnv[$k]) }
}

AfterAll {
    foreach ($k in $script:OldEnv.Keys) { [Environment]::SetEnvironmentVariable($k, $script:OldEnv[$k]) }
}

Describe "release.sh" {
    It "creates vX.Y.Z on origin and leaves the major tag where it was" {
        $f = New-Fixture
        $v2Before = Get-OriginTag $f "v2"

        $r = Invoke-Script $f.Work "release.sh" @("v2.3.0")

        $r.Code | Should -Be 0 -Because $r.Output
        Get-OriginTag $f "v2.3.0" | Should -Not -BeNullOrEmpty
        Get-OriginTag $f "v2" | Should -Be $v2Before
        & git -C $f.Origin cat-file -t "refs/tags/v2.3.0" | Should -Be "tag"
    }

    It "pins internal action refs to the release tag in the tagged commit, and doesn't push main" {
        $f = New-Fixture
        $mainBefore = & git -C $f.Origin rev-parse refs/heads/main

        (Invoke-Script $f.Work "release.sh" @("v2.3.0")).Code | Should -Be 0

        $wf = & git -C $f.Origin show "v2.3.0:.github/workflows/build-deploy-api-service.yml"
        $wf | Should -Contain "      - uses: PikeElectric/pike-platform/.github/actions/build-scan-push@v2.3.0"
        $wf | Should -Contain '        uses: "PikeElectric/pike-platform/.github/actions/build-scan-push@v2.3.0"  # trailing comment'
        $wf | Should -Contain "#   uses: PikeElectric/pike-platform/.github/workflows/build-deploy-api-service.yml@v2" -Because "comments aren't refs"
        $wf | Should -Contain "      - uses: actions/checkout@v7"
        & git -C $f.Origin show "v2.3.0:.github/actions/build-scan-push/action.yml" | Should -Contain "    - uses: PikeElectric/pike-platform/.github/actions/inner@v2.3.0" -Because "nested composites are pinned too"

        & git -C $f.Origin rev-parse "v2.3.0^{commit}^" | Should -Be $mainBefore -Because "the release commit sits on top of main"
        & git -C $f.Origin rev-parse refs/heads/main | Should -Be $mainBefore
        & git -C $f.Origin show "main:.github/workflows/build-deploy-api-service.yml" | Should -Contain "      - uses: PikeElectric/pike-platform/.github/actions/build-scan-push@main"
    }

    It "tags the current commit itself when there are no internal refs" {
        $f = New-Fixture -NoActions -Workflow "on:`n  workflow_call:`njobs:`n  a:`n    runs-on: ubuntu-latest`n    steps:`n      - run: true"

        (Invoke-Script $f.Work "release.sh" @("v2.3.0")).Code | Should -Be 0

        Get-OriginTag $f "v2.3.0" | Should -Be (& git -C $f.Origin rev-parse refs/heads/main)
    }

    It "refuses <Why>, pushing nothing" -ForEach @(
        @{ Why = "a malformed version"; Version = "2.3.0"; Match = "must look like" }
        @{ Why = "a version that already exists"; Version = "v2.2.0"; Match = "already exists" }
        @{ Why = "a version with no changelog heading"; Version = "v2.4.0"; Match = "no '## v2.4.0' heading" }
    ) {
        $f = New-Fixture
        $tagsBefore = & git -C $f.Origin tag --list

        $r = Invoke-Script $f.Work "release.sh" @($Version)

        $r.Code | Should -Not -Be 0
        $r.Output | Should -Match $Match
        & git -C $f.Origin tag --list | Should -Be $tagsBefore
    }

    It "refuses a version that exists only on origin" {
        $f = New-Fixture
        Invoke-Git $f.Work tag -a v2.3.0 -m x | Out-Null
        Invoke-Git $f.Work push -q origin refs/tags/v2.3.0 | Out-Null
        Invoke-Git $f.Work tag --delete v2.3.0  # not -d: PowerShell reads that as -Dir | Out-Null

        $r = Invoke-Script $f.Work "release.sh" @("v2.3.0")

        $r.Code | Should -Not -Be 0
        $r.Output | Should -Match "already exists"
    }

    It "refuses a build-deploy workflow that uses a local ./ action" {
        $f = New-Fixture -Workflow "on:`n  workflow_call:`njobs:`n  a:`n    runs-on: ubuntu-latest`n    steps:`n      - uses: ./.github/actions/build-scan-push"

        $r = Invoke-Script $f.Work "release.sh" @("v2.3.0")

        $r.Code | Should -Not -Be 0
        $r.Output | Should -Match "local action ref"
        Get-OriginTag $f "v2.3.0" | Should -BeNullOrEmpty
    }
}

Describe "promote.sh" {
    BeforeEach {
        $script:F = New-Fixture
        (Invoke-Script $script:F.Work "release.sh" @("v2.3.0")).Code | Should -Be 0
    }

    It "moves the major tag to the release and records the canary run" {
        $r = Invoke-Script $script:F.Work "promote.sh" @("v2.3.0", $script:Canary)

        $r.Code | Should -Be 0 -Because $r.Output
        Get-OriginTag $script:F "v2" | Should -Be (Get-OriginTag $script:F "v2.3.0")
        $msg = (& git -C $script:F.Origin tag --list v2 --format='%(contents)') -join "`n"
        $msg | Should -Match ([regex]::Escape("v2 -> v2.3.0 (canary: $script:Canary)"))
    }

    It "rolls back to an older release without a canary run" {
        (Invoke-Script $script:F.Work "promote.sh" @("v2.3.0", $script:Canary)).Code | Should -Be 0

        $r = Invoke-Script $script:F.Work "promote.sh" @("v2.2.0")

        $r.Code | Should -Be 0 -Because $r.Output
        Get-OriginTag $script:F "v2" | Should -Be (Get-OriginTag $script:F "v2.2.0")
        (& git -C $script:F.Origin tag --list v2 --format='%(contents)') -join "`n" | Should -Match "rollback from v2.3.0"
    }

    It "refuses <Why>, leaving the major tag alone" -ForEach @(
        @{ Why = "a release that doesn't exist"; Version = "v2.9.0"; Run = "https://github.com/PikeElectric/x/actions/runs/1"; Match = "not a release" }
        @{ Why = "a malformed version"; Version = "v2.3"; Run = "https://github.com/PikeElectric/x/actions/runs/1"; Match = "must look like" }
        @{ Why = "moving forward with no canary run"; Version = "v2.3.0"; Run = ""; Match = "needs the URL of a successful deploy run" }
        @{ Why = "a canary run outside PikeElectric"; Version = "v2.3.0"; Run = "https://github.com/someone/x/actions/runs/1"; Match = "needs the URL" }
        @{ Why = "a canary URL that isn't a run"; Version = "v2.3.0"; Run = "https://github.com/PikeElectric/x/pull/5"; Match = "needs the URL" }
        @{ Why = "the release it already points at"; Version = "v2.2.0"; Run = ""; Match = "already points at v2.2.0" }
    ) {
        $before = Get-OriginTag $script:F "v2"

        $r = Invoke-Script $script:F.Work "promote.sh" @($Version, $Run)

        $r.Code | Should -Not -Be 0
        $r.Output | Should -Match $Match
        Get-OriginTag $script:F "v2" | Should -Be $before
    }

    It "refuses a lightweight tag (not made by release.sh)" {
        Invoke-Git $script:F.Work tag v2.4.0 | Out-Null
        Invoke-Git $script:F.Work push -q origin refs/tags/v2.4.0 | Out-Null

        $r = Invoke-Script $script:F.Work "promote.sh" @("v2.4.0", $script:Canary)

        $r.Code | Should -Not -Be 0
        $r.Output | Should -Match "not a release"
    }

    It "refuses a hand-made tag whose internal refs aren't pinned to it" {
        Invoke-Git $script:F.Work checkout -q main | Out-Null
        Invoke-Git $script:F.Work reset -q --hard origin/main | Out-Null
        Invoke-Git $script:F.Work tag -a v2.4.0 -m "by hand" | Out-Null
        Invoke-Git $script:F.Work push -q origin refs/tags/v2.4.0 | Out-Null

        $r = Invoke-Script $script:F.Work "promote.sh" @("v2.4.0", $script:Canary)

        $r.Code | Should -Not -Be 0
        $r.Output | Should -Match "aren't pinned to v2.4.0"
        Get-OriginTag $script:F "v2" | Should -Be (Get-OriginTag $script:F "v2.2.0")
    }

    It "refuses a tag that isn't on origin" {
        Invoke-Git $script:F.Work tag -a v2.5.0 -m "local only" | Out-Null

        $r = Invoke-Script $script:F.Work "promote.sh" @("v2.5.0", $script:Canary)

        $r.Code | Should -Not -Be 0
        $r.Output | Should -Match "not on origin"
    }
}

Describe "pin-internal-refs.sh on this repo" {
    It "pins every internal ref in a copy of .github and the check passes" {
        $copy = Join-Path $TestDrive "copy"
        New-Item -ItemType Directory -Path $copy | Out-Null
        Copy-Item -Recurse (Join-Path $script:Repo ".github") $copy

        & bash (Join-Path $script:Scripts "pin-internal-refs.sh") v9.9.9 $copy
        $LASTEXITCODE | Should -Be 0
        $out = & bash (Join-Path $script:Scripts "pin-internal-refs.sh") --check v9.9.9 $copy 2>&1
        $LASTEXITCODE | Should -Be 0 -Because ($out -join "`n")
    }
}

Describe "manual by design (Joel, 2026-11-15; GAPS #198)" {
    It "no workflow runs release.sh or promote.sh" {
        # GITHUB_TOKEN can't push v* tags (tags-release-create) or the
        # release commit's workflow-file changes; Joel chose manual over a
        # release GitHub App. A workflow that calls them would only fail.
        $hits = & git -C $script:Repo grep -lE 'release/(release|promote)\.sh' -- '.github/workflows'
        $hits | Should -BeNullOrEmpty
    }

    It "release.sh never moves a tag itself" {
        Get-Content (Join-Path $script:Scripts "release.sh") | Where-Object { $_ -notmatch '^\s*#' } | Should -Not -Match '--force|tag -f' -Because "release.sh must not move the major tag"
    }
}
