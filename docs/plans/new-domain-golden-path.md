# New domain: a subscription and its platform, from a request

**Status:** plan; decisions open (section 6) · **Level of this doc:** L0 (every build step is L3) · **Date:** 2026-11-10

**The question this answers:** "A team needs its own subscription, plus
Container Apps, a database and storage for each environment. Can that be
self-service?" Today the app part is self-service, but only inside a domain
whose platform already exists, which means Field Services (it's the only
domain with a topology file). A new subscription and its platform are
cloud-team work done by hand. This plan turns that work into a reviewed
**domain request** that the cloud team approves, built from the domain we
most recently set up by hand: MDM.

Nothing in this plan has been built, and no Azure change has been made.

---

## 1. Recommendation in one paragraph

**Phase A: codify the domain kit.** Factor what MDM needed into reusable
pieces:
- a `domain-network` module (the spoke VNet per band, its subnets, NSGs, the
  route to the hub firewall, both sides of the hub peering, and DNS links);
- a `domain-platform` module (Log Analytics, a Container Apps environment and
  App Insights per tier, the registry per band, and optional Service Bus and
  storage);
- the pipeline grants, the onboarding roles' scopes, a Secrets Officers
  group, and the topology file.

The first new domain is then a set of PRs that fill those in, previewed and
applied by the cloud team.

**Phase B: a domain request.** A `domain-requests/<domain>.json` file (name,
owner, cost center, tiers, team, an address block taken from the repo's own
IP register) that the engine expands into exactly the units Phase A
established.

Domain creation always needs cloud-team approval: it creates a
subscription, hub routes and firewall rules. It never merges on machine
checks alone. Once the domain exists, its apps use today's app request
unchanged.

## 2. What a domain needed last time (MDM, built 2026-10-29 to 11-03)

| Piece | Where MDM has it | Scope it touches |
|---|---|---|
| Subscription | Master Data Platform - Non-Prod (`ad482d17-…`), not created by `vend-subscription.yml` | billing (MCA invoice section) and management group |
| Spoke network | `rg-mdm-shared`: VNet `10.240.44.0/22`, a Container Apps `/24` per tier, `snet-postgres-dev /26`, `snet-pe-dev /28`, an NSG per subnet, a route to the hub firewall, peering (`modules/network`) | the domain subscription **and the hub** (peering) |
| Hub return route and firewall | `workloads/shared-services/prod/rg-hub-network`: an exact `/22` route (ADR-0005) and the rule collection `fw-rcg-mdm.bicep` | **hub, prod** |
| Private DNS | Links to the hub's Postgres and Container Apps zones (`rg-dns-privatelink`) and the blob zone (Pike-Network-Group) | **hub and Microsoft Azure Enterprise subscriptions** |
| Platform | `rg-mdm-shared` registry; `rg-mdm-dev` Log Analytics, Container Apps environment, App Insights, Service Bus, Postgres, storage, alerts | domain subscription |
| Pipeline access | The deploy identity's grant instances (VNet join, the hub zone joins split out as `zone-instances/`); the onboarding identity's grant (`iac-onboard-nonprod-grant/instances/mdm-nonprod`) | domain subscription and hub zones |
| People | `Azure - MDM Non-Prod Secrets Officers` (`modules/entra-security-group`) | Entra |
| Requests | **None yet: there is no `domains/mdm.json`** | n/a |

Every row is already code. What's missing is (a) one reusable shape instead
of MDM-specific units, (b) the register that says which address block is
free, and (c) the engine path that fills it in.

## 3. Verified facts (2026-11-10)

| # | Fact |
|---|---|
| N1 | `vend-subscription.yml` exists, started by hand (`workflow_dispatch`), last run 2026-10-19. It creates the subscription (`subscription-alias.bicep`) and applies governance: management group, policy, budget, RBAC, tags. Its `existing-subscription-id` input back-fills governance onto a subscription made elsewhere. |
| N2 | Joel's adm account holds **Billing Account Contributor** on Pike's MCA account (2026-09-18), which is enough to create subscriptions. "Information Technology" is the agreed invoice section (`docs/environment-strategy.md`, GAPS #13). |
| N3 | ADR-0005 is the network standard: one shared VNet per domain and band, one delegated subnet per tier, and an **exact-match** `/22` return route to the hub firewall (loose aggregates broke on-prem connectivity before). |
| N4 | The known blocks are Field Services non-prod `10.240.40.0/22`, MDM non-prod `10.240.44.0/22` and Field Services prod `10.240.64.0/23`. **There is no IP register in the repo, and tenant discovery is still pending**, so which blocks are free isn't known from code. |
| N5 | The onboarding roles are deliberately assignable only in the Field Services and MDM Non-Prod subscriptions (#374, #381). A new domain means widening `assignableScopes`, which is an L3 change Joel applies. |
| N6 | Your rule from 2026-11-08 holds: nothing outside Field Services and MDM changes until the new path has proven itself. So a third domain is a decision in its own right (D5). |

## 4. Build order

**Phase A: the domain kit (each its own PR, tests in the same PR)**

| # | PR | Level |
|---|---|---|
| A-1 | `platform/ipam.json`: the register of allocated address blocks per domain and band, seeded from the units (N4), plus a consistency test that every VNet a unit declares is registered and none overlap. It records what's known; free blocks are added only when you assign them (D1). | L0 |
| A-2 | `modules/domain-network`: MDM's `rg-mdm-shared` network as a module (VNet, tier subnets sized by parameter, NSGs, route table, peering both sides, DNS links), with `rg-mdm-shared` moved onto it **compiling byte-identical** (zero change). | L1 |
| A-3 | `modules/domain-platform`: Log Analytics, a Container Apps environment and App Insights per tier, the registry per band, and optional Service Bus and storage accounts, factored from MDM's units the same zero-change way where they fit.  **Built 2026-11-23** as `band.bicep` (registry), `tier.bicep` (environment, and the tier's own workspace only when no central one is passed: ADR-0014 sends new domains to `law-platform-<band>`) and `tier-services.bicep` (App Insights, optional Service Bus and storage, which grant the components and so deploy after them). MDM moved onto it at zero change. | L1 |
| A-4 | Generated pieces for a domain: the onboarding grant instance, the onboarding roles' scope list as data, a Secrets Officers group instance, `domains/<domain>.json`, and a `ci/merge-policy/domains.json` entry, all from one domain description. | L1 (rendered), L3 when applied |
| A-5 | Hub pieces as data: the exact `/22` return route and a firewall rule collection per domain, rendered from the domain description into `rg-hub-network`, not hand-edited. | **L3: hub, prod** |

**Phase B: the domain request**

| # | PR | Level |
|---|---|---|
| B-1 | `domain-requests/<domain>.json` schema and engine render to A-1…A-5 plus a `subscription-vending/subscriptions/<domain>-<band>` entry. `--check` covers it. | L1 |
| B-2 | Merge policy: a domain request is always `normal-review` plus a cloud-engineers approval, never machine-merged. | L2 |
| B-3 | The pipeline order for a new domain: vend (or adopt) the subscription → governance → network and hub → platform → grants → topology live. Each step is previewed with what-if; hub and Entra steps are cloud-lead applies until each has its own scoped identity. | L3 |
| B-4 | MCP: `check_request` answers domain requests (`needs_info`, `blocked` without a free block, the cost of a new subscription), and the assistant gets a "new team" form. | L1 |

**First real use:** a pilot team that genuinely needs its own subscription,
non-prod only, after D1 and D5.

## 5. What stays out

- **Prod for new domains:** this waits for the prod deploy stage and identity
  (GAPS #148), the same as apps.
- **On-prem connectivity changes beyond the exact route:** for example, new
  ExpressRoute or on-prem firewall rules stay network-team work.
- **Sandboxes:** individual and team sandboxes keep their own
  `vend-subscription.yml` path (N1). This plan is for landing-zone domains.

## 6. Decisions for Joel

**All six decided by Joel on 2026-11-23, as recommended, with D1's pool set
to `10.240.160.0/19`** (eight `/22`s, in `platform/ipam/ipam.json`'s
`pool`). Before the first domain takes a block, the network team confirms
on-prem doesn't use the range (`pool.onPremConfirmed`). D2's management
group is created by a cloud lead; D6's subscription is created by Joel's adm
account.

| # | Decision | Recommendation |
|---|---|---|
| D1 | **The address pool and who assigns from it.** This is the blocking decision. | Set aside a pool for new domains (for example a range of `/22`s in `10.240.0.0/16`, once tenant discovery confirms what's free) and record it in `platform/ipam.json`. You assign each domain's block in its request PR. |
| D2 | Management group placement for new domain subscriptions (ADR-0001) | One management group per domain, under the landing-zone group, as ADR-0001 Rule 1/2 says |
| D3 | Hub route and firewall rules: rendered by the platform but applied by a cloud lead, or applied by a pipeline identity | Rendered and applied by a cloud lead for now; a hub-scoped identity later, with its own decision |
| D4 | Is domain creation ever machine-approved? | No. It's always a cloud-engineers approval (B-2) |
| D5 | When the first third domain is allowed (your 2026-11-08 rule) | After Field Services and MDM have run real requests end to end, including databases and storage, for a few weeks |
| D6 | Which identity creates subscriptions | Your adm account now (N2); a vending identity with the invoice-section role later, decided separately |

## 7. Effort, roughly

- **Phase A:** five PRs, about half of it moving MDM onto modules at zero change.
- **Phase B:** four PRs.
- **The first real domain:** a request PR plus your applies (subscription, hub, Entra), after D1.
- **In the meantime:** S-0 of `docs/plans/storage-in-requests.md` (`domains/mdm.json`) is worth doing anyway. It opens MDM to app requests without any new infrastructure.
