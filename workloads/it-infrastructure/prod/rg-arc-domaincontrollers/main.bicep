// workloads/it-infrastructure/prod/rg-arc-domaincontrollers/main.bicep
// NOT scaffolded from an export: `az group export` refuses this resource
// group. ARM caps template export at 200 tracked resources and 'rg-arc-domaincontrollers'
// holds 338, all of them Azure Arc agent projections
// (Microsoft.HybridCompute/machines and its extensions, licenseProfiles and
// runcommands). Found 2026-09-30 adopting IT Infrastructure; see GAPS #78.
//
// The export limit does not change what this unit should contain. Every one
// of those 338 resources is curated out by ci/units/lib/export-curation.jq
// (rule: arc-machine) precisely because the Connected Machine agent creates
// and re-registers them, not ARM. An export would therefore have produced
// this same resource-group declaration and nothing else -- identical in
// shape to the already-adopted rg-arc-fps and rg-arc-boomi units.
//
// Verified rather than assumed: a type census of the live resource group
// returned 338 resources and zero that survive curation.
//
// mode: adoption. Tags stay exactly as live (ADR-0007 section 8).


