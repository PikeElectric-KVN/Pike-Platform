# Runbook: Deploy to prod

Prod deploys only through the pipeline, and only from a git tag (Joel,
2026-11-11; `docs/plans/prod-stage.md`). Merging a prod unit to `main`
previews it and deploys nothing. `deploy-units.yml` skips the prod wave
and says so in its summary.

## Deploy to prod

1. **Merge** the change to `main` as usual: PR review, the what-if gate,
   and a green `deploy-units` run for any non-prod part.
2. **Tag** the merged commit on `main` with an annotated `prod/` tag. The
   name is `prod/YYYY.MM.DD-N` (N counts from 1 per day), and the message
   says what's going to prod:

   ```bash
   git fetch origin main
   ```

   ```bash
   git tag -a prod/2026.11.12-1 -m "pdf-extractor prod: first deploy (#351, #338)" <main sha>
   ```

3. **Push** the tag:

   ```bash
   git push origin prod/2026.11.12-1
   ```

4. **Approve.** `deploy-prod.yml` starts on the tag. It refuses a tag that
   isn't on `main` or isn't named `prod/YYYY.MM.DD-N`, plans the prod units
   changed since the last `prod/` tag that deployed, filters them to
   `ci/units/granted-prod-units.txt` minus `ci/units/held-prod-units.txt`,
   and re-runs their what-if. Read the
   plan and the re-check in the run's summary, then approve the `deploy`
   job's `prod` environment review. It deploys as
   `id-iac-deploy-workloads-prod`.

The run's last job writes the tag, its message, the commit, the units and
each unit's result to the summary.

## Before an app's first prod tag

A prod unit merged to `main` deploys nothing until these are done. All of
them are by hand, by a cloud team lead (Joel for now), under their own
privileged access. Agents never do them (ADR-0008 decision C). The unit's
PR only puts them in the repo.

1. **Network the database needs, once per domain.** A prod unit with a
   database puts its server in the tier's Postgres subnet and registers it
   in the tier's Postgres zone (`domains/<domain>.json` `tiers.prod.postgres`).
   The zone must be linked to that subnet's VNet first, or the deploy fails.
   Field Services: the hub's `privatelink.postgres.database.azure.com`
   (`rg-dns-privatelink`, Shared Services) wasn't linked to
   `vnet-fieldservices-prod-eastus2-001` (read live 2026-11-16). The link,
   `link-vnet-fieldservices-prod`, is codified in
   `workloads/field-services/prod/rg-fieldservices-prod/main.bicep` (Joel,
   2026-11-16). It's the Postgres zone only: every other zone keeps the
   prod vault decision (2026-11-11: hub-resolved zone, no spoke link, no
   firewall change), and Postgres is the exception only because a
   VNet-integrated Flexible Server requires its zone linked to its VNet.
   A cloud team lead applies it, never an agent. The unit is an adopted
   draft that nothing deploys, so apply just the link, with the unit's exact values, under an identity
   with Private DNS Zone Contributor on `rg-dns-privatelink`. The what-if
   shows one **Create** (`link-vnet-fieldservices-prod`) and every other
   resource in the group as Ignore (previewed 2026-11-16):

   ```bash
   az deployment group what-if --subscription dd3b0df5-64b5-4957-91d9-460799751de0 \
     --resource-group rg-dns-privatelink --name dns-link-privatelink.postgres.database.azure.com \
     --template-file modules/private-dns-zone-vnet-link/main.bicep \
     --parameters zoneName=privatelink.postgres.database.azure.com linkName=link-vnet-fieldservices-prod \
       virtualNetworkId=/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-fieldservices-prod/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-prod-eastus2-001 \
       environment=prod costCenter=CC-FIELDSERVICES owner=field-services-team applicationName="Field Services Platform"
   ```

   Then the same with `az deployment group create`. Verify:

   ```bash
   az network private-dns link vnet show --subscription dd3b0df5-64b5-4957-91d9-460799751de0 \
     -g rg-dns-privatelink -z privatelink.postgres.database.azure.com -n link-vnet-fieldservices-prod \
     --query "{state:provisioningState, vnet:virtualNetwork.id}"
   ```
2. **Apply the unit's prod grant instance**
   (`modules/iac-deploy-workloads-prod-rg-grant/instances/<unit>.bicepparam`):
   what-if, then create, at subscription scope, as in
   `docs/runbooks/pipeline-identities.md`, "Grant a prod workload RG". It
   creates the app's resource group and the deploy identity's conditioned
   access. A rendered instance says `APPLIED BY HAND, NEVER BY A PIPELINE`;
   so does every hand-written one, in its own words.
3. **Entra groups.** Prod vaults name the tier's officers
   (`tiers.prod.secretsOfficers`), not the request's. Field Services' is
   `Azure - Field Services Prod Secrets Officers` (#338, no standing
   members, activated just in time), which already exists: no new group.
   A request's `developers` group gets nothing in prod.
4. **Tag and approve** as in "Deploy to prod" above. The first tag after
   the unit merges includes it.
5. **The app repo's `prod` GitHub environment**, set by a repo admin of
   the app repo:
   - deployment refs: selected tags only, `v*`, no branches;
   - required reviewer `sirschrockalot`, self-review allowed (D3, the same
     recorded SOC exception as here);
   - variables from the prod unit's deployment outputs
     (`az deployment group show -g <rg> -n <deployment> --query properties.outputs`):
     `AZURE_CLIENT_ID` (`deployIdentityClientId`), `AZURE_TENANT_ID`,
     `AZURE_SUBSCRIPTION_ID`, the vault name, the prod registry
     (`crfieldservicesprodeastus2001`), and for a database
     `AZURE_MIGRATE_CLIENT_ID`, `POSTGRES_SERVER_FQDN` and
     `POSTGRES_DATABASE_NAME`. `onboard-units.sh --outputs` lists the
     dev tier's only.
   The deploy identity trusts only `environment:prod`, so nothing else in
   the repo can deploy to prod.
6. **Seed secrets** with `modules/app-platform-stack/seed-secrets.sh` from
   Pike's network (the vault is reachable only through its private
   endpoint), after activating into the prod Secrets Officers group.

App-side work, in the app's own repo: a promotion workflow that deploys
to the `prod` environment from a release tag (pdf-extractor's
`promote-prod.yml` is the pattern).

### F4: UnitTrack and ops-request-assistant (2026-11-16)

| Step | UnitTrack (`rg-unittrack-prod`) | ops-request-assistant (`rg-ops-request-assistant-prod`) |
|---|---|---|
| Unit | rendered from `workload-requests/field-services/unittrack.json` | hand-written (its `main.bicep` says why) |
| 1. Postgres zone link | `link-vnet-fieldservices-prod`, once, before either | (shared with UnitTrack) |
| 2. Grant instance | `field-services-prod-rg-unittrack-prod` | `field-services-prod-rg-ops-request-assistant-prod` |
| 3. Groups | none new; `developers` stays non-prod | none new |
| 5. Repo environment | `PikeElectric/UnitTrackWebservice` | `PikeElectric/ops-request-assistant` |
| App work | a prod promotion workflow | a prod promotion workflow; sign in to Postgres with an Entra token (the prod server is Entra-only; the app reads `PGPASSWORD` today, GAPS #81) |

Both servers are `prod-standard` (4 vCore, zone-redundant HA,
geo-redundant backup, 35-day restore). Geo-redundant backup can't be
changed after the server is created.

### ofs-spl: OFS SharePoint Link Sync (#502, 2026-11-19)

A `container-apps-job` (scheduled), rendered from
`workload-requests/field-services/ofs-spl.json`. No database or storage, so
there is no zone link to apply.

| Step | ofs-spl (`rg-ofs-spl-prod`) |
|---|---|
| 2. Grant instance | `field-services-prod-rg-ofs-spl-prod` |
| 3. Groups | none new (prod vault uses `Azure - Field Services Prod Secrets Officers`) |
| 5. Repo environment | `PikeElectric/ofs_workorder_sharepoint_integration` |
| App work | a prod deploy calling `build-deploy-container-apps-job.yml@v2` from the `prod` environment; stays `Sync__DryRun=true` until non-prod is verified |

Logs: the prod environment's diagnostic setting sends console and system
logs to `log-fieldservices-prod-eastus2-001` (read live 2026-11-19), the
same workspace the unit names.

## Rules and what they mean

- **Only the cloud team can push `prod/` tags.** The `tags-release-create`
  ruleset (`.github/rulesets/`) lets only `cloud-engineers` and repo admins
  create, move or delete `prod/*` and `v*` tags.
- **A pushed `prod/` tag is permanent.** `tags-release-immutable` blocks
  moving or deleting `prod/*` (and semver `v*.*.*`) tags for everyone. A
  wrong tag, a refused one, or a failed deploy is fixed with the next
  number (`-2`), never by re-pushing the same name.
- **A failed or rejected deploy isn't lost.** The next tag diffs from the
  last `prod/` tag whose deploy *succeeded*, so it picks up the units the
  failed one didn't deploy.
- **First release:** with no earlier successful prod deploy, the plan is
  every unit on `granted-prod-units.txt`.
- **Approval (D3, recorded SOC exception):** Joel is the only `prod`
  reviewer for now and may approve a tag he pushed himself. Revisit when a
  second approver joins; then turn on "prevent self-review".
- **Only granted units deploy.** A prod unit that isn't on
  `ci/units/granted-prod-units.txt` is listed as skipped. Its grant (plan
  PS-2) is applied by Joel once per app, and the line is added in the same
  PR as the grant.
- **Held units don't deploy (Joel, 2026-11-20).** A granted unit on
  `ci/units/held-prod-units.txt` (an app that isn't prod-ready) is listed as
  held and skipped, and the deploy job refuses it again. To release it, take
  it off the list in a PR: that counts as changing the unit, so the next
  `prod/` tag deploys it with everything that waited. Add a line only with
  the reason and who decided.

## Required GitHub settings

Set once by a repo admin; `deploy-prod.yml` doesn't work without them.

| Setting | Value |
|---|---|
| `prod` environment: deployment refs | tags matching `prod/*` only, no branches |
| `prod` environment: required reviewers | `sirschrockalot`; self-review allowed (D3) |
| `prod` environment: variables | `AZURE_DEPLOY_PROD_CLIENT_ID` (id-iac-deploy-workloads-prod), `AZURE_TENANT_ID` |
| `plan` environment: deployment refs | add tags matching `prod/*` next to `main`, so the what-if re-check can run on a tag |
| Tag rulesets | `ci/github/apply-rulesets.sh` (see `ci/github/README.md`) |
