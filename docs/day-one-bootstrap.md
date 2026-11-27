# Day-One Bootstrap Checklist

Ordered. Each step assumes the previous one is done — don't skip ahead even
if a later step looks independent, because policy inheritance and RBAC
scoping both depend on the management-group hierarchy existing first.

**This is a brownfield environment with an active SOC 1 posture and SOC 2
underway — Phase -1 below is not optional preamble, it's load-bearing.**
Skipping it and going straight to Phase 0 risks creating a compliance
evidence gap in an environment that's already being audited.

## -1. Discovery, inventory & compliance coordination (do this FIRST)

- [ ] Loop in whoever owns the SOC 1/SOC 2 audit relationship before
      touching any existing subscription — see `docs/compliance-considerations.md`.
      Agree a change window; don't restructure RBAC/policy on existing
      resources mid-audit-period without their sign-off.
- [ ] Inventory every existing Azure subscription: what's in it, what
      management group (if any) it currently sits under, who has access
      today, and which are SOC-1-in-scope
- [ ] Map the IP address space already in use across existing resources —
      the 10.10/10.11/10.12 ranges in the deployment units' network
      params (`workloads/*/*/*/main.bicepparam`, formerly
      `environments/*/network.bicepparam`) are placeholders for a NEW workload and may collide with something
      that already exists. Confirm before deploying anything.
- [ ] Run a baseline security assessment (Defender for Cloud, or whatever
      Pike already has) against existing resources — know the current
      posture before layering new policy on top
- [ ] Confirm current spend/cost baseline for existing subscriptions
      before FinOps guardrails go in, so "waste reduced" is measured
      against a real number, not a guess
- [ ] Get an explicit Log Analytics retention period agreed with the
      audit owner (see compliance-considerations.md) — this affects the
      landing zone deploy in step 5 below

## 0. Prerequisites (should already be true by this point)

- [ ] This repo's modules have been compiled (`az bicep build`) and
      `what-if`'d against a sandbox subscription at least once
- [ ] GitHub repo exists, CI is green on a test PR
- [ ] `docs/rbac-design.md` and `golden-paths/new-service/SPEC.md`'s open
      questions have actual answers, not placeholders

## 1. Identity foundation (Entra ID)

- [ ] Create the break-glass emergency-access account (do this before
      anything else touches Conditional Access — see rbac-design.md)
- [ ] Configure Conditional Access baseline (MFA required, legacy auth
      blocked)
- [ ] Create the Entra ID groups per `docs/rbac-design.md`'s naming pattern
- [ ] Configure PIM for the eligible-role groups (contributor+ in
      staging/prod)
- [ ] Create the app registration + federated credential for GitHub Actions
      OIDC (this unblocks CI actually running against real subscriptions,
      not just sandbox)

## 2. Management group hierarchy

- [ ] Create `pike-root` → `pike-platform` / `pike-landing-zones`
      → `pike-corp` / `pike-online` per the hierarchy in rbac-design.md
- [ ] Assign the baseline Azure Policy initiative (Security Benchmark) at
      `pike-root` so it inherits everywhere before anything else deploys

## 3. Subscription vending

- [ ] Create dev/staging/prod subscriptions for the first product, under
      the correct management group
- [ ] Move sandbox testing over to the real dev subscription; retire the
      personal/sandbox one for this purpose (keep it for future local
      experiments, just stop treating it as "dev")

## 4. Policy assignment

**Brownfield rule: every policy below starts in Audit mode, no exceptions,
regardless of what its default parameter says in this repo.** This
environment has existing resources that predate this platform effort —
assigning any policy as Deny on day one will either break something
already running or silently fail to catch what it should. Audit first,
review what it would have caught, remediate existing resources, then
flip to Deny on a schedule you control.

- [ ] Assign `policies/require-tags.json` at `pike-root`, mode: Audit —
      let it run for a week and see what it would have blocked before
      flipping to Deny
- [ ] Assign `policies/allowed-locations.json` at `pike-root`, mode: Audit
      initially even though the default in this repo is Deny — confirm no
      existing resource lives outside the approved regions first
- [ ] Assign `policies/deny-public-network-prod.json` at `pike-online`
      only, mode: Audit
- [ ] Assign `policies/audit-diagnostic-settings.json` at `pike-root`
      (already Audit by design)

## 5. Landing zone deploy

- [ ] Run the Azure Landing Zone accelerator (Bicep + AVM) for networking
      (hub-spoke), the central Log Analytics workspace, and the hub
      resources
- [ ] Update the deployment units' `main.bicepparam` files
      (`workloads/`, formerly `environments/`) with the real Log Analytics
      workspace resource ID (replace the placeholder)

## 6. First real deploy

- [ ] Deploy `modules/network` into the real dev subscription via the
      CI/CD pipeline (not manually — this is the first real test that
      `deploy-units.yml`'s OIDC auth actually works end to end)
- [ ] Confirm the deployed VNet shows up with correct tags and diagnostics
      flowing to the central workspace

## 6.5 Sandbox branch (can happen in parallel with step 6)

- [ ] Pike's billing agreement type is **confirmed**: Microsoft
      Customer Agreement, verified directly via the
      `Microsoft.Billing/billingAccounts` API (`GAPS.md` #13) — this
      corrects an earlier, incorrect EA conclusion that had relied on
      a legacy per-subscription `quotaId` field. Still needed: decide
      which of Pike's two Invoice Sections `vend-subscription.yml`'s
      automation identity should get Contributor on (or the narrower
      "Azure subscription creator" role) — Contributor at the Billing
      Account level, once granted, already covers this without any
      further per-section delegation.
- [ ] Create the `pike-sandbox` management group as a sibling of
      `pike-landing-zones`, per `docs/environment-strategy.md`
- [ ] Confirm hub network peering configuration explicitly excludes any
      future sandbox VNets — this is the actual isolation boundary, verify
      it, don't assume it
- [ ] Bundle `policies/sandbox-baseline.json` into a policy initiative
      (doesn't exist yet — see GAPS.md #17) and assign at the
      `pike-sandbox` management group
- [ ] Per-individual-vs-per-team is **decided** (both, self-service —
      GAPS.md #15) and budget-breach behavior is **decided** (alert-only,
      `modules/sandbox-budget-alert` — GAPS.md #16). Still open: the
      actual budget cap dollar figures (module takes them as parameters
      on purpose; no agreed number yet).
- [ ] Dry-run `vend-subscription.yml` once, end to end — including the
      real `subscription-alias.bicep` creation step — for a single test
      sandbox before offering it as a self-service option to anyone

## 7. Only after all of the above

- [ ] Start on the golden path build (Section "What's Open" in the
      marching-orders doc) — portal selection and the first golden path's
      actual scaffold
