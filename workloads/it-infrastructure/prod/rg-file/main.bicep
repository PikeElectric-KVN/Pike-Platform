// workloads/it-infrastructure/prod/rg-file/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-file' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (4 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  asr-seed-disk: Azure Site Recovery seed disk (asrseeddisk-*) from the Azure Migrate replication; Azure-managed runtime state, created and deleted by Server Migration Service. Removed here after replication deleted it live (2026-10-29)
