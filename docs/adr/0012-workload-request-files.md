# ADR-0012: Workload Request Files Generate Deployment Units

**Status:** Accepted (2026-11-06). Proposed 2026-10-28. The generator and the Field Services topology are built; no app has moved to a request yet.
**Date:** 2026-10-28
**Deciders:** Joel Schrock; the cloud team (CODEOWNERS)
**Related:** ADR-0007 (deployment units), ADR-0011 (app-team-authored
changes, draft), `modules/app-platform-stack`, `platform-mcp/`

## Context

Every app on the platform gets the same thing per environment: the
`modules/app-platform-stack` unit. That's a resource group with the app's
Key Vault and GitHub OIDC deploy identity, attached to the domain's shared
Container Apps environment, registry and workspace. Today each environment is
a hand-written unit. pdf-extractor's dev, qa and uat units are 3 `unit.json`
files and 3 `main.bicepparam` files that differ in 5 lines. Each one pastes the
domain's workspace resource ID, registry and environment names, the GitHub
org ID, the repo ID and Entra object IDs.

So adding an app means an infra engineer copies a unit and edits IDs. App
teams can't do it themselves, and an AI assistant has nothing to target
except "copy a similar folder". The app's real decisions are its name,
environments, tags, repo and who manages its secrets. Those decisions are
scattered among platform topology the app team shouldn't need to know.

The architecture review (2026-10-28) proposed two changes. The first is a
request file per workload. The second, which the first depends on, is a domain
topology module that answers "where does a tier's app attach?" in one place.

## Decision

1. **Workload request file:** `workload-requests/<domain>/<workload>.json`
   ([schema](../../workload-requests/request.schema.json)). It holds only the
   app's decisions: `workload`, `applicationName`, `owner`, `costCenter`,
   `environments`, `githubRepo` and `secretsOfficers`. Unknown fields are
   rejected, so there are no raw SKUs, IDs or escape hatches.
2. **Domain topology:** `domains/<domain>.json`
   ([schema](../../domains/domain.schema.json)). For each tier it gives the
   subscription, stage, `dependsOn` and the shared pieces apps attach to. It is
   cloud-team owned (CODEOWNERS). A tier missing from the file can't be
   requested, which is how "not set up yet" is said.
3. **Generator:** `ci/units/generate-from-request.sh` expands a request into
   ordinary units at `workloads/<domain>/<stage>/rg-<workload>-<env>/`. **Units
   stay the deploy interface. ADR-0007 is unchanged**: one unit per resource
   group, committed, what-if gated and deployed by `deploy-units`. The request
   is a level above units. It replaces hand-copying, not units.
   *Amended 2026-11-06 (D-ENGINE):* the generator is implemented by the
   request engine, `platform-mcp/pike_request_engine`; the script is its CLI.
   *Amended 2026-11-06 (D-COMPONENTS):* a workload has components; see
   [Workload components](#workload-components-d-components-2026-11-06).
4. **Generated units are marked and checked.** Their `main.bicepparam` starts
   with a `GENERATED` header. `iac-ci`'s lint job runs `--check`, which fails
   if a generated unit is missing, stale or hand-edited, or has lost its
   request. The generator never overwrites a hand-written unit.
5. **Generation is offline.** The GitHub repo ID and the Entra object IDs are
   looked up once by `--resolve` (`gh api`, `az ad`) and written into the
   request. App teams name a repo and a group, never an ID, and CI checks
   without credentials.

## Options considered

- **Keep hand-written units (status quo).** It works, but every app is an
  infra-engineer task, which is the bottleneck this is meant to remove.
- **One parameterized `main.bicep` driven by a config file at deploy time**
  (the pike-infra-eaas approach). This loses what ADR-0007 bought: per-unit
  what-if, deployment stacks, change-scoped deploys and a reviewable diff of
  exactly what deploys. The config would become the only record, and a
  template that takes everything as parameters becomes impossible to review.
- **Generate at deploy time without committing units.** This is simpler to
  author, but the PR would no longer show the exact params that deploy, and
  the what-if gate and `affected-units.sh` would need to learn about requests.
  Committing the output keeps every existing tool working unchanged.
- **Chosen: request in, committed units out, with a check that keeps them in
  step.**

## Consequences

- Adding an app is a short JSON file plus a regenerate. That makes it
  something an app team or an AI assistant can author, in line with
  ADR-0011, and `platform-mcp` can write the request instead of describing
  it.
- Equivalence is proven. Requests written for pdf-extractor and
  ops-request-assistant regenerate their existing units exactly (same
  `unit.json`, same params; the Pester suite asserts it). So moving an existing
  app to a request is a no-op in Azure. The move itself is a deliberate PR:
  delete the hand-written units and add the request and generated units, and
  the what-if gate confirms zero change.
- Topology lives in one place per domain. When a workspace or environment
  moves, editing `domains/<domain>.json` and regenerating updates every app.
  Later, the domain file can be produced from landing-zone outputs without
  changing the request format.
- Scope for now is the app platform stack only. Databases still go through the
  database-request golden path, which deploys from the app's repo. Bringing
  them into requests is a separate change: they'd become units too (review
  candidate 3).
- Only Field Services dev, qa and uat have topology. Prod is left out
  deliberately until app units deploy there (GAPS #148). *Update
  2026-11-16 (F4): Field Services has a prod tier; the engine renders prod
  units and their hand-applied grants.*

## Resolved decisions (2026-11-06)

- **Existing apps:** pdf-extractor and ops-request-assistant stay hand-written
  for now; requests are for new apps first. They move after the request
  engine (implementation plan F2) lands, as one PR whose what-if shows zero
  change.
- **Who authors `workload-requests/<domain>/`:** the cloud team, for now.
  App-team request PRs can qualify for ADR-0011's merge policy in non-prod
  only (implementation plan G2), but that takes effect with the ADR-0011 §4
  amendment and its policy-script change, not with this ADR.
- **Next domain with topology:** whichever domain's next app asks for it.
  MDM doesn't fit the request shape yet: it runs many components in one
  unit. The request can now say that (D-COMPONENTS, below), but rendering it
  waits for the workload-stack module.

## Workload components (D-COMPONENTS, 2026-11-06)

Implementation plan F3, from review candidate 4. A request names a
**workload**, and the workload has **components**: its deployable parts.

- **Workload level** keeps what the workload decides or owns: name, tags,
  environments, repo, secrets officers, and (when those capabilities land)
  the entities it owns, such as topics, queues, an API or an archive.
- **`components[]`** lists each deployable part with a `name`, an
  `archetype` (`api-service`, `worker`, `container-apps-job` or
  `static-frontend`, the build-deploy golden paths, kept equal to
  `platform-mcp`'s catalog by a test) and the access it uses. Each component
  gets its own identity and Key Vault, so every grant is scoped to one named
  component, never to the workload as a whole. Today the only access is
  `secrets: read | readwrite` on its own vault (the module's
  `identityWritesSecrets`). Access to workload-owned entities arrives with
  each entity's section, as a list on the component, for example
  `"uses": [{"queue": "sap-orders-in", "access": "receive"}]`, with the rule
  that every entry names an entity the workload owns.
- **No `components` means one implicit component** named after the workload,
  with no archetype stated. Existing requests and their units are unchanged,
  byte for byte. Listing that same component explicitly also renders
  identically.
- **What renders.** `modules/app-platform-stack` is one component per
  resource group. A request with **one** component renders as before, with
  `appName` set to the component's name and `identityWritesSecrets = true`
  for `readwrite`. A request with **several** validates but doesn't render:
  the engine reports it, and `generate`/`--check` fail on it. Rendering
  several needs a workload-stack module, MDM's hand-written orchestration in
  `rg-mdm-dev` extracted, which is separate work and changes no unit until a
  workload uses it. The archetype doesn't change today's output; it's
  recorded for the registry (R1) and the assistant (F6).
- Per-component secrets officers, alerts, scaling and Key Vault name tokens
  (all in MDM's unit) are added to `components[]` with that module, not
  before.

