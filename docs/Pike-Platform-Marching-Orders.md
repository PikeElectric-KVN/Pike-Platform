# Pike Platform Engineering: Where We're Going, How Fast, and Why

**Status:** Direction is decided. Approach on several pieces is genuinely open — see "What's Open" below.
**Audience:** Pike engineering org (100+ engineers, multiple products).
**Owner:** Platform Engineering (new, standing up per this doc).
**How to respond:** Read the whole thing before reacting to any one piece. If you disagree with something in "Decided," don't argue it in a comment thread — write a one-page counter-proposal per the process at the end. If you have a better answer for something in "Open," that's exactly where we want it.

---

## TL;DR

We're standing up a dedicated platform engineering team and rebuilding how code moves from idea to production on Azure. The target: a developer can request a new service, get it provisioned, secured, cost-checked, and observed automatically, and ship to production the same week — without filing a ticket. We're doing this because Gartner's data says 80% of large engineering orgs will have a platform team by 2027, but fewer than 30% get measurable value from it, and the difference is almost entirely execution discipline, not tooling. This doc is the execution discipline. Phase 0 starts now and has a hard external deadline (more below). Full operating model targeted in 6 months.

---

## Why now, and why this shape

Pike is past the size where ad hoc infrastructure practices scale. At 100+ engineers across multiple products, every team solving provisioning, security, and deployment independently is not a diversity-of-approaches strength — it's duplicated effort and inconsistent risk. That's the problem platform engineering exists to solve, and the data on how to solve it well is now unambiguous enough to act on rather than debate from first principles.

Three things are true and worth stating plainly because they justify everything downstream:

**A platform team without product discipline is a cost center that doesn't pay for itself.** The 80%-adoption-30%-success gap isn't a tooling problem. Every write-up of what separates the successful 30% says the same thing: they run the platform like a product — a roadmap, a backlog, measured developer satisfaction, and the discipline to say no to scope that doesn't leverage. We are committing to that model from day one, not retrofitting it after the first reorg.

**Security and cost bolted on after the fact get routed around.** Compliance rates run 60–75% when security is a gate developers have to satisfy, and 95%+ when it's a capability the platform provides by default. Same logic for cost — teams that see cost in the PR before they deploy over-provision at half the rate of teams that find out from the invoice. We are building both in from the start, not adding them once teams complain.

**AI is already writing our infrastructure code whether we govern it or not.** Industry-wide, AI coding tool adoption runs around 97% and governance of that usage runs around 30%. That gap is a foreseeable incident. We're closing it in Phase 1, not after something breaks.

None of this is Pike-specific insight — it's what Stripe, Netflix, Spotify, and most engineering orgs above 100 people have converged on over the last two years. We're not experimenting; we're catching up to a known-good pattern.

---

## Where we're going

The target state, in one sentence: a developer's request for a new service or environment triggers an automated path through provisioning, security, cost, and testing, lands in production behind a canary, and shows up on a dashboard with an owner — with no ticket, anywhere, in that path.

Structurally, that's five stages a request moves through, sitting on two things that apply at every stage:

```
   REQUEST → PROVISION → BUILD & REVIEW → DELIVER → OPERATE
   (portal,   (Bicep +    (policy-as-code,  (GitOps +   (Azure Monitor,
   golden      AVM, on     AI-assisted       canary,     SLOs, on-call,
   paths)      landing     review)           auto-       DORA/DX
                zone)                        rollback)   metrics)

   ── applies at every stage above ──
   Security & supply chain · FinOps/cost · Governed AI · Identity & access

   ── underneath all of it ──
   Azure Landing Zone: management groups, Entra ID, network, policy inheritance
```

Each stage is gated by the one below it. A request can't skip a layer, and no developer has to think about more than one layer at a time. Platform Engineering owns the foundation, the cross-cutting capabilities, and the golden paths. Application teams own everything that happens inside a golden path once they're on it.

---

## Decided — not up for relitigating

These four are settled. If you have concerns, they belong in the counter-proposal process below, not a hallway conversation.

**1. We stay on Bicep. We adopt Azure Verified Modules (AVM).**
Microsoft unified module governance across Bicep and Terraform through AVM — the thing that used to make Terraform the safer enterprise choice no longer differentiates the two. Bicep additionally gets us day-one support for new Azure services with no state file to manage. A Terraform migration would cost us multiple quarters for a benefit — multi-cloud flexibility — we don't currently need. This has a forcing function attached: **the classic ALZ-Bicep module was pulled from Microsoft's accelerator in February 2026 and the repo archives in February 2027.** Migrating our platform code onto AVM is not optional and not later — it's Phase 0. We will revisit Terraform only if a real multi-cloud requirement shows up; until then this isn't a live debate.

**2. Platform Engineering is a dedicated team, not a rotation or a side project.**
5–15 engineers plus a product manager, reporting distinctly from application teams. We will scope ruthlessly: this team owns the ~20% of capabilities that make everyone else faster, and nothing else. The moment platform work becomes >80% interrupt-driven tickets, we've failed at this and will course-correct publicly, not quietly.

**3. Security, cost, and AI review are capabilities the platform provides, not gates teams satisfy.**
Secrets get auto-provisioned and auto-rotated. Network policy gets auto-generated default-deny. Cost estimates show up in the PR, not the invoice. AI can draft and can flag issues, but policy-as-code and a human reviewer are mandatory before anything reaches production — no exception for AI-authored changes, and no exception for changes that pass every automated check. This is where we're most exposed if we get it wrong, so it ships in Phase 1, immediately after the AVM migration starts.

**4. Every infrastructure change is a pull request. No console changes to shared or production resources, ever.**
This isn't new, but it's being enforced structurally now, not just written in a wiki.

---

## How fast, and why that pace

| Phase | Timing | What ships | Why this pace |
|---|---|---|---|
| **0** | Weeks 1–6 | AVM migration for foundational resources (networking, storage, Key Vault) | External deadline (Feb 2027) makes this non-negotiable and first |
| **1** | Weeks 4–12 | Policy-as-code, supply-chain security (signing, SBOM), Entra + PIM formalized | AI-governance gap is a live risk; this can't wait for the portal to exist |
| **2** | Months 2–6 | Golden paths from the top 5 ticket types, portal live (Port), platform team staffed | Building the portal before the golden paths is the #1 way platform teams fail — we're sequencing to avoid that specific mistake |
| **3** | Months 3+ | Canary/rollback, feature flags, cost-in-PR | Needs the pipeline foundation from Phase 1 to have anywhere to hook into |
| **4** | Months 3+ | Governed AI assistance, conversational platform Q&A | Deliberately after policy-as-code exists, not before |
| **5** | Month 1+ | Observability, DORA + developer-experience dashboards, ROI tracking | Starts immediately so we have a baseline before anything else changes |

Six months to a working operating model is aggressive but not invented — it matches what orgs at our scale report when they sequence correctly. The most common way to blow this timeline is building the portal first and the golden paths never, so that's the mistake we're explicitly sequencing around.

---

## What's open — this is where we want your answers, not just your reactions

**Portal: Port (SaaS) vs. Backstage (self-hosted).** Leaning Port to get golden paths live fast without spending platform-team capacity running Backstage. If you think Backstage is right from day one, make the case — specifically, tell us what capability we'd lose with Port that's worth the build/maintenance cost.

**Which five tickets become the first golden paths.** We haven't audited the queue yet. If you already know what your team files tickets for most, that's direct input, not a suggestion box comment — bring the actual numbers.

**Team topology as we scale past 500 engineers.** Federated model (central platform team + embedded platform engineers per vertical) is the standard next step, but "when exactly" is unresolved. If your team is straining against the dedicated-team model before headcount gets there, say so.

**Specific golden path design.** The five paths themselves — what a "new service" scaffold actually contains, what the escape hatch looks like — are not designed yet. This is real engineering work, not a rubber-stamp exercise, and it's the highest-leverage place for people outside Platform Engineering to shape the outcome.

---

## If you disagree

Say so — in writing, not in a thread. If it's about something in "Decided": write a one-pager stating the alternative, what it costs, what it buys us that the current plan doesn't, and what evidence changed since this doc was written. Bring it to Platform Engineering's weekly review. We will read it fully before responding, and we will change course if the argument is better than the one here — but we won't relitigate a decided item in a comment thread or a hallway.

If it's about something in "Open": just tell us. That's what that section is for.

---

## Reference

*Kept short deliberately — this is context, not the point of the document.*

**Stack:** Bicep + AVM (provisioning) · ArgoCD/Flux (delivery) · AKS (runtime) · Azure Monitor + Grafana (observability) · Azure Policy/OPA + Key Vault + Trivy + GitHub Artifact Attestations (security) · Azure Cost Management + Infracost (FinOps) · Copilot/Claude Code (AI assistance).

*2026-09-15: "Sigstore/Cosign" refined to "GitHub Artifact Attestations" — same underlying Sigstore-based provenance, but GitHub's native GA feature (`actions/attest-build-provenance`) rather than self-managed Cosign, per the decision to lean GitHub-native given Pike already runs GitHub in-house (see `BACKLOG.md` E5, `GAPS.md` #33). This is a reference-table refinement, not a change to anything in "Decided."*

**Metrics we're tracking from day one:** deploy frequency, lead time, change-failure rate, MTTR (DORA) · developer NPS, time-to-first-deploy, golden-path adoption (developer experience) · cost per engineer, waste reduction (FinOps) · policy-as-code compliance rate (security).

**Glossary:** AVM = Azure Verified Modules, Microsoft's unified IaC module standard for Bicep and Terraform. Golden path = an opinionated default workflow with a documented escape hatch. GitOps = Git as source of truth, reconciled by a controller rather than pushed to. Canary = expose a new version to a small slice of traffic before full rollout. SBOM/SLSA = software bill of materials / supply-chain integrity framework. DORA = the four delivery metrics from Google's DevOps Research and Assessment program.
