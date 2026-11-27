# Runbook: credentials found in adopted Bicep

**Status:** open. Owner: cloud team. Raised 2026-09-30 during IT
Infrastructure adoption. Tracking: GAPS #79.

Adoption reproduces what is live. Where a live resource stores a
credential inside its own properties, `az group export` writes that
credential into the unit, and it reaches Git. This runbook covers what
was found, why it cannot simply be deleted, and the order to fix it in.

---

## 1. What was found

| Where | Credential | Live? | Status |
|---|---|---|---|
| `workloads/units-billing/nonprod/rg-units-billing-{dev,qa,uat}/main.bicep` | Logic App trigger callback URL (`sig=`), in `microsoft.insights/actionGroups` → `properties.logicAppReceivers[].callbackUrl` | **Yes, and does not expire** | On `main` since #104 |
| `workloads/it-infrastructure/prod/rg-sccm-cmg/main.bicep` | Blob SAS in the VMSS DSC extension, `settings.configurationArguments.webDeployPackage` | No — read-only, expired 2024-08-19 | Never merged; unit held back |

### Blast radius

- Repository is **private**, **0 forks**, created 2026-09-23.
- Exposure began **2026-09-29** (#104), so roughly one day at the time
  of writing, to users with read access to a private internal repo.
- This bounds the urgency. It does **not** remove the need to rotate:
  the signature is a bearer credential, `sp=//*`, with no expiry, and it
  is in Git history, where deleting the line does not remove it.

### One thing that is true regardless of Git

The SCCM SAS sits in a VM extension's `settings`, not
`protectedSettings`. `settings` is returned by a plain ARM GET, so
anyone with Reader on that resource group can read it **in Azure**,
independently of this repository. Moving it to `protectedSettings` is
worth doing on its own merits.

---

## 2. Why the code cannot just be edited

These units are `mode: adoption`. The gate requires the unit to match
live exactly, and blocks any diff. Replacing a literal callback URL with
`listCallbackUrl(...)`, or moving a value into `protectedSettings`,
changes the deployed resource. That is a real change to running
infrastructure and adoption must never make one.

So the credential cannot be removed from an adopted unit without either
changing live first, or removing the unit from adoption. Deleting the
line and leaving the unit in adoption mode would simply block the gate
forever — the same failure mode as GAPS #65.

---

## 3. Order of operations

**Do not start at step 3.** Regenerating a Logic App access key
invalidates every callback URL signed with it, including the one the
action group is currently using. Rotating first means alerts stop firing
and nobody finds out until an alert that should have fired does not.

1. **Exclude from adoption.** Done for `rg-sccm-cmg` (2026-09-30): its
   resource group is still declared by the subscription unit, only the
   description of its contents is gone.

   The three `units-billing` groups were deliberately left on `main`.
   Removing them would not fix the exposure -- the value is in history,
   and only rotation retracts it -- and would drop the codified
   description of 72 resources for no security gain.

   **This creates work for whoever does step 2.** Those three units are
   at zero diff against live *today*. The moment you remediate, they
   will not be, and the gate will block every PR touching them until
   they are re-scaffolded. Re-scaffold them as part of the remediation
   change, not afterwards.

2. **Remediate live, as its own reviewed change.** Target state:
   - Action groups: stop pinning a signed URL. Either resolve it at
     deploy time
     ```bicep
     callbackUrl: listCallbackUrl(resourceId('Microsoft.Logic/workflows/triggers', logicAppName, 'manual'), '2019-05-01').value
     ```
     or, better, move the receiver to Entra authentication
     (`useAadAuth: true`) so there is no shared secret at all.
   - SCCM DSC extension: give the scale set a user-assigned identity
     with **Storage Blob Data Reader** and download artifacts via
     `protectedSettings.managedIdentity`. If a SAS is unavoidable, it
     belongs in `protectedSettings`, never `settings`.

   Note the same resource already does this correctly for one value:
   `storageConnectionStringInKeyVault` points at Key Vault instead of
   embedding the connection string. The pattern is established; it was
   not applied consistently.

3. **Rotate, using both keys so nothing breaks.** Logic Apps expose
   `Microsoft.Logic/workflows/regenerateAccessKey` with a key type
   (Primary / Secondary), the same two-key model as storage accounts.
   That is what makes a non-breaking rotation possible: the old URL stays
   valid while the new one is put in place.

   **Verify before executing** whether your path can mint a
   secondary-signed callback URL directly, or whether the sequence has to
   be "update the consumer to resolve the URL at deploy time, then
   regenerate." The safe order either way is: put the new value in place,
   confirm alerts still fire, and only then invalidate the old key.

4. **Confirm.** Fire a test alert through each of the three action
   groups (dev, qa, uat) and confirm the Logic App run history shows it.
   Only then consider the old signature dead.

5. **Adopt afterwards**, once there is no credential left to codify.

### History

Deleting the line from `HEAD` does not remove it from Git history.
Rotation is what makes the leaked value worthless, which is why step 3
is the one that actually closes this. History rewrite is optional and
secondary; decide it separately, and note it requires coordinating every
clone.

---

## 4. Preventing recurrence

The scaffolder currently writes whatever the export contains. It should
**fail loudly** on a credential pattern rather than write it — and
rather than silently dropping it, which would create a permanent diff and
hide the problem. Fail closed, force a human decision.

The existing `secret` curation rule only drops whole secret *resources*
(Key Vault secrets, Container Apps secrets). It has no concept of a
credential embedded inside another resource's properties, which is
exactly what both of these are. That is the gap.

Alongside that: GitHub secret scanning with **push protection**, and a
`gitleaks` step in CI, so the same class of mistake is caught at three
independent points.
