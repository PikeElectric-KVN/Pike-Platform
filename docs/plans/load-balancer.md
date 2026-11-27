# Load balancer as a platform capability

**Status:** LB1-LB6 accepted (Joel, 2026-11-20; section 6); LB-2 built in #524 · **Level of this doc:** L0 · **Date:** 2026-11-20

**Why now:** Joel expects demand soon and wants a load balancer ready as a
base capability before a workload needs it (reversing "no demand, dropped"
from the eaas-retirement review). This note settles how it fits the
platform before anything is built. Nothing has been built, and no Azure
change has been made.

---

## 1. Recommendation in one paragraph

Build `modules/load-balancer`: an **internal, Standard-SKU** load balancer
wrapping AVM `avm/res/network/load-balancer:0.8.0`, Pike-named
(`lbi-<workload>-<env>-<region>-<instance>`), tagged, with diagnostics on by
default. It fronts **VMs or scale sets** in a domain's VNet: Tier 3 vendor
servers built by the cloud team, and Tier 4 legacy VMs. It does not front
Container Apps (each environment already has its own Azure-managed load
balancer), AKS (which manages its own), or PaaS (reached by private
endpoint). It's **cloud-team-only** (ADR-0011, network): it lives in the
unit of the workload it fronts, never in a self-service request, and the
platform MCP reports it as cloud-team work. No public load balancer: inbound
internet traffic stays on the hub App Gateway and firewall. Ship the module
and its tests now; deploy nothing until a real backend exists.

## 2. What exists today (checked live 2026-11-20)

- **No backends.** Field Services and MDM (both bands) have zero VMs and
  zero scale sets.
- **Only Azure-managed load balancers.** Every load balancer in those four
  subscriptions is a `capp-svc-lb` that Azure creates inside a Container
  Apps environment's managed resource group. None are ours to manage.
- **No subnet to put one in.** The `snet-cae-*` subnets are delegated to
  `Microsoft.App/environments`, so they can't hold a load balancer frontend
  or VM NICs. The `snet-pe-*` and `snet-postgres-*` subnets are for private
  endpoints and Postgres.
- **Address space is tight.** Field Services Prod's
  `vnet-fieldservices-prod-eastus2-001` (`10.240.64.0/23`) is fully
  allocated. Field Services Non-Prod has `10.240.43.208/28` onward free; MDM
  Non-Prod has `10.240.47.64/26`, `10.240.47.128/26` and
  `10.240.47.208/28` onward free. MDM Prod has no VNet yet.

## 3. Design

| Question | Answer |
|---|---|
| Internal or public | **Internal only.** A public load balancer would bypass the hub firewall and WAF, so it would need Security sign-off like the App Gateway did. Out of scope until someone asks for one. |
| SKU | **Standard only.** Basic is retired. |
| Zones | Frontend **zone-redundant (1, 2, 3) in prod**, no zone in non-prod, matching the other modules. |
| Where it sits | **In the fronted workload's own unit**, not in `domain-network`. A load balancer's rules and backends belong to one workload, and a shared one would make workloads collide on ports. The frontend IP goes in the backends' own subnet. |
| Subnet | A non-delegated workload subnet (for example `snet-vm-<tier>`), added to `domain-network` **when the first backend arrives**, as part of that workload's network change. None exists today, and Field Services Prod first needs more address space (decision LB4). |
| Backends | VM NICs or a scale set in the same VNet. Never Container Apps, AKS or PaaS (section 1). |
| Health probes | Default **TCP on the backend port, every 5 s, 2 failures** to mark down. Optional HTTP or HTTPS probe with a path; the Tier 1 template's `/health` is the convention to follow. |
| Rules | Each rule names its protocol and ports explicitly (no defaults that open ports). TCP reset on, floating IP off, 4-minute idle timeout, `disableOutboundSnat: true`. |
| Outbound | **No outbound rules.** Backends leave through the hub firewall on the domain's route table, as everything else does. A Standard internal load balancer gives backends no default outbound access, which is the intent. |
| Inbound NAT | **None.** No RDP/SSH port forwarding; administrative access goes through the hub (Bastion or VPN). |
| Diagnostics | On by default to the domain's Log Analytics workspace (`AllMetrics` plus health event logs), with an opt-out parameter as in the other modules. |
| Naming and tags | `lbi-<workload>-<env>-<region>-<instance>`; `lbi` gets added to `docs/naming-and-tagging.md`'s table (CAF's abbreviation for an internal load balancer). The five mandatory tags. |
| How it's requested | Through capability intake, as part of the Tier 3 or Tier 4 workload it serves. **Not** a field in `workload-requests/` (ADR-0012), and not in `domains/<domain>.json` (it isn't a shared per-tier piece apps attach to). |
| How it's reported | `get_capabilities` lists it under cloud-team-only (network aliases `load-balancer`, `lb`). `describe_domain`'s live section already shows what's deployed. |

## 4. Rollout

1. **LB-1** (this PR): this note. Docs only.
2. **LB-2**, after the decisions: `modules/load-balancer` (AVM 0.8.0 wrapper,
   the defaults above), `main.tests.bicepparam`, a what-if case in
   `modules/modules.tests.ps1`, `lbi` in the naming table, and the
   `load-balancer`/`lb` aliases in the platform MCP's network list. No
   `domain-network` change and no deployment.
3. **Later, per real workload:** the backend subnet in `domain-network`
   (and more address space for Field Services Prod first), then the load
   balancer in that workload's unit through the normal what-if and review
   flow.

## 5. Risks

- **Built ahead of demand.** The module could be shaped wrong for the first
  real backend. Kept small and explicit (no outbound or NAT rules) so the
  first workload adds what it needs instead of removing defaults.
- **The first backend is a VM.** Under the tier model a new VM is Tier 3
  only (a vendor requires it), so demand may be smaller than expected. The
  module doesn't change that rule.
- **Address space.** Field Services Prod has none left; the first prod
  backend there means extending the VNet and both sides of its hub peering.

## 6. Decisions (Joel, 2026-11-20: all accepted)

| # | Decision | Recommendation |
|---|---|---|
| LB1 | Internal only for now; public needs Security first | Yes |
| LB2 | Backends are VMs and scale sets (Tier 3 and Tier 4) only; not Container Apps, AKS or PaaS | Yes |
| LB3 | One per workload, in that workload's unit; not one shared per domain and band in `domain-network` | Yes |
| LB4 | No backend subnet until the first real backend; Field Services Prod's VNet needs more space before then | Yes |
| LB5 | Cloud-team-only: capability intake, reported by the platform MCP; no `workload-requests` field | Yes |
| LB6 | Build LB-2 (module, tests, naming, MCP alias) now, deploy nothing | Yes |

## 7. Out of scope

Public load balancers, cross-region (global) load balancers, Gateway Load
Balancer, Private Link Service, and any change to the hub App Gateway.
