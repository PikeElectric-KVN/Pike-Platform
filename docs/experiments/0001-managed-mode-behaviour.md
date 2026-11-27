# Experiment 0001: What `mode: managed` Actually Does

**Status:** Run 2026-09-29. Results below; see "Findings".
**Date:** 2026-09-29
**Owner:** Joel Schrock (subscription), cloud team (review)
**Subscription:** `Joel Schrock Sandbox` (`0bd53422-507a-4055-a1a3-d9a7aeef4815`)
**Related:** ADR-0006, ADR-0007, `GAPS.md` #65, #67

## Findings (2026-09-29)

Run end to end in `rg-iac-experiment`, since torn down. Five phases, five
answers, and two of them were not what this repo currently claims.

### Phase 2 — a zero-diff what-if is a genuine no-op deploy ✅

The headline result. A unit proven at zero diff by what-if was switched to
`mode: managed` and deployed with the exact command `deploy-plan.sh`
emits. Afterwards, compared against the pre-deploy baseline:

| | |
|---|---|
| Resource inventory | identical |
| Container app secrets | identical |
| Key Vault secrets and keys | identical |
| Image, env vars, ingress | identical |
| **`latestRevisionName`** | **unchanged** (`ca-iac-experiment--7fy31qc`) |

The revision name is the strongest signal: a container app modified in any
way spins a new revision. It did not.

**The guarantee underneath all 129 adopted units holds.** This was the one
result that could have stopped the roadmap, and it did not.

### Phase 3 — `GAPS.md` #65 is right that secrets can be deleted, and wrong about how it would happen

Three distinct behaviours, not one:

1. **The export's template is invalid.** Reproduced exactly:
   `ContainerAppSecretInvalid - Container app secret(s) with name(s)
   'demo-secret-one, demo-secret-two' are invalid: value or keyVaultUrl and
   identity should be provided.` Same error that blocked the 13 resource
   groups. **Confirmed.**
2. **Removing the secrets block while env vars still reference them does
   not delete anything — ARM refuses the deploy.**
   `ContainerAppSecretRefNotFound: SecretRef 'demo-secret-one' defined for
   container 'ca-iac-experiment' not found.` The deployment fails
   atomically and the live secrets survive untouched.
3. **An *unreferenced* secret removed from the template IS deleted.**
   Isolated by adding a third secret referenced by nothing, bringing it
   under management, then dropping it: gone after the deploy.

**And in every case the gate blocked first**, with
`property-removal → properties.configuration.secrets`. So the risk is real
but #65's "quietly destructive" framing is wrong on both counts: it is not
quiet (the gate blocks by default, and an override label is required), and
where references exist it is not destructive at all (ARM refuses).

The better reason to keep those 13 resource groups out is simpler and
still holds: **an adoption unit whose export is invalid can never reach
zero diff**, so it would block every PR forever rather than sit green.

### Phase 4 — `GAPS.md` #67 confirmed, and this one *is* silent ⚠️

The sequence, verbatim:

```
image moved out of band  ->  containerapps-helloworld:latest  (rev --0000001)
what-if gate verdict     ->  PASS, "noise-only: 1"
deploy                   ->  succeeded
image after              ->  k8se/quickstart:latest           (rev --0000002)
```

A production rollback to the code's image, **with the gate reporting
PASS**, in `managed` mode. Unlike the secrets case there is no second line
of defence: the noise entry suppresses the finding precisely so adoption
units stay green, and that same suppression hides a real difference the
moment the unit becomes managed.

**This is the sharpest finding of the experiment.** #67's precondition —
parameterise the image before any `containerApps` unit goes managed — must
be enforced, not documented.

### Phase 5 — `detachAll` behaves as ADR-0006 assumes, and `deleteResources` is narrower than expected

| Scenario | `detachAll` | `deleteResources` |
|---|---|---|
| Resource created out of band, **never** in the stack | survives | **survives** |
| Resource previously managed by the stack, then dropped from the template | survives | **deleted** |

The second row is the documented behaviour. The first was not obvious and
matters for ADR-0009: **`actionOnUnmanage` only ever applies to resources
the stack itself has managed.** Switching a unit to `deleteResources` does
not hoover up everything else in the resource group — a resource the stack
never owned is invisible to it regardless of the setting. That makes the
opt-in model ADR-0009 proposes meaningfully safer than it reads.

### What this changes

- `GAPS.md` #65 — reword: the claim survives, the framing does not. Two
  defences exist; the reason to hold the 13 back is that they can never
  reach zero diff.
- `GAPS.md` #67 — upgrade from reasoning to observation, and make image
  parameterisation an enforced precondition rather than a note.
- ADR-0009 — `deleteResources` is narrower than assumed; worth stating.
- Nothing about the adoption model needs to change.

### Caveats

- One resource group, five resource types, one region. Azure behaviour can
  vary by resource provider.
- Phase 4 swapped a different **image**, not a different **tag** of the
  same image, because the quickstart image publishes only `:latest`. Same
  property, same code path, but that is what was tested.
- Run under a human account, not a pipeline identity, on purpose.
- **Still untested: a real adopted unit.** These were five hand-built
  resources. The 129 units on `main` are 295-763 line decompiled exports.
  Phase 2 passing here is good evidence, not proof, for those.

## Why this exists

`main` holds 133 deployment units. **129 of them are `mode: adoption`, which
can never deploy. Exactly one is `managed` and active. Nothing in this repo
has ever been deployed to Azure.**

That is the correct position for the adoption phase, and it means three
things we rely on daily are assumptions rather than findings:

1. **That a zero-diff what-if implies a no-op deploy.** Every adoption unit
   is "proven" by what-if. What-if is a *prediction*. Nobody has run the
   deploy it predicts.
2. **That a managed deploy would delete live Container Apps secrets**
   (`GAPS.md` #65). We are holding 13 resource groups out of adoption on
   the strength of this. It is reasoning, not evidence.
3. **That a managed deploy would roll a container app back to the exported
   image tag** (`GAPS.md` #67). Same: written as fact, never observed.

Before any real unit moves to `managed`, those should be facts. This
experiment makes them facts somewhere being wrong is free.

## What it is not

Not a test of the identity model (ADR-0008) or of deploy approvals. Those
are separate and later. This answers one question only: **what does ARM
actually do when a deployment stack is applied to a resource group that
already has resources in it?**

## Safety

- A **new, empty resource group** (`rg-iac-experiment`) in Joel's sandbox,
  with purpose-built resources. **Nothing existing is touched.** The
  sandbox's other resource groups (`rg-piketrack-sandbox`,
  `rg-pike-photo-cicd`, `rg-unittrack-ai-dev`,
  `rg-field-intelligence-suite`) look like real project work and are out of
  scope — "we can rebuild it" is easy to say before something is gone.
- Every deploy is scoped to that one resource group.
- Phases 3 and 4 are **deliberately destructive**, against resources built
  for the purpose. That is the point: we are trying to make the damage
  happen on purpose, once, where it costs nothing.
- Run under a human's credentials, not a pipeline identity. Adding an
  identity would test two things at once and muddy the result.

## Test bed (Phase 0)

Build in `rg-iac-experiment`, in this order:

| Resource | Why it is here |
|---|---|
| Container Apps managed environment | Prerequisite for the app |
| **Container App** with **2 inline secrets** and image `:v1` | The subject of #65 and #67 |
| Key Vault with one secret and one RSA key | Exercises the curation rules |
| Storage account with a blob service and one container | An ordinary, well-understood resource as a control |
| Log Analytics workspace | The app's diagnostics target |

Use a public image (for example `mcr.microsoft.com/k8se/quickstart:latest`
retagged, or any image with two distinct tags) so the test does not depend
on ACR setup.

**Skip PostgreSQL.** It is slow to create, costs meaningfully more than the
rest combined, and the `server_version` behaviour it would demonstrate is
already settled by a curation rule.

Record the baseline immediately after building: `az resource list`, plus
`az resource show` for the container app and Key Vault, saved to files. Every
later phase compares against these.

## Phases

### Phase 1 — Adopt it

Run `ci/units/scaffold-adoption.sh resource-group` against the new RG,
curate, and iterate to zero diff exactly as we did for 25 subscriptions.

*Proves:* the adoption loop works on a resource group nobody has seen
before. Low risk of surprise; mostly this produces the artefact Phase 2
needs.

### Phase 2 — The no-op deploy (the important one)

Switch the unit to `mode: managed`, keep `actionOnUnmanage: detachAll`, and
run the real deploy:

```
az stack group create --name <unit> --resource-group rg-iac-experiment \
  --action-on-unmanage detachAll --deny-settings-mode none --yes
```

Then diff live state against the Phase 0 baseline.

**Expected:** nothing changes at all.

*Proves:* that "zero diff in what-if" means "this deploy is a no-op". If
anything changes here, **the guarantee under all 129 adopted units has a
hole**, and that is the single most valuable thing this experiment could
discover. It would be worth stopping the roadmap over.

### Phase 3 — Do secrets actually disappear? (`GAPS.md` #65)

1. Confirm both secrets are present and readable by the app.
2. Deploy a variant of the unit with the `secrets` array **removed** —
   exactly the shape an `az group export` produces.
3. Inspect the container app's secrets and whether the app still runs.

**Expected:** the secrets are gone, because a deployment is a full PUT of
the resource and `secrets` is a property of it — incremental mode protects
*undeclared resources*, not *unlisted properties of a declared resource*.

*Proves or disproves #65.* If they survive, we have been holding 13
resource groups back for no reason and should adopt them. If they vanish,
#65 becomes evidence and the 13 stay out until their secrets move to Key
Vault references.

### Phase 4 — Does the image roll back? (`GAPS.md` #67)

1. Update the app's image to `:v2` **out of band** (`az containerapp
   update`), simulating what an app pipeline does.
2. Confirm `:v2` is live, and that the unit still declares `:v1`.
3. Run the gate: confirm it reports the image difference, and that the
   `noise.json` entry suppresses it to PASS. **This is the dangerous
   combination #67 describes: the gate says PASS while the code and live
   disagree.**
4. Deploy the unit.
5. Check which image is running.

**Expected:** the app is back on `:v1` — a silent production rollback that
the gate approved.

*Proves or disproves #67*, and more importantly demonstrates the failure
mode end to end rather than as an argument in a GAPS entry.

### Phase 5 — Does `detachAll` really leave things alone?

1. Create a resource in the RG out of band (a second storage account) that
   the unit does not declare.
2. Deploy the stack.
3. Confirm it still exists.
4. Repeat with `actionOnUnmanage: deleteResources` and confirm it is
   removed.

*Proves:* the `detachAll` default that ADR-0006 rests on, and that
`deleteResources` does what ADR-0009 assumes when it makes deletion opt-in.

### Phase 6 — Tear down

Delete `rg-iac-experiment`. Record findings, update #65 and #67 to cite
observation rather than reasoning, and open a PR with whatever changes the
results imply.

## What we learn either way

| Result | What it changes |
|---|---|
| Phase 2 is a true no-op | The zero-diff guarantee holds; the roadmap proceeds |
| Phase 2 changes anything | Stop. The safety model under 129 units needs rework before any unit goes managed |
| Secrets vanish (#65 confirmed) | The 13 held-back RGs stay held back; Key Vault references become a prerequisite, not a nice-to-have |
| Secrets survive (#65 wrong) | Adopt the 13; we blocked them on a bad inference |
| Image rolls back (#67 confirmed) | Image parameterisation becomes a hard precondition of `managed`, enforced rather than documented |
| Image does not roll back | The `noise.json` warning is over-cautious and can be relaxed |

## Cost and effort

Container Apps consumption, a Key Vault, a storage account and a Log
Analytics workspace for a day or two — a few dollars. Perhaps half a day of
work, most of it in Phase 1's adoption loop.

## What is needed to start

- Contributor on `rg-iac-experiment` only, in the sandbox subscription.
- Confirmation from Joel that the sandbox's existing resource groups are
  genuinely out of scope (this plan assumes they are untouched).

## Open question

**Should Phase 2 also be run against a real adopted nonprod unit?** The
sandbox proves the mechanism; it does not prove our 129 flat, decompiled
units deploy cleanly — those are 295-763 lines of hardcoded export, and 992
resources across the estate with 2 module calls and 11 parameters between
them. A no-op on a hand-built 5-resource RG is weaker evidence than a no-op
on a real one. Proposal: **yes, once, on the smallest nonprod unit**, as a
separate follow-up with its own review — but only after Phase 2 passes here.
