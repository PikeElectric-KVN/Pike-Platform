# Scrub: Hexaware EaaS Architecture vs. What Pike Has Actually Built

Box-by-box comparison of the Hexaware "Azure Environment Provisioning
— End to End Flow" diagram (received 2026-09-21) against this
repo's real, working implementation. Status key: **Built** (real,
tested), **Partial** (some of it exists, gaps noted), **Not built**
(designed or not even that), **Different approach** (Pike solves the
same problem a different way).

| # | Their step | Pike's status | Detail |
|---|---|---|---|
| 1 | Requester (Dev/QA/UAT/Prod personas) | **Built** | Matches Pike's real environment tiers exactly — `docs/environment-strategy.md`. No SIT gap after all; their diagram uses the same terms Pike's real tenant does. |
| 2 | Jira EaaS / Request Entry | **Partial** | Only [`github-repo-request`](golden-paths/github-repo-request/README.md) uses Jira as intake today (Jira Automation → `repository_dispatch`). The other five golden paths (`build-deploy-*`, `database-request`, `app-identity-request`, `containerize-service`, `sandbox-decommission`) intake via a config-file PR or `workflow_dispatch` — GitHub-native, not Jira. If the vendor's model assumes Jira as the *universal* front door for all resource types, that's a real gap to close, not something already covered. |
| 3 | Request parameters (env, resource type, SKU, project/app ID, region, uptime, business info) | **Partial** | Each golden path already takes its own structured input (e.g. `app-identity-request`'s JSON config: `appName`, `owner`, `costCenter`, `environment`...), but there's no single unified parameter schema across all resource types the way their box 3 implies. Reconciling this is really the same work as closing gap #2. |
| 4 | Project Assessment — new vs. existing environment | **Partial** | The *decision rule* exists and is real: `ADR-0001` Rule 1, "check whether an existing domain group already fits before minting a new one" — already applied in practice (Field Services was the worked example). But there's no automated branching step that asks this and routes accordingly — each golden path/human applies the rule manually. The composition layer that would do this for real (`golden-paths/new-service`, `BACKLOG.md` `E19`) is **sized but explicitly not built yet**. |
| 5 | Environment Standard / Landing Zone (OS standard, SKU sizing, config baseline, security/networking standards, approved images, deployment guidelines) | **Built**, mostly | Security/networking standards: real (`policies/pike-domain-baseline.initiative.json`, `docs/rbac-design.md`, `docs/environment-strategy.md`'s network-isolation model). Config baseline: real (`modules/` — `network`, `key-vault`, `storage-account`, `sql-database`, `postgresql-flexible-server`, `container-apps`, `aks`). **Gap**: no formal "approved image" catalog or VM SKU-sizing standard — Pike's compute default is Container Apps/AKS (`ADR-0002`), not VMs, so a VM-centric "approved SKU/OS standard" concept doesn't have a direct Pike equivalent yet. Worth clarifying on the call whether the vendor's design assumes VM-based workloads Pike doesn't currently target. |
| 6 | Cost Analysis (pre-approval spend estimate) | **Not built** | Pike only has *after-the-fact* budget alerting (`modules/sandbox-budget-alert`), not a pre-approval cost estimate. Real, open gap — no pretense otherwise. |
| 7 | Designated Approval | **Built**, pattern exists | `github-repo-request` already has a human-approval-gated Jira transition. Other golden paths use PR review as the approval gate (also a real, working "designated approver," just via GitHub instead of Jira). |
| 8 | Ready for Deployment (status flag) | **Built** (repo requests only) | Same caveat as #2 — real for `github-repo-request`, not wired for the other five. |
| 9 | Jira Automation → external system trigger | **Built** (repo requests only) | `github-repo-request`'s Jira Automation rule → GitHub REST API → `repository_dispatch`. Real, tested. |
| 10 | List of Azure Resource Modules (VM, SQL, Storage, Network, Other) | **Partial** | Real modules exist: `sql-database`, `postgresql-flexible-server`, `storage-account`, `network`, `key-vault`, `container-apps`, `aks`, plus alerting (`alerts-database`, `alerts-container-apps`, `action-group`). **No VM module** — deliberate, per `ADR-0002`'s Container Apps/AKS-first decision, not an oversight. Worth surfacing directly: if the vendor's design leans on VM provisioning as a first-class path, that's a real conflict with Pike's stated compute direction, not just a missing module. |
| 11 | GitHub Actions (receive payload, validate, resolve config, select modules, deploy via Bicep) | **Built** | This is exactly Pike's existing pattern across every golden path — `.github/workflows/*.yml` + `modules/*/main.bicep`. Already real, already the platform's own convention, not something to build in parallel. |
| 12 | Azure Target (subscription/RG/VNet/subnet/region approved, resources deployed) | **Built** | Subscription vending, MG placement, and scoped RBAC grants are real-tested end to end (this week's live create → decommission lifecycle test). |
| 13 | Mandatory Tagging | **Built, but schema differs** | Pike enforces 5 tags in CI (`docs/naming-and-tagging.md`): `CostCenter`, `Environment`, `Owner`, `Application`, `ManagedBy`. Their diagram lists 9: adds `Project ID`, `Fin ID`, `Business Unit`, `Business Criticality`, `Resource Type`, `Region`. **Needs reconciliation** — pick one schema, don't run two. |
| 14 | Deployment Result (success/failure, resource details, reference) | **Built** | Standard GitHub Actions job output/status; real for every golden path already. |
| 15 | Update Request (write status back to Jira) | **Built** (repo requests only) | Same caveat as #2/#8/#9 — real for `github-repo-request`'s Jira write-back, not built for the other five paths. |
| 16 | Notify Requester (email/Jira notification) | **Built** (repo requests only) | Comes along with #15's Jira write-back for repo requests; GitHub's own notification suffices for the other paths today (no explicit email step). |
| — | Monitoring & Integration (marked **TBD** in their own diagram — LogicMonitor) | **Different approach, also open** | Pike already has native Azure Monitor wiring in golden paths (`modules/alerts-database`, `modules/alerts-container-apps`, `modules/action-group`, `modules/platform-workbook`) — this is real, not TBD, on Pike's side. But *which tool* actually pages a human is still unresolved on Pike's side too (`GAPS.md` #38 — no confirmed on-call/paging tool). Both sides have a gap here; they're just different gaps. Worth asking directly: is LogicMonitor meant to *replace* Azure Monitor, or sit on top of it for paging/dashboards specifically? |

## The three things most worth raising in the room

1. **Jira-as-universal-front-door (#2/#3/#8/#9/#15/#16) is only real for one
   of six golden paths today.** If their design assumes every resource
   request flows through Jira with status write-back, that's real,
   not-yet-built work across the other five paths — worth being direct
   about the size of that gap rather than letting the diagram's box
   count imply parity.
2. **VM-centric steps (SKU sizing, OS standard, VM module) don't map
   cleanly onto Pike's Container Apps/AKS-first compute decision
   (`ADR-0002`).** Good to confirm explicitly whether the vendor's
   design targets VM workloads Pike isn't currently building modules
   for, or whether this is terminology that already maps to what
   Pike calls Container Apps/AKS sizing.
3. **Mandatory tagging schemas don't match (#13)** — an easy, concrete
   fix once someone picks one schema, but worth resolving in the room
   so it doesn't become two competing "mandatory" standards.

## Noted for later (not today's call)

- **Azure MCP Server** — Microsoft's official, open-source MCP server
  ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/developer/azure-mcp-server/get-started),
  [Azure SDK blog](https://devblogs.microsoft.com/azure-sdk/introducing-the-azure-mcp-server/))
  exposes Azure Resource Graph queries, ARM deployments, and general
  Azure CLI operations as MCP tools an AI agent can call directly.
  There's also a narrower **Azure Resource Manager MCP Server**
  ([Microsoft Tech Community](https://techcommunity.microsoft.com/blog/azuregovernanceandmanagementblog/introducing-the-azure-resource-manager-mcp-server/4517521))
  for ARM-specific operations. Relevant to `docs/ai-agent-access-
  model.md`'s Tier 0 "Observe" agent — could replace custom read-only
  scripts with Microsoft's own maintained tool surface. **Important
  caveat**: MCP is a tool-exposure/transport layer, not a permissions
  model — whichever identity the MCP server authenticates as still
  needs the same least-privilege, tier-scoped RBAC already designed;
  adopting it doesn't loosen that requirement. Worth a real look once
  Tier 0 is actually being built, not a blocker for anything today.
