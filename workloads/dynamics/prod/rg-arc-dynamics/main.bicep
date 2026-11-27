// workloads/dynamics/prod/rg-arc-dynamics/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-arc-dynamics' (adb5ae00-1d28-405c-a89e-118ce5fd5d21), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (46 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   46  arc-machine: an on-prem server registered by the Connected Machine agent, not created by ARM; its properties (osInstallDate, agent version, status) are agent telemetry, and the agent re-registers them


