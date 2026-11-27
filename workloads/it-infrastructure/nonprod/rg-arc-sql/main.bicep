// workloads/it-infrastructure/nonprod/rg-arc-sql/main.bicep
// NOT scaffolded from an export: `az group export` refuses this resource
// group. ARM caps template export at 200 tracked resources and
// 'rg-arc-sql' holds 281 -- 21 Arc-discovered SQL Server instances, their
// 161 databases and 17 availability groups, plus the Connected Machine
// agent objects for the servers they run on. See GAPS #78.
//
// The export limit does not change what this unit should contain. All 281
// are curated out by ci/units/lib/export-curation.jq (rules: arc-machine,
// arc-sql-instance) because agents create and re-report them, not ARM. An
// export would have produced this same resource-group declaration and
// nothing else.
//
// Verified rather than assumed: a type census of the live resource group
// returned 281 resources and zero that survive curation.
//
// mode: adoption. Tags stay exactly as live (ADR-0007 section 8).


