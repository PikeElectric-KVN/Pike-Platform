Fixture repo for ci/units tests (PIKE_REPO_ROOT points here). Not real
infrastructure, and not discovered as units by the real repo: units only
live under the top-level unit roots (ADR-0007 §2).

Dependency shape exercised by the tests:
  modules/net        <- rg-demo-dev (direct using)
                     <- modules/composite <- rg-demo-shared (using)
                                          <- workloads/demo/nonprod/rg-demo-qa/main.bicep <- rg-demo-qa (using)
  modules/sub        <- demo-nonprod (subscription scope)
  modules/mg         <- landing-zone/management-groups (tenant scope)
  modules/unused     <- nothing
  modules/net/main.tests.bicepparam is a consumer of net but NOT a unit.
