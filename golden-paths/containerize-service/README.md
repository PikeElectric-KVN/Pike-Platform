# Golden path: Containerize a service

**Status: in development** — not yet self-service. See "Launch
readiness" below for why.

Per `AGENTS.md` §2.1: produces a Dockerfile (and matching devcontainer
config) built from Pike's curated, pre-scanned base image registry —
never `FROM` an arbitrary public image. This path's output (a built,
scanned container image) is deploy-target agnostic; it feeds either
Azure Container Apps or AKS (see `docs/adr/0002-compute-target-escalation-criteria.md`).

## What you get

- A multi-stage `Dockerfile` for your stack (`dotnet/`, `node/` or
  `python/`), pinned to the stack's **Recommended** version in
  `base-images.md`, non-root by default in the final stage. Each stack
  also has a **Latest** version: swap both `FROM` lines to its images
  and nothing else changes.
- A matching `.devcontainer/devcontainer.json` for local dev, built
  from the same Dockerfile's `build` stage (the one with the actual
  SDK/toolchain — the shipped runtime stage is deliberately minimal and
  has no shell to develop in).
- A reusable CI scan gate
  (`.github/workflows/containerize-service-scan.yml`): builds the
  image, checks it's built from an approved base image, runs a Trivy
  vulnerability scan (SARIF uploaded to code scanning), and — on merge
  to main — pushes to GHCR with a build-provenance attestation.

## Usage

1. Copy the directory for your stack (e.g. `dotnet/`) into your
   service's repo, including its `.devcontainer/`.
2. Each stack is a runnable hello world with telemetry (see "Telemetry"
   below): replace its endpoints with your own. For `dotnet/`, rename
   `YourApp.csproj` (and `YourApp.csproj` / `YourApp.dll` in the
   Dockerfile) to your project's name; for `node/`, the `name` in
   `package.json`.
3. Call the scan gate from your own workflow:
   ```yaml
   jobs:
     containerize:
       uses: PikeElectric/pike-platform/.github/workflows/containerize-service-scan.yml@v1
       with:
         dockerfile-path: dotnet/Dockerfile
         image-name: my-service
         push: ${{ github.ref == 'refs/heads/main' }}
   ```

## Telemetry with no hand wiring (plan A8)

Every stack is a working hello world, not just a Dockerfile (`GET /` and
`GET /health` on `$PORT`, default 8080), with a telemetry bootstrap that
sets up the Azure Monitor OpenTelemetry Distro
([.NET](https://learn.microsoft.com/azure/azure-monitor/app/opentelemetry-enable?tabs=aspnetcore),
[Node.js](https://learn.microsoft.com/azure/azure-monitor/app/opentelemetry-enable?tabs=nodejs),
[Python](https://learn.microsoft.com/azure/azure-monitor/app/opentelemetry-enable?tabs=python)).
It sends the service's requests, dependencies (HTTP, Azure SDK including
Service Bus, Postgres), logs and metrics to the domain tier's Application
Insights (`appi-<domain>-<tier>-eastus2-001`, `modules/app-insights`).

| Stack | Bootstrap | Where it's called | Logs that reach App Insights |
|---|---|---|---|
| `dotnet/` | `Telemetry.cs` | `builder.AddPikeTelemetry()` before `builder.Build()` in `Program.cs` | `ILogger`, at the levels in `appsettings.json` |
| `node/` | `src/telemetry.js` | `require("./telemetry").configure()`, the first statement of `src/index.js` | `console.*` |
| `python/` | `telemetry.py` | `telemetry.configure()`, the first two lines of `main.py` | the `logging` module, INFO and above |

The new-service `api-service` and `worker` templates carry the same
`telemetry.js` as `node/`.

**It reads everything from the environment the platform sets:**

| Variable | Set by | Used for |
|---|---|---|
| `APPLICATIONINSIGHTS_CONNECTION_STRING` | build-deploy with `platform-bindings: true` (or your `config-file` `env`) | Where to send. Not set: telemetry is off and the service runs normally with console logs only, so local runs and tests need nothing. |
| `AZURE_CLIENT_ID` | build-deploy with `platform-bindings: true` | The app's managed identity, which `DefaultAzureCredential` asks Container Apps for. App Insights has local auth off, so ingestion takes only an Entra token; the identity has Monitoring Metrics Publisher on the component. |
| `CONTAINER_APP_NAME` / `CONTAINER_APP_JOB_NAME` | Container Apps itself | `cloud_RoleName`, unless `OTEL_SERVICE_NAME` is set. It equals the component name, which the integration workbook and alerts split on. |

**Rules that matter:**
- Configure telemetry before anything else is loaded. The Node and
  Python Distros instrument libraries by patching them as they load, and
  one loaded first escapes it. (Python: FastAPI then falls back to its own
  tracing without the `/health` exclusion, and Flask and Django aren't
  traced; `configure()` logs a warning. Node: `http` itself escapes, so
  no requests are traced.) A worker or job does the same, with no web
  framework.
- `/health` isn't traced, so probes don't fill the requests table.
- Node only: `src/index.js` calls `telemetry.shutdown()` on SIGTERM, which
  Container Apps sends when it stops a replica; without it the last few
  seconds of telemetry are lost. If you add your own SIGTERM handler, call
  it there. .NET and Python flush on shutdown by themselves.
- Never log or attach payload bodies (strategy §3.1): they go to the
  payload archive, not telemetry.
- Sampling is each Distro's default: at most 5 traces a second, which
  keeps nearly every trace at dev volumes. It's adaptive and counts
  untraced `/health` probes too, so a few requests right after a start or
  a burst of probes can be dropped; logs inside a dropped trace are
  dropped with it. To use the strategy's 25% in prod, set the prod
  `config-file` `env` per stack: .NET and Python,
  `OTEL_TRACES_SAMPLER: microsoft.fixed_percentage` and
  `OTEL_TRACES_SAMPLER_ARG: "0.25"`; Node,
  `OTEL_TRACES_SAMPLER: parentbased_trace_id_ratio` and
  `OTEL_TRACES_SAMPLER_ARG: "0.25"`. (Node's Distro 1.20.1 ignores
  `microsoft.fixed_percentage` and keeps its rate limit. .NET's 1.6.0 reads
  neither variable, so `Telemetry.cs` applies the two `microsoft.*`
  samplers itself.)
- Locally, to send to dev's App Insights, set the connection string and
  `OTEL_SERVICE_NAME`; `DefaultAzureCredential` then uses your `az login`,
  which needs Monitoring Metrics Publisher on the component.
- Library versions are pinned exactly (`docs/dependency-version-policy.md`);
  your service owns them once copied.

**If nothing arrives:** the container log says `telemetry is off` (no
connection string; turn on `platform-bindings`), `DefaultAzureCredential
failed` / `CredentialUnavailableError` (no `AZURE_CLIENT_ID`), or the
exporter logs a 403 (the identity lacks Monitoring Metrics Publisher: the
domain unit's `metricsPublisherPrincipalIds`). Check with
`requests | where cloud_RoleName == "<component>"` in the tier's App
Insights.

## Python: the runtime image is patched at build (v2.2.0)

`python:3.14-slim` lags Debian's security updates and ships pip with
vendored packages, and on 2026-11-14 that alone failed build-deploy's
Trivy gate (HIGH or CRITICAL findings that have a fix). So the final
stage runs `apt-get -y upgrade` and uninstalls pip. Your service can't
run pip at runtime: install what it needs in the build stage. See
`CHANGELOG.md`.

Tests: `containerize-service.tests.ps1` runs the python app with
`python-telemetry-harness.py` against a local stand-in for App Insights
ingestion (telemetry off, on, and the framework imported too early), and
builds and runs the image with and without a connection string, and
checks it has Debian's security updates and no pip.

For `dotnet/`, `node/` and the new-service `api-service` and `worker`
templates, it builds each real image and runs it with
`container-telemetry-harness.py`: telemetry off, and on against local
stand-ins for App Insights ingestion (HTTPS) and Container Apps' managed
identity endpoint. "On" passes when the requests arrive under the
Container App's name, carry the stand-in's Entra token, and that token was
asked for with `AZURE_CLIENT_ID`, and `/health` isn't among them. Behind a
TLS-inspecting proxy, set `PIKE_BUILD_CA_CERT` to the proxy's root
certificate (PEM) so `npm ci` works in the local build; CI doesn't need it.

Where the built image actually gets pushed is `golden-paths/build-
deploy/README.md`'s concern, not this golden path's — see its
"Registry model" section (`ADR-0004`, `E18`): one registry per domain
per environment tier, and production never gets a direct push, only a
promoted copy of what was already built and scanned here for
non-prod.

## Escape hatch

If a service genuinely doesn't fit this shape (a stack not in
`base-images.md`, a build that can't be expressed as the multi-stage
pattern here), document why in your own service's README under an
`## Exceptions` heading, and note it in the PR that adopts this golden
path. Exceptions are allowed; undocumented ones are not.

## Launch readiness (`S5.5`)

Run against `docs/launch-readiness-checklist.md`, 2026-09-16:

This golden path's own output — a Dockerfile template and a CI scan
gate — doesn't itself create a running Azure resource with telemetry,
alerting, or an on-call surface. Those checklist items apply once an
image built this way is actually deployed and running (Container Apps
or AKS, via `E6`/`E14`), not to this epic's output in isolation. Most
of the checklist's items (telemetry flows, alerting proven to fire, a
dashboard, on-call/escalation, runbooks) genuinely don't apply here —
**not because this path is exempt, but because there's no running
thing yet to attach them to.** That's why status stays **in
development**: it's a real, working starter kit, but "self-service, no
ticket" implies a fully supported path end-to-end, and this is only
the first stage of that (containerize → build/deploy → running
resource with its own readiness check). Re-run this checklist once
`E6`/`E14` deployment is wired to this path's output, not before.

One checklist item genuinely does apply now and is met: **rollback/
self-remediation without platform-team intervention** — a dev team can
re-run `docker build` and redeploy on their own; nothing here requires
a platform-team hand-off.
