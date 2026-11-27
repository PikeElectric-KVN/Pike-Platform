# Domain values for a new service

`S19.3`'s fulfillment step (`.github/workflows/github-repo-request-fulfillment.yml`)
substitutes per-domain values into a new service's `deploy.yml`, and
`S19.4` passes them on to `generate-addon-requests.py`. They come from the
domain's topology file, [`domains/<domain>.json`](../../domains/), the
only per-domain topology source (plan F5), through
[`domain-config.py`](domain-config.py):

```bash
python3 golden-paths/new-service/domain-config.py field-services prod
```

The request's `environment` picks the band: `prod` reads `bands.prod`,
anything else `bands.nonprod`. The output always has the same nine keys:

| Key | From the domain file |
|---|---|
| `subscriptionId` | `bands.<band>.subscriptionId` |
| `resourceGroup` | `bands.<band>.resourceGroupName`, where the band has one |
| `logAnalyticsWorkspaceId` | `bands.<band>.logAnalyticsWorkspaceId`, where the band has one |
| `containerAppsEnvironmentName`, `acrLoginServer`, `costCenter`, `owner`, `dbAdminGroupId`, `dbAdminGroupName` | Not recorded: always `null` |

**Every `null` is a real gap, not an oversight.** `substitute-tokens.py`
treats `null` exactly like a missing value: the `__TOKEN__` stays
visible in the new repo rather than being replaced with a guess.
Workload requests (ADR-0012) are the supported way to get a domain's
Container Apps environment, registry and workspace wired in; this path
predates them.

A domain with no topology file, or no band for the environment, gets
`{}` and a workflow warning, so every token stays a placeholder.

## Adding a domain

Add `domains/<domain>.json` (cloud team, `CODEOWNERS`), following
[`domain.schema.json`](../../domains/domain.schema.json). Every
subscription, resource and unit it names must already be declared by a
unit in the repo: `platform-mcp/tests/test_topology.py` fails otherwise.
Codify first, then reference.

Before plan F5 these values lived in `golden-paths/new-service/domains.json`,
a hand-kept copy; its non-null values for `field-services` are the domain
file's `bands` now, and the output is identical.
