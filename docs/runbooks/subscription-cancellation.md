# Runbook: Cancelling a Subscription

Manual procedure for cancelling an Azure subscription, pending the general
`decommission` golden path (ADR-0009, still Proposed). Written 2026-09-29
against the first real case, `Pike Track - Non-prod`, which is **on hold**
awaiting Owner rights — see "Pending" at the end.

This is the single most destructive operation the platform performs. It is
deliberately a named human step (ADR-0009 §3a), not automation.

---

## Before you start

- [ ] **Confirm the workload is genuinely unused**, from someone who owns
      it — not inferred from metrics. Apps pinned at `minReplicas: 1` look
      busy and may be idle; apps at zero may still be called weekly.
- [ ] **You hold Owner on the target subscription.** Contributor is not
      enough. Check:
      ```bash
      az role assignment list --scope /subscriptions/<sub-id> \
        --query "[?roleDefinitionName=='Owner'].principalName" -o tsv
      ```
      If you are not listed, stop. **Do not delete resources instead** —
      that trades a reversible decommission for an irreversible one and
      still leaves the subscription behind (ADR-0009 §3a).
- [ ] **The repo no longer manages it.** Remove its units first, so nothing
      claims to describe something being torn down.

## 1. Inventory what will be destroyed

Read-only. Keep the output; it goes in the audit issue.

```bash
SUB=<sub-id>
az account list --all --query "[?id=='$SUB'].{name:name,state:state}" -o tsv
az group list --subscription "$SUB" --query '[].name' -o tsv | sort
az resource list --subscription "$SUB" \
  --query '[].{rg:resourceGroup,name:name,type:type}' -o tsv | sort
```

Azure-managed resource groups (`rg-cae-*-managed` for Container Apps
environments, `NetworkWatcherRG`) appear here but are not yours to delete
directly — they go with their owner, or Azure recreates them.

## 2. Find what breaks *outside* the subscription

A subscription is rarely self-contained. Cancellation does not clean up
references held elsewhere, and those live in other subscriptions the
decommission never touches.

**Hub peerings.** Every spoke VNet has a matching `hub-to-vnet-<spoke>`
peering on `vnet-hub` in Shared Services. When the spoke goes, that peering
is left `Disconnected`:

```bash
HUB=dd3b0df5-64b5-4957-91d9-460799751de0
az resource show \
  --ids /subscriptions/$HUB/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub \
  --query "properties.virtualNetworkPeerings[?contains(properties.remoteVirtualNetwork.id,'<spoke-name>')].name" -o tsv
```

Removing those needs rights in **Shared Services**, which is a separate
subscription and a separate authorisation. List them before cancelling;
clean them up after.

**Key Vaults** enter soft-delete and keep their names reserved until
purged. If the name will be reused, purge deliberately.

**Container registries** may hold the only copy of an image. Check before
assuming the workload's history is reproducible elsewhere.

## 3. Cancel

```bash
az account subscription cancel --id "$SUB"
```

**This is reversible for roughly 90 days.** Azure disables the subscription
and retains its resources; it can be reactivated from the portal within
that window. After it, everything is permanently deleted — resources,
resource groups, the lot. That grace period is the real safety net, and it
only works if you *use* it rather than deleting resources by hand first.

Confirm:

```bash
az account list --all --query "[?id=='$SUB'].{name:name,state:state}" -o tsv
# expect: Disabled
```

## 4. Record it

Open an issue containing the inventory from step 1, who authorised it, why
the workload is no longer needed, where it moved to, and the list of
external references from step 2 still to clean up. This is the audit record
until the golden path produces one automatically.

## 5. Clean up the strays

Once cancellation is confirmed, remove the orphaned hub peerings and purge
soft-deleted vaults if their names are needed. These are separate changes in
separate subscriptions and should be reviewed as such.

---

## Pending: Pike Track - Non-prod

`ca89986a-54e1-4211-87ef-b36052a1d405`, under `mg-businessapps`.

Confirmed unused 2026-09-29 by Joel Schrock, who requested the subscription
and deployed its workloads. The PikeTrack workload now runs in the Field
Services subscriptions (`ca-api-piketrack-prod` in Field Services - Prod).
There is **no separate PikeTrack Prod subscription**; this is the only one.

**Blocked on Owner.** Joel holds Contributor; the sole Owner is
`rwitteman-adm@pike.com`. Per §3a we are not deleting resources instead.

Inventory as of 2026-09-29 — **22 resources, 6 resource groups**:

| Resource group | Contents |
|---|---|
| `rg-piketrack-dev` | container app, managed environment, ACR, Key Vault, UAMI, VNet, route table, Log Analytics |
| `rg-piketrack-uat` | the same eight |
| `rg-piketrack-qa` | empty |
| `rg-cae-piketrack-dev-managed`, `rg-cae-piketrack-uat-managed` | Azure-owned (Container Apps load balancer + public IP) |
| `NetworkWatcherRG` | Azure-created |

External references to clean up afterwards:

- `hub-to-vnet-piketrack-dev` and `hub-to-vnet-piketrack-uat` on `vnet-hub`
  in **Shared Services** — both currently `Connected`.
- Two Key Vaults (`kv-piketrack-dev-dvchg7j`, `kv-piketrack-uat-qtmzoxj`)
  will soft-delete.

Not in scope: `rg-piketrack-ext` is in **Field Services - Non-Prod**, a
different subscription, and is untouched by this. Whether it is a leftover
of the migration is a separate question.

When Owner is available, run steps 1-5 above, then remove
`workloads/piketrack/` and
`subscription-vending/subscriptions/piketrack-nonprod/` from the repo.
