// workloads/platform/shared/rg-platform-shared/main.bicepparam
// Shared, cross-domain base-image mirror registry (GAPS.md #116).
// Deliberately NOT a domain registry (ADR-0004) -- it holds nothing
// but re-hosted, already-public MCR images (golden-paths/
// containerize-service/base-images.md), with anonymousPullEnabled
// set so every Dockerfile everywhere (local dev, generic CI, a real
// authenticated deploy) can pull FROM it with one plain FROM line, no
// build-context-sensitive registry switching. Lives in Shared
// Services (where the hub network and other genuinely cross-domain
// platform infra already live), not any one domain's subscription.
using '../../../../modules/container-registry/main.bicep'

param domainName = 'baseimages'
param environment = 'non-prod'
// Overrides the computed cr<domainName>... name -- this isn't one of
// a domain's non-prod/prod pair (ADR-0004), so that naming scheme
// doesn't fit; domainName/environment above are still passed for the
// module's other needs (tags, the allowed-values check) but the name
// itself is this instead.
param name = 'crpikebaseimages'
param logAnalyticsWorkspaceId = '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-monitoring/providers/Microsoft.OperationalInsights/workspaces/law-sharedservices'
param anonymousPullEnabled = true

// No push/pull principal grants here (declaratively) -- this registry
// is re-populated by a rare, manual operation (import-base-images.yml
// dispatch, same cadence as a golden-path version bump per
// AGENTS.md §5), not a standing CI identity. Whoever runs the import
// grants themselves AcrPush for that one run; anonymousPullEnabled
// already covers every consumer's pull side.
param pushPrincipalIds = []
param pullPrincipalIds = []

param costCenter = 'CC-PLATFORM'
param owner = 'team-platform'
param applicationName = 'Pike Platform Base Image Mirror'
