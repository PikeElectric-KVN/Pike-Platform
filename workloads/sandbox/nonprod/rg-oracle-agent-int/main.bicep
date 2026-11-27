// workloads/sandbox/nonprod/rg-oracle-agent-int/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-oracle-agent-int' (aea0e798-b4fd-4978-9773-5ef983bba0b2), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//
// Excluded from adoption (docs/runbooks/credential-in-code-remediation.md
// step 1, GAPS.md #86): the `DirectLineChannel` and `WebChatChannel` child
// resources. `az group export` nulls out their `key`/`key2` fields, but each
// channel's `sites[].siteId` is itself a live, working Direct Line bearer
// credential -- confirmed by GitHub secret scanning rejecting the push on
// this exact value ("Microsoft Azure Web App Bot Key"), not assumed. Per
// the runbook, a credential found live cannot simply be edited out of an
// adoption unit (replacing it with a literal/null is a real diff against a
// `mode: adoption` unit, and the gate would block on it forever), so the
// channel resources themselves are left out instead; the bot service and its
// `MsTeamsChannel` channel (no credential-bearing properties) are still
// adopted below. Follow the runbook's order of operations before
// re-adding: remediate live first (the Direct Line secret belongs in Key
// Vault, not inline), then rotate, then re-scaffold.

resource botServices_ab_orc_agnt_teams_name_resource 'Microsoft.BotService/botServices@2023-09-15-preview' = {
  kind: 'azurebot'
  location: 'global'
  name: 'ab-orc-agnt-teams'
  properties: {
    disableLocalAuth: false
    displayName: 'ab-orc-agnt-teams'
    endpoint: 'https://edyo-test.fa.us2.oraclecloud.com/api/fusion-ai/orchestrator/collabTools/v1/teams-message'
    iconUrl: 'https://docs.botframework.com/static/devportal/client/images/bot-framework-default.png'
    isCmekEnabled: false
    isStreamingSupported: false
    luisAppIds: []
    msaAppId: 'b0dc2019-092e-40a5-8180-118e39ccfaed'
    msaAppTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    msaAppType: 'SingleTenant'
    schemaTransformationVersion: '1.3'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  sku: {
    name: 'S1'
  }
  tags: {
    'used by': 'skatta'
  }
}

resource botServices_ab_orc_agnt_teams_name_MsTeamsChannel 'Microsoft.BotService/botServices/channels@2023-09-15-preview' = {
  parent: botServices_ab_orc_agnt_teams_name_resource
  location: 'global'
  name: 'MsTeamsChannel'
  properties: {
    channelName: 'MsTeamsChannel'
    etag: 'W/"56b96b755b8886c8aa9b0676c1489f1e10/6/2026 9:29:56 PM"'
    location: 'global'
    properties: {
      acceptedTerms: true
      callingWebhook: null
      deploymentEnvironment: 'CommercialDeployment'
      enableCalling: false
      incomingCallRoute: 'graphPma'
      isEnabled: true
      isTeamsIvrEnabled: false
    }
    provisioningState: 'Succeeded'
  }
}
