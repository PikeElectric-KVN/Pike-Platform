# Landing zone

The platform's shared pieces that every domain uses: the hub network and
firewall, the private DNS zones the hub resolves from, and the central Log
Analytics workspaces (ADR-0014). GAPS #130.

## Where things are

| Piece | Unit (adopted, brownfield) |
|---|---|
| Hub VNet `vnet-hub`, firewall `fw-hub` | `workloads/shared-services/prod/rg-hub-network` |
| Private DNS zones (Postgres and others) | `workloads/shared-services/prod/rg-dns-privatelink` |
| Vault, blob and file zones the hub resolves from | `workloads/microsoft-azure-enterprise/prod/vNet-DevTest-EDW`, `Pike-Network-Group`, `core-shared` |
| Central workspaces `law-platform-nonprod`, `law-platform-prod` | `workloads/platform/prod/rg-platform-logs` |

These units stay where they are. Moving them would rename live units and
their deployment stacks.

## Using the shared IDs

The IDs are recorded once, in `platform/<band>.json`. The request engine and
the MCP read that file. `exports.bicep` publishes it to Bicep. A hand-written
unit imports the values instead of copying them:

```bicep
using './main.bicep'
import { landingZone } from '../../../../landing-zone/exports.bicep'

param hubVnetResourceId = landingZone.nonprod.hubVirtualNetworkId
param hubFirewallPrivateIp = landingZone.nonprod.hubFirewallPrivateIp
param postgresPrivateDnsZoneId = landingZone.nonprod.privateDnsZoneIds['privatelink.postgres.database.azure.com']
```

`landingZone.<band>` has:
- `hubVirtualNetworkId`;
- `hubFirewallId` and `hubFirewallPrivateIp`;
- `logAnalyticsWorkspaceId`;
- `privateDnsZoneIds`, keyed by zone name.

Generated units get the same values from `domains/<domain>.json` and the
band file through the request engine.

## Changing a value

Edit `platform/<band>.json` in a reviewed PR. `ci/units/affected-units.sh`
follows `.bicepparam` imports, so every unit that imports the exports is
previewed and deployed. `platform-mcp/tests/test_topology.py` fails if the
band file names anything no unit declares. `landing-zone.tests.ps1` checks
that the exports match the band file and that no hand-written Field Services
or MDM unit copies a landing-zone ID.
