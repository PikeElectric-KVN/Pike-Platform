// workloads/microsoft-azure-enterprise/prod/rg-arc-sql-dev/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-arc-sql-dev' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (167 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   30  arc-machine: an on-prem server registered by the Connected Machine agent, not created by ARM; its properties (osInstallDate, agent version, status) are agent telemetry, and the agent re-registers them. The prefix match also covers the machine's children: extensions, licenseProfiles and runcommands. runcommands matter most -- each one is an imperative script that already ran on the server (IT Infrastructure has 151, on domain controllers, SQL, file and print servers), so a template that declared them would re-execute them on a later deploy
//   137  arc-sql-instance: a SQL Server instance, database or availability group discovered on an Arc-connected machine by the SQL Server extension, not created by ARM. Its properties are inventory and telemetry (edition, version, patch level, last inventory upload) and the extension re-reports them. Same shape as arc-machine, one layer up: the machine is the projection of the server, this is the projection of what is running on it


