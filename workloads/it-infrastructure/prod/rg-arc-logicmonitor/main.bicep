// workloads/it-infrastructure/prod/rg-arc-logicmonitor/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-arc-logicmonitor' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (39 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   39  arc-machine: an on-prem server registered by the Connected Machine agent, not created by ARM; its properties (osInstallDate, agent version, status) are agent telemetry, and the agent re-registers them. The prefix match also covers the machine's children: extensions, licenseProfiles and runcommands. runcommands matter most -- each one is an imperative script that already ran on the server (IT Infrastructure has 151, on domain controllers, SQL, file and print servers), so a template that declared them would re-execute them on a later deploy


