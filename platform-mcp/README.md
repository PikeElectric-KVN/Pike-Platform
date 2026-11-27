# pike-platform MCP server

An MCP server that helps anyone working with an AI assistant ask for Azure
infrastructure the way pike-platform requires. It answers three things: what
the platform supports, what already exists for a domain, and whether a request
is ready, missing information or out of scope.

It is **read-only**. It reads this repo, and for the live view it runs
read-only Azure Resource Graph queries as the developer's own `az login`.
`request_status` reads PRs and deploy-units runs through `gh`. It never writes
to Azure or GitHub. It stops at "ready": a ready answer shows the request file and the units it
renders, but the server doesn't write them, open PRs or deploy. The plan is
to grow it here and move it into its own repo once it's rolled out to app
teams (see [EXTENDING.md](EXTENDING.md)).

## Tools

| Tool | What it answers |
|---|---|
| `get_capabilities` | What can be requested today (database engines and tiers, container app archetypes), what can't and why, what's cloud-team only, domains, request fields, escalation route |
| `describe_domain(domain, live=True)` | Per tier, the domain's resource groups (from the repo's units) and platform pieces (Container Apps environment, registry, workspace, Service Bus namespace, VNet) from its topology file, `domains/<domain>.json`, plus the band's shared pieces from `platform/<band>.json` (plan F5). The `live` section compares Azure with the repo and reports drift (see below) |
| `request_status(request, github=True)` | Where a workload request has got to after "ready": whether the request file is present and valid, the units the request engine generates for it, and for each whether it's on main, its open PRs and last merged PR, and its last deploy state from the deploy-units runs |
| `whats_running(domain=None)` | What's running and who owns it: every live Container App and job with its image, active revision, URL and last change, joined to the registry's workload, owner and cost center, plus what's declared but not live and live but declared nowhere (see "Deploy facts" below) |
| `check_request(request, domain, edit=None)` | The request engine's check of a request in the request-file shape (see below): `ready`, `needs_info` (with the questions to ask), `blocked` (the domain lacks platform pieces) or `out_of_scope` (with the reason and the escalation route), plus a per-environment plan. A `ready` answer carries the request file and the units it renders. If something registered already looks like the request, `existing` lists it and a warning says so; it never changes the status (D-DUP) |
| `find_existing(name)` | What's already registered under a name like this one (workload, application, component, app or resource group), with its owner and where it lives |

The server also sends the AI instructions. In short: check before building,
ask instead of guessing, refuse out-of-scope work instead of finding a way
around it, and never ask app teams for resource IDs.

## check_request

`check_request` runs `pike_request_engine/check.py` (implementation plan F6),
so it gives the answers CI gives:

- **`request`** is the request-file shape, the JSON of
  `workload-requests/<domain>/<workload>.json` (see
  [workload-requests/README.md](../workload-requests/README.md)), and
  **`domain`** is its folder. Schema problems come from the same validator and
  wording as `generate-from-request.sh`. IDs (`githubRepoId`, `objectId`) are
  never asked for: `--resolve` fills them in.
- **`ready`** carries `file` (the request file to commit, `{path, content}`)
  and `units` (the units it renders: paths, and their files once the IDs are
  filled in). A request with several components is `blocked` until the
  workload-stack module exists. Each non-prod plan entry says whether the
  pipeline is `granted` its resource group (`ci/units/granted-nonprod-units.txt`).
  A new workload's isn't, so the entry also says who onboards it:
  `onboarding: "in-request"` when the domain's topology has an `onboarding`
  block (the PR carries the rendered grant instance, merging needs one
  cloud-engineers approval, and deploy-units creates the group on merge), or
  `"cloud-team"` when it doesn't (the cloud team onboards it by hand, and
  until then its what-if and first deploy wait). `warnings` says which.
- **`edit`** replaces one top-level section of `request` before checking
  (`{"section": "owner", "value": "field-services-team"}`; `null` removes it).
  It never merges. Every answer returns the checked `request`, so a client
  edits that.
- **`rulesVersion`** is on every answer: the package version, which pins the
  rules. The data (the request schema, `domains/`, `capabilities/`) is read
  from the checkout; `data` says which commit and whether its data files match
  `origin/main`.

**The old shape**, `{domain, workloadName, environments, applicationName,
owner, costCenter, githubRepo, resources: [{type, ...}]}`, still works until
rules version 0.2.0 (`pike_platform_mcp/legacy.py`). It's mapped onto the
request-file shape, fields come back under their old names, and the answer
carries `deprecated`. Database resources are checked there against the
capability folders, because the request file has no database section yet.

## Where the rules come from

- **Database engines and tiers, and storage:** read live from the
  capability folders, `capabilities/<name>/catalog.json`, by the request
  engine. Each folder's `status` says whether it's self-service.
- **Domains and topology:** scanned from the `workloads/*/*/*/` units. This
  covers adopted Bicep and module-based `.bicepparam` files.
- **Supported, unsupported and cloud-team-only lists:**
  `pike_platform_mcp/capabilities.json`, hand-maintained, with a source for
  each entry.

## The request engine

`pike_request_engine/` is the request engine (ADR-0012, implementation plan
F2): it validates workload requests against the full JSON Schema and expands
them into deployment units. For a non-prod unit in a domain with an
`onboarding` block, it also renders the unit's grant instance and its line in
`ci/units/granted-nonprod-units.txt`, and `check_request` returns the instance
with each unit. `ci/units/generate-from-request.sh` is its CLI,
and its tests are `tests/test_request_engine.py`. It lives in this project so
the MCP server can move onto it (F6) instead of keeping its own copy of the
rules. It has no MCP dependency.

## Request status

`pike_request_engine/status.py` (implementation plan F7) answers "where has
my request got to?". Given a workload name or a request file, it validates the
request and renders its units with the engine, then looks each one up:

- **On main:** `git cat-file` against `origin/main` in this checkout, so run
  `git fetch` first for an up-to-date answer.
- **PRs:** the last 200 PRs (`gh pr list --state all`), matched by the files
  they change. Open PRs and the newest merged one are reported.
- **Deploy state:** the newest of the last 20 deploy-units runs whose
  `deploy-plan.json` artifact names the unit, read with `gh run download`.
  Runs that only list it as "preview only" are passed over. A unit in the
  nonprod wave counts as `deployed` only if it's in
  `ci/units/granted-nonprod-units.txt` and the run's deploy job succeeded.
  Prod and global waves have no deploy identity yet, so they stay `planned`.
  A unit not on main is `not-merged`, and no run is downloaded for it.
- **Onboarding:** each non-prod unit says whether it's `granted`, from
  `ci/units/granted-nonprod-units.txt`, even offline. A new workload's
  resource group and its pipeline grant are a cloud-team step
  (`docs/runbooks/pipeline-identities.md`), so ungranted units are listed
  under `onboarding` before the PR merges.

The GitHub and git lookups go through a `Sources` object; `GhSources` runs
them for real, and `tests/test_request_status.py` passes fixtures
(`tests/fixtures/request-status/`). Without `gh` or a sign-in, the report
says so and the local checks still come back. From this folder:

```bash
uv run python -m pike_request_engine.status pdf-extractor            # or a request file path
uv run python -m pike_request_engine.status pdf-extractor --offline  # request and units only
```

## The registry projection

`pike_request_engine/registry.py` (implementation plan R1 and R2) is the
service registry, computed on demand from the repo. Nothing it produces is
committed. Entries come only from the golden path (D-REG):

- **`source: request`**: each workload request's components, what it
  provides, what it consumes and its resources (the units the engine renders,
  and whether each is committed). `consumes` is derived from the request's
  capability sections (a capability folder's `requestSection`): an object
  with `access`, or with `components: [{name, access}]`, is a grant, and its
  role comes from the capability's catalog. Nobody writes `consumes` by hand,
  so it can't disagree with what's granted.
- **`source: adopted`**: each resource-group unit under `workloads/` that no
  request generated, seeded through the unit reader
  (`pike_request_engine/units.py`) from its params (managed units), its
  resource group's tags in the subscription unit, or failing those its
  resources' tags. Tags are codified as live and not remediated, so the
  spellings seen live (`owner`, `used by`, `cost-center`, `project`, ...) are
  read, and missing, misspelt or conflicting tags come back as `flags` with a
  `tagStatus` of `complete`, `partial` or `missing`. They never fail the run.

Read only: no Azure, no gh. From this folder:

```bash
uv run python -m pike_request_engine.registry --summary                # counts and flag totals
uv run python -m pike_request_engine.registry --source adopted         # the brownfield seed
uv run python -m pike_request_engine.registry --workload crew-sync     # one entry
```

`find_existing` (R7) looks for entries a new request may duplicate. It
compares names by stem (no `rg-`/`ca-`/`job-` prefix, tier suffix, case or
punctuation), so `rg-pdf-extractor-dev`, `ca-pdf-extractor-qa` and "PDF
Extractor" all match. It checks the request's workload, applicationName and
components against every entry's names, Container Apps and managed units'
`appName`s. It also flags resource groups the request would create that
already exist, a shared `githubRepo`, and something another workload already
provides. `check_request` puts what it finds in `existing`, with one warning:
warn, never refuse (D-DUP). A match is a question for the requester, not
proof.

`tests/test_registry.py` covers it over fixture repo trees, plus a smoke run
over this checkout.

## Deploy facts: what's running

`pike_request_engine/live.py` (implementation plan R6) pulls deploy facts
instead of having build-deploy push them. One read-only Resource Graph query
(`live.QUERY`, also its export allowlist: container names and images, never
the env or secrets) reads every Container App and Container Apps job: image
(repository, tag, digest), active revision, URL, state and last change. They
are joined to the registry by subscription, resource group and name.

What counts as declared:
- a request component (api-service, worker, container-apps-job) in each
  committed unit's resource group;
- a `Microsoft.App/containerApps` or `Microsoft.App/jobs` resource in an
  adopted unit's `main.bicep`;
- each `appName` in a hand-written managed unit (the app's pipeline creates
  the app, not the unit).

A declared name matches a live app named `<name>`, `ca-<name>`,
`<name>-<tier>`, `ca-<name>-<tier>` or `job-<name>[-<tier>]`: build-deploy's
`app-name` is the caller's choice, and those are the names in use. The result
has `running` (every live app, declared or not), `declaredNotLive` and
`liveUndeclared`. An owner the registry doesn't know comes from the app's own
tags.

Nothing is committed. The nightly `deploy-facts` workflow runs it under the
read-only plan identity and publishes `whats-running.md` (also the job
summary) and `whats-running.json` as an artifact. The `whats_running` tool
runs it as the developer's own `az login`, over the subscriptions the units
name. drift-detect's nightly run appends the declared-vs-live part to its
report (R9, `--section declared-vs-live`): what-if can't see an app nobody
declared. From this folder:

```bash
uv run python -m pike_request_engine.live --azure --markdown /tmp/running.md > /tmp/running.json
uv run python -m pike_request_engine.live --facts rows.json --domain mdm   # saved az graph query output
uv run python -m pike_request_engine.live --query                          # the KQL
```

`tests/test_live.py` covers it with Resource Graph fixtures
(`tests/fixtures/deploy-facts/`); CI never calls Azure.

## The live view

`describe_domain` queries Azure Resource Graph for the domain's subscriptions
(taken from its `unit.json` files) and reports, per resource group:

- `inAzure`: resources Azure has.
- `taggedAsIaC`: resources not named in the unit but tagged `ManagedBy`.
  Module-based units compute their names, and apps deploy their own container
  apps through build-deploy, so these aren't drift.
- `notInRepo`: everything else. This is drift. The AI is told never to build
  on it, and that fixing it is cloud-team work.

It also lists domain resource groups with no unit and units that weren't found
in Azure. It skips resource groups Azure creates and owns itself (`managedBy`
set, such as a Container Apps environment's infrastructure group). It only sees
what the developer's login can read. Without `az` or a sign-in, the live
section says so and the repo view still comes back. Tests replace the Graph
call with a fake, so CI never calls Azure.

## Run it

From this folder:

```bash
uv run --group dev pytest -q        # behaviour tests against this repo
uv run pike-platform-mcp            # stdio server
```

By default it reads the repo it lives in. Set `PIKE_PLATFORM_REPO` to point it
at a different checkout.

### Hosted mode (P5)

`uv run pike-platform-mcp --http` serves the same tools over streamable HTTP
(stateless, JSON responses) at `/mcp`, with `/healthz` for probes. It's the
entry point the hosted Container App runs; see
[docs/plans/p5-hosted-platform-mcp.md](../docs/plans/p5-hosted-platform-mcp.md).

**Sign-in (P5-2, `pike_platform_mcp/auth.py`).** With the three `PIKE_MCP_*`
Entra settings below, every request to `/mcp` needs an Entra v2 access token
for the API registration:
- a person through Claude needs the scope `Platform.Read` and the app role
  `Platform.User` (the pilot group, D5);
- the ops-request-assistant needs an app-only token with the app role
  `Platform.Assistant`.

A missing or invalid token gets a 401 whose `WWW-Authenticate` header points at
the protected resource metadata (`/.well-known/oauth-protected-resource/mcp`),
which is how Claude finds Entra. A valid token without the role gets a 403.
Without the Entra settings the server refuses to listen anywhere but
localhost.

| Setting | Default | What it does |
|---|---|---|
| `PIKE_MCP_HOST`, `PIKE_MCP_PORT` | `127.0.0.1`, `8000` | Where it listens |
| `PIKE_MCP_TENANT_ID`, `PIKE_MCP_API_CLIENT_ID`, `PIKE_MCP_PUBLIC_URL` | unset (no sign-in, localhost only) | Entra sign-in. `PIKE_MCP_PUBLIC_URL` is the connector URL, e.g. `https://<fqdn>/mcp`: exactly the API registration's Application ID URI, no trailing slash |
| `PIKE_MCP_ALLOWED_HOSTS` | local only, or the public URL's host when sign-in is on | Comma-separated `Host` header values it answers to (DNS-rebinding protection), e.g. its public FQDN |
| `PIKE_MCP_READER_CLIENT_ID` | unset (use `az`) | Client ID of the read-only managed identity for Azure reads |
| `PIKE_MCP_GITHUB_APP_ID`, `PIKE_MCP_GITHUB_INSTALLATION_ID`, `PIKE_MCP_GITHUB_APP_KEY` | unset (use `gh` and this checkout) | The read-only GitHub App; the key is the PEM, from a Key Vault secret reference |
| `PIKE_MCP_REPO_DIR`, `PIKE_MCP_REFRESH_SECONDS` | `/tmp/pike-platform`, 300 | Where the mirror of main lives, and how often it's refreshed |
| `PIKE_MCP_RATE_PER_MINUTE` | 60 | Calls per caller per minute |
| `PIKE_MCP_RESULT_LIMIT` | 140000 | Largest answer in characters; claude.ai and Desktop cap tool results at about 150,000 |

**Hosted Azure reads (P5-3a, `pike_platform_mcp/azure.py`).** With
`PIKE_MCP_READER_CLIENT_ID` set, `describe_domain`'s live view and
`whats_running` run Resource Graph over REST as that managed identity
(`id-platform-mcp-reader-<tier>`, Reader on the Field Services and MDM
subscriptions, D3), not `az`. It uses that identity explicitly, never a default
credential chain, because the app also carries its deploy identity. Subscriptions
it can't read come back as `unreadableSubscriptions`, and nothing in them is
reported as missing.

**Hosted GitHub reads and data (P5-3b, `pike_platform_mcp/github.py`).** With
the three `PIKE_MCP_GITHUB_*` settings, the server uses the read-only
"pike-platform reader" GitHub App (D4) instead of `gh` and a checkout:
- at start-up it makes a shallow clone of `main` (readiness waits for it) and
  points `PIKE_PLATFORM_REPO` at it. Every few minutes it fetches main, checks
  the new commit out beside the old one and switches with one symlink swap.
  Rules stay pinned by the image; data is main's. `/healthz` shows
  `dataCommit` and `dataAgeSeconds`;
- `request_status` reads PRs (GraphQL), deploy-units runs, jobs and
  `deploy-plan` artifacts through the App's installation token, asked for
  read permissions on pike-platform only. The token never goes into argv,
  logs or git config.

In both modes:
- every tool call writes one audit event to stderr, a JSON line with
  `"event": "platform_mcp.tool_call"`: the tool, its arguments (capped at
  4 KB), the caller (`oid`, `upn`, `tid` and client from the token), the
  outcome, the duration and the rules version. A refused token writes
  `platform_mcp.auth_failure`. Tokens are never logged;
- every tool is marked read-only (`readOnlyHint`);
- `request_status` only reads request files under `workload-requests/`;
- PR titles and Azure tag values come back as one line of at most 256
  characters, with control characters removed.

## Use it from Claude Code

```bash
claude mcp add pike-platform -s user -- uv run --directory <path-to-pike-platform>/platform-mcp pike-platform-mcp
```

`-s user` makes it available in every folder, including app repos. Start a new
session after adding it, then try:

- "I need a Postgres database and an API for a new app called crewboard in Field Services dev."
- "Can I get a Cosmos DB for my app?"
- "Add a subnet for my app in the Field Services VNet."
- "What does Field Services already have in qa?"

Remove it with `claude mcp remove pike-platform -s user`.

## Known limits

- Drift is matched by resource name and `ManagedBy` tag, not by deployment
  stack membership, so a mistagged resource can hide drift.
- The owner, cost center and workload name checks follow conventions seen in
  the repo, not a published standard.
- No writing files, PR or deploy. It stops at "ready". `request_status`
  reports on what happened after that; it doesn't act on it.
- `request_status` only sees the last 200 PRs and 20 deploy-units runs, and
  deploy-plan artifacts expire after 90 days. Older history shows as
  `not-seen`. It reads the granted-units list from this checkout, which may
  differ from the list at the time of a run.
