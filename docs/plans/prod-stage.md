# Prod stage: deploy prod through the pipeline, from a git tag

**Status:** plan; D1–D5 decided by Joel 2026-11-11 (section 6) · **Level of this doc:** L0 · **Date:** 2026-11-11

**Source:** Joel, 2026-11-11, on pdf-extractor prod (#351, #338): "this
needs to be deployed through the pipeline. It should be required to have a
git tag before it could be deployed to prod". GAPS #148 (no prod deploy
stage or identity); plan F4; ADR-0008 §2–§3 and decision C, which already
define the prod identity and environment.

Nothing in this plan has been built, and no Azure or GitHub change has been
made.

---

## 1. Recommendation in one paragraph

Merging a prod unit to `main` **previews it and deploys nothing**. A prod
deploy happens only when someone pushes a **`prod/` tag** on a commit
that's already on `main`. A new workflow, `deploy-prod.yml`, then:
1. works out the prod units changed since the previous `prod/` tag;
2. re-runs their what-if as the plan identity;
3. waits for approval on the `prod` GitHub environment, which only accepts
   `prod/*` tags;
4. deploys as **`id-iac-deploy-workloads-prod`** (ADR-0008), which holds
   Contributor only on each granted prod resource group.

The app side follows the same rule: pdf-extractor's promotion to prod runs
only from a **version tag in the app repo**, and only if uat is running that
tagged commit's image. pdf-extractor is the first user, and every later prod
unit and app follows the same path.

## 2. Verified facts (2026-11-11)

| # | Fact |
|---|---|
| F1 | `deploy-units.yml` runs on push to `main` and always skips prod and global waves ("no deploy identity exists yet"). `deploy-plan.sh` already marks the prod wave `requiresApproval`. |
| F2 | ADR-0008 already decides: `id-iac-deploy-workloads-prod` (trust `environment:prod`, Contributor on each Prod RG its grant names); the `prod` environment with 1 reviewer from a cloud-team **team**, **prevent self-review** on (decision C, the four-eyes control). |
| F3 | The repo's GitHub environments today are alert-fire-test, dev, nonprod, nonprod-onboarding, plan and platform. There is **no `prod`** environment. |
| F4 | #351 (`rg-pdf-extractor-prod`, stage `prod`) is `app-platform-stack` pointed at the Field Services prod platform: `cae-fieldservices-prod-eastus2-001` (`rg-fieldservices-prod`), `crfieldservicesprodeastus2001` (`rg-fieldservices-shared-prod`), `log-fieldservices-prod-eastus2-001`, all declared by adopted units, in Field Services - Prod `368a720d-…`. |
| F5 | #338 adds the "Azure - Field Services Prod Secrets Officers" group. #351's `secretsOfficerPrincipalIds` waits on it. |
| F6 | The app's prod promotion (aep-oncor-pdf-extractor #40, open) is `workflow_dispatch`. It copies uat's running image to the prod registry and deploys it, behind the app repo's `prod` environment. There's no tag requirement. |
| F7 | `domains/field-services.json` has no prod tier, so requests can't render prod. #351 is a hand-written unit. That's fine for this plan; prod requests are a later step. |

## 3. Platform side (pike-platform)

| # | PR | Level | Applied by |
|---|---|---|---|
| **PS-1** | **Prod deploy identity:** `id-iac-deploy-workloads-prod`, a module like the non-prod one, with one federated credential for `repo:PikeElectric/pike-platform:environment:prod`. Location per D1. | **L3** | Joel, once (bootstrap) |
| **PS-2** | **Prod grant module + pdf-extractor instance:** `iac-deploy-workloads-prod-rg-grant`, copied from the non-prod one. It creates `rg-pdf-extractor-prod` with its tags, then grants Contributor and the conditioned RBAC Grantor on it, and the conditioned Grantors on the prod registry and Container Apps environment groups. Adds `ci/units/granted-prod-units.txt`. | **L3: prod RBAC** | Joel, per app (D2) |
| **PS-3** | **`deploy-prod.yml`**, triggered on `push` of tags `prod/*`. It: (a) refuses a tag whose commit isn't on `main`; (b) plans the prod units changed between the previous `prod/` tag and this one (`affected-units.sh --base`); (c) runs the what-if re-check as `id-iac-plan-main`; (d) deploys in environment `prod` as the prod identity, granted units only; (e) writes a summary with the tag, units and stack results. `deploy-units.yml` keeps skipping prod, and its summary says "deploys on the next `prod/` tag". | L2 (the release mechanism for prod) | pipeline |
| **PS-4** | **The `prod` GitHub environment:** deployment refs = **tags matching `prod/*` only**, no branches; required reviewers per D3; prevent self-review per D3; vars `AZURE_DEPLOY_PROD_CLIENT_ID` and `AZURE_TENANT_ID`. Set through the API, with a `repo-settings` test pinning it. | L2 | me (API), after D3 |
| **PS-5** | **pdf-extractor prod:** rebase #351 (fill `secretsOfficerPrincipalIds` once #338's group exists) and #338. Merge both: a preview only. Joel pushes `prod/2026.11.NN-1` and approves, and the pipeline deploys `rg-pdf-extractor-prod`. | normal | pipeline |

The **tag format** is `prod/YYYY.MM.DD-N`, an annotated tag whose message
says what's going to prod. Tags are protected by a tag ruleset (D4), so only
the cloud team can create `prod/*`.

## 4. App side (aep-oncor-pdf-extractor, after PS-5)

| # | Change | Notes |
|---|---|---|
| **PA-1** | `promote-prod.yml` triggers on `push` of tags `v*` (semver, for example `v1.4.0`), not `workflow_dispatch`. | One rule, the same for every app |
| **PA-2** | Before promoting, it checks that uat runs exactly the image built from the tagged commit (the image tag is the commit SHA). A mismatch fails with "tag the commit uat is running". So prod always gets what uat tested, and the tag names it. | Keeps #40's "promote uat's bytes" design |
| **PA-3** | The app repo's `prod` environment: deployment refs = tags `v*` only, required reviewer, prevent self-review (D3). | The app repo's settings |
| **PA-4** | Prerequisites #40 already lists: the prod Entra app registration (in #351) and the prod session share (#349). | #349 needs its own look |

## 5. What this doesn't do

- **Prod onboarding automation:** new prod resource groups and grants stay
  a cloud-lead step per app (D2), the way non-prod was before O1–O8.
- **Prod in requests:** that needs a prod tier in `domains/field-services.json`.
  It's a follow-up once the first prod unit has gone through.
- **Prod for other domains:** each gets its own grants as its apps arrive.

## 6. Decisions for Joel

| # | Decision | Recommendation → **Joel's decision (2026-11-11)** |
|---|---|---|
| D1 | Where the prod deploy identity lives | Same place as the non-prod one for now (`rg-pike-dev-sandbox`), moving to the platform management subscription with its siblings later (ADR-0008 decision D). An honest note: a prod identity in a non-prod subscription is weaker isolation. The alternative is a new `rg-platform-iac-identities` in Field Services - Prod now. |
| D2 | Who applies a prod app's resource group + grants | You, once per app, from the reviewed grant instance (prod RBAC stays human: ADR-0008 decision C). A prod onboarding identity can come later. |
| D3 | Prod approvers and self-review | ADR-0008 says a cloud-team team with **prevent self-review on**. You're the only approver for now, and prevent self-review would stop you approving a tag you pushed yourself. Recommended: a `prod-approvers` team of you plus one other person, with prevent self-review **on**, so the person who tags isn't the person who approves (SOC four-eyes). If no second person is available yet, self-review stays allowed and that's recorded as a SOC exception until there is one. |
| D4 | Who may create `prod/*` tags | A tag ruleset: only `cloud-engineers` and admins can create `prod/*` and `v*` tags, and no one can update or delete them. |
| D5 | App tag scheme | Semver `v*` in app repos. pdf-extractor first, then the template repos. |

**Decided 2026-11-11:**
- **D1:** next to the non-prod identities (`rg-pike-dev-sandbox`), as recommended.
- **D2:** Joel applies each prod app's resource group and grant, as recommended.
- **D3:** **Joel alone approves for now, with self-review allowed.** That's a recorded SOC exception: the person who pushes a `prod/` tag can also approve it until a second approver joins. Revisit when one does. The PR review on `main` is still a separate approval.
- **D4:** add the tag ruleset (`prod/*` and `v*`: create only by `cloud-engineers` and admins; no update or delete), as recommended.
- **D5:** semver `v*` tags in app repos, pdf-extractor first, as recommended.
