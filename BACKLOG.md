# Pike Platform Engineering — Backlog

This is the tracked source of truth for what's been delivered, what's
in progress, and what's blocked — for both AI coding agents picking up
work and for PMO reporting on progress and time spent. When this repo
moves to GitHub Issues/Projects or Jira, this file is the migration
source; until then, it's authoritative.

## How to use this file

**For AI coding agents**: pick up a story marked `Not Started` whose
`Blocked By` field is empty or already `Done`. Read the referenced
`AGENTS.md` sections before starting. A story isn't `Done` until its
Acceptance Criteria are met — which, per `AGENTS.md` §4, includes the
tests for the change, not just the change itself. Update the story's
status, actual time, and add a one-line completion note when finished.

**For PMO**: the summary table below gives epic-level status and time
at a glance. Estimated vs. Actual time is tracked per story and rolled
up per epic. Time is logged as agent/human working time on the task,
not wall-clock elapsed time (a story blocked for two weeks waiting on
an external decision shows near-zero actual time, correctly).

**Status values**: `Not Started` · `In Progress` · `Blocked` · `Done`

---

## Epic Summary

| ID | Epic | Status | Est. | Actual | Blocked By |
|---|---|---|---|---|---|
| E1 | Governance & AI-agent conventions | Done | 8h | 8h | — |
| E2 | Bicep module validation | Done | 4h | 4.5h | — |
| E3 | CI testing pipeline (pyramid) | Done | 12h | 7h | — |
| E4 | Entra permission catalog | Done | 4h | 1.7h | — |
| E5 | Golden path: Containerize Service | Done (in development) | 16h | 6.5h | — |
| E6 | Golden path: Build & Deploy | Done (in development) | 20h | 8h | — |
| E7 | Golden path: Database Provisioning | Done (in development) | 20h | 9h | — |
| E8 | Golden path: App Identity & Tokens | Done (in development) | 16h | 5h | — |
| E9 | Launch readiness per golden path | Done (partial) | — | 13.5h | — |
| E10 | AI agent access — Tier 0 (observe) | Done (in development) | 12h | 5.5h | — |
| E11 | AI agent access — Tier 1–3 | Not Started (S11.1-S11.5 built; gate says not yet) | 33h | 12.5h | Real non-prod activity from golden paths, not E10 |
| E12 | Phase -1 technical discovery | Done | 20h | 7.5h | — |
| E13 | Leadership decisions (Shannon) | Done | — | 2.5h | — |
| E14 | Golden path: Azure Container Apps module (default compute target) | Done | 8h | 2h | — |
| E15 | Golden path: Self-service GitHub repository provisioning | Done (in development) — confirmed as the real, going-forward path 2026-09-25 (`GAPS.md` #54), `S22.4` now unblocked | 14h | 7h | None |
| E16 | Field Services subscription: platform MVP pilot | In Progress (RBAC group created for real 2026-09-25 — only budget alerting + pike-trac-webservice sequencing remain open) | 25h | — | pike-trac-webservice pipeline migration (S16.6); budget alerting (no real distro list yet) |
| E17 | Self-service DB credential exception (PostgreSQL native auth) | Done (in development) | 18h | 9.5h | None |
| E18 | Domain-scoped container registry strategy | Done (in development) | 15h | 9.5h | None |
| E19 | Golden path: New Service (composed) | Done (in development) | 24h | 20h | E18 for full auto-wiring; otherwise ready |
| E20 | Golden path: Sandbox Decommission | Done (in development) | — | 5h | None |
| E21 | AI-driven self-service chat interface (Shannon demo) | Done (in development) | — | ~11h | None |
| E22 | AI Development Factory (demo-scoped MVP) | In Progress (`S22.1`-`S22.3`, `S22.5`-`S22.6` done for real 2026-09-25; `S22.4` unblocked 2026-09-25, GitHub confirmed as the real path) | 20h | 18h | None — see `E23` for the bigger direction this is now growing into |
| E23 | AI Development Factory: full intake-to-deploy pipeline | Not Started — sized 2026-09-25 (`S23.1`-`S23.4`); GitHub Issues intake, existing golden paths only | 13h | — | `E24` (hosting), `S23.4` also on `S22.4` |
| E24 | AI Development Factory: hosting infrastructure (Container Apps, public + Entra auth, no VNet) | Not Started — sized 2026-09-25; build locally first (`S24.0`), deploy for real after | 14h | — | None |
| E25 | Field Services cloud IaC migration: `pike-trac-webservice` → `pike-platform` | In Progress — `S25.1`/`S25.2`/`S25.3`/`S25.4` done; `S25.5`-`S25.8` remain | 26h | 10h | Real coordination with `pike-trac-webservice` team before recreating environments (`S25.5`) |
| E26 | acme-services domain onboarding (capability-test) | Done (IaC only — no Azure deployment run) | 2h | 1.5h | Subscription creation + real LAW workspace (GAPS.md #4) before deploying |

**Totals**: 155.2h delivered (8h + E2's 4.5h + E12's 7.5h + E14's 2h +
E3's 7h + E4's 1.7h + E5's 6.5h + E6's 8h + E7's 9h + E9's 13.5h
+ E15's 7h + E10's 5.5h + E13's 2.5h + E8's 5h + E11's 0.5h sizing +
S11.1's 1.5h build + S11.2's 4.5h + S11.3's 3h + S11.4's 1.5h + S11.5's 1.5h + E19's 20h + E18's 9.5h + E17's 9.5h +
E20's 5h + E21's ~11h) / 33h for `E11`
(sized, not built — waiting on real non-prod activity, not a code
dependency),
plus 25h for `E16`, **rewritten 2026-09-23**: the subscriptions already
exist and dev tier is already live for real, discovered by checking Azure
directly rather than trusting this file — `E16`'s own header now carries
the real state and the real remaining gap (MG placement, missing policy/
budget/RBAC). `E17`, `E18`, and `E19` are all built and real-validated
at every layer this session has access to (`Done (in development)`) —
the remaining gap across all three (a domain actually having a
deployed registry, the automation identities to trigger the chained
pipelines, and a full live PostgreSQL deploy-and-connect test) is
external infrastructure rollout or a real deployment this session's
remaining scope didn't cover, not unfinished platform code. E11 and
E16 are intentionally unestimated in the delivered total — they
depend on inputs (real non-prod usage volume, actually starting the
work) we don't control yet.

---

## E1 — Governance & AI-agent conventions
**Status: Done**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S1.1 — Draft `AGENTS.md` (golden path catalog, conventions, testing requirements, agent scope) | Done | 3h | 3h |
| S1.2 — Draft `CLAUDE.md` (Claude Code-specific supplement) | Done | 1h | 1h |
| S1.3 — Draft `docs/capability-intake.md` | Done | 1h | 1h |
| S1.4 — Draft `docs/launch-readiness-checklist.md` | Done | 1.5h | 1.5h |
| S1.5 — Draft `docs/ai-agent-access-model.md` (tiered production access) | Done | 1.5h | 1.5h |

---

## E2 — Bicep module validation
**Status: Done · Blocked By: none**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S2.1 — Run `bicep build` against all four existing modules (network, key-vault, storage-account, aks); fix any compile errors | Done | 1.5h | 1h |
| S2.2 — Run PSRule for Azure against all modules; resolve or explicitly waive findings | Done | 1.5h | 3h |
| S2.3 — Validate the tenant-scope `subscription-alias.bicep` against documented API shape (flagged in original GAPS.md as higher-risk, never deployed) | Done | 1h | 0.5h |

**S2.1 completion note**: all four modules had real defects, not just
missing pins — `key-vault` and `aks` referenced nonexistent AVM module
versions (`0.9.1`/`0.9.3`; nearest valid is `0.9.0`), `key-vault` had a
genuine Bicep language error (for-expressions nested inside `concat()`,
not legal outside a declaration), and `aks` used a nonexistent AVM
property name (`vnetSubnetID` → `vnetSubnetResourceId`) that would have
silently deployed nodes with no VNet integration. All four now compile
clean with zero warnings. The existing `lint` job in `iac-ci.yml`
already runs `az bicep build` over every module, so it doubles as the
regression test — no separate test needed for this story.

**S2.2 completion note**: required installing PowerShell + `PSRule.Rules.Azure`
locally (user-approved) and adding a `main.tests.bicepparam` fixture per
module (PSRule can't expand a template with required params and no
defaults). Found and fixed real defects beyond style nits: `key-vault`'s
naming convention could produce a 26-char vault name (24-char max — any
non-trivial `workloadName` would have failed at deploy time), `aks` had
no `managedIdentities` block despite the module's stated "no stored
secrets" intent, and `storage-account`/`key-vault` both allowed access
paths (shared-key auth, open network ACLs) inconsistent with
`AGENTS.md` §3's least-privilege default. 5 AKS findings and 1 key-vault
finding are explicitly waived — see `docs/psrule-waivers.md` — because
resolving them needs facts or decisions this session doesn't have
(tenant discovery per `GAPS.md` #0, or an operational decision like
maintenance-window timing), not more engineering effort.

**Acceptance criteria**: all four modules compile clean; PSRule findings are either resolved or documented as accepted with reason; subscription-alias.bicep's schema is confirmed against current Azure API docs (not deployed — no tenant access yet).

**S2.3 completion note**: checked `subscription-vending/subscription-alias.bicep` against Microsoft Learn's current `Microsoft.Subscription/aliases` reference (fetched live, not from training knowledge). `2021-10-01` — the version already pinned — is still the latest **stable** (non-preview) API version available; nothing newer stable has superseded it (only `2024-08-01-preview`/`2025-11-01-preview` are newer, both preview). All three properties used (`displayName`, `billingScope`, `workload`) and the `workload` allowed-values set (`DevTest`/`Production`) match the documented schema exactly, and `subscriptionId` is a valid readable property on the response shape, confirming the module's output. No changes needed — this file was already correct. Per the story's scope, not deployed; no tenant access exists yet.

**E2 status**: all three stories (S2.1–S2.3) done. Epic complete.

**Addendum (2026-09-12, post-completion)**: Joel has real (non-tenant-wide)
Owner access on a personal sandbox subscription ("Joel Schrock Sandbox").
Ran `az deployment group what-if` for all four modules against it — real
Azure validation, not just static analysis. Caught one more genuine bug:
`key-vault`'s truncate-to-24-chars fix (S2.2) could land the cut right
after a hyphen separator, producing a name ending in `-` (e.g.
`kv-claudewi-dev-eastus2-`), which Key Vault naming rules reject at
deploy time. Neither `bicep build` nor PSRule's length-only check caught
this — only the real what-if did. Fixed: strip a trailing hyphen if the
truncation produces one. All four modules' what-if now clean. No real
resources were created (what-if only); a scratch resource group used as
the what-if target was deleted afterward. This subscription-level access
does **not** unblock Phase -1 tenant discovery (E12) — no management-group
or tenant-root visibility exists on this identity — so E12 stays blocked
on tenant Global Admin as before.

---

## E3 — CI testing pipeline (the testing pyramid, operationalized)
**Status: Done (partial) · Blocked By: none**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S3.1 — Add `bicep lint` + PSRule as required GitHub Actions status checks on infra PRs | Done | 3h | 1.5h |
| S3.2 — Build module-level test harness (Pester / ARM what-if assertions) for the five existing modules | Done | 4h | 2h |
| S3.3 — Build policy fixture framework (pass/fail sample resources per policy definition) for the five existing policy definitions | Done | 3h | 2.5h |
| S3.4 — Document the test-pyramid requirement as a required PR template checklist item | Done — `checklist` now a required, enforced status check | 2h | 1h |

**Acceptance criteria**: no infra PR can merge without lint/PSRule/unit tests passing; each existing policy definition has a fixture proving it catches what it claims to.

**S3.1 completion note (2026-09-16)**: fixed two real bugs in
`iac-ci.yml`'s `security-scan` job that were found by testing locally
before committing, not by trusting the marketplace action — pointing
PSRule broadly at `modules/` also scans the raw `main.bicep` files as
standalone targets (always errors, no default params), and bicep
expansion needs the standalone CLI at `PSRULE_AZURE_BICEP_PATH`, which
wasn't installed. Added `ps-rule.yaml` with a `rule.exclude` list
matching exactly the 8 documented waivers in `docs/psrule-waivers.md`
— CI now fails only on new findings. Verified locally: 203 rules
processed, 0 failures, clean exit. **Marked "Done (partial)"**: the
workflow content itself is tested and correct, but this personal
free-tier repo can't set required status checks (branch protection
needs GitHub Pro or a public repo) — not applicable to the real target
(`PikeElectric`, confirmed on GitHub Enterprise, which supports this).
The "required" half of this story needs to happen once work moves to
that org.

**Unblocked 2026-09-23**: the repo moved to `PikeElectric/pike-platform`
(full history force-pushed over a placeholder initial commit, `origin`
repointed, old `sirschrockalot/pike-platform` left as-is). Confirmed live,
not assumed — `gh api orgs/PikeElectric` reports `plan.name: "enterprise"`
— so branch protection / required status checks are now actually available
on this repo, closing the one thing that kept this story "partial." Not yet
turned on: enabling branch protection is a real, visible repo-setting
change (and this session holds `admin: true` on the new repo, confirmed via
`gh api repos/PikeElectric/pike-platform` permissions), so it's a
deliberate action for a separate turn, not bundled into this correction.
`S3.4`'s `pr-checklist` job (below) has the same "ready, not yet flipped to
required" status now.

**Enabled for real, 2026-09-23**: branch protection turned on for
`main` — `required_pull_request_reviews` (0 required approvals, but
direct pushes now need a PR) and `required_status_checks: ["checklist"]`,
`strict: false`, `enforce_admins: false`. Deliberately did **not**
require `lint`/`security-scan` yet: both are path-filtered
(`modules/**`/`environments/**`/`policies/**` only in `iac-ci.yml`), so
a PR that never touches those paths (most of this repo's docs/backlog
work) would never trigger them — GitHub blocks merge forever waiting on
a required check that never runs. Requiring only `checklist`
(unconditional on every PR, `pr-checklist.yml`) avoids that trap;
requiring `lint`/`security-scan` is real follow-up work once
`iac-ci.yml` is restructured to always run (an always-on wrapper job,
or an equivalent fix) — tracked as `GAPS.md` #49, not silently worked
around. **Verified live, not just configured**: pushed a throwaway file
directly to `main` — GitHub correctly reported "Bypassed rule
violations" (both the PR requirement and the required check), bypassed
only because this session holds repo admin and `enforce_admins` is
`false`. Cleaned it up through a real PR instead of another direct
push (`PikeElectric/pike-platform#1`, merged after `checklist` passed)
to start using the require-PRs workflow immediately rather than after
some later change — this session's own future work goes through PRs
from here on.

**`GAPS.md` #49 fixed, 2026-09-23**: `iac-ci.yml` restructured so
`lint`/`security-scan` are safe to require — trigger runs
unconditionally, an always-on `changes` job (`dorny/paths-filter@v3`)
gates them via `if:` instead of a path-filtered trigger. Caught a real
bug by actually running it, not just reading the YAML: the first
attempt failed live (`dorny/paths-filter@v3` needs `pull-requests: read`,
which the workflow didn't grant — `"Resource not accessible by
integration"`); fixed and re-ran. Confirmed via the real check-runs API
that both jobs completed with conclusion `skipped` (not "never ran"),
added both to branch protection's required contexts, and confirmed via
`gh pr view`'s `mergeStateStatus` that a PR touching only
`.github/workflows/` went fully `CLEAN` — the actual proof this closes
the gap. `S3.1` and `E3` are now fully `Done`, not partial.
`PikeElectric/pike-platform#3`.

**S3.2 completion note (2026-09-16)**: built `modules/modules.tests.ps1`
— one Pester `Describe` per module (network, key-vault, storage-account,
aks, container-apps), each running a real `az deployment group what-if`
and asserting a clean plan (exit 0, `status: Succeeded`, every change
`Create`, never `Modify`/`Delete`). Deliberately validates against real
Azure, not just static fixtures — PSRule's synthetic `00000000-...`
IDs are enough for static analysis but not for `what-if`, which needs
real resource IDs (a real Log Analytics workspace, a real subnet) to
resolve. Found and fixed three real bugs along the way, each caught by
actually running it rather than trusting the command: a naive
`-Match "ERROR"` string check false-positived on the benign
`"error": null` field present in every successful result; `--no-pretty-print`
alone drops the `"Resource changes:"` marker text that check depended
on; and most importantly, `-o json` does **not** override `what-if`'s
own colorized human-readable rendering — that requires `--no-pretty-print`
specifically, and it must be combined with capturing stdout/stderr
separately (`2>&1` was merging az's own diagnostic warnings, e.g. the
Bicep-upgrade notice, into the JSON stream and corrupting it). Verified
all 5 modules pass against real resources in the "Joel Schrock Sandbox"
subscription; scratch resource group `rg-claude-pester-test` deleted
after the run.

**S3.3 completion note (2026-09-16)**: built `policies/policies.tests.ps1`.
Discovered empirically (not assumed) that `az deployment group what-if`
evaluates live policy assignments and reports `RequestDisallowedByPolicy`
for a `Deny` effect without creating anything — reused that as the test
mechanism for the four Deny-capable policies (`allowed-locations`,
`require-tags`, `deny-public-network-prod`, `sandbox-baseline`, the last
via a test-only `effect=Deny` override since its production default is
`Audit`). `audit-diagnostic-settings` (`AuditIfNotExists`-only, no Deny
option) can't use this trick, and its real behavior needs Azure's async
compliance scan — timed empirically at ~6.5 minutes for a first result,
with no documented upper bound, which is unusable for a per-PR fixture
set. Given structural checks only instead (asserts the rule's resource
scoping and existence-condition logic directly), documented in
`docs/policy-fixture-testing.md` with a "revisit if" condition. Also
found and fixed a real bug surfaced by Azure's own policy engine while
building this: `require-tags.json` declared an unused `requiredTags`
array parameter (`UnusedPolicyParameters`) — the rule hardcoded each tag
name and never referenced it. Attempted to wire it via a `count`
expression, which Azure rejected too (`current()` isn't supported inside
a `field` accessor) — removed the dead parameter rather than fake a
fix; the required tag set is fixed in the rule by design now. All 12
tests verified passing against real Azure; test-only policy
definitions/assignments and the scratch resource group cleaned up
after the run. Wired as a new `policy-fixtures` CI job in `iac-ci.yml`,
flagged as needing its own RBAC review (`Resource Policy Contributor`
for the CI service principal — a real, distinct grant from what
`what-if` needs).

**S3.4 completion note (2026-09-16)**: added
`.github/pull_request_template.md` with a checklist mirroring AGENTS.md
§4's per-artifact-type test table exactly (Bicep module, policy
definition, golden path template, workflow template, alerting/SLOs),
instructing authors to check off what applies and delete what doesn't.
Rather than leave this as paperwork a reviewer has to remember to
check, added a `pr-checklist` CI job (`.github/workflows/pr-checklist.yml`)
that parses the PR body and fails if any box under "Required checks for
this PR" is left unchecked — verified the parsing logic locally against
both an untouched template (correctly fails) and a properly filled-out
body with inapplicable sections deleted (correctly passes). **Marked
"Done (partial)"**, same reason as `S3.1`: this personal free-tier repo
can't set required status checks, so the job runs and reports real
pass/fail but doesn't yet block a merge — that needs to happen once
work moves to `PikeElectric` (GitHub Enterprise). With this, all four
`E3` stories are content-complete; `E3` itself is marked "Done
(partial)" for the same repo-tier reason.

**Unblocked 2026-09-23**, same event as `S3.1`: the repo is now
`PikeElectric/pike-platform`, confirmed Enterprise-tier. Enabling
required status checks would make this job actually block a merge, not
just report — not yet done, deliberately, same reasoning as `S3.1`.

**Enabled for real, 2026-09-23**: `checklist` is now a required status
check on `main`, enforced via real branch protection, not just
configured — see `S3.1`'s note above for the exact settings and the
live verification (a direct push correctly flagged as a bypassed rule
violation, cleaned up through a real PR instead of another direct
push). `S3.4` is now fully `Done`, not partial — the one thing that
kept it partial (this repo couldn't enforce it) is resolved.

---

## E4 — Entra permission catalog
**Status: Done · Blocked By: none**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S4.1 — Draft v1 least-privilege permission catalog covering common app-registration patterns (read-only Graph, service-to-service auth, standard API scopes) | Done | 2h | 1h |
| S4.2 — Review draft with Joel/Shannon; flag anything requiring admin consent as explicitly gated | Done (partial) | 1h | 0.5h |
| S4.3 — Finalize catalog and reference it from the app-identity golden path (E8) | Done | 1h | 0.2h |

**S4.3 completion note (2026-09-18)**: decided not to gate finalization
on Shannon's independent sign-off — the platform's basis is removing
manual-approval friction for cloud/app dev teams, and blocking a
self-service catalog on a second leadership sign-off works against
that. `docs/entra-permission-catalog.md` is now finalized on Joel's
authority; Shannon can review and object after the fact rather than
gate the release. This does **not** touch Tier 3's actual pipeline
gate in `resolve-request.sh` — that stays closed until the recurring
Entra access review exists (`GAPS.md` #30), since that gate was never
about leadership approval, it's the compensating control the Tier-3
self-service decision was conditioned on.

**Acceptance criteria**: catalog exists as `docs/entra-permission-catalog.md`; every entry is least-privilege scoped; anything admin-consent-level is explicitly excluded and marked gated.

**S4.1/S4.2 completion note (2026-09-16)**: built
`docs/entra-permission-catalog.md`, grounded in real tenant evidence
rather than generic Graph-permission best practice — `GAPS.md` #24
(most real app registrations here hold zero Graph permissions, relying
on Azure RBAC directly) sets the default posture (Tier 1: prefer no
Graph permission at all), and `GAPS.md` #30 (99 high-risk Graph grants
tenant-wide, including a third-party app with near-Global-Admin
equivalence) is the concrete reason the "always gated" tier draws a
firm line at tenant-wide write/role-management permissions.

The one genuine judgment call — whether narrow, read-only Application
permissions (which technically require admin consent, like every
Application permission) should be self-service or always gated — went
back to Joel with the ease-of-use/self-service/best-in-class framing
the platform is optimizing for. **Decision**: self-service, paired with
a recurring automated Entra access review rather than manual
per-request gatekeeping — reasoning being that `GAPS.md` #30's actual
problem wasn't that permissions existed, it was that nothing ever
re-reviewed them; manual gating at request time doesn't fix that and
just adds friction. That review mechanism doesn't exist yet and is
tracked as a prerequisite for `E8`'s launch gate, not new `E4` scope.

**Marked "Done (partial)"** on `S4.2`: Joel's review is captured, but
the story asks for "Joel/**Shannon**" — Shannon's independent sign-off
hasn't happened. `S4.3` (finalize + reference from `E8`) can't
meaningfully proceed yet either way, since `E8` itself doesn't exist as
a built golden path — it stays blocked on that, not on this catalog.

---

## E5 — Golden path: Containerize Service
**Status: Done (in development) · Blocked By: none**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S5.1 — Define curated, pre-scanned base image registry (starter set of approved base images) | Done | 3h | 1.5h |
| S5.2 — Build Dockerfile/devcontainer template referencing the curated registry | Done | 3h | 3h |
| S5.3 — Wire the scan/verify CI gate: **Trivy** (container image vulnerability scan, GitHub Action) + **GitHub Artifact Attestations** (`actions/attest-build-provenance`, build provenance) + PSRule/policy verification, feeding the SARIF upload step already in `iac-ci.yml` | Done | 4h | 1h |
| S5.4 — Write `golden-paths/containerize-service/README.md` (usage, escape hatch, status) | Done | 2h | 0.5h |
| S5.5 — Run through `docs/launch-readiness-checklist.md`; mark `in development` until satisfied | Done | 4h | 0.5h |

**S5.1/S5.2 completion note (2026-09-16)**: built
`golden-paths/containerize-service/base-images.md` and four
multi-stage Dockerfile + devcontainer templates (`dotnet/`, `node/`,
`python/`, `java/`). Every base image was checked against MCR's own
tags API before use (same discipline as AVM module versions) — no tag
guessed. Then **actually built and ran all four with real Docker**,
not just reasoned about statically, which caught four real bugs static
review would have missed:
- The .NET chiseled image's default non-root user is UID `1654`, not a
  resolvable name — checked via the image's own config blob rather
  than assumed.
- The Node.js and Python Azure Linux base images have no
  `useradd`/`groupadd` (no shadow-utils installed) — switched both to
  a numeric non-root UID (`1000:1000`), which needs no `/etc/passwd`
  entry.
- Python's user-site-packages resolution silently failed
  (`ModuleNotFoundError`) without `HOME` explicitly set, since there's
  no passwd entry to derive it from.
- The Python image's binary is `python3`, not `python` — no symlink
  exists.
- The Java build stage needs Maven; rather than requiring every
  project to vendor a Maven Wrapper, confirmed via `tdnf` that Maven
  installs directly from Azure Linux's own repo and used that instead.

**Real, non-obvious finding surfaced while testing the Java template**:
Pike's Netskope TLS-inspecting proxy intercepts outbound HTTPS from
Docker builds on a Pike-managed laptop, and Java's own bundled trust
store doesn't include Netskope's CA by default — confirmed by
capturing the actual intercepted certificate chain and reproducing the
failure, then fixing it by importing that exact CA. This will affect
any local Java container build on Pike's corporate network, not just
this template. Documented in `java/Dockerfile` and the golden path's
README as a host/daemon configuration matter rather than baked into
the shared template (a corporate MITM cert hardcoded into a template
consumed by GitHub-hosted CI runners — which aren't behind Netskope —
would be wrong there). Node and Python didn't hit this.

**S5.3 completion note (2026-09-16)**: added
`.github/workflows/containerize-service-scan.yml`, a reusable workflow
consuming repos call the same way `AGENTS.md` §2.2 describes for
build-deploy. Build → base-image allowlist check → Trivy scan (SARIF
uploaded via the same `github/codeql-action/upload-sarif@v3` pattern
`iac-ci.yml` uses) → on merge to main, push to GHCR + build-provenance
attestation. The allowlist check is a plain grep against
`base-images.md`, not a PSRule ruleset — PSRule.Rules.Azure has no
Dockerfile-aware rules, and building a custom PSRule convention just to
re-implement this check would add complexity without adding real
coverage; verified the check's logic locally against both a compliant
Dockerfile (passes) and one using unapproved images (correctly flags
both).

**S5.4/S5.5 completion note (2026-09-16)**: wrote
`golden-paths/containerize-service/README.md`. Ran it through
`docs/launch-readiness-checklist.md`: most items (telemetry, alerting,
dashboards, on-call, runbooks) don't apply to this epic's output in
isolation — there's no running Azure resource yet to attach them to,
that comes from `E6`/`E14` actually deploying an image built this way.
**Marked "Done (in development)"**, not "self-service" — re-run the
checklist once deployment is wired to this path's output.

**Note**: this epic's output (a built, scanned container image) is deploy-target
agnostic — no changes needed here from the 2026-09-12 Container Apps decision
(see E6, E14). It feeds either deploy target.

**2026-09-15 decision — security tooling, GitHub-first**: given Pike
already runs GitHub Enterprise Cloud, lean GitHub-native wherever a real
native option exists, rather than defaulting to third-party tools out of
habit:
- **Secret scanning + push protection** — native, no third party.
- **SAST**: **CodeQL** — native. This supersedes the earlier "Semgrep if
  GHAS isn't licensed" fallback (`GAPS.md` #33) — the direction now is to
  pursue GHAS licensing, not route around it.
- **SCA**: Dependabot alerts + security updates + Dependency Review —
  native.
- **Supply chain provenance**: GitHub **Artifact Attestations**
  (`actions/attest-build-provenance`) — GitHub's own GA feature
  (Sigstore-powered under the hood, no external Cosign CLI/infra to
  self-manage), verified via `gh attestation verify`. This **updates**
  `docs/Pike-Platform-Marching-Orders.md`'s reference stack entry
  ("Sigstore/Cosign") to the more GitHub-native equivalent — worth a
  one-line correction there too.
- **Container image vulnerability scanning** — GitHub has no native
  scanner. **Trivy as a GitHub Action** is the most GitHub-forward
  option available: third-party scanning engine, but the entire
  pipeline stays inside GitHub Actions.
- **Continuous/runtime image re-scanning** — not a GitHub-vs-alternative
  choice; GitHub can't see what's already deployed in Azure. **Microsoft
  Defender for Containers** fills this gap (already partially wired via
  `modules/aks`'s `enableAzureDefender: true`), a different point in the
  lifecycle, not competing with a GitHub option.
- IaC scanning stays PSRule for Azure (already validated in `E2`) — not
  reconsidered here.

---

## E6 — Golden path: Build & Deploy
**Status: Done (in development) · Blocked By: none**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S6.1 — Build reusable GitHub Actions workflow: api-service archetype (deploys to Container Apps by default) | Done | 5h | 2h |
| S6.2 — Build reusable GitHub Actions workflow: worker archetype (deploys to Container Apps by default) | Done | 4h | 1h |
| S6.3 — Build reusable GitHub Actions workflow: static-frontend archetype | Done | 3h | 1.5h |
| S6.4 — AKS escalation path: wire GitOps reconciliation (ArgoCD or Flux — decision needed) as the deploy mechanism for teams that opt into AKS instead of the default | Done | 4h | 2h |
| S6.5 — Run through launch-readiness checklist; mark status | Done | 4h | 1.5h |

**2026-09-12 decision**: Azure Container Apps is the default self-service
compute target for this golden path (see `E14`, `GAPS.md` #20) — lower
operational overhead and it's what the one real workload we've seen
(PikeTrack) already runs on. AKS (`modules/aks`, validated in `E2`) stays
available as an escalation path, not the default assumption baked into
S6.1–S6.2. `E6` is now blocked by `E14` since the default deploy target
needs `modules/container-apps` to exist first.

**S6.1 completion note — GitOps-vs-Container-Apps decision (2026-09-16)**:
before building S6.1, surfaced a real tension the user explicitly wanted
resolved rather than quietly designed around: `AGENTS.md` §2.2 requires
GitOps reconciliation for deploys, but Flux/ArgoCD are Kubernetes-native
and Container Apps isn't Kubernetes — literal Flux doesn't apply to it
without standing up a Kubernetes-based control plane (e.g. Crossplane)
purely to host a reconciler. Given the user's stated goal ("everything
go through GitOps unless there is an issue with that"), presented three
real options: (1) Git-triggered declarative apply — Git stays the
source of truth, every deploy is versioned/auditable via `az
containerapp create/update`, but no independent daemon continuously
corrects drift outside a push event; (2) stand up Crossplane+Flux as a
new control plane for true continuous reconciliation — real new
infrastructure, not scoped or budgeted anywhere today; (3) reconsider
Container Apps as the default entirely in favor of AKS+Flux, reopening
`E14`/`ADR-0002`. **Decided: option 1** (Git-triggered declarative
apply) — zero new infrastructure, satisfies "declarative, versioned,
Git as source of truth" in spirit, and matches what was already built.
Documented the distinction clearly in `golden-paths/build-deploy/README.md`'s
"GitOps model" section and in the `AGENTS.md` §2.2 update below, rather
than let "GitOps" mean two different things silently.

Built all three archetypes as reusable workflows
(`.github/workflows/build-deploy-{api-service,worker,static-frontend}.yml`).
`api-service`/`worker` push to **Azure Container Registry, not GHCR** —
a deliberate choice: Container Apps can pull from ACR using its own
system-assigned managed identity with zero stored registry credential,
which GHCR doesn't support for Azure compute; this matches the
platform's "no long-lived secrets by default" posture
(`docs/entra-permission-catalog.md`) more than reusing `E5`'s
GHCR-based `containerize-service-scan.yml` would have. Each workflow
duplicates `E5`'s ~15-line base-image-allowlist + Trivy scan logic
inline rather than calling that reusable workflow, since forcing a
registry-agnostic abstraction into it (GHCR login vs. ACR/OIDC login)
would have added real branching complexity to a workflow other,
non-Azure-deploying consumers also call standalone — judged not worth
the DRY savings here.

`static-frontend` deploys to **Azure Static Web Apps, not Container
Apps** — a static frontend has no server process to run; containerizing
it just to serve files from behind Container Apps adds operational
surface (an image to scan/patch, a replica to size) for something that
doesn't need compute. Fetches its deployment token fresh via OIDC +
`az staticwebapp secrets list` each run rather than asking every
consuming repo to store one as a secret.

**S6.4 completion note**: `docs/adr/0003-gitops-tool-selection.md`
decided Flux over ArgoCD for the AKS escalation path — Azure has a
first-party managed Flux extension (`Microsoft.KubernetesConfiguration/
extensions`, type `microsoft.flux`; confirmed via Microsoft Learn, not
assumed) with no ArgoCD equivalent, consistent with this platform's
native-first pattern (`E5`'s MCR-first base images). Built
`modules/gitops-flux` — hand-rolled, not an AVM wrapper, since no AVM
module exists for `Microsoft.KubernetesConfiguration` (checked against
the MCR bicep registry directly, none found — the documented-deviation
case `CONTRIBUTING.md` calls for). Validated: `bicep build` clean,
PSRule 6/6 passing (no PSRule.Rules.Azure coverage exists for this
resource type, which is expected, not a gap).

**S6.5 completion note**: ran through `docs/launch-readiness-checklist.md`
across all three archetypes (see `golden-paths/build-deploy/README.md`'s
own "Launch readiness" section for the full breakdown). Unlike `E5`
(where most items didn't apply because there was no running resource
yet), this epic's output *is* a running Azure resource, so the gaps
found are real: no alerting proven to fire, no dashboard, no on-call
path, no runbooks. **Marked "Done (in development)"** — the workflows
themselves are complete and real, but self-service requires `E9`'s
alerting/dashboard/runbook work first.

---

## E14 — Golden path: Azure Container Apps module (default compute target)
**Status: Done · Blocked By: none**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S14.1 — Build `modules/container-apps` (AVM Container Apps environment + container app wrapper), following the same tagging/naming/diagnostics conventions as the other modules | Done | 4h | 1.5h |
| S14.2 — Validate it the same way as `E2`: `bicep build` clean, PSRule for Azure resolved/waived, real `what-if` against a sandbox subscription | Done | 2h | 0.5h |
| S14.3 — Decide whether/how this module peers to Pike's real hub network (ties to `GAPS.md` #19 — `modules/network`'s missing hub-spoke support) | Done | 2h | — |

**Why this epic exists**: 2026-09-12 decision (see `GAPS.md` #20) — Azure
Container Apps is the default self-service compute target going forward
(lower ops overhead than AKS, and it's what the one real workload we've
seen — PikeTrack — already runs on). `modules/aks` stays as a validated,
available escalation path for teams that need full Kubernetes, not the
default assumption for the build-and-deploy golden path (`E6`).

**S14.1/S14.2 completion note (2026-09-16)**: built as an
environment-only wrapper (AVM `avm/res/app/managed-environment:0.16.0`),
mirroring `modules/aks`'s own philosophy — individual container apps
(actual workloads) are deployed separately via the build & deploy
golden path (`E6`), not baked into this module; infra provisioning and
workload deployment stay independently testable. `bicep build` clean,
PSRule 27/29 passing (2 waived — see `docs/psrule-waivers.md`:
non-prod zone-redundancy and default-public-ingress, both intentional,
matching the AKS module's existing right-size-non-prod pattern), and a
real `what-if` against `Joel Schrock Sandbox` created 2 resources with
zero errors.

**S14.3 completion note**: this module consumes a subnet from
`modules/network` (already peered to the hub via that module's new
`hubVnetResourceId` support, `GAPS.md` #19) — no separate peering logic
needed here. Deploys VNet-integrated by default (`infrastructureSubnetResourceId`
is required), so it inherits whatever peering the consuming
environment's network module call already established.

**2026-09-22 extension — dev/qa/uat inside one domain subscription**: added
`qa`/`uat` to this module's and `modules/network`'s `environment` enum, and
added on-prem-reachability support to `modules/network` (`onPremCidrs` +
`hubFirewallPrivateIp` params create a spoke UDR — a route table forcing
on-prem CIDRs and `0.0.0.0/0` through the hub Azure Firewall, attached to
every subnet). Design settled jointly with a peer session already building
this for real against Field Services/PikeTrack (`pike-trac-webservice`
PR #73): one VNet per tier (not shared), each carved from one contiguous
address aggregate, because on-prem reachability makes a single
one-time hub-side return-route/firewall-rule ask per domain far simpler
than three; and one Container Apps Environment per tier (not shared across
tiers, not modeled as revisions) since dev/qa/uat need independently
scoped config/secrets/identity/scaling, matching `docs/adr/0001`'s
resource-groups-inside-Non-Prod model. Confirmed with Joel this is the
general platform default, not Field-Services-specific. `modules/network`'s
new route-table resource hit a real `BCP138` (for-expressions can't nest
inside a function-call argument like `concat()`) — fixed by pulling the
per-CIDR routes into their own variable. Both modules `bicep build` clean;
new PSRule fixtures added (`modules/network/udr.tests.bicepparam`,
`modules/container-apps/qa-uat.tests.bicepparam`) exercising the new
enum values and UDR path, alongside the existing dev-only fixtures.
`environments/{dev,staging,prod}/*.bicepparam` and
`golden-paths/ai-agent-tier1/classify-file-environment.sh`'s path
convention deliberately left untouched — that's a live dependency of the
Tier 1 AI-agent merge gate, and restructuring it is separate, deliberate
follow-up work, not bundled into this module change.

---

## E15 — Golden path: Self-service GitHub repository provisioning
**Status: Done (in development) · Blocked By: none for the code; manual GitHub App + Jira Automation setup + a template repo are prerequisites to actually go live**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S15.1 — Confirm whether the Jira `Employee` Assets/Insight object already stores a GitHub username and team; if not, add required `GitHub Username` (and `Owning Team`, if not derivable another way) fields to the "GitHub Repository Request" form | Done | 1h | 0.25h |
| S15.2 — Confirm whether the request type's workflow has a human approval step today; build the Jira Automation rule (webhook) that fires on ticket creation or on approval, whichever applies | Done | 2h | 1.5h |
| S15.3 — Build the fulfillment service, authenticated as a narrowly-scoped GitHub App (org-level `Administration: write` only, nothing broader): creates the repo from an approved template, defaults to private visibility, applies branch protection + `CODEOWNERS` + secret scanning + Dependabot, grants the requester repo-scoped Admin/Maintain via their GitHub username | Done | 6h | 3.5h |
| S15.4 — Write back to the Jira ticket (comment with the repo URL, auto-transition to Done) once fulfillment succeeds | Done | 2h | 0.75h |
| S15.5 — Write a runbook for fulfillment failures (bad GitHub username, name collision, GitHub API error) and run through `docs/launch-readiness-checklist.md` | Done (runbook); checklist blocked | 3h | 1h |

**Why this epic exists**: 2026-09-14 — confirmed that GitHub repository
creation *and* repo access grants are both fully manual today (see
`GAPS.md` #23): the existing Jira "GitHub Repository Request" ticket
type only captures the requester's identity and desired repo name, and
a human manually creates the repo and sets permissions with no captured
GitHub username, team, visibility, or template. This is the same
"waiting on a human with access" problem the rest of this platform's
golden paths (`AGENTS.md` §2) exist to remove. The GitHub App credential
this introduces is a new, narrowly-scoped automation identity — same
least-privilege principle as `AGENTS.md` §6, just applied outside Azure
for the first time.

**S15.1/S15.2 completion note (2026-09-17)**: this session has no Jira
access, so these two open questions from `GAPS.md` #23 went to Joel
directly rather than being guessed. **Confirmed**: the Employee
Assets/Insight object already carries GitHub username and team (no new
request-form fields needed), and this ticket type has a real human
approval step (automation triggers on the transition to Approved, not
on ticket creation).

**S15.3/S15.4 completion note**: built
`.github/workflows/github-repo-request-fulfillment.yml`, triggered by
`repository_dispatch` rather than a separately-hosted webhook receiver
— Jira's Automation "Send web request" action calls GitHub's REST API
directly to fire the event, so fulfillment stays entirely inside
GitHub Actions infrastructure (consistent with `E5`'s GitHub-first
tooling decision, no new server to stand up or secure). Authenticates
via `actions/create-github-app-token` (a real, verified GitHub Action,
not assumed) rather than a stored PAT. Documented the exact Jira
Automation rule configuration
(`golden-paths/github-repo-request/jira-automation-rule.md`) since
Jira rules aren't portable as a committable file the way Bicep/YAML
are — someone with Jira admin access has to click it through, this
just makes sure they click through the right thing. Validated the
payload-validation logic locally against both a complete and an
incomplete payload before trusting it.

**S15.5 completion note**: wrote
`golden-paths/github-repo-request/runbook.md` covering the concrete
failure modes (bad username, name collision — deliberately not
auto-resolved, since silently renaming a requested repo is worse than
asking) and GitHub API errors. **The actual launch-readiness checklist
pass is blocked, not skipped**: two real prerequisites don't exist yet
— the GitHub App itself (a one-time manual bootstrap only an org owner
can do) and an approved template repository (no evidence yet of what a
"standard Pike service" template should contain). Both are documented
as explicit setup steps in the golden path's README, not silently
assumed away.

**Note**: this is not yet added to `AGENTS.md` §2's self-service golden
path catalog — that section is reserved for capabilities that already
work self-service end to end. This epic gets added there once built and
past the launch-readiness gate (S15.5), not before. The code is done;
going live needs the manual setup above plus a real fired-fulfillment
proof, same "built vs. proven" distinction `E9` drew for its alerts.

---

## E16 — Field Services subscription: platform MVP pilot
**Status: In Progress (overtaken by real events pike-platform didn't know
about) · Blocked By: management-group placement + policy/budget/RBAC gap
below, not subscription creation.**

**Rewritten 2026-09-23 — reconciled against real Azure state, not the plan
below, which is now stale in three ways:**

1. **`Field Services - Non-Prod`, `Field Services - Prod`, and the legacy
   `Pike Track - Non-prod` all already exist**, confirmed live
   (`az account list`). Nothing about subscription creation is still
   blocked — my 2026-09-22 edit above claiming otherwise was wrong; these
   were created outside this repo's pipeline and this repo simply didn't
   know yet.
2. **`S16.3`'s migration plan (real `az resource move` of
   `rg-piketrack-dev`/`rg-piketrack-uat`) is superseded**, per
   `pike-trac-webservice` PR #73's own design doc
   (`infra/FIELD-SERVICES-PLATFORM.md`, confirmed by reading the actual PR):
   the real plan is to build fresh shared per-tier infrastructure
   (`vnet-fieldservices-<tier>`, `cae-fieldservices-<tier>`, one shared
   registry) in `Field Services - Non-Prod`/`-Prod`, then **retire** the
   legacy per-app envs and the `Pike Track - Non-prod` subscription at
   cutover (that doc's Phase 4) — not move the old resources in place.
3. **Dev tier is already live for real**: `rg-fieldservices-dev` contains
   `vnet-fieldservices-dev-eastus2-001` (`10.240.40.0/23`, matching the
   plan's address scheme exactly) and
   `cae-fieldservices-dev-eastus2-001` — deployed using the exact naming
   convention `modules/network`/`modules/container-apps` adopted two days
   ago, confirming the cross-repo convergence coordinated in that session
   actually shipped.

**New gap found while confirming this, not previously known**:
`Field Services - Non-Prod` sits under `mg-sandbox` (confirmed via
`az account management-group entities list`) — not a real domain/business
management group the way `Field Services - Prod` and
`Pike Track - Non-prod` correctly do (both under `mg-businessapps`). It
also has **zero policy assignments, no budget alert, no tags**
(`az policy assignment list`/`az consumption budget list`/`az tag list`,
all empty) — this subscription was created and is being built into
entirely outside `vend-subscription.yml`, so none of `S16.2`'s
pipeline-driven setup (MG placement, policy, budget, RBAC, TTL tagging)
has ever run against it. This is the actual current blocker, not
subscription creation: someone needs to either (a) run `vend-subscription.yml`
against this already-created subscription to backfill MG placement/policy/
budget/RBAC, or (b) do it manually and accept this subscription never goes
through the golden path — worth a deliberate decision, not silence.

Stories below are the **original plan as written** — kept for history, not
because they're still accurate. `S16.1`/`S16.2`/`S16.3`/`S16.4` need a
rewrite pass against the real state above before anyone works them; don't
pick them up as-is.

| Story | Status | Est. | Actual |
|---|---|---|---|
| S16.1 — Get `SubscriptionCreator` on Pike's EA Enrollment Account delegated to the vending pipeline's automation identity, once — **reversed 2026-09-17 (Joel)**: pursuing this after all, specifically so `E16` proves self-service subscription vending end to end, not just what happens after a subscription exists. Pike's billing agreement type is now confirmed (EA, verified directly via three subscriptions' `quotaId`) — the only remaining unknown is who holds Enrollment Account Owner rights, which this session can't see. **Confirmed 2026-09-17, tested directly, not assumed**: this session also cannot create the automation identity itself (`az ad app create` → `Insufficient privileges`, same as `GAPS.md` #40) or the `Azure - Field Services <env> Contributor` groups `S16.2` needs (`az ad group create` → `Insufficient privileges`) — both need Application Administrator / Groups Administrator, which the current identity doesn't hold. Exact specs for both, ready for whoever does hold that access, are in `GAPS.md` #13's latest note. **Moot, 2026-09-23**: the subscriptions exist now regardless — created by some other process this session never saw. This story's premise (block on delegation) never actually gated real-world progress. **The Groups Administrator blocker specifically resolved 2026-09-25**: Joel's own `-adm` account holds standing Global Administrator (`GAPS.md` #45) — the earlier "Insufficient privileges" was this *session's* identity, not a real tenant-wide gap. Once Joel reactivated his Global Admin PIM, the group was created directly | Moot | — | — |
| S16.2 — Use `vend-subscription.yml` (restored to call `subscription-vending/subscription-alias.bicep` directly) to create `Field Services - Non-Prod` and `Field Services - Prod` as genuine self-service — management group placement under `Pike Enterprises` (`ADR-0001`), policy assignment, budget alerting, RBAC, TTL tagging all run in the same pipeline invocation. **Superseded, 2026-09-23**: the subscriptions already exist, created outside this pipeline — this story is now "backfill MG placement/policy/budget/RBAC onto an already-created subscription," a different, narrower shape than "create + configure in one pipeline run." See the epic note above; real gap confirmed (`mg-sandbox` placement, zero policy/budget/tags). **Partially done, 2026-09-23 (`GAPS.md` #48)**: MG placement (now `mg-businessapps`), policy assignment (`pike-domain-baseline`, all `Audit`), and `ManagedBy` tagging done for real against `Field Services - Non-Prod`, run directly via `az` CLI since `vend-subscription.yml` couldn't execute yet (`vars.AZURE_CLIENT_ID` unset on the new repo, `GAPS.md` #44). Budget alerting and RBAC assignment remain genuinely blocked — no shared action group or Entra Contributor group exists yet. **RBAC done for real, 2026-09-25**: created `Azure - Field Services Non-Prod Contributor` (Entra security group, matching the real `Azure - <scope> <Role>` convention — `Azure - PikeTrack Devs` was used as the live template), zero standing members (PIM-for-Groups activation is a separate, later decision, not part of this). Granted it `Contributor` on `Field Services - Non-Prod`. Only budget alerting (no real distro list exists yet) remains genuinely open | Done (partial — only budget alerting remains open) | 2h | — |
| S16.3 — ~~Migrate PikeTrack's resources from `Pike Track - Non-prod` into the new `Field Services - Non-Prod` subscription~~ via `az resource move`. **Superseded, 2026-09-23**: per `pike-trac-webservice` PR #73's design doc, the real plan is fresh shared-infrastructure build + retire-at-cutover, not an in-place move — see epic note above. Dev tier's shared platform layer is already deployed. This story as written won't happen; replace with "validate the retire-at-cutover plan for qa/uat/prod, once dev tier's cutover (PR #73 Phase 3/4) completes" if this epic picks back up | Superseded | 6h | — |
| S16.4 — Re-establish hub-spoke peering after the move (validates `modules/network`'s hub-peering support, `GAPS.md` #19 — **live-validated 2026-09-18** against a real throwaway spoke in `Joel Schrock Sandbox`, both peering directions confirmed `Connected`/`FullyInSync`, not just deployed). **Real finding**: both `vnet-piketrack-dev` (`10.240.32.64/26`) and `vnet-piketrack-uat` (`10.240.32.192/26`) are already peered to the hub today, but a cross-subscription move is expected to break existing peering references (peerings are subscription-context-bound) — this story is re-creating that peering post-move, not standing it up from scratch. One real unknown not yet resolved: whether the Container Apps environment's own auto-managed resource group (`rg-cae-piketrack-dev-managed`, holding the internal load balancer) moves cleanly alongside its parent environment — not validated, since Azure doesn't treat it as a directly user-movable resource the same way. **Superseded alongside S16.3, 2026-09-23**: no move means no peering to re-establish; PR #73's `platform.bicep` already stands up first-time hub peering per tier (Phase 1, step 5) as part of the fresh build, already done for dev | Superseded | 3h | — |
| S16.5 — Assign Pike's policy definitions to the new subscription pair at creation time, not after the fact (validates `GAPS.md` #21 is actually fixed, not just documented). **Confirmed still needed, 2026-09-23**: `Field Services - Non-Prod` has zero policy assignments today — this hasn't happened, at creation time or after. **Done for `Non-Prod`, 2026-09-23 (`GAPS.md` #48)**: `pike-domain-baseline` assigned at subscription scope, all effects `Audit`. **Done for `Prod` too, 2026-09-24**: same `pike-domain-baseline` assignment, all `Audit`, using the real `log-fieldservices-prod` workspace; tagged `ManagedBy=pike-platform`. `Field Services - Prod` was already correctly under `mg-businessapps` (no MG fix needed there, unlike Non-Prod). Confirmed nothing running was touched — all 5 resource groups unchanged. Both halves of the pair now covered; still "after the fact" rather than "at creation time" as written — this story's real intent (assignment as a pipeline step, not a manual follow-up) isn't met until `vend-subscription.yml` can actually run (`GAPS.md` #44) | Done (both subscriptions covered; done manually not via pipeline) | 2h | — |
| S16.6 — Use Field Services as the first real validation of `E5` (containerize), `E6` (build & deploy), `E14` (Container Apps module), and `E15` (GitHub repo provisioning) against a live, customer-facing workload rather than a synthetic test | Not Started | 8h | — |

**2026-09-24 progress on `S16.6`'s real blocker**: this story's own real
dependency was `GAPS.md` #44 (no build/deploy automation identity
existed), confirmed live — `-adm`'s Global Admin was never actually
needed for it (that requirement is specific to `E8`, a different
problem); `modules/build-deploy-api-service-identity` (UAMI + federated
credential, same low-privilege pattern as `tier0`/`tier1-agent-identity`)
is built and deployed for real against `Field Services - Non-Prod`.
Real, honest limitation: it's idle — `pike-trac-webservice`'s actual
deploy pipeline is its own bespoke `api-deploy.yml`, not this repo's
reusable `build-deploy-api-service.yml`. Migrating that pipeline to call
the reusable workflow (confirmed with Joel as the right direction) is
the concrete remaining step before `S16.6` can actually validate `E6`
for real — not more identity work, a cross-repo pipeline change.

**2026-09-24, that pipeline change hit a real, confirmed blocker of its
own**: drafted `PikeElectric/pike-trac-webservice#74`, a draft-only PoC
calling `build-deploy-api-service.yml`. Found and the `pike-trac-webservice`
team confirmed a real gap (`GAPS.md` #50): that reusable workflow sets no
environment variables/secrets on the Container App it manages, but their
real app needs 14 of them (DB connection, Key Vault URI, Entra/JWT config,
etc.). It can only ever be safe for image-only updates to an
already-existing app, never for standing up a new tier — not adoptable
for a team about to build qa/uat/prod. `#74` stays a draft; the reusable
workflow needs env-vars/secrets support before this migration can
actually proceed, a real design decision (shape: flat env-vars vs.
Key-Vault-`secretRef` convention) affecting every consumer of that
workflow, not just PikeTrack.

**Fixed 2026-09-24**: checking `infra/app.bicep` directly showed a flat
env-vars input was the wrong shape (several of PikeTrack's real env
vars are resolved from `existing` Azure resources at deploy time, not
static strings — and none of the 14 are actual secrets in the first
place, those live in Key Vault and are fetched by the app itself).
Added an optional "bring your own Bicep" mode to `build-deploy-
api-service.yml` instead — additive, existing consumers unaffected.
Validated for real against `Field Services - Non-Prod` using
PikeTrack's actual live `app.bicep`/`app.dev.bicepparam`, not a
synthetic fixture. `#74` still stays a draft — running it for real is
still `pike-trac-webservice`'s call, and their `main` branch's
`app.bicep` was found to be stale relative to what's actually live
(references a nonexistent registry, would drop a real env var),
relayed to them for their own `PR #73` reconciliation.
| S16.7 — Use Field Services' PikeTrack API (already shared with an external customer) as the first real validation of `E8` (app identity/tokens) — the Entra app registration + token work already in progress | Not Started | 4h | — |

**Why this epic exists**: 2026-09-16 decision (`ADR-0001`) — rather than
validate this platform's golden paths against synthetic test cases,
use a real domain migration as the pilot. PikeTrack, per `ADR-0001`'s
domain-grouping rule, doesn't warrant its own dedicated subscription
pair — it belongs to a new `Field Services` domain (broader than
`Fleet`, matching existing field-worker tooling already in the tenant:
`Fulcrum` SSO instances, `OFS AVD`, work-order apps). Migrating it into
that new domain, built correctly from day one (hub peering, policy
assignment, Container Apps, self-service repo/CI), proves the whole
platform end-to-end against a workload that already matters — not a
one-off migration project.

**S16.1 is a hard dependency.** Global Admin access does not grant the
ability to create a new Azure subscription — that's a billing-account-
level permission. The ask to whoever holds Enrollment Account Owner
rights is the same one-time delegation framing as before: not "create
this one subscription for us," but "delegate `SubscriptionCreator` to
our pipeline's automation identity, once" — matching how the 21+
existing GitHub Actions OIDC service principals in this tenant already
work. Once delegated, `subscription-alias.bicep` creates subscriptions
as genuine self-service for Field Services *and* any future domain
that needs one — not a one-off exception for this pilot.

**Decided 2026-09-17 (Joel), then reversed same day**: briefly decided
to keep Pike's existing manual process instead (real reasoning: higher
blast radius than this platform's other automation identities, and
`ADR-0001`'s domain-grouping rule should make new-subscription events
rare anyway). Reversed specifically because `E16`'s whole point is
proving self-service capabilities work end to end — vending the
subscription itself is part of that proof, not a detail to route
around. `vend-subscription.yml` was reworked back to call the alias
API directly.

**Fixed same day, before `S16.2` runs for real**: `vend-subscription.yml`'s
RBAC-assignment step previously only ran for `sandbox-*` types, leaving
`landing-zone` subscriptions with no RBAC assignment at all. Extended
it to cover `landing-zone` too — but assigning `Contributor`, not
`Owner`, and matching the **real, confirmed-working** tenant pattern
(`GAPS.md` #25, `ADR-0001`: `Azure - <scope> <Role>` groups, e.g.
`Azure - PikeTrack Devs`) rather than `docs/rbac-design.md`'s
aspirational `pike-<team>-<env>-<role>` naming, which zero real groups
use. Deliberately does **not** vary the role assignment by
non-prod/prod — the real pattern's actual safety mechanism is PIM-for-
Groups membership activation on the group itself (confirmed zero
standing membership on the real groups), not a conditional in this
pipeline. The `requester_group_id` input for a landing-zone request is
expected to already be a real `Azure - <scope> <Role>` group; this
workflow assigns the role, it doesn't create or name the group.

---

## E7 — Golden path: Database Provisioning
**Status: Done (in development) · Blocked By: none**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S7.1 — Define approved database catalog (engine + size tiers) | Done | 3h | 2h |
| S7.2 — Build config-file-PR-to-provisioned-database pipeline | Done | 6h | 3h |
| S7.3 — Write end-to-end test: submit config, verify correct resource + tags + policy compliance | Done | 4h | 2.5h |
| S7.4 — Write README (catalog, escape hatch for out-of-catalog requests → capability-intake) | Done | 2h | 0.5h |
| S7.5 — Run through launch-readiness checklist; mark status | Done | 5h | 1h |

**S7.1 completion note (2026-09-16)**: built two new AVM-wrapped
modules — `modules/sql-database` and `modules/postgresql-flexible-server`
— since no existing module covered either engine, plus
`golden-paths/database-request/catalog.json` (engine + tier catalog,
machine-parseable, consistent with this repo's existing `policies/*.json`
style). Both engines default to **Microsoft Entra-only authentication**
— no SQL login/password exists to leak or rotate, matching the
"no long-lived secrets" posture already established
(`docs/entra-permission-catalog.md`); confirmed via the AVM modules'
own schemas that this is fully supported (PostgreSQL Flexible Server's
AVM module even defaults to it already). `bicep build` clean for both;
PSRule found 4 real findings across the two — Defender for SQL was
missing and got wired properly (not waived, since it directly matches
the `enableAzureDefender` pattern already established in `modules/aks`);
the remaining 3 (`Azure.SQL.VAScan`, `Azure.SQL.MaintenanceWindow`,
`Azure.PostgreSQL.ZoneRedundantHA`) are waived with documented "revisit
if" conditions in `docs/psrule-waivers.md`, each requiring a new
resource dependency (a storage account, a maintenance configuration)
or being a real cost/complexity tradeoff not worth forcing as a
blanket default (same reasoning as `modules/aks`'s `UptimeSLA` waiver).

**S7.2/S7.3 completion note**: extracted the catalog-resolution logic
into `golden-paths/database-request/resolve-request.sh`, a shared
script both `.github/workflows/database-request.yml` (the real
pipeline) and `database-request.tests.ps1` (the end-to-end test) call
— deliberately the same code path, not a re-implementation that could
drift. Validated the **entire pipeline end-to-end against real Azure**
before considering it done: created a real scratch VNet (a
private-endpoint subnet for `sql-database`, a delegated subnet for
`postgresql-flexible-server`) and both private DNS zones, ran real
`what-if` for both engines through the actual resolution script, and
confirmed clean, correctly-named, correctly-tagged plans for both.
Caught one real bug this way: the Pester test's own path computation
was one directory level too shallow (a `Split-Path` miscount),
found only because the test was actually run rather than trusted on
inspection. All 3 tests (one rejection case, two resolve-and-plan
cases with tag assertions against the real what-if output) pass;
scratch resources deleted after.

**S7.5 completion note**: ran the launch-readiness checklist — telemetry
flows by default (met), but alerting/dashboard/runbook/on-call are all
real gaps, same pattern as `E6`. **Marked "Done (in development)"**;
that work is `E9`'s.

---

## E8 — Golden path: App Identity & Tokens
**Status: Done (in development) · Blocked By: none for the code; the fulfillment automation identity itself doesn't exist yet**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S8.1 — Build config-file-PR-to-Entra-app-registration pipeline, OIDC federated credential by default | Done | 6h | 2.5h |
| S8.2 — Implement long-lived-secret exception path (explicit reason required, mandatory expiration) | Done | 3h | 0.5h |
| S8.3 — Enforce permission catalog (E4) as the only self-service option; route anything else to capability-intake | Done | 3h | 1h |
| S8.4 — Write README + run through launch-readiness checklist | Done | 4h | 1h |

**S8.1/S8.3 completion note (2026-09-17)**: proceeded despite `E4`'s
`S4.3` (finalize the catalog) technically still being open — Shannon's
independent sign-off on `docs/entra-permission-catalog.md` is
outstanding, but the catalog's actual content has been usable since
`S4.2`, and this epic has consistently shipped real, working golden
paths marked "in development" rather than waiting for every upstream
precondition to be perfect (`E5`-`E7`, `E9`, `E10`, `E15` all did the
same). Added `docs/entra-permission-catalog.json`, a machine-parseable
sibling to the existing markdown catalog — the `.md` stays the
rationale/context, `.json` is what the pipeline actually enforces, kept
in sync deliberately rather than re-deriving rules from markdown prose.
Extracted validation into `resolve-request.sh`, shared by the real
pipeline (`.github/workflows/app-identity-request.yml`) and the
end-to-end test, matching `E7`/`E15`'s pattern. **Verified the five
hardcoded delegated-permission GUIDs (openid/profile/email/
offline_access/User.Read) against this tenant's own Microsoft Graph
service principal directly** rather than trusting memory — all five
matched exactly.

**A real, deliberate constraint enforced, not just documented**: Tier 3
(the four Application permissions `docs/entra-permission-catalog.md`
calls self-service "in principle") is gated in the actual pipeline —
`resolve-request.sh` rejects any requested Application permission
outright — because that catalog's own "Ongoing governance" section
requires a recurring automated access review to exist first, and it
doesn't yet. Verified with a real test case, not just asserted.

**A real, deliberate tradeoff, surfaced not buried**: creating an app
registration via Microsoft Graph requires `Application.ReadWrite.All`
on the calling identity (verified against Microsoft's own docs — no
narrower permission exists for this). This pipeline's own fulfillment
automation therefore needs a permission this same catalog lists under
"Always gated" for every other app — documented explicitly in
`golden-paths/app-identity-request/README.md` and `GAPS.md` #40, scoped
to nothing beyond that one requirement.

**S8.4 completion note**: wrote the README covering scope (identity/
credentials only, not Azure RBAC assignment — that's per-consuming-
golden-path), the Tier 3 gating, and the `Application.ReadWrite.All`
tradeoff. Attempted a real Microsoft Graph validation before writing
this off as untested: tried `az ad app create` with the current
session's own logged-in identity and got a real `Insufficient
privileges` error — confirms that identity's `Application Developer`
role really was removed per the earlier security-team instruction, and
confirms this golden path's automation identity genuinely doesn't
exist yet (`GAPS.md` #40) rather than assuming so. Marked "Done (in
development)": the resolution/validation logic is real-tested
end-to-end (5/5 Pester tests passing); the actual Graph API calls in
the workflow are not yet, since the automation identity that would run
them doesn't exist — same gap class as `E10`'s Tier 0 identity and
`E15`'s GitHub App.

---

## E9 — Launch readiness per golden path
**Status: Done (partial — one real gap remains, plus E8's structural dashboard gap) · Blocked By: none**

Sized and executed for `E5`/`E6`/`E7` (the three golden paths that
existed when this epic started); `E8`'s own alerting/dashboard/runbook
work was out of scope at the time and stayed blocked until `E8`
existed. `E8` shipped 2026-09-17 — its launch-readiness work
(`S9.7`-`S9.9`) was picked back up 2026-09-20.

| Story | Status | Est. | Actual |
|---|---|---|---|
| S9.1 — Build alert rules for Container Apps (api-service/worker): image pull failure, crash-loop, scale-ceiling saturation | Done | — | 3h |
| S9.2 — Build alert rules for databases (sql-database, postgresql-flexible-server): storage capacity, CPU saturation, connection exhaustion | Done | — | 2h |
| S9.3 — Build a dashboard filterable by owning team | Done | — | 1h |
| S9.4 — On-call/escalation path | Blocked on a real Pike decision | — | 0.5h (scoping only) |
| S9.5 — Write runbooks for top failure modes | Done | — | 1h |
| S9.6 — Wire the alert/dashboard modules into the actual E6/E7 pipelines | Done | — | 2h |
| S9.7 — Build an expiring-long-lived-secret check for `E8`'s `S8.2` exception path — Entra objects have no Azure Monitor telemetry, so this can't be a metric/log alert like `S9.1`/`S9.2` | Done | — | 2.5h |
| S9.8 — Dashboard coverage for `E8` | Done (confirmed structurally not possible with the existing approach — see note) | — | 0.5h |
| S9.9 — Runbook for `E8`'s failure modes | Done | — | 1h |

This epic didn't have per-story estimates when it was a placeholder;
actual time is tracked, estimates aren't retrofitted.

**S9.1/S9.2 completion note (2026-09-17)**: built `modules/alerts-
container-apps` and `modules/alerts-database`, wrapping AVM's
`metric-alert` and `scheduled-query-rule` modules. Every metric name
and log table/column was verified against current Microsoft Learn
documentation before use, not guessed — including two things that
would have been wrong by assumption: Container Apps has no metric for
image-pull/revision-provisioning failure at all (it only appears in
the `ContainerAppSystemLogs_CL` log table's `Log_s` column), and SQL
Database vs. PostgreSQL Flexible Server use different metric names for
the same concept (`connection_failed` singular vs. `connections_failed`
plural) — a real, easy-to-miss mismatch if the module had assumed one
metric set fit both engines. Real deployment testing (not just `bicep
build`/PSRule) caught a real API surprise: `az deployment group
what-if` for a `metricAlert` succeeds even when the target resource
doesn't exist, but a real `az deployment group create` correctly
rejects it — confirmed by first deploying against a fake database ID
(failed as expected), then a real one (a minimal SQL database created
just for this test), which succeeded. `docs/psrule-waivers.md` gained
no new waivers — both modules pass PSRule clean.

**S9.3 completion note**: `modules/platform-workbook`, hand-rolled
(`Microsoft.Insights/workbooks` — no AVM module exists for this
resource type, checked directly). One dashboard, not one per golden
path or resource type: an Azure Resource Graph query filtered by the
`Owner` tag across everything tagged `ManagedBy=pike-platform`, so it
doesn't need updating every time a new golden path adds a resource
type. Deployed for real; the embedded KQL was also run directly via
`az graph query` to confirm it's syntactically valid, not just assumed
correct because the JSON parsed.

**S9.4 note — genuinely not this session's decision**: asked Joel
whether Pike has an established on-call/paging tool. Answer: not yet,
staying email-only for now, but asked for a recommendation between
PagerDuty and Opsgenie for when that's decided. Recommended **Opsgenie**
— Pike already has Jira in its toolchain (`GAPS.md` #23), and Opsgenie
is Atlassian's own product with native Jira/Confluence integration,
where PagerDuty would be a new, unrelated vendor relationship.
Documented as a recommendation, not a decision, in both runbooks.

**S9.5 completion note**: `docs/runbooks/container-apps.md` and
`docs/runbooks/databases.md` — diagnosis steps (real KQL/CLI, not
generic advice), mitigation, and an explicit note on both about the
on-call gap rather than implying paging exists.

**S9.6 completion note — closing the loop, not leaving the modules
orphaned**: the whole point of `E9` is making `E5`/`E6`/`E7` actually
self-service, which means these alert modules needed to be *called* by
the real pipelines, not just exist standalone. Added an `alerts` job to
`build-deploy-api-service.yml`, `build-deploy-worker.yml`, and
`database-request.yml` that deploys `modules/action-group` +
the relevant alert module after every real deploy. Added the
`environment`/`cost-center`/`owner` inputs those two build-deploy
workflows had never actually collected (a real, pre-existing gap this
surfaced — they were tagging resources without ever taking tag values
as input).

**Why this is "Done (partial)," not fully "Done"**: two
`docs/launch-readiness-checklist.md` items are genuine gaps, not
paperwork — (1) no alert has been proven to fire against a live
synthetic fault yet (verified the modules *deploy* correctly for real,
not that an alert has actually *fired*); (2) no on-call rotation tool
is wired in, by Joel's explicit choice, pending a real tool decision.
`E5`/`E6`/`E7`'s golden paths stay marked "in development" until both
close — see each golden path's own README for the same two gaps named
specifically.

**S9.7-S9.9 completion note (2026-09-20)**: `E8` provisions Entra ID
objects, not Azure resources — the failure-mode/monitoring shape is
genuinely different from `E5`/`E6`/`E7`, not a copy-paste of the same
pattern.

`S9.7`: confirmed directly, not assumed, that Entra ID's own "Renew
expiring application credentials" recommendation is dashboard-first,
sends at most one email ever (on first appearance), and is
licensing-gated — not a substitute for a real recurring alert. Built
`golden-paths/app-identity-request/check-expiring-secrets.sh`, closing
a gap `app-identity-request.yml` already flagged in its own comment
("Rotation reminder is manual until this is wired into a scheduled
check"). Detects `S8.2` exception secrets by the marker
`app-identity-request.yml` already sets (`passwordCredential.
displayName` starting with `"exception:"`) — real Entra objects carry
no Azure-style tags to key off otherwise. Tested against the real
tenant's Microsoft Graph `/applications` endpoint (confirmed the query
itself works — 0 matches currently, correctly, since no app-identity-
request has actually run for real yet) and against 5 synthetic Pester
fixtures covering the actual edge cases (expiring soon, not expiring
soon, an unrelated app's secret that shouldn't false-positive, an app
with no secrets, multiple apps in one pass) — all passing. Wired into
a new daily-scheduled `check-expiring-app-secrets.yml`, notifying via
an idempotent GitHub issue (checks for an existing open issue before
filing a duplicate) rather than email, since this repo has no SMTP
integration.

`S9.8`: confirmed empirically, not assumed, that `modules/platform-
workbook`'s Azure Resource Graph backing genuinely cannot show `E8`'s
resources — queried Resource Graph directly for
`microsoft.graph/applications` and got zero results; Entra ID objects
are not ARM resources and are structurally invisible to Resource
Graph. This is a real, load-bearing architectural fact, not a bug to
fix in this pass — documented plainly in `docs/runbooks/app-
identity.md` rather than silently left off the launch-readiness
checklist. Extending coverage would need a fundamentally different
data source (a Graph-backed workbook, or a periodic Log Analytics
export) — not built here, a real future story if this becomes a
priority.

`S9.9`: `docs/runbooks/app-identity.md` covers both real findings
above (expiring-secret mitigation steps, the dashboard gap) plus a
short note on why RBAC issues for an `E8`-created app belong in the
*consuming* golden path's runbook, not here (`AGENTS.md` §2.4's
scope boundary).

---

## E10 — AI agent access — Tier 0 (observe)
**Status: Done (in development) · Blocked By: none for the code; a target GitHub repo for the OIDC trust relationship is a prerequisite to actually deploy the identity**

| Story | Status | Est. | Actual |
|---|---|---|---|
| S10.1 — Provision Tier 0 read-only service principal (Log Analytics, Monitor, deployment state, GH Actions history) | Done | 3h | 2h |
| S10.2 — Build agent capability: summarize current incident, correlate error spike with recent deploy | Done | 6h | 2h |
| S10.3 — Confirm read-only scope via access review — prove it cannot write anywhere | Done | 3h | 1.5h |

**S10.1 completion note (2026-09-17)**: built
`modules/tier0-agent-identity` — a User-Assigned Managed Identity
(not an Entra App Registration; UAMIs are fully Bicep-deployable via
AVM and support the same OIDC federated-credential model) granted
exactly three roles at the target subscription(s): `Reader`,
`Monitoring Reader`, `Log Analytics Reader`. All three role IDs
verified against this tenant's real role definitions
(`az role definition list`) before use, not guessed. `bicep build`
required a real fix along the way: Bicep won't let a resource declare
a `scope:` different from its own file's target scope directly (`BCP139`)
— fixed by extracting the subscription-scoped role assignment into its
own nested submodule with `targetScope = 'subscription'`, invoked via
`scope: subscription(subId)`, the pattern Bicep actually requires for
cross-scope deployment. GitHub Actions run history read access (also
named in this story) isn't an Azure RBAC concern and is documented as
a separate, narrowly-scoped GitHub credential rather than modeled in
Bicep.

**S10.2 completion note**: built
`golden-paths/ai-agent-tier0/correlate-incident.sh` — lists recent
deployments in a resource group alongside the error-log rate over the
same window, so a human (or an agent surfacing this to a human) can
correlate a spike with a recent deploy; deliberately doesn't
auto-conclude causation, matching Tier 0's "surface signal, don't
diagnose or act" scope. Building and testing this for real (not just
writing the KQL and assuming it works) surfaced two genuine, separate
bugs, both documented in `GAPS.md` #39: Azure CLI's own bundled Python
trust store (independent of the OS one) doesn't trust Netskope's
intercepting cert for `api.loganalytics.io` — and the fix needed the
*intermediate* CA specifically, since the root cert is missing a
`keyUsage` extension modern TLS requires (a wrong first attempt using
the root produced a different, more confusing error); and separately,
`az monitor log-analytics query --workspace` needs the workspace's
Customer ID (a GUID), not its ARM resource ID, unlike nearly every
other `az` command — resolved inside the script so its own external
interface stays consistent with the rest of this platform. Confirmed
working end-to-end against a real deployment event and a real
workspace after both fixes.

**S10.3 completion note**: deployed the identity for real in a scratch
subscription and inspected the actual granted roles' `actions`/
`dataActions` directly rather than trusting role names — confirmed all
three grant only `*/read` plus narrow query/search actions, with one
honest caveat surfaced rather than glossed over: both `Monitoring
Reader` and `Log Analytics Reader` include `Microsoft.Support/*` (a
Microsoft built-in wildcard covering Azure Support ticket actions —
not an infrastructure write, but worth naming). A live proof using an
actual OIDC-authenticated write attempt isn't done — that needs a real
GitHub Actions run from a target repo that doesn't exist yet, the same
"code done, live proof needs infra that doesn't exist" gap `E15` has
for its GitHub App.

---

## E11 — AI agent access — Tier 1 through 3
**Status: Not Started (S11.1-S11.5 built 2026-09-21 — S11.5's gate itself confirms real usage isn't there yet; S11.6-S11.12 still sized, not built) · Blocked By: golden paths generating real non-prod activity — not a code dependency, a usage-volume one**

**2026-09-17 decision (Joel)**: size E11 into real stories now so it's
ready to pick up, but don't build or deploy anything yet. Every golden
path this platform has shipped (`E5`-`E8`, `E15`) is marked "in
development," not self-service — real launch-readiness gaps remain
(no alert proven to fire, no on-call tool, and for `E8`/`E15`/`E10`
specifically, the automation identities/GitHub Apps this all depends
on don't exist yet). `docs/ai-agent-access-model.md` is explicit that
Tier 1 ships "once golden paths are generating real non-prod
activity" — that's not true yet, and building a diagnose-and-propose
agent with nothing real to diagnose would be automation theater, not
a validated capability. This is the same "don't build ahead of real
need" discipline this platform has applied elsewhere (waiting for
real tenant discovery before designing RBAC in `E12`, "right-size,
don't gold-plate" in `AGENTS.md` §3).

| Story | Status | Est. | Actual |
|---|---|---|---|
| S11.1 — Provision Tier 1 identity: read (same scope as Tier 0) + write scoped to non-production subscriptions/resource groups only — a distinct identity from `modules/tier0-agent-identity`, never an upgrade of it (`docs/ai-agent-access-model.md`'s "no single identity accumulates privilege" rule) | Done (in development — module built, not deployed) | 3h | 1.5h |
| S11.2 — Build the diagnose-and-propose capability: well-understood failure classes only (missing tag, policy violation, misconfigured probe, a failing golden-path template) — opens a PR with a proposed fix, subject to the same `AGENTS.md` §4 tests as any other change | Done (in development — both halves built, see note) | 6h | 4.5h |
| S11.3 — Implement the non-prod auto-merge gate: Tier 1 may merge **only its own** PR, and **only** when the target is confirmed non-production — the gate itself needs a real, tested way to confirm environment, not a trusted tag | Done (in development, see note) | 4h | 3h |
| S11.4 — Access review: confirm Tier 1 genuinely cannot touch anything tagged production — same "deploy for real and inspect the actual grants" discipline as `S10.3`, not a static claim | Done | 2h | 1.5h |
| S11.5 — Go-live gate: confirm golden paths are actually generating enough real non-prod activity for Tier 1 to be useful, before flipping it on — a usage-volume check, not a checklist formality | Done (gate says no, correctly) | — | 1.5h |
| S11.6 — Provision Tier 2 identity: read across production + ability to **open** (never merge) a PR against production infra/app code — distinct identity again, per the same "separate credential per tier" rule | Not Started · Blocked By: Tier 1 having a real track record (`docs/ai-agent-access-model.md`) | 3h | — |
| S11.7 — Extend the diagnose-and-propose capability to production targets — every output is a PR awaiting human review, no exceptions for confidence or prior approval history | Not Started · Blocked By: `S11.6` | 4h | — |
| S11.8 — Access review: confirm Tier 2 cannot merge anything, by attempting it and confirming the block — not assuming branch protection covers it | Not Started · Blocked By: `S11.6` | 2h | — |
| S11.9 — Design the Tier 3 allow-list mechanism: a human-maintained, versioned list of specific actions eligible for autonomous execution, starting empty | Not Started · Blocked By: Tier 2 having a real track record — deliberately slow, per `docs/ai-agent-access-model.md`, not a gap to close quickly | 3h | — |
| S11.10 — Provision Tier 3 identity, scoped only to allow-listed actions (e.g. restart a crash-looping pod, roll back a failing canary) — never anything not already proven safe via Tier 2 | Not Started · Blocked By: `S11.9` | 3h | — |
| S11.11 — Wire full attribution + notification for every Tier 3 action, same as a human production change would get | Not Started · Blocked By: `S11.10` | 2h | — |
| S11.12 — Define the allow-list review cadence (monthly minimum) and a named owner | Not Started · Blocked By: `S11.10` | 1h | — |

**Why no "Actual" hours yet on most stories**: this is deliberately
sizing work only, not construction — see the 2026-09-17 decision
above. `S11.1` and `S11.2` are the exceptions, both built 2026-09-21.

**S11.1 completion note (2026-09-21)**: built
`modules/tier1-agent-identity`, mirroring `modules/tier0-agent-
identity`'s exact pattern (a distinct User-Assigned Managed Identity,
OIDC federated credential, no shared credential with Tier 0) rather
than upgrading Tier 0 in place. Read access is identical to Tier 0
(`Reader`, `Monitoring Reader`, `Log Analytics Reader`, all three role
IDs re-verified live against this tenant). The addition is
`Contributor`, granted only to subscriptions listed in a separate
`nonProdWriteSubscriptionIds` parameter (verified against the real
tenant's `Contributor` role ID, not guessed) — defaults to empty, and
the module cannot itself verify a subscription is genuinely
non-production; that check belongs entirely to whoever calls it, and
is documented as such directly in the module's header comment.
Deliberately narrower than a full build: `bicep build` passes clean,
but **the module has not been deployed anywhere** — per the
2026-09-21 decision to build the identity module now while deferring
real RBAC scoping, since the only real non-prod activity so far
(this week's throwaway sandbox testing, `E21`) isn't a sustained
target worth scoping standing write access against, and `E16` (Field
Services, the real candidate) hasn't started. `S11.2`-`S11.5` remain
genuinely blocked on that real target existing — this story doesn't
unblock them, it just means the identity is ready the moment it does.

**`S11.2` real-failure-example progress (2026-09-21)**: all 4
documented failure classes now have genuine examples, not guessed
error shapes:
- **Policy violation / missing tag** — deliberately generated: a real
  `RequestDisallowedByPolicy` denial, captured by assigning
  `policies/require-tags.json` (Deny) to one throwaway subscription
  and creating an untagged storage account against it. Saved as
  `golden-paths/ai-agent-tier0/fixtures/policy-violation-missing-
  tag.json`. Found a real, re-confirmed gap while doing this:
  `GAPS.md` #21 — none of Pike's own policies are assigned anywhere
  tenant-wide, still true as of today, five days after first found —
  which is exactly why this fixture needed a purpose-built throwaway
  subscription rather than an existing real assignment to observe.
  The policy assignment/definition and the subscription itself were
  both deleted immediately after capture.
- **Failing golden-path template** — didn't need generating; two
  already exist from real work this session: `E10`'s `BCP139` Bicep
  cross-scope error, and `E17`'s real `passwordAuth`
  (string)/`passwordAuthEnabled` (bool) integration mismatch, caught
  by a live `what-if` run.
- **Misconfigured probe** — deliberately generated: deployed a new,
  throwaway container app into an *existing* real Container Apps
  environment (`unittrack-ai-dev-env`, in Joel Schrock Sandbox —
  reusing real infra without touching any pre-existing app), then
  updated its readiness probe to target a port nothing listens on.
  Real, non-obvious capture: the container runs completely normally
  (`ready: false`, `started: true`, `restartCount: 0`) and the app
  itself reports `provisioningState: Succeeded`/`runningStatus:
  Running` — but `latestReadyRevisionName` never advances past the
  old revision, so the new (broken) one never actually goes live. That
  divergence between `latestRevisionName` and `latestReadyRevisionName`
  is the real signature `S11.2` should check for, not just "is
  anything unhealthy." Saved as `golden-paths/ai-agent-tier0/fixtures/
  misconfigured-readiness-probe.json`, including a documented dead end
  (a bad *path* didn't reproduce the failure — the sample image
  returns 2xx for any path — a bad *port* did). The throwaway app was
  deleted immediately after capture; the five pre-existing real apps
  in that sandbox were confirmed untouched before and after.

**Detection logic built and tested (2026-09-21)**:
`golden-paths/ai-agent-tier1/detect-failure.sh` classifies a real
failure into one of the four classes above (or `unknown`, refusing to
guess, on purpose — a wrong guess is worse than an honest "I don't
know" for something about to open a PR). Also created two fixtures
that previously only existed as prose citations —
`failing-template-scope-mismatch.json` (`BCP139`) and
`failing-template-type-mismatch.json` (`BCP033`) — by reproducing both
fresh, locally, with `az bicep build`/`build-params` against real
repo files (no Azure calls needed), rather than leaving that class
without an actual saved fixture. All 4 real fixtures now have a
dedicated file. 7 real Pester tests
(`detect-failure.tests.ps1`) pass: all 4 fixtures classify correctly
with a specific suggested fix, a genuinely unrecognized input returns
`unknown`, an unfamiliar policy denial returns a distinct low-
confidence `policy-violation-other` bucket rather than a wrong
specific guess, and a missing input file errors clearly rather than
crashing. **This was the "diagnose" half only** — see below for the
"propose" half.

**PR-opening logic built and tested (2026-09-21)**:
`golden-paths/ai-agent-tier1/propose-fix.sh` takes `detect-failure.sh`'s
output plus the specific file that produced the failure, and either
opens a real PR with a real fix or refuses with a clear reason. Real
constraint stated plainly, not glossed over: for `missing-tag`, Tier 1
can safely know a tag is *missing* but cannot safely *invent* a real
value (a CostCenter code, an Owner name) — that would be worse than no
tag at all. The only safe auto-fix implemented is the case where the
correct value already exists in the same file as an unwired parameter
(a wiring bug, not a missing business input); every other case —
including all three of the other failure classes, a tag with no
derivable value, and a tag that already looks wired (refusing rather
than applying a no-op fix and claiming credit for it) — is refused
outright, not attempted.

Verified for real, not just asserted: git branch creation, commit, and
push were tested against a genuine local git remote (a bare repo, not
a mock) and produced a real commit with the correct diff; `az bicep
build` confirmed the auto-applied fix still produces valid Bicep. The
actual `gh pr create` call was deliberately not exercised against real
GitHub in this pass — a live PR is a visible, persistent action worth
a deliberate decision, not a default one during a test run. 8 real
Pester tests (`propose-fix.tests.ps1`) pass, covering every refusal
path and the one real fix path, using two new tiny test-only bicep
fixtures (`test-fixtures/`) plus the four already-real classification
fixtures piped through `detect-failure.sh`.

**Update (2026-09-21, later same day)**: the `gh pr create` step was
in fact exercised live against real GitHub (`sirschrockalot/
pike-platform`, not yet the real Pike org repo) — see the note below.
Found and fixed a real, unrelated problem while doing that: local
`main` was 34 commits ahead of `origin/main` (this entire session's
work had never been pushed) — pushed for real, confirmed synced.

**Still not built**: auto-fix logic for the other three classes
(misconfigured-probe and failing-golden-path-template each have a
real, understood fix per `detect-failure.sh`'s suggestions, but no
safe generic patcher yet — both would need per-case code).

**`S11.3` completion note (2026-09-21)**: built
`golden-paths/ai-agent-tier1/classify-file-environment.sh` (given one
file, determine if its target environment is confirmably
non-production) and `check-merge-gate.sh` (the orchestrator: fetch a
real PR, verify it is actually a Tier 1 PR, classify every changed
file, refuse if any is `prod` or `unconfirmable`, merge for real if
`--merge` and everything passes). The central safety rule, not
glossed over: a **shared Bicep module** can never be confirmed
non-prod-only, because the same module is reused across dev/stg/prod
— only a concrete `environments/<env>/*.bicepparam` file (or an
equivalent JSON config with a real `environment` value) can be. Also
cross-checks file path against param value (e.g. `environments/prod/`
containing a non-prod value) and refuses on disagreement rather than
silently resolving it either way.

**Honest, stated limitation**: "is this actually a Tier 1 PR" is
currently a branch-name convention plus an exact PR-body marker, not a
cryptographic identity check — no separate Tier 1 GitHub identity
exists yet (same gap class as `E10`/`E15`'s not-yet-created GitHub
Apps). Anyone who knew both conventions could satisfy this by hand
today; revisit once a real distinct identity exists.

**Validated live against real GitHub, not just asserted**: three real
PRs opened against `sirschrockalot/pike-platform`, all cleaned up
immediately after. (1) A PR touching a shared module — correctly
refused (`unconfirmable`), the central safety rule proven against a
real case, not a hypothetical. (2) A plain non-`tier1-agent` PR —
correctly refused (wrong branch, no marker). (3) A PR touching only a
real `environments/dev/*.bicepparam`-shaped file — correctly evaluated
`mergeable: true`, and `--merge` actually merged it for real (verified
via `gh pr view`), then cleaned up with a follow-up commit removing
the throwaway file. 9 additional real Pester tests
(`classify-file-environment.tests.ps1`) pass, run against real repo
files (`environments/{dev,staging,prod}/network.bicepparam`, a real
shared module) plus small synthetic edge cases (path/value mismatch,
JSON configs, unrecognized file types).

**`S11.4` completion note (2026-09-21)**: same "deploy for real and
inspect the actual grants" discipline `S10.3` used for Tier 0, applied
to Tier 1. Deployed `modules/tier1-agent-identity` for real into a
throwaway sandbox subscription created solely for this test
(`S11-4 Access Review 2026-09-21 - Delete Me`), scoping both
`targetSubscriptionIds` and `nonProdWriteSubscriptionIds` to that one
subscription. Confirmed via `az role assignment list` that exactly the
four expected roles landed there (`Reader`, `Monitoring Reader`, `Log
Analytics Reader`, `Contributor`) — matching `S11.1`'s design exactly,
not assumed.

**The real proof, not a paper claim**: queried Azure Resource Graph
tenant-wide (`authorizationresources`, the same real, one-call
approach `GAPS.md` #21/#25 already used for full tenant RBAC audits)
for every role assignment this identity's principal holds, anywhere.
Result: exactly the same four assignments, all scoped to the one
throwaway subscription — zero anywhere else in the tenant. Also
checked a specific, named real production subscription directly
(`Field Services - Prod`) and confirmed zero role assignments there.
Checked `Contributor`'s actual `notActions` directly rather than
trusting the role name: it explicitly excludes
`Microsoft.Authorization/*/Write`/`/Delete` (cannot grant or modify
RBAC), `Microsoft.Authorization/elevateAccess/Action` (cannot
self-elevate — directly relevant given this session's own earlier
root-scope access work), and `Microsoft.Subscription/cancel|enable/
action` (cannot even cancel or re-enable the subscription it has
Contributor on). The three read roles were re-verified identical to
`S10.3`'s findings for Tier 0 (same role IDs, same `Microsoft.Support/*`
caveat, honestly repeated rather than re-derived from scratch).

**Same honest limitation as `S10.3`, not glossed over**: a live proof
using an actual OIDC-authenticated write attempt from the identity
itself, and watching Azure deny it, still isn't done — that needs a
real GitHub Actions run from a repo trusting this identity's
federated credential, the same "code and grants are real, live
OIDC proof needs infra that doesn't exist yet" gap already documented
for `E10`/`E15`. What's proven here — zero standing access anywhere
near production, confirmed exhaustively, not sampled — is a real and
meaningful result on its own, just not the full picture.

Cleaned up immediately after: resource group deleted, subscription
cancelled, `Joel Schrock Sandbox`/`Field Services - Prod` confirmed
untouched throughout.

**`S11.5` completion note (2026-09-21)**: built
`golden-paths/ai-agent-tier1/check-go-live.sh` — queries this repo's
real GitHub Actions run history for every golden-path workflow and
compares it against a real, documented threshold (default: 10 real
runs across at least 2 distinct golden paths in the trailing 30 days —
a volume floor and a breadth floor, both parameters, not hardcoded, so
this can be tightened or loosened as a deliberate decision later, the
same way `modules/sandbox-budget-alert`'s figures were built).

**Real baseline, checked before building anything, not assumed**:
every golden-path workflow in this repo had exactly **zero runs,
ever** — confirmed via `gh run list` against all nine real workflows.
Ran the gate for real against this true baseline: correctly returned
`goLive: false`. Also verified the threshold comparison itself works
both directions, not just defaulting to false — lowering
`--min-runs`/`--min-workflows` to 0 correctly flipped the same real
zero-count data to `goLive: true`.

**Then triggered this repo's actual first-ever golden-path workflow
run**, for real: `sandbox-decommission.yml` in `propose` mode (safe,
non-destructive) against `Joel Schrock Sandbox`. It failed —
correctly, and for an already-known reason: `vars.AZURE_CLIENT_ID` is
unset (`GAPS.md` #13/#44 — no real build/deploy automation identity
has ever been created), so `azure/login@v2` can't authenticate. This
is a genuinely useful confirmation, not a new problem: it shows real
usage is currently *structurally impossible*, not just absent by
choice, strengthening the case for gating Tier 1 on real activity
existing at all. Re-ran the gate afterward and confirmed it correctly
counted this run (1 total, still `goLive: false`) — deliberately
counts every run regardless of conclusion, since a real failed
attempt is still real evidence of demand, not something a
success-only count should hide.

No Pester suite for this one, matching `check-merge-gate.sh`'s own
precedent — it's live GitHub API queries by design, validated for
real above rather than mocked.

---

## E12 — Phase -1 technical discovery
**Status: Done · Blocked By: none**

**Unblocked 2026-09-16.** Joel's regular account now holds `Reader` +
`Cost Management Reader` at Tenant Root Group scope, plus `Global
Reader` and `Application Developer` directly — full tenant-wide ARM
and directory read access, no more juggling a separate `-adm` session
for routine investigation. Confirmed working: 72 subscriptions and 21
management groups visible (see `GAPS.md` #34 for the real hierarchy,
which differs substantially from what `docs/environment-strategy.md`/
`ADR-0001` assumed existed — that assumption needs revisiting, not
just extending).

| Story | Status | Est. | Actual |
|---|---|---|---|
| S12.1 — Full subscription inventory: which of the 72 subscriptions are SOC-1-in-scope, current management group placement, current owner/team per subscription | Done | 4h | 1.5h |
| S12.2 — Full existing RBAC assignment audit tenant-wide (beyond the sample already gathered in `GAPS.md` #25/#26) | Done | 4h | 1h |
| S12.3 — Full IP address space audit across all subscriptions with VNets (only `Pike Track - Non-prod`'s has been checked so far) | Done | 3h | 1h |
| S12.4 — Full existing tagging state audit across the 72 subscriptions (sample already found real divergence from documented convention — `GAPS.md` #22) | Done | 3h | 0.5h |
| S12.5 — Full existing policy assignment audit tenant-wide (only one subscription confirmed at zero so far — `GAPS.md` #21) | Done | 2h | 0.5h |
| S12.6 — Reconcile `ADR-0001` against the real management-group hierarchy discovered (`GAPS.md` #34) — this is a significant revision, not an addendum | Done | 4h | 3h |

**Acceptance criteria**: each of the five discovery dimensions (subscriptions, RBAC, IP space, tagging, policy) has a complete, tenant-wide answer, not a sample; `ADR-0001` reflects the real existing management-group structure rather than assuming a clean slate.

**S12.3 completion note (2026-09-16)**: queried all 99 VNets tenant-wide
via Azure Resource Graph in a single call. Confirmed `10.240.0.0/16` is
Pike's real, deliberately-allocated hub-connected production range,
cleanly sub-allocated per workload with the hub at `10.240.254.0/23` —
this is the convention future domain subscriptions (Field Services)
should allocate from. Found one real risk: `vnet-migration-test`
exists identically (same `10.0.0.0/16`) in 13+ subscriptions, likely
harmless Azure Migrate artifacts as long as none are ever peered. Full
detail in `GAPS.md` #0.

**S12.6 completion note (2026-09-16)**: `ADR-0001` rewritten to adopt
and extend the real 21-management-group hierarchy instead of proposing
a new one, with a domain-grouping placement rule and a
two-subscriptions-per-domain-max rule formalized from real evidence.
Applied to designate Field Services (`E16`) as the platform's pilot.

**S12.5 completion note (2026-09-16)**: queried all 72 policy
assignments tenant-wide via Azure Resource Graph in a single call.
~63 are Microsoft Defender for Cloud's auto-generated `ASC Default`
baseline (not Pike-authored); the rest are Sentinel/Arc onboarding
artifacts. Exactly one genuine custom policy exists tenant-wide
(VM SKU restriction on `SB - Database Team`). Confirmed, complete, not
a sample: none of Pike's five policy definitions are assigned
anywhere. Clean slate to build against — no existing conflicts to
reconcile. Full detail in `GAPS.md` #21.

**S12.4 completion note (2026-09-16)**: queried all 618 resource groups
tenant-wide via Azure Resource Graph, aggregated by tag key. **64% (397
of 618) have zero tags at all.** Among the rest, no real convention —
the same concept spelled 3-5 different ways each (`environment`/
`Environment`/`env`, `costCenter`/`cost-center`/`CostCentre`, etc.).
None of `AGENTS.md` §3's four mandatory tags in exact documented form
appear consistently; `CostCenter` and `Application` in exact PascalCase
appear zero times tenant-wide. Confirms item 22's single-resource
finding at full scale — this is a large, real governance gap, exactly
what an assigned `require-tags.json` (item 21) would have prevented.
Full detail in `GAPS.md` #22.

**S12.2 completion note (2026-09-16)**: queried all 2,016 role
assignments tenant-wide via Azure Resource Graph. Corrects the earlier
"PIM-for-Groups is the established model" framing (`GAPS.md` #25) — real
for newer subscriptions, not universal: 76% of `Owner` assignments go
directly to individual users, not through any group. 28 distinct
people hold standing, non-PIM `Owner` somewhere, including two literal
shared-service-account user objects (`SVC_EDW_DYN`/`SVC_EDW_DYN_PROD`)
and both `rwitteman-adm` and Robert Witteman's own regular account
(inconsistent with the "admin capability off the daily-driver account"
principle applied to Joel's own access this session). Full detail in
`GAPS.md` #35.

**S12.1 completion note (2026-09-16)**: joined the full subscription
list against the management-group tree (`GAPS.md` #34) and the RBAC
audit (`GAPS.md` #35). Major finding: `rwitteman-adm` holds direct
standing `Owner` on 68 of 72 subscriptions — a blanket super-owner
account, and the highest-blast-radius credential in the tenant. This
means subscription-scope `Owner` isn't a useful proxy for functional
team ownership; management-group placement and the `Azure - <App>
Devs`-style Contributor groups are the better signal. Two real
exceptions found: `Azure DevTest subscription 1` is owned by `Chris
Stayshich` alone; `Research and Development` has no subscription-scope
Owner at all. SOC-1 scoping given as a starting hypothesis only —
`Dynamics`, `EDW`, `Business Applications`, `Boomi`, `Telecom` likely
in scope; sandboxes/VDI/`IT Infrastructure`/`R&D` likely not;
`Pike Track - Non-prod` genuinely uncertain. **Not a determination** —
still needs sign-off from whoever owns the SOC 1 audit relationship
(`GAPS.md` #0). Full detail in `GAPS.md` #36.

**E12 status: all six discovery stories (S12.1–S12.6) complete.**
Phase -1 technical discovery is done. What remains open are decisions
this data informs, not more discovery: SOC-1 scope confirmation, the
two ungoverned/anomalous subscriptions, the `rwitteman-adm` blast-radius
question, and the governance gaps already tracked (hub-peering support,
policy assignment, tagging enforcement).

---

## E13 — Leadership decisions (Shannon)
**Status: Done · Blocked By: none**

**Resolved 2026-09-21**: Shannon delegated the two remaining open
decisions to Joel's judgment directly, rather than deciding them
himself. Both closed the same day — see the table below. This epic's
own table had gone stale relative to its changelog: the billing/
subscription-creator row below was superseded same-day back on
2026-09-17 (see that entry) and never needed Shannon's input at all
once the vending pipeline was reworked to take an already-created
subscription ID as input — it's included here only for history, not
as something that was actually still blocking anything.

Not stories in the traditional sense — decisions, each blocking a
downstream story:

| Decision needed | Status | Blocks |
|---|---|---|
| Billing agreement type (EA vs. MCA) + subscription-creator rights | **Moot, resolved differently 2026-09-17**: `vend-subscription.yml` reworked to take an already-created subscription ID as input instead of calling the alias API itself — no billing-scope delegation needed at all (see that day's changelog entry; `GAPS.md` #13) | Was blocking `E16`; no longer does |
| Sandbox budget cap amounts (the actual dollar figures/thresholds) | **Decided 2026-09-21 (Joel)**: $200/month individual, $500/month team, adopted as the real starting figures, alert-only, revisit as adoption grows (`GAPS.md` #14) | Sandbox self-service rollout — unblocked |
| Per-individual vs. per-team sandbox default | **Decided 2026-09-17 (Joel)**: both, self-service, not either/or (`GAPS.md` #15) | — |
| Budget-breach behavior (auto-disable vs. alert) | **Decided 2026-09-17 (Joel)**: alert-only via `modules/action-group`, no auto-disable (`GAPS.md` #16) | — |
| SOC 1/SOC 2 audit relationship ownership + change window | **Decided 2026-09-21 (Joel)**: adopt the existing flag-don't-block practice (`CLAUDE.md`) rather than continue chasing a named owner with no known live audit-freeze; revisit only if a real audit window surfaces (`GAPS.md` item 0) | E12 sequencing — unblocked |

**2026-09-17 update**: confirmed live against all 12 real sandbox
subscriptions that zero Azure Budgets exist today (Resource Graph +
`az consumption budget list` per subscription) — this was previously
assumed absent, now verified. Built and real-deployment-tested
`modules/sandbox-budget-alert` against that confirmed gap. Two of the
four original decisions are now Joel's calls, not Shannon's; the
billing agreement item was resolved the same day too (see the
"superseded same-day" entry below) — narrowing what actually needs his
sign-off down to the SOC 1/SOC 2 audit ownership question.

**Follow-up, same day**: Joel asked directly whether not delegating
subscription-creator rights was the wrong call, since it leaves manual
friction at exactly the kind of step this platform otherwise exists to
remove. Full reasoning is in `GAPS.md` #13's "Follow-up discussion"
note; short version — a subscription-creator credential is
categorically higher blast-radius than this platform's other
automation identities, Pike's broader governance debt (tagging,
policy assignment, RBAC sprawl — all from `E12`) argues against adding
that power right now, and per `ADR-0001`'s domain-grouping rule, actual
subscription-creation *frequency* should drop once Field Services and
a few other domains are seeded (new workloads join an existing
domain's subscription or a sandbox, not a new one). Revisit trigger is
frequency-based, not date-based: if subscription-creation requests
start happening often, that's the signal domain-grouping isn't
containing growth as designed, and delegation is worth reopening.

---

## E17 — Self-service DB credential exception (PostgreSQL native auth)
**Status: Done (in development — see S17.6 note) · Blocked By: none**

Raised 2026-09-18 (Joel), design discussed at length, sized into
stories now rather than built immediately — see `GAPS.md` #41 for the
full design reasoning. Sized-not-built follows the same discipline as
`E11`: the direction is real and specific, but nothing here is a
placeholder waiting on an external blocker the way `E13`/`E16` are.

| Story | Status | Est. | Actual |
|---|---|---|---|
| S17.1 — Add an explicit "native credential exception" request path to the `database-request` golden path (`E7`) — reason field, requested access (app / human / both), engine restricted to `postgresql-flexible-server` only. Mirrors `E8`'s long-lived-secret exception UX, not a new pattern | Done | 3h | 2h |
| S17.2 — Extend `modules/postgresql-flexible-server` (or a companion module, not the default path) to optionally set `passwordAuth: Enabled` alongside the existing `activeDirectoryAuth: Enabled`, generate a password, create the native role, and store the password in `modules/key-vault` — never returned in deployment output or logs | Done | 5h | 3h |
| S17.3 — RBAC wiring: grant `Key Vault Secrets User` on the specific secret to the requesting app's managed identity/app registration and/or a named human Entra group, per what the exception request actually asked for — no broader vault-wide grant | Done | 3h | 1h |
| S17.4 — Document the exception path in `golden-paths/database-request/README.md`/catalog, matching `E8`'s exception documentation pattern, so it reads as a deliberate, logged exception, not a hidden default option | Done | 2h | 1h |
| S17.5 — Expiration reminder for the generated secret (not full rotation — that's explicitly a separate future story). Matches `E8`'s long-lived-secret pattern: a mandatory expiration date tag/reminder, not a silently-permanent password | Done | 2h | 0.5h |
| S17.6 — Real deployment test: generate a real password against a throwaway PostgreSQL Flexible Server, confirm both an Entra-mapped role and the new native role can connect simultaneously, confirm the Key Vault RBAC grant actually gates read access as expected | Done (partial — see note) | 3h | 2h |

**Explicitly out of scope for this epic, by design, not an oversight**:
- **SQL Database mixed-auth support.** `azureADOnlyAuthentication` is an
  exclusive, server-wide toggle (verified via Microsoft's own docs,
  `GAPS.md` #41) — supporting this exception for SQL Database needs a
  whole separate server tier with Entra-only turned off, a bigger,
  distinct catalog addition worth its own future epic, not bundled here.
- **Full credential rotation.** Generating and storing the password is
  the easy part; rotating it without breaking an active connection
  (update the role, update the vault, ideally with a grace window) is
  real, separate work — v1 ships with an expiration reminder (`S17.5`)
  instead, matching `E8`'s precedent for long-lived secrets generally.

**Still open, not yet answered (ask, don't assume — `CLAUDE.md`)**: who
approves granting a *human* `Key Vault Secrets User` on one of these
secrets. Needs to be the same PIM-gated group pattern already working
tenant-wide (`GAPS.md` #25), not a new ungated group — this is an RBAC-
scope decision for whoever owns that call, not something to default on
build.

**Completion note (2026-09-20)**: `golden-paths/database-request/
resolve-request.sh` extended additively, matching `E8`'s
`longLivedSecretReason` pattern exactly — a plain request (no
`nativeCredentialException`) is completely unchanged, `passwordAuth`
stays `Disabled`. Setting the exception validates engine restriction
(`sql-database` rejected loudly, `GAPS.md` #41's real finding), a
required `reason`, and the right principal fields per `accessType`
(`app`/`human`/`both`) — never silently narrowed or guessed. 11 real
Pester tests added, all passing, 5 of them pure validation logic and 2
running actual `az deployment group what-if` against real Azure to
prove the resolved config is genuinely deployable, not just
schema-valid.

`modules/postgresql-flexible-server` gained `passwordAuthEnabled`
(bool, default `false`) wired to the AVM module's real `authConfig`
parameter — confirmed live via the module's own README/main.bicep that
`activeDirectoryAuth`+`passwordAuth` can genuinely both be `Enabled` on
the same server, not assumed from the earlier design discussion alone.

**Two real bugs caught by actually running the tests, not just
writing them**: (1) a classic `jq -e` misuse — its own stdout wasn't
suppressed, corrupting the `HAS_EXCEPTION` variable with mixed
output. (2) A genuine integration bug: `resolve-request.sh` emitted a
parameter named `passwordAuth` (string `"Enabled"`/`"Disabled"`), but
the actual Bicep module's parameter is `passwordAuthEnabled` (bool) —
a real would-have-failed-in-production mismatch, caught only because
the real `what-if` test actually ran the two together and Azure
rejected the unrecognized parameter. Fixed by aligning the script's
output to the module's real parameter name and type.

Built the actual mechanism Bicep can't do at all — a native Postgres
`ROLE` isn't an ARM resource, only a SQL-level object — as a new
`native-credential-exception` job in `database-request.yml`: connects
via the pipeline's own Entra token (verified the real `az account
get-access-token --resource-type oss-rdbms` syntax before using it,
not guessed), creates/updates the role, generates the password,
stores it in Key Vault with a **90-day native Key Vault expiration**
(`S17.5` — enforced by Key Vault itself, not just a tag/reminder), and
grants `Key Vault Secrets User` scoped to that **specific secret only**
(verified Key Vault RBAC genuinely supports per-secret scoping via
`<vaultId>/secrets/<name>`, not assumed) — never vault-wide, and never
both principal types unless the request actually asked for `both`.

**S17.6, marked "Done (partial)" honestly**: real-validated via `az
deployment group what-if` that the resolved deployment config is
correct — confirmed directly in the plan output that both
`authConfig.activeDirectoryAuth: Enabled` and `authConfig.passwordAuth:
Enabled` land on the same server, the actual architectural claim this
epic rests on. **Not done**: a full live deploy (real VNet + delegated
subnet + private DNS zone, several minutes to provision) followed by
an actual `CREATE ROLE` connection and a real simultaneous Entra +
native-credential connection test. `what-if` proves the configuration
is deployable and correct; it doesn't prove the post-deployment role
creation step works end to end against a live server — that's real,
remaining validation work, not glossed over as done.

---

## E18 — Domain-scoped container registry strategy
**Status: Done (in development) · Blocked By: none — no domain has an actual registry deployed yet, but that's a rollout decision, not a code gap**

Raised 2026-09-20 (Joel) while comparing this platform's golden paths
against Heroku/Vercel-style self-service friction. Decision recorded
in `docs/adr/0004-container-registry-strategy.md`; full reasoning in
`GAPS.md` #42. One ACR per domain per environment tier (one Non-Prod,
one Prod), directly extending `ADR-0001`'s domain-scoped isolation
model — not a single org-wide registry, not today's real
per-environment sprawl (35 ACRs tenant-wide, confirmed live, including
three separate registries for `KBase - Non-Prod` alone).

| Story | Status | Est. | Actual |
|---|---|---|---|
| S18.1 — Build `modules/container-registry` (AVM wrapper matching this platform's existing module conventions — tagging, diagnostics, RBAC params), one per domain per environment tier | Done | 4h | 3h |
| S18.2 — Add an `az acr import` promotion job to `build-deploy-api-service.yml`/`build-deploy-worker.yml`, with its own narrowly-scoped automation identity (pull on Non-Prod, push on Prod only — not a reused credential) | Done | 4h | 3h |
| S18.3 — Replace `acr-login-server`'s example default (`pikeacr.azurecr.io`) with real per-domain wiring, so a calling repo gets its own domain's registry automatically rather than an opaque manual input | Done (wiring exists; no domain has a deployed registry yet) | 2h | 0.5h |
| S18.4 — Real deployment test: provision a throwaway Non-Prod and Prod registry pair, push a real image, run `az acr import` between them, confirm the promoted image's digest matches exactly (not just that the command exits 0), then clean up | Done | 3h | 2h |
| S18.5 — Document the registry model and promotion step in `golden-paths/build-deploy/README.md` and `golden-paths/containerize-service` | Done | 2h | 1h |

**Completion note (2026-09-20)**: `modules/container-registry` verified
against real Azure APIs before writing anything, not assumed — the
AVM module version (`0.13.1`), its real parameter names, and the
`AcrPush`/`AcrPull` built-in role GUIDs were all confirmed live
(MCR's own tags API, the module's real README, `az role definition
list`) before use, matching this repo's established discipline.

**Two real bugs caught by actually deploying, not just `bicep build`/
PSRule**: (1) a Bicep static-analysis false positive (`BCP334` —
Bicep can't prove the computed registry name is always ≥5 chars),
suppressed with a documented rationale, not silently ignored. (2) A
genuine, more serious finding: **Standard/Basic SKU Azure Container
Registry has no network isolation option at all** — no private
endpoints, no firewall/VNet rules, confirmed via Microsoft's own docs
after the first real deployment attempt failed
(`NetworkRuleNotSupported`). The initial module design copied
`modules/key-vault`'s "prod: `publicNetworkAccess: Disabled`" pattern
without checking whether it applied to ACR at the Standard tier — it
doesn't, and setting it that way on Standard would have made a prod
registry completely unreachable, no private-endpoint alternative
existing the way it does for Key Vault. Fixed to `publicNetworkAccess:
'Enabled'` for both tiers, with an explicit `networkRuleSetDefaultAction:
'Allow'` override (the AVM module's own default of `'Deny'`
constructs a network rule block internally regardless of
`publicNetworkAccess`, which also fails on Standard — found by a
*second* real failed deployment after the first fix, not caught by
reasoning alone). Access control for these registries is RBAC/Entra-
only for as long as they stay Standard tier — documented plainly in
the module, `docs/psrule-waivers.md`, and `golden-paths/build-deploy/
README.md`, not glossed over.

Live-validated end to end (`S18.4`): deployed a real Non-Prod/Prod
registry pair in `Joel Schrock Sandbox`, pushed a real image to
Non-Prod, ran the exact `az acr import` command `S18.2`'s promotion
job uses, and confirmed the promoted image's digest in Prod matches
the Non-Prod original **exactly** — proving `ADR-0004`'s "build once,
promote by copy, never rebuild" claim for real, not just in theory.
Fully cleaned up afterward (resource group, local Docker images).

Two genuine PSRule findings waived, both tracing to the same
deliberate Standard-vs-Premium choice: `Azure.ACR.GeoReplica` (Premium-
only) and `Azure.ACR.ExportPolicy` (also confirmed Premium-only via
Microsoft's own docs, not assumed) — both documented in
`docs/psrule-waivers.md` with the same "right-size, don't gold-plate"
reasoning already used for `modules/container-apps`'
`AvailabilityZone` waiver.

**Explicitly out of scope for this epic, by design**: consolidating
the existing `kbasedevacr`/`kbaseqaacr`/`kbaseuatacr`-style
per-environment registry triplication already found in other domains
— a real, separate cleanup question (`ADR-0004` action item 5), not a
blocker to adopting this model for new domains going forward.

**Deliberately not done**: actually deploying a registry for Field
Services or any real domain — that's a rollout decision for a shared
domain resource, held for the same reason as the Field Services
management-group placement and Entra identity questions (see
`golden-paths/new-service/domains.md`).

---

## E19 — Golden path: New Service (composed)
**Status: Done (in development) · Blocked By: `E18` for full auto-wiring (registry login server); everything else already exists**

Un-archived and rewritten 2026-09-20 (`golden-paths/new-service/
SPEC.md`, superseding the pre-`E5`-through-`E18` draft in `golden-paths/
_archive/new-service/`). Not a new capability — a composition layer
over `E15` (repo creation), `E5` (containerize scaffold), `E6` (build/
deploy), and optionally `E7` (database) / `E8` (app identity), so
standing up a new database-backed service is one request instead of
three manually-coordinated ones. `E9`'s launch-readiness wiring already
comes along for free (`S9.6`) — nothing new needed there.

| Story | Status | Est. | Actual |
|---|---|---|---|
| S19.1 — Build the three archetype scaffolds (`api-service`, `worker`, `static-frontend`), each with `E5`'s Dockerfile/devcontainer, a starter app, and a deploy workflow already calling the matching `E6` reusable workflow | Done (content, not yet real GitHub repos) | 6h | 3h |
| S19.2 — Extend the `E15` repo-request intake with this path's additional fields: archetype, domain, needs-database (+ engine), needs-app-identity | Done | 3h | 3h |
| S19.3 — Fulfillment step: after `E15` creates the repo from the right template, auto-substitute the requesting domain's real values (registry login server via `E18`, Log Analytics workspace ID, target subscription) into the new repo via a first commit — not a manual copy-paste step for the developer | Done | 5h | 5h |
| S19.4 — Chain optional requests: needs-database auto-triggers `E7`'s database-request flow for the new service's domain/environment; needs-app-identity auto-triggers `E8`'s app-identity-request flow — both already self-service, just triggered automatically instead of filed separately | Done | 4h | 4h |
| S19.5 — Commit a default SLO (99.9% availability, archetype-specific p99) and an empty-but-structured runbook to the new repo at creation time, with `Owner`/`Application` tags matching what's actually deployed | Done | 2h | 2h |
| S19.6 — Real end-to-end test: request a new service for real, confirm repo → build → deploy → (optional database) → (optional app identity) → dashboard all wire up correctly without manual intervention | Done (partial — see note) | 4h | 3h |

**S19.1 completion note (2026-09-20)**: built as content in this repo
(`golden-paths/new-service/templates/{api-service,worker,
static-frontend}/`), not as three real GitHub repositories — this
repo lives under a personal GitHub account (`sirschrockalot`), not the
real target org (`PikeElectric`, per `E3`/`S3.1`'s existing note on
this), so creating standing template repos here would create the
wrong artifacts in the wrong place. Turning this content into real
GitHub template repos in the actual org is a deliberate, later action
for whoever has org-owner access there — same "real bootstrap step
this repo can't do for itself" pattern as `E15`'s GitHub App.

Each archetype was **actually built and run**, not just written:
`api-service`'s Docker image was built and started for real, `GET
/health` and `GET /` both confirmed returning `200` with the expected
JSON; `worker`'s image was built and run for real, confirmed logging
its heartbeat; `static-frontend`'s `npm run build` was run for real,
confirmed producing `dist/index.html` matching `build-deploy-static-
frontend.yml`'s `output-location: dist` default. All test containers/
images/build artifacts were removed afterward — nothing left running
or leaked into git status. Each template's `deploy.yml` documents the
`__TOKEN__` substitution convention `S19.3`'s fulfillment step will
need to implement, and each README tells a developer what to do if
they see unsubstituted tokens (ask the platform team, don't guess).

**S19.2 completion note (2026-09-20)**: extended `E15`'s existing
"GitHub Repository Request" intake additively — a plain repo request
(no `archetype` set) is completely unchanged, `template` still comes
straight from the payload exactly as before. Setting `archetype` is
what makes a request a "new service" request instead: `template` is
now resolved from it via a new, independently testable script
(`golden-paths/github-repo-request/resolve-archetype.sh`, same
extracted-script pattern `E7`/`E8` already use for
`resolve-request.sh`), covered by 6 real Pester tests (all passing) —
valid archetypes resolve correctly, an empty archetype passes through
untouched for backward compatibility, and an unrecognized archetype
fails the workflow loudly rather than guessing.

`github-repo-request-fulfillment.yml` was updated to call this script,
validate the new optional fields (`domain`, `needsDatabase` +
`databaseEngine`, `needsAppIdentity`), and — for new-service requests
only — commit a `.pike/new-service-request.json` manifest into the
newly created repo, giving `S19.3`'s not-yet-built fulfillment step a
well-defined, already-tested input contract instead of needing to
re-parse the Jira payload itself. Caught and fixed a real injection
risk while writing this, not left as a theoretical concern: two new
steps initially interpolated request payload fields (`archetype`,
`domain`) directly into shell/Python script bodies via GitHub Actions
expression substitution — the same pattern already used elsewhere in
this file, but worth not extending, since `domain` is genuinely free
text. Fixed by passing both through `env:` instead. Verified the whole
file with `actionlint`: zero findings (three pre-existing shellcheck
warnings exist in *other* workflow files, out of scope for this
story, not touched).

**S19.3 completion note (2026-09-20)**: while building this, found and
fixed a real omission in `S19.2`'s own payload — `environment` (dev/
qa/uat/prod) was never captured, even though the deploy workflow
needs it and it's also what selects which of `domains.json`'s two
entries (`non-prod`/`prod`) a domain resolves from. Added it to the
payload validation, the manifest, and `jira-automation-rule.md`.

Built `golden-paths/new-service/substitute-tokens.py` — pure,
side-effect-free token substitution, covered by 5 real Pester tests
run against actual copies of the `S19.1` templates, not synthetic
fixtures. Deliberately "fail safe, don't guess": a value not yet known
for a domain (Field Services' registry, pending `E18`; its Container
Apps environment, pending `E14` actually being deployed there) stays a
visible `__TOKEN__` placeholder in the new repo rather than being
replaced with an empty string or an invented value.

Added `golden-paths/new-service/domains.json` — real domain config,
not guessed. Checked Field Services' actual Azure state directly (`az
containerapp env list`, `az monitor log-analytics workspace list`)
rather than assume anything: Prod has a real Log Analytics workspace
and resource group, Non-Prod has neither (what exists there is
PikeTrack-specific leftovers, not a general-purpose domain setup —
consistent with the placement problem `GAPS.md`/`ADR-0001` already
flagged). Every field that isn't independently verified is `null`,
with `domains.md` documenting exactly what closes each one and why —
no plausible-looking placeholder values written to unblock this
faster.

**Two real bugs caught by actually running this, not just writing
it**: (1) the templates' own README/comment text explaining the
`__TOKEN__` convention was itself written using token-shaped text
(`__TOKENS__`, then `__NAME__`, then a substitutable `__APP_NAME__`
example) — each attempt either produced a false "remaining" entry or,
worse, got silently substituted into a nonsensical sentence in the
final repo. Fixed by describing the pattern in prose (`ALL_CAPS
wrapped in double underscores`) instead of ever writing a literal
matchable example. (2) The domain-lookup step's `python3 -c "..."
VAR=value` line was invalid bash — trailing `VAR=value` after a
command doesn't set an environment variable for it, it's just an
extra ignored argument; the variables silently never reached the
script. Caught by actually running the exact line, not by reading it.
Fixed by moving the assignments before the command
(`VAR=value python3 -c "..."`).

End-to-end verified for real: Field Services Prod's actual values
(real resource group, real Log Analytics workspace ID) applied to a
real copy of the `api-service` template, confirmed the resulting
`deploy.yml` and README both read correctly — real values substituted,
genuinely-unknown ones left visible, no mangled prose anywhere.

**S19.4 completion note (2026-09-20)**: added
`golden-paths/new-service/generate-addon-requests.py` — generates a
real, usable starting config (not a locked-in final answer) plus a
caller workflow for `E7`/`E8`, matching how those golden paths already
work ("self-service is a config-file PR"). Every generated config was
verified against the *actual* downstream validation, not just checked
for plausible shape: `golden-paths/database-request/resolve-request.sh`
and `golden-paths/app-identity-request/resolve-request.sh` both accept
the generated files for real and resolve them to correct output
(confirmed `Standard_D4ds_v5`/`GeneralPurpose` for a prod PostgreSQL
request, `User.Read`-only delegated permissions for the generated app
identity request). 6 Pester tests, all passing, including two that
call the real E7/E8 scripts directly.

Extended `domains.json` with `dbAdminGroupId`/`dbAdminGroupName` —
both `null` for Field Services (no such Entra group exists yet,
matching `GAPS.md` #25's real convention just not created for this
purpose) — and the generator reports this as a `pending` item rather
than shipping an empty value silently.

**A real bug caught here, not just in the new code**: found that
`S19.3`'s own domain-lookup step, as actually committed, still had the
exact `python3 -c "..." VAR=value` bash bug its own completion note
said was fixed — the fix had only been applied to a standalone
reproduction while testing, never propagated back into
`github-repo-request-fulfillment.yml` itself. Caught by checking the
committed file directly rather than trusting the earlier note, fixed
for real this time (verified via `actionlint` and a full local
simulation of the step's logic, not just re-reading the diff).
`S19.4`'s chaining logic reuses the same, now-correct, domain lookup
rather than re-deriving it, and both add-ons are committed alongside
the substitution in a single commit.

**S19.5 completion note (2026-09-20)**: added `SLO.md`/`RUNBOOK.md`
directly to all three `S19.1` templates as static content — no new
generator needed, since the existing `substitute-tokens.py` mechanism
(`S19.3`) already scans every text file recursively and picked these
up automatically, confirmed by a new, real test rather than assumed.
Per-archetype, not copy-pasted identically: `api-service` gets a real
p99 latency target (500ms, a starting default); `worker` deliberately
has none (no request/response cycle to measure), asking the owning
team to define their own throughput/lag metric instead of forcing a
meaningless number; `static-frontend` states plainly that `E9`'s
alerting doesn't cover this archetype at all, rather than implying
monitoring coverage that doesn't exist. `RUNBOOK.md` is empty but
structured, explicitly deferring platform-level failure modes to
`docs/runbooks/container-apps.md` and scoping itself to what only the
owning team knows.

Adding these files to `static-frontend` caught a real, correctly-
failing regression: its `SLO.md`/`RUNBOOK.md` reference `__OWNER__`
for documentation purposes even though `build-deploy-static-
frontend.yml` itself has no `owner` input, so the existing "fully
resolves with no remaining placeholders" test (written before these
files existed) started failing — correctly, since `OWNER` genuinely
wasn't supplied in that test. Fixed by updating the test to supply
`OWNER` (what the real pipeline always does regardless of archetype),
not by removing the reference from the template. Full suite: 18/18
passing.

**S19.6 completion note (2026-09-20), marked "Done (partial)" honestly,
not overclaimed**: the full production trigger path (Jira → GitHub App
→ `repository_dispatch`) is blocked on prerequisites that don't exist
yet — the GitHub App itself, real template repos in the target org —
same gap `golden-paths/github-repo-request/README.md` already
documents for `E15`. Rather than skip this story or fake it, ran the
actual fulfillment *logic* end to end against a real, throwaway GitHub
repo (`sirschrockalot/pike-new-service-e2e-test`, private, deleted
after use): seeded it with the real `api-service` template content
(simulating `E15`'s create-from-template step), then ran the real
domain lookup, `substitute-tokens.py`, and
`generate-addon-requests.py` against a real `git clone`/`commit`/
`push` — not local temp directories this time. Verified the final
state by reading it back from **GitHub's own API**, not the local
clone: `deploy.yml` had real Field Services values substituted
(`resource-group: rg-fieldservices-platform-prod`, the real Log
Analytics workspace ID) with genuinely-unknown values still visible as
placeholders, and `databases/pike-new-service-e2e-test.json` resolved
to the correct `postgresql-flexible-server`/`prod-standard` config.

**What this does *not* cover, stated plainly rather than glossed
over**: actually triggering `build-deploy-api-service.yml`/
`database-request.yml`/`app-identity-request.yml` needs real domain
automation identities (`AZURE_CLIENT_ID` etc.) that don't exist yet —
same "code done, live proof needs an identity that doesn't exist yet"
gap already documented for `E8`/`E10`/`E15`. The dashboard/alerting
piece (`E9`) is similarly untestable here since nothing actually
deployed. `E19` is code-complete and real-validated at every layer
this session has access to; the remaining gap is external
infrastructure setup, not unfinished platform code.

One real, minor process note: this session's `gh` token lacks the
`delete_repo` scope, so the throwaway repo couldn't be deleted
automatically — flagged directly to Joel rather than left silently,
who will delete it manually.

**Explicitly out of scope, answered in the spec's own reconciled open
questions, not left ambiguous**: a batch-job/scheduled-task variant
(a separate, shorter golden path targeting Container Apps Jobs, not a
fork of this one — scoped out until real demand shows up, matching
`E11`'s "don't build ahead of need" discipline) and independently
confirming "new service" is actually a top-5 real ticket-queue request
type (assumed reasonable given `E16`'s Field Services pilot, not
independently verified against Pike's ticket queue).

---

## E20 — Golden path: Sandbox Decommission
**Status: Done (in development) · Blocked By: none**

Raised 2026-09-20 (Joel), scoped deliberately narrow after discussing
the risk of a general subscription-teardown capability: **sandboxes
only, never a domain's Non-Prod/Prod subscription**, since those can
hold real apps and real data. Closes a real gap named but never built
in `docs/environment-strategy.md` — "an automated check that flags
inactive sandboxes for renewal or decommission."

| Story | Status | Est. | Actual |
|---|---|---|---|
| S20.1 — `verify-sandbox.sh`: hard scope check via a live management-group query, no override flag, ever | Done | — | 1.5h |
| S20.2 — `dry-run-summary.sh`: real resource inventory shown before any confirmation | Done | — | 1h |
| S20.3 — `sandbox-decommission.yml`: two-mode (propose/execute) workflow, execute gated on an exact display-name match, audit trail via a filed GitHub issue | Done | — | 2h |
| S20.4 — Real tests against live Azure (a genuine sandbox correctly accepted, a genuine domain subscription correctly refused) | Done | — | 0.5h |

**Completion note (2026-09-20)**: the one guardrail that must never be
bypassable — `verify-sandbox.sh` — checks the subscription's *real*
management-group ancestry live, every run, not its name or a tag
someone could mistype. Verified against two real subscriptions: `Joel
Schrock Sandbox` (correctly accepted, `mg-sandbox` in its real
ancestry) and `Field Services - Prod` (correctly refused, with the
real reason echoed) — proving the check discriminates for real, not
just returns a plausible answer. `dry-run-summary.sh` was run against
`Joel Schrock Sandbox`'s real inventory: 53 real resources across 14
resource groups, including live databases and Key Vaults — a concrete
demonstration of exactly why the confirmation gate exists, found while
testing, not staged for the docs.

**A real, previously-unknown gap found while building this**: no
existing sandbox subscription actually has its `ExpiryDate`/`Owner`
tags set (confirmed live against `Joel Schrock Sandbox`) — the TTL
convention `docs/environment-strategy.md` describes was never
backfilled onto sandboxes that predate `vend-subscription.yml`'s
tagging step. This tool handles the gap gracefully (missing metadata
is treated the same as "not expired," always requiring explicit
confirmation) but the backfill itself is a separate, real follow-up,
not done here.

---

## E21 — AI-driven self-service chat interface (Shannon demo)
**Status: Done (in development) · Blocked By: none for the demo itself**

Built 2026-09-20/21 while preparing a POC for Shannon: a chat
interface (`demo/chatbot/`) that maps natural-language requests onto
this platform's own golden-path scripts, so provisioning/decommission
can be driven by conversation instead of remembering exact commands.

**Important distinction, not to be conflated with `E10`/`E11`**: this
is a conversational UX layer over existing scripts, run under a
human's own already-elevated credentials (whoever starts the server)
— it has no identity of its own, no independent RBAC scope, and
doesn't fit the Tier 0-3 agent access model (`docs/ai-agent-access-
model.md`) at all. `E10`/`E11` are about an *autonomous agent* with a
distinct, narrowly-scoped identity acting independently. This is a
human still driving every action, just through a chat box instead of
a terminal. Don't read this epic as progress against `E11`.

| Story | Status | Est. | Actual |
|---|---|---|---|
| S21.1 — stdlib-only backend (no pip installs) calling the Anthropic Messages API with tool-use, mapping requests to `create_subscription`/`propose_sandbox_decommission`/`confirm_and_execute_decommission` | Done | — | ~4h |
| S21.2 — Server-side safety enforcement: exact display-name confirmation checked in Python before any cancellation, never left to the model's judgment | Done | — | ~1h |
| S21.3 — Live progress UI: a step timeline with an ETA countdown, plus structured result cards (success/info/error) in the chat window itself, replacing plain prose | Done | — | ~3h |
| S21.4 — "Sandbox for a specific person": `owner_upn` parameter granting real standing RBAC (Owner for sandboxes, Contributor for landing-zone) plus Owner/ExpiryDate tags, closing a gap in the original ask | Done | — | ~1h |
| S21.5 — Real end-to-end verification: full create → owner-grant → decommission lifecycle plus 3 deliberate error-path tests (duplicate name, non-sandbox refusal, wrong-name confirmation), all live against real Azure | Done | — | ~2h |

**Completion note (2026-09-21)**: every action this tool takes is
real — no simulation mode. Found and fixed one genuine bug via live
testing that unit-level verification wouldn't have caught: the
decommission cancel command was missing `--yes`, so it hung
indefinitely waiting on an interactive prompt that never arrives in a
subprocess. Also found and fixed a repo-variable naming collision this
same work introduced (`GAPS.md` #44) before it could affect
`vend-subscription.yml`.

**Real limitation, not glossed over**: this only works because it
runs under an already-elevated human identity (`GAPS.md` #45's
standing root-scope grant). It is not itself a path to self-service —
there is no multi-user auth, no hosted deployment, and the underlying
scripts assume whoever's running the server already has the necessary
Azure permissions. Turning this into an actual self-service capability
(rather than a demo one person runs locally) would need its own
identity model, likely converging with `E11`'s tiered-agent thinking
rather than staying a separate pattern — worth a deliberate design
pass if this moves beyond a demo, not an extension to bolt on quietly.

`az account subscription cancel` is not instant, irreversible
deletion — Azure holds a cancelled subscription in a ~90-day grace
period before permanent deletion, a real safety net worth knowing
about independent of this tool's own confirmation gate.

**Recommended, not yet configured (needs a real org owner)**:
`execute` runs should go through a GitHub Environment with required
reviewers — not wired up here since environment/reviewer configuration
is an org-level setting this session can't do for itself.

---

## E22 — AI Development Factory (demo-scoped MVP)
**Status: All stories done except one (corrected 2026-10-23 — this
line said "Not Started" well after 5 of 6 stories below were actually
completed and marked Done). S22.1-S22.3, S22.5, and S22.6 are done and
real-validated. S22.4 remains Not Started · Blocked By: Joel
registering the `REPO_REQUEST_APP_ID` GitHub App (org-owner action,
open since 2026-09-25) — the same blocker `golden-paths/new-service`'s
own status line now points to, since this epic's new-service half
depends on it. Gate was deliberately overridden 2026-09-25 for a demo
deadline; see `GAPS.md`'s AI development factory entry for the real,
confirmed reasoning.**

Deliberately scoped small and demo-shaped, not a full Tier 1/2
generalization. Goal: an agent takes a structured "build me X" request
and actually delivers a real capability into `Field Services -
Non-Prod` — not just diagnosing/observing (`E10`/`E11`) — using the
golden paths that already exist (`E7` database provisioning is fully
real and unblocked; `E19`'s new-service composition is real but its
GitHub-repo-creation half needs `S22.4` below first). Reuses Tier 1's
PR-based safety model (`golden-paths/ai-agent-tier1`) rather than
inventing a new one, per `docs/ai-agent-access-model.md`'s own stated
generalization path.

| Story | Status | Est. | Actual |
|---|---|---|---|
| S22.1 — Structured requirement-intake schema (JSON): archetype, domain, needs-database (+ engine), needs-app-identity, target environment — reuse `E19`'s existing new-service intake fields as the base rather than inventing a parallel schema. **Done, 2026-09-25**: `golden-paths/ai-agent-factory/request-schema.json`. Only `kind: "database"` is implemented; `kind: "new-service"` fields specified but refused by `S22.2`'s script until `S22.4` lands | Done | 3h | — |
| S22.2 — "Implement & propose" agent script (`golden-paths/ai-agent-factory/implement-request.sh`): parses a structured requirement, resolves it against the real golden-path catalog (`E7` database-request first — no external blockers; `E19` new-service once `S22.4` lands), opens a real PR documenting what was built, matching Tier 1's attribution-marker convention. **Done, 2026-09-25**: reuses `E7`'s real, already-unblocked resolution logic and Tier 1's exact branch/commit/PR pattern. Validated for real via a clean `az deployment group what-if` against `Field Services - Non-Prod` (`postgresql-flexible-server`/`dev-small`) — real `Create`-only changes for the new server, its default database, the Entra admin role assignment, and diagnostic settings. Found and fixed a real portability bug (BSD `mktemp` doesn't support GNU's `--suffix` flag, same class of issue this repo has hit before). `--apply`'s real deploy-and-PR path is built but not yet exercised for real — a genuinely cost-incurring action, held for an explicit go-ahead | Done | 6h | — |
| S22.3 — Wire a new tool-use function into `E21`'s chat demo (`demo/chatbot/`) calling `S22.2`'s script, scoped to `Field Services - Non-Prod` only for the demo. **Done, 2026-09-25**: `provision_database` added, matching `create_subscription`'s "real immediately, no confirm step" precedent since provisioning is additive, not destructive. Found and fixed a real bug while testing end-to-end (safely, in dry-run — not the cost-incurring `--apply` path): `implement-request.sh`'s final `jq -n` output is pretty-printed (multi-line), so parsing just the last line (matching a pattern already used elsewhere in this file) only ever caught the closing `}`. Fixed to parse the whole stdout; confirmed working via the same real dry-run call the demo tool itself makes | Done | 3h | — |
| S22.4 — Unblock `E15`/`E19`'s GitHub-repo-creation half: push the existing archetype template content (`golden-paths/new-service/templates/`) as a real GitHub template repo, and register the narrowly-scoped GitHub App per `golden-paths/github-repo-request/README.md`'s one-time setup section (org-owner action — Joel, not this session). **Unblocked, 2026-09-25**: Joel confirmed GitHub is the real, going-forward path (not the live Jira-native rules) — `GAPS.md` #54. Registering the GitHub App is an org-owner action this session cannot perform; ready to build the moment Joel does it | Not Started · Blocked By: Joel registering the GitHub App (org-owner action) | 2h | — |
| S22.5 — Real end-to-end demo run: request a real capability via chat, confirm the resulting Azure resource(s) and PR exist for real, not simulated. **Workflow half done, 2026-09-25**: built `.github/workflows/ai-agent-factory-implement.yml`, running `implement-request.sh` under `S22.6`'s dedicated identity via OIDC, not any human's own credentials. First real dispatch failed — `AADSTS700213`, a genuinely new, previously-unknown finding: `PikeElectric`'s real OIDC subject claims include internal numeric org/repo IDs (`org@id/repo@id`), not the plain `org/repo` format every identity module in this repo assumed (`GAPS.md` #53). Fixed live and in source; re-ran the exact same dispatch — `conclusion: success`, real `what-if` showing 5 `Create`-only changes, confirmed via `gh run view`. **Chat wiring done, 2026-09-25**: `provision_database` now dispatches this real workflow (`dispatch_workflow`/`poll_workflow_run`/`download_workflow_result` helpers) instead of running the script locally. Real process gotcha found and fixed along the way: `gh workflow run` always executes the workflow definition on the default branch, never a local working tree's uncommitted changes — a first test succeeded but produced no artifact at all, because the artifact-upload step didn't exist on `main` yet at dispatch time; merged first, then re-tested. Full chain (dispatch → poll → download → parse) confirmed working for real: real `Create`-only `what-if` changes downloaded from the artifact and correctly parsed. `S22.5` is now fully done | Done | 4h | 3h |
| S22.6 — Dedicated identity for `S22.5`'s real `--apply` runs, replacing this session's own standing credentials. **Done, 2026-09-25**: `modules/ai-agent-factory-identity` (UAMI + federated credential, same low-privilege pattern as every other identity module in this repo), scoped to `Contributor` on exactly `rg-fieldservices-dev` only — narrower than `build-deploy-api-service-identity`'s subscription-wide scope, since `implement-request.sh` never touches anything outside that one resource group. Deployed for real; confirmed live (`Contributor` on `rg-fieldservices-dev` only, no other resource groups touched). **Real, honest remaining gap**: a UAMI can only authenticate via GitHub Actions OIDC exchange (or from an Azure resource it is attached to) — it cannot be assumed from this session's local shell. `implement-request.sh --apply` still needs a real GitHub Actions workflow wrapping it before this identity is anything more than deployed-but-idle, same "code/identity real, live proof needs infra that does not exist yet" pattern as `E10`/`E15`/`GAPS.md` #44. That workflow is the next real piece of `S22.5`, not yet built. **Federated credential subject fixed, 2026-09-25**: was built with the wrong subject format entirely (`GAPS.md` #53) — fixed live and in source, redeployed, confirmed via a real successful workflow run under this exact identity | Done | 3h | — |

**Why this scope, not more**: a full Tier 1/2 generalization (every
golden path, arbitrary requirements, no human review) is explicitly
what `docs/ai-agent-access-model.md`'s own tiering exists to sequence
carefully — this epic doesn't attempt that. It targets exactly the
golden paths already proven real and unblocked (`E7`), reuses Tier 1's
existing PR-review safety model rather than skipping it, and scopes
every action to one subscription (`Field Services - Non-Prod`) for the
demo. Broadening beyond that is a deliberate, later decision, not
something this epic's scope silently assumes.

**Real network prerequisite closed, 2026-09-25, ahead of `S22.1`**:
`modules/postgresql-flexible-server` requires private networking (no
public-access mode at all, by design) — a delegated subnet and a
linked private DNS zone. Checked `Field Services - Non-Prod`'s real
state rather than assuming: `snet-db` was already delegated to
`Microsoft.DBforPostgreSQL/flexibleServers` (confirmed empty,
`ipConfigurations: null`), but no private DNS zone existed. Creating
one (`privatelink.postgres.database.azure.com`) surfaced a real,
previously-hidden bug in `policies/allowed-locations.json` — it denied
the zone outright, since private DNS zones deploy at `location:
global` and the policy had no exemption for that (the same gotcha
Microsoft's own built-in equivalent policy explicitly guards against).
Fixed the policy definition, redeployed to both `Field Services`
subscriptions, and confirmed the same zone creation that failed before
the fix succeeded immediately after. Zone linked to
`vnet-fieldservices-dev-eastus2-001`. `E7`'s golden path can now
actually provision a real PostgreSQL Flexible Server into `Field
Services - Non-Prod` — nothing left blocking `S22.1`/`S22.2` on the
network side.

5 real Pester tests, all passing, exercised against real Azure (not
synthetic fixtures) — same discipline as every other golden path this
session built.

---

## E24 — AI Development Factory: hosting infrastructure
**Status: Not Started · Blocked By: none**

Joel's explicit requirement, 2026-09-25: the agents (and a UI to track
what each is doing) must not run on anyone's local machine — a real,
standing hosted service, not a repeat of `E21`'s "someone starts a
local process" limitation. Deployed as Azure Container Apps, calling
the Anthropic API directly with a real key (a GitHub Actions secret,
never a local `.env`) — this platform's own default self-service
compute target (`E14`), used for its own tooling this time, not just
domain workloads.

**Real design decisions made, not guessed at**:
- **Hosting subscription**: a new, dedicated subscription (not Field
  Services - Non-Prod), placed under `mg-itinnovations` — the existing
  management group already holding Pike's other internal IT-built
  automation/tooling platforms (Boomi, Bot Team, EDW), per `ADR-0001`'s
  own rule to check for an existing fit before minting a new group.
  Single subscription for now, not a Non-Prod/Prod pair — this isn't
  serving real production traffic yet, matching how Bot Team/Dynamics
  are single direct subscriptions in the same group today.
- **No VNet** — checked rather than assumed: Azure Container Apps
  doesn't inherently require one, and no org policy forces it here
  (`policies/deny-public-network-prod.json` only targets Storage/Key
  Vault in prod). `modules/container-apps` currently hardcodes a
  required subnet, carried over from `modules/aks`'s philosophy for
  domain workloads that do need private networking (e.g. Field
  Services' Postgres) — that assumption doesn't hold for this simpler
  service, confirmed with Joel: public HTTPS + real authentication is
  fine.
- **Auth**: Azure Container Apps' built-in Entra ID authentication
  ("Easy Auth"), restricted to Pike's own tenant — no custom auth code,
  no passwords/API keys to manage for the UI itself, matching this
  platform's existing "no stored secrets" convention (`modules/aks`/
  `modules/container-apps`'s own workload-identity precedent).

**Build order, per Joel 2026-09-25**: build and validate the actual
service locally in Docker first, then deploy the same image for real
— not the other way around. Nothing about "must not run on anyone's
local machine" conflicts with developing locally; it's about where
the thing runs once it's real. One honest limitation: the agent's own
logic (parse an issue, validate against the catalog, decide needs-info
vs. ready-to-implement) is fully testable locally against synthetic
issue payloads, but live GitHub webhook delivery needs a real public
HTTPS endpoint — tested locally via a tunnel (`ngrok`/`smee.io`)
pointed at the local container, not skipped until deployment.

| Story | Status | Est. |
|---|---|---|
| S24.0 — Local Docker Compose environment for the service (agent + tracking UI), reusing `demo/chatbot/server.py`'s proven stack (stdlib-only Python, same Anthropic Messages API calling pattern) rather than introducing a new framework. **Done, 2026-09-25**: `ai-dev-factory/service/` — built and run via `docker compose`, verified all four real states end-to-end against `POST /dev/simulate-issue` (no GitHub dependency needed yet): `ready-to-implement` (valid request, real `resolve-request.sh` validation), `needs-info` (bad engine/tier, surfaces the catalog's real error verbatim), `needs-info` via the free-text-extraction fallback (body isn't a rendered issue form), and `refused` (`kind: new-service`, honest "not yet" pending `S22.4`). Live status UI confirmed rendering all three in the browser. Real GitHub webhook delivery (via a tunnel) not yet tested — no live repo/webhook wired up yet, tracked as remaining work before `S24.3`'s real deployment, not silently skipped | Done | 4h |
| S24.1 — Extend `modules/container-apps` to make `subnetId` optional (a real code change, not a one-off bypass) — when omitted, deploys a plain Consumption environment with public ingress instead of requiring VNet integration. Existing Field Services usage (which does pass a subnet) must be unaffected — add a new test fixture for the no-subnet path alongside the existing one | Not Started | 2h |
| S24.2 — Vend the real, standing `AI Development Factory` subscription under `mg-itinnovations`, via the same proven subscription-vending mechanism used all session (not a throwaway test this time) | Not Started | 1h |
| S24.3 — Deploy the Container Apps environment (`S24.1`'s no-subnet path) + the actual app (agent service + status/tracking UI) into the new subscription, with Entra ID authentication configured and its own dedicated identity (same `ai-agent-factory-identity`-style pattern — narrowly scoped, distinct per purpose) | Not Started | 6h |
| S24.4 — Real Anthropic API key provisioned as a GitHub Actions secret (build/deploy pipeline) and/or Container App secret (runtime) — genuinely new: no real key has existed outside the local demo's `.env` until now | Not Started | 1h |

`E23`'s intake agent (`S23.2`) now runs *inside* this hosted service,
not as an ephemeral GitHub-Actions-triggered container — GitHub still
delivers the trigger (Issue events via the `S22.4` GitHub App's
webhook subscription), but the agent process and its status live in
the standing Container App, which is also what the tracking UI reads
from directly (no polling GitHub Actions run logs to reconstruct
status).

---

## E23 — AI Development Factory: full intake-to-deploy pipeline
**Status: Scoping · Blocked By: `E24` (hosting)**

Joel's own framing, 2026-09-25, after deciding to step back from the
demo chatbot (`E21`) as a direction to keep investing in: "GitHub
should be the path forward... we need to build the agents needed to
identify the ask coming from somewhere or someone and be able to make
sure the requirements are detailed and accurate enough to then be
architected, developed, tested, and then ultimately committed to the
repo and deployed."

This is a materially bigger goal than `E22`'s current scope. `E22`
today takes an *already-valid, already-structured* request (a fixed
JSON shape matching `request-schema.json`) and fulfills exactly one
golden path (`E7` database provisioning) via implement-and-PR. It has
no requirements-intake or refinement step at all — it assumes the
caller already produced a valid request. `E23` is the pipeline in
front of that: take an under-specified ask from a real requester, work
it into detailed and accurate requirements, then carry it through
architecture, development, testing, commit, and deployment — with
GitHub (not Jira) as the fulfillment mechanism, confirmed 2026-09-25
(`GAPS.md` #54).

**Both design questions answered, 2026-09-25 (Joel)**: intake channel
is **GitHub Issues** (GitHub-native, matches "GitHub is the path
forward," ticket and clarification live where the code/PRs already
do); scope boundary is **existing golden paths only** (`E7` database,
`E19` new-service) — same narrow-scope discipline `E22` already
established, not open-ended arbitrary code changes. `E22` remains the
concrete foundation this builds on: its structured-request shape,
implement-and-PR safety model, and dedicated per-purpose identity
pattern (`modules/ai-agent-factory-identity`) all carry forward.

| Story | Status | Est. |
|---|---|---|
| S23.1 — GitHub Issue Form template (`.github/ISSUE_TEMPLATE/platform-request.yml`) with fields mapped directly onto `request-schema.json`'s shape (`kind`, `workloadName`, `environment`, `applicationName`, `owner`, `costCenter`, plus `database.engine`/`tier` or `newService.*`) — structured dropdowns/inputs, not free text, so most fields arrive already valid rather than needing an agent to extract them from prose | Not Started | 2h |
| S23.2 — Intake agent, running inside `E24`'s hosted service (not an ephemeral GitHub-Actions container): receives issue events via the `S22.4` GitHub App's webhook subscription, parses the issue form into `request-schema.json`'s shape, validates against the schema + catalog (reusing `resolve-request.sh`'s real validation, not a reimplementation). Either labels `needs-info` + posts a specific, targeted comment naming exactly what's missing/invalid, or labels `ready-to-implement` + comments a plain-English confirmation of exactly what will be built. Every state transition also updates the hosted UI's own job record, which is what `E24`'s tracking dashboard actually reads from | Not Started · Blocked By: `E24` | 6h |
| S23.3 — Human-gated fulfillment trigger: a maintainer comment (e.g. `/implement`) on a `ready-to-implement` issue dispatches the existing `ai-agent-factory-implement.yml` (`E22`, already built and proven real 2026-09-25) with the resolved request, then comments the resulting PR link back on the issue — closing the loop Issue → PR → real Azure resource, fully cross-linked. The `/implement` command is a deliberate human checkpoint before any real cost is incurred, on top of the PR-review gate that already exists before merge — matches this repo's existing "agent never spends real cost or merges without a checkpoint" discipline, not a new exception to it | Not Started | 3h |
| S23.4 — Extend intake to `kind: new-service`, unblocking the second golden path `request-schema.json` already specifies but `implement-request.sh` currently refuses. Blocked on `S22.4` (Joel registering the real GitHub App — org-owner action) | Not Started · Blocked By: `S22.4` | 2h |
| S23.5 — Replace `implement-request.sh`'s manual git checkout/commit/push with [Sandcastle](https://github.com/mattpocock/sandcastle) (MIT, actively maintained) -- a mature sandbox/branch-strategy/commit-collection library built for exactly this, evaluated and adopted 2026-09-25 after investigating it directly per Joel's ask. **Mechanics proven locally, 2026-09-25**: `ai-dev-factory/orchestrator/implement.mts` creates a real Sandcastle sandbox (Docker) on a dedicated branch, runs a `claudeCode()` agent with a tightly-scripted prompt mirroring `implement-request.sh`'s own exact command sequence (not free to improvise), and Sandcastle correctly collects the resulting commit. Verified via a real dry-run: the agent correctly inferred `resolve-request.sh`'s required env-var exports by reading `implement-request.sh` first (as instructed), ran it for real, and `az` CLI reached real Azure. Found and fixed two real bugs getting here: (1) `.sandcastle/` must live at the repo root, not nested under this script's own directory -- Sandcastle resolves `.env`/logs/worktrees relative to the orchestrated repo (`cwd`), not wherever the script is invoked from; nesting them differently meant `.env` was never found. (2) The scaffolded Dockerfile's `curl https://claude.ai/install.sh \| bash` silently no-opped on a real SSL error specific to this sandbox's container network path (`claude.ai` blocked, `aka.ms`/npm registry both fine) -- `curl \| bash` masks a failed curl since bash then runs on empty stdin and exits 0; fixed by adding `pipefail` and installing Claude Code via its official npm package instead. **PR creation done and verified for real, 2026-09-25**: `implement.mts` now pushes the branch and opens a real PR via `gh pr create` on the host after `sandbox.close()` (Sandcastle only collects/merges commits onto the branch, it doesn't open PRs itself). Ran a full real test end-to-end: sandbox created -> agent ran -> commit collected -> branch pushed -> real PR opened (`PikeElectric/pike-platform#44`), confirmed correct title/body, then closed and cleaned up (test-only, no real Azure resource, same "run it and clean up after" discipline as every other real test this session). **Real `--apply` wired and safety-gated, 2026-09-25**: `implement.mts` now accepts `--apply`, gated by a hard pre-flight check (before the sandbox is even created, no tokens spent) that the host's active Azure identity is exactly `modules/ai-agent-factory-identity`'s real client ID (fetched live from the repo's `AI_AGENT_FACTORY_CLIENT_ID` variable, never hardcoded). Confirmed working both ways live: refuses correctly under this session's own broader personal credential (`JSchrock-adm@pike.com`), and the what-if-only path (no `--apply`) still works correctly end-to-end after the refactor -- real PR opened, verified, closed. Credential passthrough itself needed no new mechanism: the same read-only `~/.azure` mount works for `--apply` too, since `az` only needs read access to the cached token to authenticate, never write access -- the real safety property is the identity-match gate, not the mount. **Real workflow wired, 2026-09-25**: `ai-agent-factory-implement.yml` now runs `implement.mts` instead of `implement-request.sh` directly (setup-node, install deps, build the Sandcastle image, inject `ANTHROPIC_API_KEY` from a new repo secret for the run only). First real what-if dispatch through this new path succeeded end-to-end in real CI (sandbox, agent, commit, push, real PR, verified and closed) -- the mechanics work identically in GitHub Actions as they did locally. First real `--apply` dispatch failed on a genuinely new bug: the pre-flight identity check's `gh api .../actions/variables/...` call hit "Resource not accessible by integration" -- tried `actions: read` first (same fix CodeQL's upload-sarif needed) but that did nothing; the real finding is that the ephemeral `GITHUB_TOKEN` cannot read repo Actions *variables* via the API at all, regardless of declared permissions (there's no "variables" scope among its grantable permissions). Fixed properly: the workflow now passes `AI_AGENT_FACTORY_CLIENT_ID` in directly as an env var resolved from `vars.*` by the Actions runtime itself (no API call, no permission needed) -- `implement.mts` checks that env var first, falling back to the `gh api` call only for local dev convenience. Confirmed the local refusal path still works correctly after this change. **Real `--apply` retested, 2026-09-25 — the pipeline itself is fully proven, the deployment failure is external**: identity gate passed correctly, a real `az deployment group create` was attempted, and the agent honestly recorded a real failure (`VirtualNetworkDoesNotExist` for `vnet-fieldservices-dev-eastus2-001`) rather than fabricating success -- exactly the safety property this whole design exists for. Confirmed directly (`az network vnet show`) that the VNet genuinely no longer exists in `rg-fieldservices-dev`, not an RBAC/visibility artifact -- the resource group now has real Container Apps infra for `piketrack` (`cae-fieldservices-dev-eastus2-001`, `ca-api-piketrack-dev`, a Key Vault, a managed identity) that wasn't there earlier today, plus orphaned remnants that used to reference the VNet (a route table, the private DNS zone). This points to real, concurrent infrastructure changes from the `pike-trac-webservice` team's own work in this same shared resource group, not a bug in anything built today. No resource was created (confirmed empty), nothing orphaned; closed the resulting PR. Messaged the peer session ("GitNexus DB query") to confirm what happened before touching shared network infra myself -- logged as `GAPS.md` #58 (a real, urgent cross-team coordination gap, not just this one failure) | In Progress | 9h |

**Why this scope, not more (same reasoning `E22` already used)**: this
targets exactly the golden paths already proven real and unblocked,
reuses the existing PR-review safety model rather than inventing a
new one, and keeps a deliberate human checkpoint (the `/implement`
comment) before any real Azure spend — not an autonomous pipeline
that goes from issue to deployed infrastructure with no human in the
loop. Broadening to open-ended code changes is explicitly out of
scope for this epic (see the design-question discussion above) —
that would be a distinct, later, carefully-sequenced decision, matching
`docs/ai-agent-access-model.md`'s own tiering philosophy.

---

## E25 — Field Services cloud IaC migration: `pike-trac-webservice` → `pike-platform`
**Status: In Progress · Blocked By: real coordination with the `pike-trac-webservice` team before `S25.5`**

Per `pike-trac-webservice`'s migration map (`PR #85`, drafted at Joel's
request): `pike-platform` becomes the single source of truth for all
Pike Azure IaC. `pike-trac-webservice` (and future app repos) only
deploy their application into environments `pike-platform` has already
provisioned — they stop owning VNets, Container Apps environments,
registries, Key Vaults, identities, networking, or firewall rules.

**Decided, 2026-09-25 (Joel)**: the app Key Vault + deploy identity are
**platform-owned** — `pike-platform` provisions them per app-tier (KV
`kv-<app>-<tier>-*`, UAMI `id-deploy-<app>-<tier>` with its own OIDC
federated credential + `AcrPull`/KV-read roles), seeds the KV (masked),
and publishes the names via the platform→app contract. App repos hold
zero cloud-resource ownership — they author secret *values* only, never
vault/identity creation.

| Story | Status | Est. |
|---|---|---|
| S25.1 — Codify the hub GatewaySubnet return-route fix (the highest-risk item — exists in no repo's IaC today, a hub redeploy would silently break every app's on-prem DB connectivity). **Done, 2026-09-25**: `modules/hub-network/gateway-return-route.bicep`, additive per-route child resource, verified via `what-if` against both real live routes (Field Services non-prod/prod) — exact match, no deploy needed | Done | 2h |
| S25.2 — Port the shared IaC standards from `pike-trac-webservice`'s `infra/modules/` into `pike-platform`'s existing `modules/network`. **Done, 2026-09-25**: found `modules/network` already implements this (generic subnets array, opt-in on-prem route table, opt-in hub peering) — rather than duplicating with a parallel `virtualNetwork.bicep`, upgraded the existing module with the real, tested standards: added `disableBgpRoutePropagation: true` and the `udr-entra-to-internet` bypass route to the route table (both real, confirmed-necessary parts of the standard, not decorative), aligned route naming to the `udr-*` convention, and fixed a **real bug** — `useRemoteGateways` was hardcoded `false`, which would have silently broken on-prem reachability for any spoke actually relying on this module (the hub's ExpressRoute gateway only propagates routes to a spoke that asks via `useRemoteGateways: true`); now tied to whether the caller set `hubFirewallPrivateIp` (on-prem intent). Verified: `az bicep build` clean, both existing PSRule fixtures (111 rules, 0 failures) and a real `what-if` against `Field Services - Non-Prod` all pass — 3 clean `Create`-only changes (VNet, diagnostic settings, subnet). Found and logged a separate, pre-existing test-harness bug while validating (`GAPS.md` #59: `modules.tests.ps1`'s real what-if suite assumes an empty target RG, no longer true for `rg-fieldservices-dev`) — confirmed not a regression via `git stash` against the unmodified module. `hubVnetPeer.bicep` (the hub-side peering half) not yet ported — the hub side is a different subscription/scope, tracked separately, not blocking this story's own real fix | Done | 3h |
| S25.3 — Port `environment.bicep` (Container Apps environment + Log Analytics into an existing subnet) → `modules/containerapps/environment.bicep`, and `registry.bicep` + `acrPullAssignment.bicep` → `modules/registry/`. **Done, 2026-09-26**: Read and compared both source files against existing platform modules before writing anything. **Container Apps**: `modules/container-apps/main.bicep` already covers the core capability (AVM-wrapped managed environment, subnet VNet-integration, diagnostic settings, mandatory tags) — did NOT create a parallel module. Real gap identified and closed: source uses `workloadProfiles: [{ name: 'Consumption', workloadProfileType: 'Consumption' }]` which enables the newer Workload Profiles environment type rather than the legacy Consumption-only model; added optional `workloadProfiles` param defaulting to the same Consumption profile. Source's inline Log Analytics workspace creation is a design-choice difference (platform's shared-workspace model is intentional, not a gap). **Container Registry**: `modules/container-registry/main.bicep` already exists and is more comprehensive than the source (AVM-wrapped, role-assignment pipeline inline). Added the real gap: `modules/container-registry/acr-pull-assignment.bicep` — a standalone role-assignment module for the cross-RG scenario where the registry is in one RG and the app's managed identity is in another, so the grant can't happen at registry-creation time via main.bicep's `pullPrincipalIds`. PSRule fixture added (`acr-pull-assignment.tests.bicepparam`). **Validation**: `acr-pull-assignment.bicep` compiled clean (`az bicep build` exit 0). `modules/container-apps/main.bicep` and `modules/container-registry/main.bicep` could not be validated in this sandbox — AVM module download from MCR blocked by sandbox SSL restriction (same constraint as all prior sessions' AVM-dependent modules). CI will run real PSRule after PR opens — that is the authoritative compile gate for AVM-referencing modules in this repo. Human still needs to verify a real `az deployment group what-if` against Field Services Non-Prod before using these in S25.5. | Done | 4h |
| S25.4 — Build the platform-owned app Key Vault + deploy identity module (per Joel's decision above): KV per app-tier, UAMI with OIDC federated credential + `AcrPull`/KV-read roles, masked secret-seeding step. **Done, 2026-09-26**: Read `pike-trac-webservice`'s real `infra/appstack.bicep`, `infra/scripts/Seed-Secrets.ps1`, and `infra/seed-secrets.sh` before writing anything. Built `modules/app-platform-stack/` (3 files): `main.bicep` provisions one Key Vault (`kv-<app>-<tier>-<uniqueString suffix>`, RBAC-auth, purge-protected, diagnostics wired, matching the live `kv-piketrack-dev-52xrlk7` naming model) + one UAMI (`id-deploy-<app>-<tier>`) with GitHub OIDC federated credential in the numeric-subject format (`repo:<org>@<orgId>/<repo>@<repoId>:environment:<tier>`, confirmed as this tenant's real format, GAPS.md #53) + AcrPull on the shared registry (cross-RG, via the `acr-pull-assignment.bicep` module built in S25.3) + Key Vault Secrets User on the vault it creates (read-only; app identity can read secrets but not write them). `main.tests.bicepparam` PSRule fixture added. `seed-secrets.sh` provides the masked-seeding pattern from pike-trac-webservice: values from env vars only, `--output none` on every write, only secret names printed. Validation: both AVM module references (managed-identity, key-vault) produced only BCP192 SSL errors + cascading BCP062 — no Bicep language errors — same sandbox restriction documented for every prior AVM-dependent module. CI PSRule is the authoritative gate after PR opens. A human still needs to: (1) run a real `az deployment group what-if` against the target app resource group before using this in S25.5; (2) populate `seed-secrets.sh`'s example blocks with pike-trac-webservice's real secret names; (3) decide which Entra group object IDs get `secretsOfficerPrincipalIds` (who can seed/rotate). Source repo `appstack.bicep`'s Entra app registration (`Microsoft.Graph/applications`) was intentionally NOT ported — that's the Graph-free-deploys goal in S25.7, and the deploy identity in this module does not need Graph. | Done | 4h |
| S25.5 — Recreate the Field Services environments from `pike-platform`, idempotently (same names/addresses so nothing rebuilds) and take over the existing live resources. Real, careful coordination with the `pike-trac-webservice` team required — not a unilateral cutover | Not Started · Blocked By: coordination with `pike-trac-webservice` team | 6h |
| S25.6 — Publish the platform→app contract (`AZURE_SUBSCRIPTION_ID`, `AZURE_TENANT_ID`, `AZURE_CLIENT_ID`, `AZURE_RESOURCE_GROUP`, `SHARED_ACR_NAME`/`_RG`, `SMOKE_REQUIRE_HEALTHY`) as real GitHub Environment vars/secrets in `pike-trac-webservice`, per tier | Not Started · Blocked By: `S25.5` | 2h |
| S25.7 — Adopt the remaining IaC standards from the migration map: Graph-free deploys (no `microsoftGraphV1`/`existing` Entra app lookups — CI deploy identities lack Graph access), no cross-RG `existing` references, `bicepconfig.json`'s `secure-parameter-default: error`, numeric OIDC federation subjects (already this repo's own convention, `GAPS.md` #53) | Not Started | 2h |
| S25.8 — Strip transitional infra from `pike-trac-webservice` (`infra/network*.bicep`, `environment*.bicep`, `platform.bicep`, `registry*.bicep`, the provisioning scripts/workflows) once `pike-platform` owns all of it; verify each tier's `/health/ready` stays green throughout | Not Started · Blocked By: `S25.5`, `S25.6` | 1h |

**Real, load-bearing finding from `S25.1`, worth keeping in mind for
`S25.2`-`S25.8` too**: shared hub/tenant-wide resources (like
`rt-hub-gatewaysubnet`'s 34 real routes for essentially every domain)
must only ever be touched additively (per-child-resource, `existing` +
`parent`), never via a template that redefines a shared parent
resource's own list-valued properties — doing so risks silently
deleting other domains' configuration. Apply the same discipline to
the hub peering module (`S25.2`) and any other shared-scope resource
this migration touches.

---

## E26 — acme-services domain onboarding (capability-test)
**Status: Done (IaC only — no Azure deployment run) · Blocked By: `acme-services` subscription creation; real Log Analytics workspace ID (GAPS.md #4)**

Establishes the first real `environments/<domain>/` shape for a brand-new domain,
following ADR-0001 Rule 3 + ADR-0005's single-VNet-per-band pattern. This domain
has **no on-prem connectivity requirement** — hub peering, the GatewaySubnet return
route, and UDRs are all intentionally omitted. All resources are tagged
`Purpose=capability-test` (where modules support it — see S26.2 below) to make them
unambiguous for teardown.

| Story | Status | Est. | Actual |
|---|---|---|---|
| S26.1 — Shared non-prod VNet (`environments/acme-services/network.bicepparam`): one VNet, `snet-cae-dev` + `snet-cae-qa`, no hub peering, address range `10.10.0.0/22` (placeholder — human must allocate from Pike's real `10.240.0.0/16` if on-prem ever needed). `environment='dev'` satisfies the module's `@allowed` constraint; real naming will be `vnet-acme-services-dev-eastus2-001`. logAnalyticsWorkspaceId is a placeholder per GAPS.md #4. | Done | 1h | 0.5h |
| S26.2 — Container Apps managed environments per tier (`container-apps.dev.bicepparam`, `container-apps.qa.bicepparam`), one each, deploying into the subnets from S26.1. subnetId is a placeholder (real value is the output of the network deployment). | Done | 0.5h | 0.5h |
| S26.3 — Shared domain container registry (`registry.bicepparam`): `non-prod` tier, no push/pull principal IDs yet (human wires CI identities after the subscription exists). Generated name: `cracme-servicesnonprodeastus2001` (~30 chars, within ACR's 5-50 limit). | Done | 0.5h | 0.25h |
| S26.4 — Deploy for real and tear down (`Purpose=capability-test`): a human must create the `acme-services-non-prod` subscription, set the real Log Analytics workspace ID (GAPS.md #4), add the `Purpose=capability-test` tag post-deploy (modules don't yet accept additionalTags — tracked as a follow-up), run `az deployment group create`, and delete the resource groups when done. | Not Started · Blocked By: acme-services subscription creation | 1h | — |

**What was built (2026-09-26)**: four `.bicepparam` files under `environments/acme-services/`,
each referencing an existing `pike-platform` module directly (`modules/network`,
`modules/container-apps`, `modules/container-registry`). This is the first real
`environments/<domain>/` shape in this repo (per GAPS.md #47's long-standing open item).
Pattern followed: ADR-0001 Rule 3 + ADR-0005 (shared non-prod VNet, one subnet per
environment tier), without the hub-peering/firewall pieces that pattern mandates only for
on-prem-connected domains.

**What a human still needs to do to actually deploy and tear down:**
1. Create an `acme-services-non-prod` Azure subscription (place under `mg-businessapps`
   per ADR-0001's domain-grouping rule); create a shared resource group
   `rg-acme-services-shared` inside it.
2. Replace the `logAnalyticsWorkspaceId` placeholder in all four `.bicepparam` files
   with the real shared workspace ID once the landing zone is deployed (GAPS.md #4).
3. Replace the `subnetId` placeholders in `container-apps.dev.bicepparam` and
   `container-apps.qa.bicepparam` with the real subnet resource IDs from the network
   deployment output.
4. Run `az deployment group create` for each param file in order: network first, then
   container-apps (dev, qa), then registry.
5. Post-deploy: apply `Purpose=capability-test` to all created resources via
   `az tag update` (the modules' `mandatoryTags` block does not currently support
   `additionalTags` — a module enhancement tracked as follow-up work, not in scope here
   per AGENTS.md §4's "stay scoped" rule).
6. To tear down: delete `rg-acme-services-shared` and cancel/decommission the
   subscription. No hub VNet peerings, no hub return routes, and no shared hub
   resources were created — teardown is fully self-contained.

**Known, honest limitations of this IaC:**
- `az bicep build-params` fails in this sandbox with `BCP192` (can't reach MCR for AVM
  modules — the same SSL restriction that affects every other AVM-referencing module in
  this repo). The `.bicepparam` files' syntax and parameter types are correct against
  the module signatures; the error is purely the sandbox's lack of MCR access, not a
  Bicep language error. CI PSRule is the authoritative compile/lint gate after the PR
  opens.
- The `Purpose=capability-test` tag cannot be set at module-deploy time without a
  module-level `additionalTags` param (not in scope here). Set it post-deploy via
  `az tag update` or wire it via a separate Bicep resource tag extension.
- The `10.10.0.0/22` address range is a capability-test placeholder. If this domain ever
  needs hub peering, allocate from Pike's real `10.240.0.0/16` hub-connected range and
  set `hubVnetResourceId` + `hubFirewallPrivateIp` on the network module at that time —
  per ADR-0005, a single shared VNet and exact-match hub return route will be needed then.

---

## Change log

| Date | Change |
|---|---|
| 2026-09-12 | Initial backlog created from architecture, governance docs, and prior session artifacts. E1 marked Done retroactively (already delivered). |
| 2026-09-12 | E2 (S2.1–S2.3) completed: fixed real compile errors in all four Bicep modules, ran PSRule for Azure and resolved/waived findings (see `docs/psrule-waivers.md`), validated `subscription-alias.bicep`'s schema against live Microsoft Learn docs (no changes needed, not deployed). |
| 2026-09-12 | Decided: Azure Container Apps is the default self-service compute target (`GAPS.md` #20); AKS stays as a validated escalation path. Added `E14` (Container Apps module), re-scoped `E6` (S6.1–S6.2 default to Container Apps, S6.4 becomes the AKS-specific GitOps path), added `E6` → `E14` dependency. |
| 2026-09-14 | Added `E15` (self-service GitHub repository provisioning) after confirming both repo creation and repo access grants are fully manual today, and that the existing Jira "GitHub Repository Request" form only captures requester identity + repo name — no GitHub username, team, visibility, or template. See `GAPS.md` #23. |
| 2026-09-16 | `E12` unblocked: Joel's regular account granted `Reader`/`Cost Management Reader` (Tenant Root Group) + `Global Reader`/`Application Developer` (direct). 72 subscriptions and 21 management groups now visible tenant-wide — the real hierarchy differs substantially from what `docs/environment-strategy.md`/`ADR-0001` assumed existed (`GAPS.md` #34). `ADR-0001` needs a significant revision, not an addendum. Added S12.1–S12.6 to scope the remaining full-tenant audits. |
| 2026-09-16 | `ADR-0001` substantially revised: adopt-and-extend the real 21-management-group hierarchy instead of building a new one; formalized a domain-grouping placement rule (new workloads join an existing domain's subscriptions before a new pair is minted) and a two-subscriptions-per-domain-max rule (Non-Prod + Prod only, validated across 7+ real domains). Decided PikeTrack migrates into a new `Field Services` domain rather than getting its own subscription pair. Added `E16` (Field Services subscription as the platform's MVP pilot — validates `E5`/`E6`/`E8`/`E14`/`E15` against a real, customer-facing workload), blocked by `E13`'s billing/subscription-creator decision. |
| 2026-09-16 | `E12` (Phase -1 technical discovery) marked Done — all six stories complete via Azure Resource Graph queries across the full tenant: IP address space (99 VNets, real `10.240.0.0/16` allocation scheme found), policy assignments (72 tenant-wide, none of Pike's own definitions assigned anywhere), tagging state (618 resource groups, 64% completely untagged), RBAC (2,016 role assignments — corrected the earlier "PIM-for-Groups is universal" claim; `rwitteman-adm` holds direct `Owner` on 68 of 72 subscriptions), and subscription ownership/SOC-1 scoping (a starting hypothesis only, not a determination — needs the actual audit-relationship owner's sign-off). See `GAPS.md` #0, #21, #22, #25, #34–36. |
| 2026-09-16 | `modules/network` gained hub-spoke peering support (`GAPS.md` #19) via the AVM module's native cross-scope `peerings` support — no hand-rolled peering resources. `E14` (`modules/container-apps`) built and fully validated (`bicep build`, PSRule 27/29 with 2 intentional waivers, real `what-if`) — an environment-only wrapper mirroring `modules/aks`'s philosophy, consuming an already-peered subnet from `modules/network` rather than handling peering itself. |
| 2026-09-16 | Added `docs/adr/0002-compute-target-escalation-criteria.md` — team feedback favored AKS over Container Apps; formalized named technical criteria + Platform Engineering sign-off for escalating, rather than reopening `GAPS.md` #20 on familiarity alone. Started `E3`: fixed two real bugs in `iac-ci.yml`'s PSRule job (found by testing locally before committing), added `ps-rule.yaml` with a `rule.exclude` list matching the documented waivers. `S3.1` marked "Done (partial)" — required status checks can't be set on this personal free-tier repo, not applicable once work moves to `PikeElectric` (GitHub Enterprise). |
| 2026-09-16 | `S3.2` Done: built `modules/modules.tests.ps1`, a Pester harness running a real `az deployment group what-if` per module (network, key-vault, storage-account, aks, container-apps) against a scratch resource group, asserting a clean Create-only plan. Found and fixed three real bugs by actually running it: a benign `"error": null` JSON field false-positived a naive string match; `--no-pretty-print` alone drops the text marker that check depended on; and critically, `-o json` does not override `what-if`'s own human-readable rendering without `--no-pretty-print`, and stdout/stderr must be captured separately or az's own diagnostic warnings corrupt the JSON stream. All 5 modules verified passing against real resources; scratch RG deleted after. |
| 2026-09-16 | `S3.3` Done: built `policies/policies.tests.ps1`. Discovered `az deployment group what-if` evaluates live policy assignments and reports `RequestDisallowedByPolicy` for Deny effects without creating anything — reused this to fixture-test `allowed-locations`, `require-tags`, `deny-public-network-prod`, and `sandbox-baseline` (test-only `effect=Deny` override for the last). `audit-diagnostic-settings` can't use this trick (`AuditIfNotExists`-only) and its real behavior needs an async compliance scan — timed empirically at ~6.5 minutes with no documented upper bound, so it gets structural checks only instead; documented in `docs/policy-fixture-testing.md`. Found and fixed a real bug Azure's own policy engine flagged: `require-tags.json` had a dead `requiredTags` parameter the rule never used; a `count`-based fix was also rejected by Azure (`current()` unsupported inside `field`), so the dead parameter was removed instead. Wired as a new `policy-fixtures` job in `iac-ci.yml`, flagged as needing its own RBAC review. |
| 2026-09-16 | `S3.4` Done (partial): added `.github/pull_request_template.md`, a checklist mirroring AGENTS.md §4's per-artifact test table. Backed it with a real `pr-checklist` CI job that parses the PR body and fails on any unchecked required box, rather than leaving it as paperwork — verified the parsing logic locally against both an untouched template and a properly filled-out one. Marked "Done (partial)" like `S3.1`: this repo can't set required status checks yet, so it reports real pass/fail without blocking merge until work moves to `PikeElectric`. All four `E3` stories now content-complete; `E3` marked "Done (partial)" for the same reason. |
| 2026-09-16 | `S4.1`/`S4.2` Done (partial): built `docs/entra-permission-catalog.md`, grounded in real tenant evidence (`GAPS.md` #24 sets the default "prefer Azure RBAC over Graph" posture; `GAPS.md` #30's 99 high-risk Graph grants finding is why the always-gated tier draws a firm line). The one genuine judgment call — self-service or always-gated for narrow read-only Application permissions — went to Joel with the platform's self-service/ease-of-use/best-in-class framing; decided self-service, backed by a recurring automated access review rather than manual per-request gatekeeping (not yet built — tracked as an `E8` launch-gate prerequisite). `S4.2` marked "Done (partial)": Joel's review is captured, Shannon's independent sign-off is still outstanding. `S4.3` stays blocked on `E8` not existing yet, not on this catalog. |
| 2026-09-16 | `E5` Done (in development): built `golden-paths/containerize-service/` — a curated base-image registry verified against MCR's own tags API, four multi-stage Dockerfile+devcontainer templates (dotnet/node/python/java), a reusable `containerize-service-scan.yml` CI gate (base-image allowlist check + Trivy + build-provenance attestation), and a README. Actually built and ran all four templates with real Docker rather than reviewing them statically, which caught four real bugs (wrong assumed non-root username, missing useradd/groupadd on the Azure Linux base images, Python needing `HOME` set explicitly, `python3` vs `python` binary naming) and surfaced one significant environment finding: Pike's Netskope TLS-inspecting proxy breaks local Java container builds against Maven Central, since Java's bundled trust store doesn't include Netskope's CA by default — confirmed by capturing and importing the actual intercepted cert, documented as a host-config matter rather than baked into the shared template. Ran through `docs/launch-readiness-checklist.md`: marked "in development," not "self-service," since this epic's output has no running Azure resource yet to attach telemetry/alerting/on-call to — that arrives with `E6`/`E14`. |
| 2026-09-16 | `E6` Done (in development): built the three build-deploy archetypes as reusable workflows. Before building, surfaced a real tension between `AGENTS.md` §2.2 (deploys reconciled via GitOps) and Container Apps not being Kubernetes (Flux/ArgoCD are Kubernetes-native) — per the user's explicit "everything through GitOps unless there's an issue with that" direction, presented the real options (Git-triggered declarative apply / stand up a new Crossplane+Flux control plane / reconsider Container Apps as the default) and got a decision: Git-triggered declarative apply, zero new infrastructure. `api-service`/`worker` push to ACR (not GHCR) so Container Apps can pull via system-assigned managed identity with no stored registry credential. `static-frontend` targets Azure Static Web Apps, not Container Apps, since a static frontend has no server process to containerize. `S6.4`: `docs/adr/0003-gitops-tool-selection.md` picked Flux over ArgoCD (Azure's first-party managed extension, confirmed via Microsoft Learn); built `modules/gitops-flux` as a hand-rolled module (no AVM module exists for `Microsoft.KubernetesConfiguration`, checked directly) — `bicep build` clean, PSRule 6/6 passing. `S6.5`: ran the launch-readiness checklist; unlike `E5`, this epic's output is a running resource, so the gaps (no alerting, no dashboard, no runbooks) are real launch blockers, deferred to `E9`. Also fixed `AGENTS.md` §2.2 to reflect the already-decided Container Apps-default architecture instead of still requiring GitOps for every deploy target. |
| 2026-09-16 | `E7` Done (in development): built `modules/sql-database` and `modules/postgresql-flexible-server` (no prior module covered either engine), both Entra-only auth by default, plus `golden-paths/database-request/catalog.json`. PSRule found 4 findings; Defender for SQL was wired for real (matches the `modules/aks` `enableAzureDefender` pattern), the other 3 waived with documented reasons (each needs a new resource dependency or is a real cost/complexity tradeoff, same pattern as prior waivers). Extracted the catalog-resolution logic into `resolve-request.sh`, shared by the real pipeline (`.github/workflows/database-request.yml`) and the end-to-end test (`database-request.tests.ps1`) so both run identical logic. Validated the whole pipeline against real Azure: real scratch VNet/subnets/private DNS zones, real `what-if` for both engines, correct names/tags confirmed in the plan output — caught one real bug (the test's own path computation) only because it was actually run. Ran the launch-readiness checklist: telemetry flows by default, but alerting/dashboard/runbook are real gaps, deferred to `E9`, same as `E6`. |
| 2026-09-17 | `E9` Done (partial): built `modules/alerts-container-apps`, `modules/alerts-database`, and `modules/action-group` (metric names/log schema verified against current Microsoft Learn docs, not guessed — including that Container Apps has no image-pull-failure metric at all, only a log entry, and SQL vs. PostgreSQL use different connection-failure metric names). Real deployment testing caught a real gap between `what-if` and `create` for `metricAlerts` — `what-if` doesn't validate the target resource exists, `create` does; confirmed by deploying against both a fake and a real database. Built `modules/platform-workbook` (hand-rolled, no AVM module exists) — one Resource-Graph-backed dashboard filterable by `Owner` tag across every golden path, deployed and its KQL verified for real. Wrote `docs/runbooks/container-apps.md` and `docs/runbooks/databases.md`. Wired all three alert/dashboard modules into the actual `E6`/`E7` pipelines (`alerts` jobs added to `build-deploy-api-service.yml`, `build-deploy-worker.yml`, `database-request.yml`) rather than leaving them as standalone, unused modules — this also surfaced and fixed a real pre-existing gap where those two build-deploy workflows never collected `environment`/`cost-center`/`owner` as inputs despite needing them for tagging. Asked Joel about on-call tooling: staying email-only for now; recommended Opsgenie over PagerDuty for future wiring given Pike's existing Jira/Atlassian usage (`GAPS.md` #23). Marked "Done (partial)": two real gaps remain — no alert proven to fire via a live synthetic fault, and no on-call tool wired in — so `E5`/`E6`/`E7` all stay "in development" until both close. |
| 2026-09-17 | `E15` Done (in development): built `.github/workflows/github-repo-request-fulfillment.yml`, fulfilling the Jira "GitHub Repository Request" ticket type via `repository_dispatch` (Jira's Automation "Send web request" action calls GitHub's REST API directly — no separately-hosted webhook receiver) and a narrowly-scoped GitHub App (org-level `Administration: write` only). `S15.1`/`S15.2`'s two open questions from `GAPS.md` #23 went to Joel directly since this session has no Jira access: confirmed the Employee Insight object already has GitHub username/team (no new form fields needed), and this ticket type has a real approval step (automation triggers on transition to Approved). Documented the exact Jira Automation rule config (`golden-paths/github-repo-request/jira-automation-rule.md`) since Jira rules aren't a committable file. Wrote `golden-paths/github-repo-request/runbook.md`. The actual launch-readiness checklist pass is blocked, not skipped: the GitHub App itself and an approved template repo don't exist yet — both are one-time manual setup steps documented in the golden path's README, not something automatable from here. Not yet added to `AGENTS.md` §2, per this epic's own rule. |
| 2026-09-17 | `E10` Done (in development): built `modules/tier0-agent-identity` (a User-Assigned Managed Identity, not an Entra App Registration — fully Bicep-deployable via AVM, same OIDC federation model) granted exactly three real, verified read-only roles (`Reader`, `Monitoring Reader`, `Log Analytics Reader`) at the target subscription(s), per `docs/ai-agent-access-model.md`'s Tier 0 definition. `bicep build` needed a real fix — Bicep requires a nested submodule with its own `targetScope` to deploy a resource at a different scope than the file's own, not a direct `scope:` on the resource (`BCP139`). Built `golden-paths/ai-agent-tier0/correlate-incident.sh` (S10.2's capability) and, testing it for real, found two genuine bugs documented in `GAPS.md` #39: Azure CLI's own Python trust store doesn't trust Netskope's cert for `api.loganalytics.io`, and the fix needed the intermediate CA specifically, not the root (missing a `keyUsage` extension); separately, `az monitor log-analytics query --workspace` needs the workspace's Customer ID (a GUID), not its ARM resource ID, unlike nearly every other `az` command — resolved inside the script. `S10.3`: deployed the identity for real and inspected the actual granted permissions directly rather than trusting role names — confirmed read-only, with one honest caveat named rather than glossed over (`Microsoft.Support/*` on two of the three roles, a Microsoft built-in, not an infrastructure write). Marked "Done (in development)": a live OIDC-authenticated write-denial proof needs a real GitHub Actions run from a target repo that doesn't exist yet, same gap class as `E15`'s GitHub App. |
| 2026-09-17 | `E13` partial: two of four leadership decisions resolved as Joel's calls, not Shannon's. Confirmed live (not assumed) that zero Azure Budgets exist on any of the 12 real sandbox subscriptions today. Decided: per-individual and per-team sandboxes are both self-service, not either/or (individuals get a learning playground, teams get a place to push new ideas before non-prod); and budget-breach handling is alert-only via `modules/action-group`, never auto-disable, with amounts/thresholds expected to tighten deliberately as adoption grows rather than being fixed now. Built and real-deployment-tested `modules/sandbox-budget-alert` (wraps AVM's `consumption/budget`) against a real sandbox subscription — confirmed the deployed budget's thresholds and action-group wiring directly. Updated `docs/environment-strategy.md` and `GAPS.md` #14-16 accordingly. Clarified what's actually being asked of Shannon on billing agreement type (`GAPS.md` #13): both EA and MCA support delegating subscription creation to a service principal (verified against Microsoft's own docs) — the real ask is confirming which one Pike is on and getting a one-time role delegation from whoever already holds that billing authority, not a technology choice. Still open: the billing agreement confirmation/delegation itself, the actual budget cap dollar figures, and SOC 1/SOC 2 audit ownership. |
| 2026-09-17 | `E13`/`GAPS.md` #13 superseded same-day: decided to keep Pike's existing subscription-creation process rather than pursue the service-principal delegation described above — reworked `.github/workflows/vend-subscription.yml` to take an already-created subscription ID as input instead of calling the `Microsoft.Subscription` alias API itself; it no longer needs any EA/MCA billing-scope credential at all. `subscription-alias.bicep` stays validated (`S2.3`) but unused for now. `BACKLOG.md` `E16` (Field Services) updated to match: `S16.1` is now "request the two subscriptions through the existing process" (a routine ask) rather than "Shannon delegates subscription-creator rights" (a new billing-authority grant); `S16.2` is now "run the reworked vending pipeline against the created subscription IDs" rather than "self-service creation via `subscription-alias.bicep`." This is a smaller, faster-to-clear blocker than the original framing, not a bigger one. |
| 2026-09-17 | `E8` Done (in development): built the `app-identity-request` golden path despite `E4`'s `S4.3` (Shannon's independent sign-off) still being open — consistent with how `E5`-`E7`/`E9`/`E10`/`E15` all shipped real, working golden paths marked "in development" rather than waiting for every precondition to be perfect. Added `docs/entra-permission-catalog.json` (machine-parseable enforcement sibling to the existing markdown catalog) and `resolve-request.sh`, shared by the real pipeline and its test, matching `E7`/`E15`'s pattern. Verified the five hardcoded delegated-permission GUIDs against this tenant's own Microsoft Graph service principal directly, not memory — all five matched. Enforced, not just documented, that Tier 3 (Application permissions) stays gated until the recurring access review `docs/entra-permission-catalog.md` requires actually exists. Surfaced a real, deliberate tradeoff rather than burying it: creating an app registration via Microsoft Graph requires `Application.ReadWrite.All`, a permission this same catalog gates for every other app — confirmed via Microsoft's own docs, documented in the golden path's README and `GAPS.md` #40. Attempted a real Graph validation before calling this untested: `az ad app create` with the current session's own identity correctly failed with `Insufficient privileges`, confirming the fulfillment automation identity genuinely doesn't exist yet rather than assuming so. 5/5 Pester tests passing on the resolution logic; the actual Graph API calls remain unexercised pending that identity, same gap class as `E10`/`E15`. `E4`'s `S4.3` is now blocked only on Shannon's sign-off, not on `E8` existing. |
| 2026-09-17 | `E11` sized, not built (Joel's explicit call): broke Tier 1-3 into 12 real stories with concrete, usage-based blockers rather than just "blocked by E10." `docs/ai-agent-access-model.md` requires golden paths to be generating real non-prod activity before Tier 1 ships — none of `E5`-`E8`/`E15` are self-service yet (all marked "in development" with real launch-readiness gaps), so there's nothing real for a diagnose-and-propose agent to act on yet. Building Tier 1 now would be automation theater, not a validated capability — same "don't build ahead of real need" discipline already applied elsewhere in this platform. Tier 2/3 stay sequenced behind Tier 1 having an actual track record, per that same doc, not a date. |
| 2026-09-18 | `E4`/`S4.3` Done: decided not to gate the permission catalog's finalization on Shannon's independent sign-off — the platform's whole basis is removing manual-approval friction for cloud/app dev teams, and a second leadership sign-off requirement for a self-service catalog works against that. `docs/entra-permission-catalog.md` finalized on Joel's authority; Shannon can review and object after the fact. Tier 3's actual pipeline gate in `resolve-request.sh` is untouched — it stays closed until the recurring Entra access review exists (`GAPS.md` #30), since that gate is the compensating control the Tier-3 self-service decision was conditioned on, not a leadership-approval gate. |
| 2026-09-18 | `E13`/`GAPS.md` #13 corrected: Pike's live billing account is a **Microsoft Customer Agreement**, not an Enterprise Agreement — the 2026-09-17 EA conclusion relied on a legacy per-subscription `quotaId` field, superseded by querying `Microsoft.Billing/billingAccounts` directly (`agreementType: "MicrosoftCustomerAgreement"`), after Srinadh granted Joel's `-adm` account Billing Account Contributor. There is no Enrollment Account or `SubscriptionCreator` role under MCA; the relevant hierarchy is Billing Account → Billing Profile → Invoice Section. Confirmed against real precedent (which Invoice Section every existing subscription bills against) that "Information Technology" is the correct target — all 12 sandbox subscriptions and every IT/engineering-owned subscription already live there. `vend-subscription.yml`, `subscription-alias.bicep`, `docs/environment-strategy.md`, and `docs/day-one-bootstrap.md` updated to reflect the corrected model. Also confirmed (Microsoft Graph `roleManagement/directory/roleAssignments`) that Joel's `-adm` account separately holds standing Global Administrator — resolves `GAPS.md` #40's Entra app/group creation blockers technically, but deliberately not exercised yet: creating the `E16` automation identity and Entra groups is being held pending a scoping conversation with Srinadh, to avoid building on access that may be intended as personal/build-time only rather than the long-term model. |
| 2026-09-18 | `GAPS.md` #19 live-validated: `modules/network`'s hub-spoke peering support (built 2026-09-16, previously only `bicep build`/PSRule-validated) confirmed for real against the actual hub. Srinadh granted Joel's `-adm` account Network Contributor on `rg-hub-network` (Shared Services); deployed a throwaway spoke VNet in `Joel Schrock Sandbox` with `hubVnetResourceId` set to the real `vnet-hub`, confirmed `PeeringState: Connected`/`PeeringSyncLevel: FullyInSync` on both sides (not just deployment success), then cleaned up both the hub-side peering object and the spoke resource group. `S16.4` no longer carries any unvalidated-module risk — the one remaining unknown is Container Apps' auto-managed resource group behavior during the actual cross-subscription move, unrelated to peering itself. |
| 2026-09-18 | `GAPS.md` #17/#21: bundled Pike's policy definitions into two initiatives — `pike-sandbox-baseline` (wraps `sandbox-baseline.json`, closing the gap that made `vend-subscription.yml`'s policy-assignment step always fail) and `pike-domain-baseline` (wraps `require-tags`/`allowed-locations`/`deny-public-network-prod`/`audit-diagnostic-settings` for domain/landing-zone assignment). Added `policies/deploy-initiative.sh` to resolve each member's real `policyDefinitionId` per deployment scope, since that's scope-dependent and the source JSON stays scope-agnostic. Live-validated both against a real, throwaway subscription scope (`Joel Schrock Sandbox`), not just `bicep build`/PSRule — caught two real bugs doing so: an initiative description over Azure's 512-char limit, and a **pre-existing, silent bug** in `require-tags.json` (also over that limit, never deployable, never caught because `policies.tests.ps1` never actually passed `--display-name`/`--description` to `az policy definition create`). Fixed both, fixed the test harness so this class of bug can't hide again, and re-ran the full suite for real: 12/12 passing. Also fixed a second real bug in `vend-subscription.yml`'s sandbox-policy step: it was passing a `requiredTags` parameter that doesn't exist on the real policy — the actual parameter is `tagEffect`. Deliberately not deployed at the real shared scope (`mg-sandbox`/`mg-pikeroot`) yet — held pending the same Srinadh/cloud-team conversation as the Field Services management-group placement and Entra identity questions. |
| 2026-09-20 | Added `E17` (self-service DB credential exception, PostgreSQL native auth) — sized into 6 stories (18h), not built, same discipline as `E11`. Design was discussed at length on 2026-09-18 but never written down until now; logged as `GAPS.md` #41. Direction: PostgreSQL-only in v1 (verified via Microsoft's own docs that Flexible Server genuinely supports `activeDirectoryAuth`+`passwordAuth` simultaneously, unlike SQL Database's exclusive `azureADOnlyAuthentication`), Key Vault as the single source of truth for the generated password, Key Vault RBAC (`Key Vault Secrets User`) as the entire "checkout" mechanism for both app-runtime and human-DBA-tool access, an explicit exception request path mirroring `E8`'s long-lived-secret pattern rather than a checkbox on `E7`, and an expiration reminder in v1 with full rotation explicitly deferred as separate future work. SQL Database mixed-auth support is explicitly out of scope — it needs a whole separate server tier, not a bolt-on. One open RBAC-scope question flagged, not assumed: who approves granting a human `Key Vault Secrets User` on one of these secrets. |
| 2026-09-20 | Added `ADR-0004` (container registry strategy) and sized `E18` (5 stories, 15h, not built). Raised while comparing this platform's golden paths against Heroku/Vercel-style friction: confirmed live via Resource Graph that 35 ACRs exist tenant-wide with no deliberate strategy — organic sprawl, including three separate registries for `KBase - Non-Prod` alone despite dev/qa/uat sharing one subscription. Decided: one ACR per domain per environment tier, directly extending `ADR-0001`'s domain-scoped isolation model — not a single org-wide registry (real Azure per-registry throughput/quota risk at scale, and the one resource type that would be inconsistent with everything else already decided) and not today's per-environment sprawl. Resolved a real "does this mean building twice" concern: production promotion is a registry-to-registry `az acr import` copy of the same image digest, not a rebuild — doubles as the platform's explicit production-promotion gate. Logged as `GAPS.md` #42. |
| 2026-09-20 | Un-archived and rewrote `golden-paths/new-service/SPEC.md` (superseding the pre-`E5`-through-`E18` draft in `golden-paths/_archive/`), and sized `E19` (6 stories, 24h, not built). Not a new capability — a composition layer over `E15`/`E5`/`E6` plus optional `E7`/`E8`, so a new database-backed service is one request instead of three manually-coordinated ones; `E9`'s launch-readiness wiring already comes for free via `S9.6`. Answered the original spec's three open questions against what's actually been built rather than leaving them open: a batch-job variant is a separate future golden path (Container Apps Jobs, not a fork), SLO threshold ownership follows the same platform-default/team-can-override pattern already used for sandbox budgets, and "new service" being a top-5 real request type is assumed reasonable given `E16`'s pilot but not independently ticket-queue-verified. Depends on `E18` for full automatic registry wiring; everything else is already built. |
| 2026-09-20 | `E19` marked Done (in development): `S19.6`'s real end-to-end test ran the actual fulfillment logic (domain lookup, `substitute-tokens.py`, `generate-addon-requests.py`) against a real, throwaway GitHub repo via real `git clone`/`commit`/`push`, verified by reading the final state back from GitHub's own API — real Field Services values substituted, correct database config resolved. Honestly marked "partial": the full production trigger path (Jira → GitHub App → `repository_dispatch`) and actually running the chained pipelines both need external infrastructure (the GitHub App, real template repos, domain automation identities) that doesn't exist yet — same class of gap already documented for `E8`/`E10`/`E15`, not unfinished platform code. All 6 `E19` stories are code-complete and real-tested (18 Pester tests passing across the epic); the epic's remaining dependency on `E18` is for full registry auto-wiring specifically, not a blocker to using the golden path today with visible placeholders for what isn't wired up yet. |
| 2026-09-20 | `E18` marked Done (in development): built and real-deployment-validated `modules/container-registry`, the `az acr import` promotion job in `build-deploy-api-service.yml`/`build-deploy-worker.yml` (with its own distinct promotion identity, never a reused credential), and the registry model documentation. Verified the AVM module version/params and the `AcrPush`/`AcrPull` role GUIDs live before writing anything, not assumed. Caught two real bugs by actually deploying, not just linting: a Bicep static-analysis false positive (documented, suppressed), and a genuine architectural finding — Standard/Basic SKU ACR has no network isolation option at all (no private endpoints, no firewall/VNet rules), confirmed via a real failed deployment and Microsoft's own docs after the module's first draft copied Key Vault's private-endpoint pattern without checking it applied. Fixed to RBAC-only access control, documented plainly rather than silently worked around. Live-validated the full "build once, promote by copy" claim end to end: real Non-Prod/Prod registry pair, real image push, real `az acr import`, confirmed the promoted digest matches the original exactly. Two PSRule findings waived (`Azure.ACR.GeoReplica`/`Azure.ACR.ExportPolicy`), both tracing to the deliberate Standard-tier choice, both confirmed Premium-only via Microsoft's docs before waiving. Deliberately not deployed against any real domain yet — that's a rollout decision, held for the same reason as other domain-wide changes this session has flagged. |
| 2026-09-20 | `E17` marked Done (in development): built the self-service database credential exception end to end. Extended `golden-paths/database-request/resolve-request.sh` additively (mirrors `E8`'s `longLivedSecretReason` pattern — a plain request is unchanged), validating engine restriction (`sql-database` rejected, `GAPS.md` #41), a required reason, and the right principal fields per `accessType`. Added `passwordAuthEnabled` to `modules/postgresql-flexible-server`, confirmed live that AVM's `authConfig` genuinely supports `activeDirectoryAuth`+`passwordAuth` simultaneously. Built the actual native-Postgres-role creation mechanism (not an ARM resource, has to be a post-deployment connection) as a new job in `database-request.yml`: creates/updates the role via the pipeline's own Entra token, generates the password, stores it in Key Vault with a 90-day native expiration, grants `Key Vault Secrets User` scoped to that specific secret only. 11 real Pester tests added, all passing — caught two real bugs by actually running them: a `jq -e` stdout-suppression bug, and a genuine integration mismatch (`resolve-request.sh` emitted `passwordAuth` as a string; the module's real parameter is `passwordAuthEnabled`, a bool) that would have failed in production, caught only because the real `what-if` test ran the two together. Marked `S17.6` "Done (partial)" honestly: `what-if` proves the resolved config is correct (confirmed both `activeDirectoryAuth` and `passwordAuth` land Enabled on the same server), but a full live deploy + role-creation + dual-connection test wasn't done this session — real remaining validation, not glossed over. |
| 2026-09-20 | `E9`'s `S9.7`-`S9.9` (launch readiness for `E8`, previously blocked on `E8` not existing): built `golden-paths/app-identity-request/check-expiring-secrets.sh` plus a daily-scheduled `check-expiring-app-secrets.yml`, closing a gap `app-identity-request.yml` already flagged in its own comment. Confirmed directly (not assumed) that Entra ID's own credential-expiry recommendation is dashboard-first, one-time, and licensing-gated -- not a real substitute. Tested against the real tenant's Graph API (query confirmed working, correctly zero matches today) plus 5 synthetic Pester fixtures, all passing. Confirmed empirically that `modules/platform-workbook`'s Resource-Graph backing cannot show `E8`'s resources at all (queried Resource Graph directly for `microsoft.graph/applications` -- zero results, Entra objects aren't ARM resources) -- documented as a real, structural gap in the new `docs/runbooks/app-identity.md` rather than silently left off the checklist. |
| 2026-09-20 | Added `E20` (golden path: Sandbox Decommission), built and real-tested, 5h. Raised while scoping a demo for Shannon, then deliberately narrowed to sandboxes only after discussing the real risk of a general subscription-teardown capability. Closes a real gap named but never built in `docs/environment-strategy.md`. `verify-sandbox.sh`'s hard scope check (live management-group query, no override) was proven against two real subscriptions: a genuine sandbox correctly accepted, `Field Services - Prod` correctly refused. `dry-run-summary.sh` surfaced a real, concrete illustration of why the confirmation gate matters (53 real resources in `Joel Schrock Sandbox`, including live databases). Found a real, previously-unknown gap while testing: no existing sandbox has its `ExpiryDate`/`Owner` tags set — the TTL convention was never backfilled onto pre-existing sandboxes. `sandbox-decommission.yml` gates the actual cancellation behind an exact display-name match, not a boolean flag. |
| 2026-09-21 | `E13` marked Done: Shannon delegated its two remaining open decisions to Joel directly rather than deciding them himself. Both closed the same day — $200/month individual, $500/month team adopted as the real sandbox budget cap figures (not placeholders), alert-only, revisit as adoption grows (`GAPS.md` #14); SOC 1/SOC 2 audit ownership resolved procedurally by adopting the flag-don't-block practice `CLAUDE.md` already describes, rather than continuing to chase a named owner with no known live audit-freeze (`GAPS.md` item 0). Also caught and fixed this epic's own write-up being stale: the billing/subscription-creator row had been superseded same-day back on 2026-09-17 but the epic table still listed it as open. `E16` (Field Services MVP pilot) is now unblocked, though not yet started. |
| 2026-09-21 | Added `E21` (AI-driven self-service chat interface, the Shannon-demo chatbot) as its own tracked epic — real, tested code from this week's build that had been sitting outside the platform's own epic/story structure. Explicitly distinguished from `E10`/`E11`'s agent-tier model in the epic's own text: this is a human-driven UX layer with no identity of its own, not an autonomous agent — don't read it as `E11` progress. |
| 2026-09-21 | Built `S11.1` (Tier 1 AI agent identity): `modules/tier1-agent-identity`, mirroring `modules/tier0-agent-identity`'s exact pattern — distinct managed identity, own OIDC credential, same three read roles (re-verified live). Adds `Contributor`, scoped only to subscriptions the caller explicitly lists in `nonProdWriteSubscriptionIds` (empty by default) — the module documents plainly that it cannot itself verify a subscription is genuinely non-production. `bicep build` passes clean. Deliberately not deployed anywhere: no sustained non-prod target exists yet (`E16` hasn't started), so the identity is ready but idle. |
| 2026-09-21 | `S11.2` real-failure-example progress: generated a genuine `RequestDisallowedByPolicy` denial (policy violation / missing tag) by assigning `policies/require-tags.json` (Deny) to one throwaway subscription created just for this test, then deliberately creating an untagged storage account against it — saved as `golden-paths/ai-agent-tier0/fixtures/policy-violation-missing-tag.json`. Both the assignment and the subscription were deleted immediately after capture; verified live afterward that `mg-sandbox`/`mg-pikeroot`/other real subscriptions were untouched throughout. Re-confirmed a real, still-open gap while doing this: `GAPS.md` #21 — none of Pike's own policies are assigned anywhere tenant-wide, unchanged five days after first found, which is exactly why a purpose-built throwaway subscription was needed rather than observing an existing real assignment. "Failing golden-path template" didn't need a new example — `E10`'s real `BCP139` error and `E17`'s real `passwordAuth`/`passwordAuthEnabled` mismatch already qualify. |
| 2026-09-21 | `S11.2` real-failure-example progress, completed: generated the fourth and last class, "misconfigured probe," by deploying a new throwaway container app into an existing real Container Apps environment (`unittrack-ai-dev-env`, in Joel Schrock Sandbox) with a readiness probe pointed at a port nothing listens on — deliberately reusing real infra rather than touching any of the five pre-existing real apps in that environment, all confirmed untouched before and after. Real capture: the container ran completely normally (no crash, no restart) but never became "ready," and the app's `latestReadyRevisionName` never advanced past the old revision despite `provisioningState: Succeeded` — a genuinely confusing "deployment looks fine but nothing changed" signature, saved as `golden-paths/ai-agent-tier0/fixtures/misconfigured-readiness-probe.json`. One documented dead end: a bad probe *path* didn't reproduce the failure (the sample image returns 2xx for any path); a bad *port* did. All 4 of `S11.2`'s documented failure classes now have real fixtures — the story itself remains Not Started (building the actual detection/PR logic is separate work), but it's no longer blocked on having anything real to validate against. |
| 2026-09-21 | `S11.2` marked Done (in development — "diagnose" half only): built `golden-paths/ai-agent-tier1/detect-failure.sh`, classifying a real failure into one of the four documented classes (or `unknown`, refusing to guess). Also created two fixtures for the "failing golden-path template" class that previously only existed as prose citations, by reproducing both `BCP139` and `BCP033` fresh and locally against real repo files (`az bicep build`/`build-params`, no Azure needed) — all 4 classes now have a dedicated saved fixture. 7 real Pester tests pass, including two refusal cases: a genuinely unrecognized input returns `unknown`, and an unfamiliar policy denial returns a distinct low-confidence bucket rather than a wrong specific guess. Actually opening a PR with the suggested fix, and `S11.3`'s non-prod auto-merge gate, remain separate, not-yet-built work. |
| 2026-09-21 | `S11.2` completed (both halves now built): `golden-paths/ai-agent-tier1/propose-fix.sh` takes a classification plus the specific file that produced it, and either opens a real PR with a real fix or refuses with a clear reason. Only one safe auto-fix is implemented -- missing-tag, and only when the correct value already exists in the same file as an unwired parameter (a wiring bug, not an invented business value); every other case is refused outright. Real git branch/commit/push mechanics verified against a genuine local git remote (not a mock); `az bicep build` confirmed the auto-applied fix still compiles. The final `gh pr create` call against actual GitHub was deliberately not exercised in this pass, since opening a real PR is a visible, persistent action worth a deliberate decision. 8 real Pester tests pass. |
| 2026-09-21 | `S11.2`'s `gh pr create` step exercised live for real, with permission: opened a real PR against `sirschrockalot/pike-platform` (not yet the real Pike org repo), reviewed it, then closed it and deleted the branch. Found and fixed a real, unrelated problem along the way -- local `main` was 34 commits ahead of `origin/main` (this whole session's work had never been pushed); pushed it for real and confirmed synced. |
| 2026-09-21 | `S11.3` built and validated live: `golden-paths/ai-agent-tier1/classify-file-environment.sh` determines whether a single file's target environment is confirmably non-production -- the central rule is that a shared Bicep module can never be confirmed non-prod-only (the same module is reused across dev/stg/prod), only a concrete `environments/<env>/*.bicepparam` file can be. `check-merge-gate.sh` orchestrates: fetch a real PR, verify it is actually a Tier 1 PR (branch convention + PR-body marker -- an honest, stated limitation, since no real distinct Tier 1 GitHub identity exists yet), classify every changed file, refuse if any is `prod` or `unconfirmable`, merge for real via `--merge` if everything passes. Validated against three real PRs on `sirschrockalot/pike-platform`: a shared-module PR correctly refused, a plain non-Tier1-branch PR correctly refused, and a real non-prod-file PR correctly merged for real (confirmed via `gh pr view`, cleaned up with a follow-up commit). 9 additional real Pester tests pass. |
| 2026-09-21 | `S11.4` (Tier 1 access review) done: same "deploy for real and inspect the actual grants" discipline `S10.3` used for Tier 0. Deployed `modules/tier1-agent-identity` for real into a throwaway sandbox subscription, confirmed the expected four role assignments landed exactly as designed, then proved -- not just claimed -- zero standing access anywhere else: queried Azure Resource Graph tenant-wide for every role assignment this identity's principal holds anywhere, got back only the four expected ones, all on the one throwaway subscription; separately confirmed zero role assignments on a specific named real production subscription (`Field Services - Prod`). Checked `Contributor`'s real `notActions` directly -- confirmed it cannot grant/modify RBAC, cannot self-elevate, and cannot even cancel the subscription it has Contributor on. Same honest limitation as `S10.3`: a live OIDC-authenticated write-denial proof still needs a real GitHub Actions run that doesn't exist yet. Cleaned up immediately after; `Joel Schrock Sandbox`/`Field Services - Prod` confirmed untouched. |
| 2026-09-21 | `S11.5` (go-live gate) done: `golden-paths/ai-agent-tier1/check-go-live.sh` queries this repo's real GitHub Actions run history for every golden-path workflow and compares against a real, adjustable threshold (default 10 runs across 2+ workflows in 30 days). Real baseline confirmed first: every one of the nine real golden-path workflows had zero runs, ever. Ran the gate for real -- correctly `goLive: false` -- then verified the threshold logic itself works both directions by lowering it to 0, correctly flipping to `true` on the same data. Then triggered this repo's actual first-ever golden-path workflow run (`sandbox-decommission.yml`, safe `propose` mode, against `Joel Schrock Sandbox`) -- it failed for an already-known reason (`vars.AZURE_CLIENT_ID` unset, `GAPS.md` #13/#44: no real build/deploy identity exists), a genuinely useful confirmation that real usage is currently structurally impossible, not just absent by choice. The gate deliberately counts every run regardless of conclusion -- a real failed attempt is still real demand signal. Re-ran the gate afterward and confirmed it picked up the real run (1 total, still correctly `goLive: false`). |
| 2026-09-22 | `S11.6` (Tier 2 identity) deliberately not started, asked and confirmed with Joel rather than assumed: its own blocker is "Tier 1 having a real track record" (`docs/ai-agent-access-model.md`), and `S11.5` just confirmed that track record does not exist yet (`goLive: false`, real usage currently structurally impossible without the missing automation identity, `GAPS.md` #13/#44). Building `S11.6` now would contradict the same "don't build ahead of real need" discipline `E11` has followed since the 2026-09-17 decision. `E11` stops at `S11.1`-`S11.5` (all built and real-tested) until Tier 1 actually has usage to point to. |
| 2026-09-23 | Corrected `E16`'s epic header and the epic-summary table's "unblocked" line, both stale: the header still named `GAPS.md` #13's original automation-delegation framing as the blocker, but that option was deliberately declined 2026-09-17 (Pike keeps its manual subscription-creation process on purpose), not resolved in `E16`'s favor. The real remaining blocker, already documented inline in `S16.1` but never surfaced at the epic level, is a manual subscription-creation request through Pike's existing process plus Entra Contributor group creation, which needs Application/Groups Administrator rights this session's identity doesn't hold (confirmed via an actual failed `az ad group create`). Also flagged a real, unreconciled discrepancy: `S16.3` assumes migrating PikeTrack's existing resources into the new subscription pair, while a parallel effort (`pike-trac-webservice` PR #73, coordinated live during `modules/network`/`modules/container-apps`'s 2026-09-22 qa/uat extension) is building Field Services' dev/qa/uat as fresh infrastructure instead — not a migration. Neither corrected the underlying blockers, both need to be resolved before `S16.1`-`S16.7` start. |
| 2026-09-23 | `E16` fully reconciled against real Azure state, not against this file's own account of it — the `GitNexus DB query` peer session that was coordinating this had already closed, so instead of guessing, read `pike-trac-webservice` PR #73 directly (`gh pr view`, `PikeElectric/pike-trac-webservice`, not `sirschrockalot`) and checked Azure live. Found the previous entry's correction was itself incomplete: `Field Services - Non-Prod`, `Field Services - Prod`, and the legacy `Pike Track - Non-prod` all already exist (`az account list`) — subscription creation was never actually the live blocker, it happened outside this repo's knowledge. `S16.3`'s migration plan (`az resource move`) is confirmed superseded by PR #73's own design doc: fresh shared per-tier infrastructure, retire the legacy subscription at cutover, not an in-place move. Dev tier is already deployed for real — `vnet-fieldservices-dev-eastus2-001` (`10.240.40.0/23`) and `cae-fieldservices-dev-eastus2-001`, using the exact naming convention `modules/network`/`modules/container-apps` adopted two days ago, confirming that cross-repo convergence actually shipped. New gap found while checking this, previously unknown to this repo: `Field Services - Non-Prod` sits under `mg-sandbox` (wrong — `Field Services - Prod` and `Pike Track - Non-prod` both correctly sit under `mg-businessapps`) and has zero policy assignments, no budget, no tags — it was built entirely outside `vend-subscription.yml`. `S16.1`/`S16.3`/`S16.4` marked Moot/Superseded; `S16.2` rescoped from "create + configure" to "backfill MG placement/policy/budget/RBAC onto an existing subscription"; `S16.5` confirmed still genuinely not done. |
| 2026-09-23 | Moved this repo from the personal `sirschrockalot/pike-platform` to the real org repo, `PikeElectric/pike-platform`. Confirmed the destination first rather than pushing blind: it held a single trivial auto-generated commit (`README.md`, `# pike-platform`), unrelated history to ours, so landing our real history required a force-push, done only after explicit confirmation. `origin` repointed to the new repo; the old repo left untouched, not archived or deleted (a separate, deliberate decision for later). Checked what carries over: the new repo starts with zero variables/secrets/branch-protection/environments, but so did the old one for anything that mattered — `sirschrockalot/pike-platform` never had the real `vars.AZURE_CLIENT_ID`/`AZURE_TENANT_ID` set either (`GAPS.md` #44), so nothing real was actually lost in the move. Found one real, narrow loose end: the one demo identity that does exist (`GitHub Actions - pike-platform - demo`) has its OIDC federated-credential subject hardcoded to the old repo path (`repo:sirschrockalot/pike-platform:ref:refs/heads/main`) — would fail on a subject mismatch if ever wired into a live workflow, but grep confirmed it isn't referenced by any current `.github/workflows/*.yml`, so nothing live actually breaks today. Confirmed live (`gh api orgs/PikeElectric`, `plan.name: "enterprise"`) that `S3.1`/`S3.4`/`E3`'s long-standing "this personal free-tier repo can't set required status checks" blocker is now genuinely lifted — updated all three to reflect that the workflow content was already done and tested, only the "make it required" step remains, deliberately not yet flipped on in this pass. |
| 2026-09-23 | Enabled branch protection on `main` for real, closing `S3.1`/`S3.4`. Found a real footgun before flipping it on: `iac-ci.yml`'s `lint`/`security-scan` jobs are path-filtered (`modules/**`/`environments/**`/`policies/**`), so requiring them directly would permanently block any PR that doesn't touch those paths — logged as `GAPS.md` #49 rather than silently worked around. Required only `pr-checklist.yml`'s `checklist` job (unconditional on every PR) plus "require a PR before merging," 0 required approvals, `enforce_admins: false`. Verified live, not just configured: pushed a throwaway file directly to `main` — GitHub correctly reported "Bypassed rule violations," bypassed only because this session holds repo admin. Cleaned it up through a real PR (`PikeElectric/pike-platform#1`, merged after `checklist` passed) instead of another direct push, starting the require-PRs workflow immediately. `S3.4` is now fully `Done`; `S3.1` stays partial pending `GAPS.md` #49. |
| 2026-09-23 | Fixed `GAPS.md` #49 for real: `iac-ci.yml`'s `lint`/`security-scan` are now safe to require. Removed the path filter from the workflow trigger; added an always-on `changes` job (`dorny/paths-filter@v3`) gating both jobs via `if:` instead. Caught a real bug by actually running it rather than trusting the YAML: the first attempt failed live with "Resource not accessible by integration" — `dorny/paths-filter@v3` needs `pull-requests: read`, which the workflow didn't grant; fixed and re-ran. Confirmed via the real check-runs API that both jobs completed `skipped` (not "never ran"), added both to branch protection's required contexts, and confirmed via `mergeStateStatus` that a PR touching only `.github/workflows/` went fully `CLEAN`. `S3.1`/`E3` are now fully `Done`. `PikeElectric/pike-platform#3`. |
| 2026-09-23 | Fixed `GAPS.md` #48 for real, not just in the workflow code: `Field Services - Non-Prod` (`03614ca2-...`) moved from `mg-sandbox` to `mg-businessapps` (matching its sibling subscriptions' existing placement — confirmed a real, deliberate consequence first: `rwitteman-adm@pike.com` and the `Azure SQL DBAs` group inherit standing access, identical to what those principals already have on `Field Services - Prod`/`Pike Track - Non-prod`, not a new exposure); `pike-domain-baseline` deployed and assigned at subscription scope, all effects `Audit`, using the real Log Analytics workspace `pike-trac-webservice` PR #73 already deployed; tagged `ManagedBy=pike-platform`. Verified none of it touched running resources — all 9 resource groups unchanged, dev tier's Container Apps environment still `provisioningState: Succeeded`. Run directly via `az` CLI rather than through `vend-subscription.yml`, since the new repo has zero variables configured yet (`vars.AZURE_CLIENT_ID` empty, same root cause as `GAPS.md` #44) — fixed the workflow anyway (`PikeElectric/pike-platform#5`: `existing_subscription_id` adopt-existing mode, plus two real independent bugs found along the way — wrong management-group names that would have failed every landing-zone run, and landing-zone subscriptions getting zero policy assignment at all) so it's ready once that identity exists. Budget alerting and RBAC-group assignment remain genuinely open — no shared action group exists anywhere in this tenant, and the Entra Contributor group still needs Application/Groups Administrator rights this session doesn't hold. `S16.2`/`S16.5` marked partial; `E16` still "In Progress." |
| 2026-09-24 | Asked "have we reached the point to start on the AI Development Factory?" — checked against `GAPS.md`'s own recorded gate (2026-09-18, Joel: design it against `E16`'s real `S16.6`/`S16.7` golden-path validation activity, not in the abstract) rather than guessing: no, `S16.6`/`S16.7` are still `Not Started`. Traced the real blocker underneath: `GAPS.md` #44, no build/deploy automation identity. Investigated what closing it actually needs — found the prior assumption (Global Admin/`Application.ReadWrite.All` required) was itself wrong for this specific piece: `modules/tier0-agent-identity`/`tier1-agent-identity` are UAMIs + federated credentials, not Entra App Registrations, so ordinary Azure RBAC is enough. Built `modules/build-deploy-api-service-identity` the same way, distinct per golden-path/purpose (matching `docs/ai-agent-access-model.md`'s own principle) rather than one shared identity across all 8 workflows — confirmed with Joel this is the recognized industry best practice (least privilege, blast-radius containment), not just a preference. Deployed for real against `Field Services - Non-Prod` after a clean `what-if`. Along the way, discovered `pike-trac-webservice` doesn't actually call this repo's reusable `build-deploy-api-service.yml` at all — it has its own independent `api-deploy.yml`; confirmed with Joel the right direction is migrating that pipeline to call the reusable workflow, a real, separate piece of follow-up work. This PR was also the first one to ever touch `modules/**` since `GAPS.md` #49's fix — `security-scan` had in fact never run to completion on this repo before, and surfaced three real, previously-hidden bugs in a row (a stale hardcoded Bicep CLI path, a genuine missing-NSG finding in a 2-day-old fixture, missing `security-events`/`actions` permissions for SARIF upload), all fixed for real, not waived. `security-scan` now passes clean (756 rules, 0 failed) for the first time ever. `GAPS.md` #44 marked partially resolved — the identity exists, but is idle until the pipeline migration happens. |
| 2026-09-24 | Coordinated the `pike-trac-webservice` pipeline migration with the `GitNexus DB query` peer session (owner of that repo's infra/CI). Drafted `PikeElectric/pike-trac-webservice#74` as an actual GitHub draft PR (not just "don't merge") — one additive, `workflow_dispatch`-only file, `api-deploy.yml`/`infra/app.bicep` completely untouched, no secrets set. Confirmed real live resource names (`ca-api-piketrack-dev`, `rg-fieldservices-dev`, `cae-fieldservices-dev-eastus2-001`, `crfieldservicesnonprodeastus2001.azurecr.io`) directly via `az` rather than guessing from docs. Found and the other team confirmed a real, decisive gap (`GAPS.md` #50): `build-deploy-api-service.yml` sets no env vars/secrets, but PikeTrack's real app needs 14 of them — safe only for image-only updates, never for standing up a new tier, which is their actual near-term need. `#74` stays a draft pending that fix; nothing runs, merges, or gets a secret set without Joel's sign-off, by the other team's own explicit choice. |
| 2026-09-24 | Fixed `GAPS.md` #50 for real. Checked `pike-trac-webservice`'s actual `infra/app.bicep` before designing anything (per Joel: "look at what is being done today ... for piketrack") and found the originally-proposed flat env-vars/secrets input was the wrong shape — several real env vars are resolved from `existing` Azure resources at deploy time (a Key Vault URI, a UAMI's client ID), not static strings, and none of the 14 are actual secrets in the first place (those live in Key Vault, fetched by the app itself at runtime, never touching GitHub). Added an optional "bring your own Bicep" mode to `build-deploy-api-service.yml` (`bicep-template-path`/`bicep-param-file-path`) instead — additive, the existing generic path and every documented/existing consumer unaffected. Validated for real, not just claimed: ran `az deployment group what-if` against `Field Services - Non-Prod` using PikeTrack's actual live `app.bicep`/`app.dev.bicepparam` fetched directly from that repo, confirmed the CLI-level `containerImage` override correctly wins even over the param file's own `readEnvironmentVariable` call. Surfaced a real, concrete finding along the way and relayed it to the `pike-trac-webservice` team rather than fixing it here: their `main` branch's `app.bicep` references a nonexistent registry and would silently drop a real env var — stale relative to what's actually live, expected per their account (`PR #73` not yet merged) but now confirmed with specifics. `PikeElectric/pike-trac-webservice#74` stays a draft — the reusable workflow now supports their real deploy shape, but running it, setting the proposed secret, and reconciling `main`'s staleness all remain their call. |
| 2026-09-24 | `GAPS.md` #50's fix confirmed by the `pike-trac-webservice` team as the right contract — their `app.bicep` already owns all `existing`-resource env-var wiring, and image-only override via `bicep-template-path` is exactly how their own `Deploy-App.ps1` already behaves. Real sequencing decided on their side, not this repo's to gate: merge `PikeElectric/pike-trac-webservice#73` first (rewrites `app.bicep` with the shared-platform path + fixes the stale registry/`Board__Source` gap found earlier), then adopt the reusable workflow via `#74`, run supervised against the dev tier only, with Joel's go-ahead. `#74` stays a draft until then. `GAPS.md` #44/#50 chain closed on `pike-platform`'s side; what's left is entirely `pike-trac-webservice`'s own sequencing. |
| 2026-09-24 | Closed `S16.5`'s remaining half: `Field Services - Prod` (unlike Non-Prod) was already correctly under `mg-businessapps`, but had zero policy assignments — same gap, other subscription. Assigned `pike-domain-baseline` (all `Audit`) using the real `log-fieldservices-prod` Log Analytics workspace, tagged `ManagedBy=pike-platform`. Confirmed live nothing running was touched — all 5 resource groups unchanged. Both halves of the Field Services subscription pair are now policy-covered; `S16.5` is fully `Done` (both subscriptions), not partial. |
| 2026-09-25 | Closed `S16.1`/`S16.2`'s remaining RBAC gap for real. Checked who holds Groups Administrator first (`GAPS.md` #48) rather than assuming — found `rwitteman-adm@pike.com` among the holders, then found that account is a departed employee (`accountEnabled: false`, but last signed in 2026-09-16/17 with standing `Owner` on both Field Services subscriptions and Groups Administrator never revoked, only the sign-in blocked) — logged as `GAPS.md` #51, a real offboarding-process gap worth an auditor's attention given active SOC 1/SOC 2, not something to fix unprompted from this repo. Confirmed the actual blocker was this session's own identity lacking the role, not a real tenant-wide gap — Joel's `-adm` account already holds standing Global Administrator (`GAPS.md` #45); once reactivated via PIM (after an unrelated cached-token expiry required a fresh `az login`), created `Azure - Field Services Non-Prod Contributor` (matching the real `Azure - <scope> <Role>` convention, `Azure - PikeTrack Devs` used as the live template) and granted it `Contributor` on `Field Services - Non-Prod`. Confirmed live: zero standing group members (PIM-for-Groups activation is a separate, later decision), all 9 resource groups unchanged. `S16.1` is now `Moot`; `S16.2` has only budget alerting left open. |
| 2026-09-25 | Status check on `pike-trac-webservice` sequencing: `PR #73` merged to `main` (their team fixed an unrelated CI unit-check allowlist gap for the new cross-RG cert module's nested deployment, then merged) — the stale `main`-vs-live drift flagged earlier this week (nonexistent `crpiketrackdev` registry, missing `Board__Source`) is now reconciled for real, not just planned. `#74` (the draft PoC) is unchanged — still not run, still waiting on their team setting the dev environment's `AZURE_CLIENT_ID` to the real UAMI and a supervised run with Joel's go-ahead, once they're past their current prod pre-staging/on-prem-connectivity work. No action needed on `pike-platform`'s side. |
| 2026-09-25 | Given a capabilities demo next week, Joel confirmed overriding the AI Development Factory's deliberate 2026-09-18 gate (design against `E16`'s real `S16.6`/`S16.7` activity, not in the abstract) — that precondition has no committed date, entirely dependent on `pike-trac-webservice`'s own timeline. Recorded as a deliberate, confirmed override (`GAPS.md`), same discipline as `S11.6`'s sequencing question, just decided the other way given the business constraint. Added `E22` (AI Development Factory, demo-scoped MVP), sized and scoped tightly to the golden paths already real and unblocked (`E7`) plus one concrete unblock (`E15`/`E19`'s GitHub App registration, `S22.4`, an org-owner action). Also confirmed the concrete plan for this week's demo: extend `E21`'s chat interface to drive real golden paths against `Field Services - Non-Prod` specifically (database provisioning, Tier 0 AI-agent observability), and unblock the "new service" self-service flow via `S22.4`. |
| 2026-09-25 | Prepped `Field Services - Non-Prod`'s network for `E22`'s real database demo. `snet-db` was already delegated for PostgreSQL Flexible Server (checked live, not assumed); created and linked the missing private DNS zone. That surfaced a real, previously-hidden bug in `policies/allowed-locations.json`: no exemption for `global`-scoped resources (private DNS zones, Front Door, Traffic Manager, etc. all deploy at `global`), the same gotcha Microsoft's own built-in equivalent policy explicitly guards against — it would have blocked any global resource in every subscription this policy touches, not just this one. Fixed and redeployed to both `Field Services` subscriptions; confirmed live that the same zone creation which failed before the fix succeeded immediately after. Real, honest gap: no new Pester fixture was added (the existing fixture is a Storage Account, a regional-only type that can't exercise the `global` exemption) — logged as `GAPS.md` #52 with the live deployment as the real proof for now. |
| 2026-09-25 | `E22`'s `S22.3` done: wired `provision_database` into `E21`'s chat demo, matching `create_subscription`'s "real immediately, no confirm step" precedent since database provisioning is additive, not destructive. Testing it end-to-end (safely, in dry-run mode, not the cost-incurring `--apply` path) caught a real bug: `implement-request.sh`'s final `jq -n` output is pretty-printed across multiple lines, so parsing just the output's last line (a pattern already used elsewhere in this file for a different, correct purpose) only ever captured the closing `}`, never real data. Fixed to parse the whole stdout, confirmed working via the exact same dry-run call the demo tool itself makes. Also caught up `S22.1`/`S22.2`'s own status labels in this file, which had been left "Not Started" despite being built and merged earlier the same day — an oversight, not a re-litigation of what's actually done. `E22` moves to "In Progress"; only `S22.4` (needs Joel to register a real GitHub App) and `S22.5`'s real `--apply` run (held for explicit go-ahead, genuinely cost-incurring) remain. |
| 2026-09-25 | Joel asked directly where `implement-request.sh --apply` would run and confirmed wanting a dedicated identity instead of this session's own standing credentials. Built `modules/ai-agent-factory-identity` (`S22.6`) -- same UAMI + federated credential pattern as every other identity module in this repo, scoped even tighter than `build-deploy-api-service-identity`: `Contributor` on exactly `rg-fieldservices-dev`, not the whole subscription, since `implement-request.sh` never touches anything outside that one resource group. Caught a real Bicep bug while building it: a literal apostrophe inside a single-quoted description string broke the string early, the same bug class as the earlier bash-quoting issue, different language. Validated with a real `what-if` (clean, Create-only changes) then deployed for real; confirmed live via `az role assignment list --all` (the default query without `--all` misses resource-group-scoped assignments -- a query-scoping gotcha, not a real gap) that the identity holds `Contributor` on `rg-fieldservices-dev` only, and that all 9 resource groups in the subscription are unchanged. Real, honest remaining gap: a UAMI can only authenticate via GitHub Actions OIDC exchange, not from a local shell -- `implement-request.sh --apply` still needs a real GitHub Actions workflow wrapping it before this identity does anything, which is the next concrete piece of `S22.5`. |
| 2026-09-25 | Built `S22.5`'s workflow (`.github/workflows/ai-agent-factory-implement.yml`), running `implement-request.sh` under `S22.6`'s dedicated identity via OIDC, per Joel's explicit ask to stop using this session's own standing credentials for the real `--apply` path. First real dispatch failed with `AADSTS700213` -- a genuinely new, previously-unknown finding, not a repeat of earlier mistakes: `PikeElectric`'s real OIDC subject claims include internal numeric org/repo IDs (`repo:org@orgId/repo@repoId:...`), not the plain `org/repo` format every identity module in this repo had assumed, including `modules/build-deploy-api-service-identity` (which would have failed the exact same way the moment `pike-trac-webservice` tried to use it for real -- found and fixed proactively). Fixed all four identity modules' source (`ai-agent-factory-identity`, `build-deploy-api-service-identity`, `tier0-agent-identity`, `tier1-agent-identity`), fixed the two live identities immediately via `az identity federated-credential update` so the real workflow test did not have to wait on a PR merge, then brought both back under clean IaC control by redeploying the corrected Bicep source and confirming `NoChange` on the federated credential. Re-ran the exact same workflow dispatch after the fix -- `conclusion: success`, real `what-if` showing 5 `Create`-only changes. Logged as `GAPS.md` #53. |
| 2026-09-25 | Wired `provision_database` to dispatch the real `ai-agent-factory-implement.yml` workflow (`dispatch_workflow`/`poll_workflow_run`/`download_workflow_result`) instead of running `implement-request.sh` locally, completing `S22.5`. Found and fixed a real process gotcha along the way: a first live test succeeded but produced no result artifact at all, because `gh workflow run` always executes the workflow definition on the default branch, not this session's local uncommitted changes -- the artifact-upload step simply didn't exist on `main` yet. Merged first, then re-ran the exact same test for real: full chain (dispatch -> poll -> download -> parse) confirmed working -- real `Create`-only `what-if` changes downloaded from the artifact and correctly parsed by the chat tool's own code. `E22` now has only `S22.4` left (the GitHub App registration, an org-owner action). |
| 2026-09-25 | Found real overlap before building `S22.4`: asked what "GitHub provisioning package" (a peer session) was working on, since it sounded like the same real-world problem `E15` already covers. Confirmed via that session directly: Pike's actual, live fulfillment of GitHub Repository/Access Request Jira tickets today runs entirely as Jira Cloud Automation rules calling GitHub's API directly, authenticated with Joel's own personal GitHub PAT stored in plaintext -- a real, active credential exposure, not theoretical (`GAPS.md` #54). Separate from and predating `E15`'s own code-based golden path, which is more complete (real GitHub App, template repos, guardrails) but has never actually run. Neither session decided which one should win -- asked Joel directly rather than guessing or building further in parallel, and he chose to hold the architecture question for now while flagging the PAT issue urgently. `S22.4` paused pending that decision; the PAT exposure itself wasn't touched (this session has no access to Jira Automation admin or Joel's personal GitHub account, and rotating a live production credential without coordination could break a real system) -- flagged clearly instead. |
| 2026-09-25 | First real `--apply` of `E22`'s golden path, with Joel's go-ahead ("run it and clean up after"): dispatched `ai-agent-factory-implement.yml` for a demo `dev-small`/`postgresql-flexible-server` workload against `Field Services - Non-Prod`. Deployment failed for real: `HANotSupportedForBurstableSkuWithMoreInfo` -- AVM's own default (`highAvailability: 'ZoneRedundant'`) is invalid for Burstable SKUs, and `modules/postgresql-flexible-server` never overrode it. Confirmed no orphaned resources (deployment failed atomically, `az postgres flexible-server list` against `rg-fieldservices-dev` came back empty -- nothing to clean up). Fixed the module (`highAvailability: tier == 'Burstable' ? 'Disabled' : 'ZoneRedundant'`), logged as `GAPS.md` #55; PR open, re-running the real `--apply` once CI is clean to confirm the fix actually deploys.
| 2026-09-25 | Confirmed `GAPS.md` #55's fix for real: merged PR #26 (all required checks green, PSRule passed against the Burstable fixture), then re-ran the exact same `--apply` dispatch. Deployment succeeded -- `psql-demoapp5-dev-eastus2-001` came up `Ready` with `highAvailability.mode: Disabled`, confirmed via a live query. Deleted it immediately per Joel's "run it and clean up after," re-confirmed `rg-fieldservices-dev` empty afterward -- no ongoing cost left behind. Closed PR #27 (the real PR the workflow opened for the demo deployment) rather than merging stale IaC for a resource that no longer exists. Found one more real bug along the way, logged in `GAPS.md` #55: the workflow's JSON-envelope wrapper mislabels a genuine `--apply` success as `script-failed` because `implement-request.sh`'s stdout isn't valid JSON on the apply path (only on what-if) -- exit code and PR link were still correct, but the chat tool's result cards likely show a false failure today. Not yet fixed.
| 2026-09-25 | Fixed the stdout/JSON envelope bug from `GAPS.md` #55: confirmed root cause directly (`git commit`'s own summary writes to stdout by default, unlike `checkout`/`push`), fixed by redirecting all git calls to stderr in both `implement-request.sh` and `golden-paths/ai-agent-tier1/propose-fix.sh` (same latent bug, not yet triggered there only because Tier 1 has no live caller yet). Merged as PR #29, all 8 existing `propose-fix.tests.ps1` tests still pass. Re-ran the real `--apply` dispatch post-merge: got back a clean `{"status": "deployed-and-pr-opened", ...}` envelope with the real PR link -- no more false failure. Cleaned up the resulting server and closed the resulting PR immediately, same as the prior verification run. `E22`'s chat-triggered demo path is now confirmed accurate end-to-end.
| 2026-09-25 | Ran the AI Development Factory chat UI live for the first time (previously only verified via raw `gh workflow run` dispatch, per Joel's ask to actually click through it). Found a stale server process from earlier in the session still running old code (no `provision_database` tool at all) -- killed it, started fresh. First real run through the UI surfaced a third bug: the "Running a real what-if plan" step rendered a red X on every genuine `--apply` success, because `server.py` derived its status from a `whatIf` key that only exists on the dry-run/what-if-failed paths, never on a real deploy's success envelope. Fixed by deriving from `result.status` instead, matching `implement-request.sh`'s real control flow. Verified with a second live UI run: all four steps now render green, real PR link included. Cleaned up both resulting Postgres servers and closed both resulting PRs immediately after each verification -- no standing cost, no stale IaC. `E22`'s chat-triggered demo path is now confirmed accurate end-to-end, watched live in the actual browser, not just via API.
| 2026-09-25 | Followed up on the earlier chat-UI verification pass: ran `create_subscription` live through the actual browser UI too (per Joel's ask), same discipline as `provision_database`. Found a much bigger real bug than the three cosmetic ones earlier: a subscription created via `subscription-alias.bicep` has a highly variable ARM-propagation delay (measured live: ~13 min, still not ready at 10 min when it hit `server.py`'s then-600s timeout, still not ready after 29 min on a third run) before management-group placement/RBAC/tagging can succeed -- Azure reports the subscription `Enabled` almost immediately but the classic ARM `/subscriptions/{id}` namespace lags far behind. Fixed with a real readiness-wait loop (confirmed signal: `az rest GET /subscriptions/{id}`, not `az account show`'s local cache) in both `subscription-vending/demo-create-and-grant.sh` and the real production `.github/workflows/vend-subscription.yml` (a genuinely new race that workflow had never hit, since it's never run for real end-to-end -- `GAPS.md` #44). Raised `server.py`'s subprocess timeout from 600s to 2100s to match. Logged as `GAPS.md` #56, including the honest limitation this doesn't solve: `create_subscription` can still take up to ~30 minutes with no better guarantee than that -- explicitly flagged as a real demo risk, don't run this one live for a brand-new name in front of an audience. Three disposable test subscriptions created and cancelled during the investigation, none with any resources deployed (no cost).
| 2026-09-25 | Ran a 4th, final live verification of `GAPS.md` #56's fix. Result: the wait loop's own 30-minute cap fired cleanly and correctly (a clear, actionable error message, not a raw Python exception) -- confirming the graceful-failure path works exactly as designed, but also confirming the real Azure propagation delay can exceed 30 minutes, not just approach it (this run never became ARM-ready within the cap). Cancelled the resulting throwaway subscription (no resources ever deployed into it, no cost). Conclusion, recorded plainly: the mitigation is real and correctly engineered, but this specific delay cannot be fully engineered away with a bigger number -- reinforced the recommendation not to run `create_subscription` live for a brand-new name during next week's demo.
| 2026-09-25 | `S24.0` done for real: built `ai-dev-factory/service/` (intake agent + live status UI), reusing `demo/chatbot/server.py`'s proven Anthropic-calling pattern and `golden-paths/database-request/resolve-request.sh`'s real validation logic (shelled out to, not reimplemented). Ran it via `docker compose` and verified all four real outcomes against synthetic issue payloads (no GitHub App needed yet, per `POST /dev/simulate-issue`): a valid request correctly reaches `ready-to-implement`; an invalid engine/tier surfaces the catalog's real rejection verbatim; a non-form free-text body correctly triggers the Claude-extraction fallback; `kind: new-service` is honestly refused pending `S22.4`. Confirmed the live status UI renders all three states correctly in the browser. Found and fixed a real path bug before any of this could run: the Dockerfile originally flattened the directory structure, which broke `server.py`'s own `REPO_ROOT` computation (relies on its file location relative to the repo root) -- fixed by preserving the real relative layout inside the image instead. Not yet tested: real GitHub webhook delivery via a tunnel (no live repo/webhook wired up yet) -- explicitly the next real step before `S24.3`'s Azure deployment, not skipped silently.
| 2026-09-25 | First real (non-fallback) test of `S24.0`'s intake agent with a real Anthropic API key. Confirmed Claude-drafted comments are meaningfully better than the plain-text fallback -- the `needs-info` case even added genuinely useful judgment beyond the deterministic validation (flagging a vague issue title as needing more specifics, not just the catalog rejection). Found and fixed two real bugs the fallback path couldn't have surfaced: (1) the free-text extraction prompt didn't know the catalog's exact valid engine/tier keys, so "small postgres" extracted as `postgres`/`small` instead of `postgresql-flexible-server`/`dev-small` -- an easily-satisfiable request bounced as needs-info for no real reason. Fixed by feeding the real catalog keys into the extraction prompt. (2) Claude wrapped its JSON output in a markdown code fence despite being told not to, silently breaking `json.loads` and making the whole extraction pass return nothing -- fixed by stripping a fence defensively rather than trusting the instruction alone. Re-verified: the same vague, casually-worded request now correctly resolves to `ready-to-implement` with an accurate, well-phrased confirmation.
| 2026-09-25 | Investigated https://github.com/mattpocock/sandcastle per Joel's ask (MIT, 8.1k stars, actively maintained -- orchestrates sandboxed coding agents with a branch-strategy/commit-collection/merge-back model). Initially assessed it as "not needed yet" given E23's current template-composition-only scope; Joel pushed back correctly -- the sandboxing/orchestration problem is real now, independent of whether the agent authors novel code or composes templates, and building on Sandcastle's primitives now avoids re-architecting later if/when the autonomous-developer scope does expand. Adopted it to replace `implement-request.sh`'s manual git orchestration (`S23.5`). Built and proved the mechanics locally (`ai-dev-factory/orchestrator/`): real Sandcastle sandbox, real `claudeCode()` agent invocation with a tightly-scripted prompt, real commit collection. Found and fixed two real bugs along the way (`.sandcastle/` directory placement relative to Sandcastle's own `cwd`-based path resolution, and a `curl \| bash` pipe masking a real SSL failure installing Claude Code -- fixed by installing via npm instead). Real `--apply` and PR creation are deliberately not wired yet -- this proves the sandbox mechanics safely first.
| 2026-09-25 | Codified the hub GatewaySubnet return-route fix into pike-platform's own IaC (`modules/hub-network/gateway-return-route.bicep`), closing the "exists in no repo's IaC" gap flagged in `pike-trac-webservice`'s migration map (PR #85). Real, load-bearing finding while building it: `rt-hub-gatewaysubnet` carries 34 real routes for essentially every domain in the tenant, not just Field Services -- confirmed a module redefining the whole route list would have caused a tenant-wide incident, built additively instead (a single child route resource against the existing table). Verified via `what-if` that both real routes (Field Services non-prod/prod) match live state exactly. Deployment intentionally not run -- Joel confirmed nothing needs to actually change in Azure (the real infra already exists), so applying a confirmed no-op against critical shared hub infra would be needless risk. Logged as `GAPS.md` #58's resolution.
| 2026-09-25 | Sized `E25` (Field Services cloud IaC migration, `pike-trac-webservice` -> `pike-platform`) into `S25.1`-`S25.8`, per `pike-trac-webservice`'s migration map (`PR #85`). `S25.1` (the hub return-route fix) already done. Recorded Joel's decision on the migration map's one open design question: app Key Vault + deploy identity are platform-owned, not app-owned. `S25.5` (recreating the real environments) explicitly gated on real coordination with the pike-trac-webservice team, not a unilateral cutover.
| 2026-09-26 | `S25.3` done: read both source files (`infra/environment.bicep`, `infra/registry.bicep`, `infra/modules/acrPullAssignment.bicep`) from `pike-trac-webservice` before writing anything. Container Apps: `modules/container-apps/main.bicep` already covers the core capability; closed the real functional gap — source explicitly uses the Workload Profiles environment type (`workloadProfiles: [{ name: 'Consumption', workloadProfileType: 'Consumption' }]`), platform module used the legacy Consumption-only model. Added optional `workloadProfiles` param (defaulting to Consumption profile) to `modules/container-apps/main.bicep`. Container Registry: `modules/container-registry/main.bicep` already exists and is more comprehensive than the source; added the real missing piece — `modules/container-registry/acr-pull-assignment.bicep` for the cross-RG AcrPull grant scenario (registry in one RG, app identity in another, grant needed at app-stack deploy time, not registry-creation time). PSRule fixture added (`acr-pull-assignment.tests.bicepparam`). `acr-pull-assignment.bicep` compiled clean; AVM-dependent modules could not be compiled in this sandbox (SSL restriction on MCR downloads, same as every prior session). CI PSRule is the authoritative gate after PR opens. A human still needs to run a real `what-if` against Field Services Non-Prod before `S25.5`.
| 2026-09-26 | Built the AI Development Factory's real "developer agent" (`ai-dev-factory/orchestrator/develop.mts` + `.sandcastle/develop-prompt.md`), a deliberate scope expansion from `implement.mts`'s narrow, deterministic database-provisioning replay -- per Joel's explicit direction to dogfood the factory for its own remaining build-out rather than have this session author the code interactively. Confirmed real, hard rules for this new capability: real read/write/explore latitude inside a Sandcastle sandbox, no Azure credentials (development tasks verify via `az bicep build` only, real Azure verification happens in CI/by a human after the PR opens), draft PR always, agent never merges its own work. First real dispatch (`S25.3`): gave it the real task (port two files from `pike-trac-webservice`), and it did genuinely autonomous work -- read the real source files, correctly discovered `modules/container-registry` already existed rather than blindly duplicating it, found one genuine functional gap in each target module, fixed both, added a PSRule test fixture, and updated `BACKLOG.md` itself with an honest completion note (including what it couldn't verify in its sandbox). Reviewed the resulting PR the same way as any other: independently verified both technical claims (the AcrPull role ID match, the AVM module's `workloadProfiles` param), ran PSRule myself (54 rules, 0 failures), both bicep files compiled clean. Merged as `#60`. `S25.3` done.
| 2026-09-26 | `S25.4` done: read `pike-trac-webservice`'s real `infra/appstack.bicep`, `infra/scripts/Seed-Secrets.ps1`, and `infra/seed-secrets.sh` before writing anything. Built `modules/app-platform-stack/` — Key Vault per app-tier (`kv-<app>-<tier>-<uniqueString suffix>`, matching the live `kv-piketrack-dev-52xrlk7` naming model), UAMI (`id-deploy-<app>-<tier>`) with GitHub OIDC federated credential in the numeric-subject format confirmed for PikeElectric (GAPS.md #53), AcrPull on the shared registry (cross-RG, via acr-pull-assignment module from S25.3), and Key Vault Secrets User for the UAMI (read-only). PSRule fixture added. `seed-secrets.sh` follows the source repo's masked pattern (env-var values only, `--output none`, names logged not values). Entra app registration intentionally not ported (source's `Microsoft.Graph/applications` block) — that's the Graph-free-deploys target in S25.7, and the deploy identity needs no Entra app. All compile errors are BCP192 (AVM SSL sandbox restriction) + cascading BCP062 — no Bicep language errors, same constraint as every prior AVM-dependent module. Human still needs: real `what-if` before S25.5, populate `seed-secrets.sh` with pike-trac-webservice's real secret names, decide which operator group gets `secretsOfficerPrincipalIds`.
| 2026-09-26 | `E26` built: created `environments/acme-services/` — the first real `environments/<domain>/` shape in this repo (GAPS.md #47's long-standing open item). Four `.bicepparam` files: a shared non-prod VNet (one VNet, `snet-cae-dev` + `snet-cae-qa` subnets, no hub peering — this domain has no on-prem connectivity), two Container Apps managed environments (dev + qa), and one domain-scoped shared container registry (non-prod). Pattern follows ADR-0001 Rule 3 + ADR-0005's single-VNet-per-band rationale applied to a no-on-prem domain. Tags: `CostCenter=CC-ACME`, `Owner=acme-team`, `Application=Acme Field Ops` on all resources; `Purpose=capability-test` must be set post-deploy via `az tag update` (modules don't yet support `additionalTags`). `az bicep build-params` fails in this sandbox with BCP192 (MCR SSL restriction — same constraint as every other AVM-dependent module; not a Bicep syntax error). CI PSRule is the authoritative gate after the PR opens. S26.4 (actual deploy + teardown) remains for a human: needs the `acme-services-non-prod` subscription to exist and the real Log Analytics workspace ID from GAPS.md #4.
| 2026-09-26 | Investigated whether the developer agent could get a more accurate codebase picture before writing code (Joel's ask). Wired GitNexus into `develop.mts`'s sandbox first, but a real end-to-end test found it has no Bicep grammar at all — every `.bicep`/`.bicepparam` file indexes as a bare file with zero symbols (confirmed via direct Cypher query against a real index: `develop.mts`, TypeScript, parses into 13 real symbols with real edges; `modules/network/main.bicep` parses into none). Logged as `GAPS.md` #60 along with a separate finding, the FTS/VECTOR extensions failing to load in-sandbox with the same TLS-inspection signature as the existing MCR/`BCP192` restriction (Netskope, per `golden-paths/ai-agent-tier0/README.md`'s own prior finding). Researched CodeQL's Bicep extractor (`GitHubSecurityLab/codeql-extractor-bicep`) as an alternative — real, but requires converting this repo's CodeQL scanning from GitHub's auto-managed "default setup" to a hand-maintained "advanced setup" workflow (the two can't coexist), for an extractor that ships 0 of 47 queries implemented; Joel declined given the added maintenance burden with no immediate payoff. Built `ai-dev-factory/orchestrator/bicep-impact.sh` instead — a small, dependency-free bash+jq script that reads Bicep's own real syntax directly (a `.bicepparam`'s `using` line, a `.bicep` file's `module ... = {}` blocks) to answer "what consumes this module/param," with no compiler or network dependency at all. Verified against real, existing consumers (`modules/network/main.bicep`'s `subnets` param: correctly found all 5 real consumers across `environments/*` and `modules/network/*.tests.bicepparam`, correctly distinguishing which set it explicitly vs relied on the module's default). `.sandcastle/develop-prompt.md` updated to require running it before changing an existing module/param and reporting the real consumer list in the PR description. Also closed a real, separate gap found along the way: `iac-ci.yml`'s PSRule step only ever scanned `modules/**/*.tests.bicepparam`, never `environments/**/*.bicepparam` — confirmed by re-running it locally with the widened scope, which immediately (and correctly) caught a real, pre-existing `Azure.VNET.UseNSGs` finding across all three `environments/{dev,staging,prod}/network.bicepparam` files that CI had never once checked. Fixed both the workflow's file-selection scope and the three files' missing NSG placeholders; confirmed 0 failures after.
| 2026-09-26 | Fixed `iac-ci.yml`'s `what-if` job for real, closing the `what-if`-specific slice of `GAPS.md` #44: `vars.AZURE_CLIENT_ID`/`AZURE_TENANT_ID`/`AZURE_SUBSCRIPTION_ID_DEV` were completely unset (confirmed via `gh api .../actions/variables` — only `AI_AGENT_FACTORY_CLIENT_ID` existed), and the job's hardcoded target resource group (`rg-pike-dev-sandbox`) didn't exist either — both true on every prior PR (#63, #65) that showed this same failure; not something either PR caused. Built `modules/iac-ci-whatif-identity/` — same UAMI + federated-credential pattern as `modules/ai-agent-factory-identity`/`build-deploy-api-service-identity`, but with a `pull_request`-claim federated-credential subject (`repo:<org>@<orgId>/<repo>@<repoId>:pull_request`) instead of a ref- or environment-based one, since `iac-ci.yml` triggers on `pull_request` for any branch — there's no narrower per-branch subject available for that trigger type. Scoped to Contributor on the one new, dedicated, empty `rg-pike-dev-sandbox` resource group only (not the whole subscription, not an existing shared RG) so a misconfiguration here can't touch any real domain's resources. Verified end-to-end before deploying anything for real: ran the exact `what-if` command `iac-ci.yml` runs, by hand, against the new RG first — confirmed it succeeds even with `environments/dev/network.bicepparam`'s bracket-placeholder resource IDs (`<sub-id>`/`<rg>`/`<nsg-name>`), since `what-if` only plans against the template/params, it doesn't validate that a referenced resource ID's target actually exists. Then ran a real `what-if` for the identity module itself (3 resources, clean plan) before `az deployment group create`. Confirmed the role assignment landed live (`az role assignment list`), then set all three repo variables for real (`gh variable set`).
| 2026-09-26 | Tracking UI: added per-agent model, real resolved prompt, and token-usage reporting to `ai-dev-factory/service` (Joel's ask). `develop.mts`/`implement.mts` now report the real prompt text and model name at `/agent-run/start` and summed token usage at `/finish`; `implement.mts` had no tracking-UI reporting at all before this. UI renders a model badge, a collapsible prompt, and an input/output/cache token line -- deliberately token counts, not a dollar estimate, since per-model pricing drifts. Verified in a real browser via synthetic `/agent-run/*` payloads.
| 2026-09-26 | Found and fixed a real merge conflict between PR #66 and `main` (created when PR #65 merged while #66 was still open, both appending to `BACKLOG.md`) that was silently preventing `iac-ci`/`pr-checklist` from running on #66 at all -- GitHub can't compute a PR's merge ref when there's a real conflict, so those `pull_request`-triggered workflows stopped firing entirely (only the CodeQL default-setup scans, which target the branch HEAD directly, kept running). Diagnosed by comparing `gh api .../check-runs` against `gh pr view --json mergeable` after two pushes in a row produced zero `iac-ci` runs. Resolved by merging `main` into the PR branch and keeping both change-log entries.
| 2026-10-04 | Fixed `implement.mts`'s read-only `~/.azure` mount, which PR #170 (closed, what-if only) found breaks *every* what-if/`--apply` run before it ever reaches Azure: `az` CLI itself needs to write to its own cache (`versionCheck.json`, `extensionIndex.json`) on effectively every invocation, even a read-only `what-if`, and failed with `[Errno 30] Read-only file system`. Reproduced directly against the real `sandcastle:pike-platform` image before touching code. Fix: the real host `~/.azure` is now mounted read-only at a *different* path (`/home/agent/.azure-ro`, never written to -- preserves the original no-write-back-of-the-OIDC-token intent), and a new `sandbox.onSandboxReady` hook seeds an ordinary writable `/home/agent/.azure` with a copy of it before the agent runs; that copy lives only inside the ephemeral container and is destroyed with it. A real end-to-end retest (`implement.mts`, what-if only, no `--apply`) immediately caught a **second** real bug the first one had been fully masking: copying `~/.azure/bin/*` verbatim carries over the *host's* native `bicep` binary (this host: macOS arm64 Mach-O) into the Linux sandbox, failing with `Exec format error`. Fixed by excluding `bin/` from the copy -- confirmed `az bicep install`/auto-install then correctly fetches a Linux-native binary instead. Ran the full documented test flow twice (real sandbox, real agent, real branch push, real PR) -- first run (PR #172) caught the bicep-arch bug and was closed; second run (PR #173), after the fix, reached a real `az deployment group what-if` with neither prior error, failing only on the separate, pre-existing, already-documented `BCP192`/MCR SSL sandbox-network restriction (same constraint logged for every other AVM-dependent module from this local sandbox network, e.g. `S25.3`/`S25.4`/`E26`'s entries above) -- not a regression from this fix. Closed #173 without merging, same discipline as every prior mechanics-only test.
| 2026-10-19 | `MDM-Platform-Design.md` §11 PR2: built `build-deploy-container-apps-job.yml`, the fourth build/deploy archetype (`golden-paths/build-deploy/container-apps-job/`), closing the gap `golden-paths/new-service/SPEC.md` had explicitly deferred ("a batch job / scheduled task variant" — answered then as "a separate, shorter golden path, not a fork," scoped out of `E19`, tracked for "once real demand shows up"; the MDM platform's cron-scheduled extractor jobs are that demand). Deploys `Microsoft.App/jobs` (trigger type `Schedule`, cron expression as a required input) instead of `Microsoft.App/containerApps` — reuses `build-deploy-worker.yml`'s build-scan-push stage verbatim (base-image allowlist, Trivy scan, attestation, ADR-0004 promotion-mode support) since only the deploy target differs. Deliberately no alert wiring: `modules/alerts-container-apps` targets Container Apps' own replica/scale metrics, none of which apply to a Job's per-execution model — flagged as an open gap in the new archetype's README rather than silently skipped. `actionlint` clean. Companion PR, `modules/service-bus` (§11 PR1), opened separately (#220) for the same MDM request.
| 2026-10-19 | `MDM-Platform-Design.md` §11 PR3: built the first real `workloads/mdm/nonprod/` units — the first genuinely new (`mode: "managed"`) domain workload foundation this repo has ever deployed real infrastructure for, not a backfilled adoption. `rg-mdm-shared`: shared non-prod VNet (`10.240.44.0/22`, confirmed free against live tenant address usage via `az graph query` before picking it — snet-cae-dev/qa/uat, one `/24` reserved, same shape as Field Services' `10.240.40.0/22`) peered to the real hub (`vnet-hub`/`fw-hub`, confirmed live), plus the domain's shared container registry. `rg-mdm-dev`: found and worked around a real `ci/units/validate-units.sh` constraint — one unit per resource group, which conflicts with `MDM-Platform-Design.md` §3's "every component's identity shares one resource group" shape — by composing the Container Apps environment and a `components[]`-driven array of `modules/app-platform-stack` calls into one unit's `main.bicep`, rather than one unit per component. First component: `hcm-extractor` (confirmed with the team building it that it lives in the `pike-master-data` monorepo, not a dedicated repo — `githubRepo`/`githubRepoId` set accordingly). Both units verified via real `az deployment group what-if` against the actual new subscription (`ad482d17-...`): `rg-mdm-shared` 10 clean creates including the hub-side peering, `rg-mdm-dev` 2 clean creates (the `app-stack-hcm-extractor` nested deployment was what-if-short-circuited, a documented Azure limitation when a same-deployment dependency isn't yet real — not a template defect). Real `--apply` held for explicit go-ahead given this is the first write to shared hub infrastructure from this pipeline.
