# Containerize a service: changelog

Each stack's template is versioned on its own; the version is the
first line of its `Dockerfile`. Templates are copied into app repos,
not referenced, so a new version reaches an app only when its team
copies the template again (`AGENTS.md` §5). Add the entry here in the
same PR as the change. A version is released when it's on `main` with
its entry dated, and `template-image-scan` (`containerize-service-tests.yml`,
build-deploy's Trivy gate on each template) passed on that PR.

## python

### v2.2.0 (2026-11-14)

- The final stage applies Debian's updates (`apt-get -y upgrade`) and
  uninstalls pip. Before this, an app built from the template failed
  build-deploy's Trivy gate (HIGH or CRITICAL findings that have a
  fix) on `python:3.14-slim` itself: `zlib1g` before `deb13u1`, and
  `msgpack`, `setuptools` and `urllib3` vendored inside pip 26.2.2.
  Re-importing the base image doesn't help, because upstream lags
  Debian's security updates. Same fix as `ci/b2-canary` (#454).
- **If your service runs pip at runtime**, install what it needs in
  the build stage instead; the runtime image no longer has pip.
- To take it: copy the final stage's new `RUN` line into your
  `Dockerfile`.

### v2.1.0 (2026-11-13)

- Runnable FastAPI hello world (`main.py`, `requirements.txt`) and
  `telemetry.py`, which sends traces, logs and metrics to the tier's
  App Insights (plan A8). The Dockerfile's build is unchanged.

### v2.0.0 (2026-10-29)

- Python 3.12 (Azure Linux, MCR) to 3.14 (`python:3.14-slim`, the
  Recommended version) from the Docker Official Image.

## dotnet

### v2.1.0 (2026-11-16)

- Runnable ASP.NET Core hello world (`YourApp.csproj`, `Program.cs`,
  `appsettings.json`) and `Telemetry.cs`, which sends requests, logs and
  metrics to the tier's App Insights with the Azure Monitor OpenTelemetry
  Distro (`Azure.Monitor.OpenTelemetry.AspNetCore` 1.6.0, `Azure.Identity`
  1.21.0, pinned exactly). Same behaviour as the python template: off
  without `APPLICATIONINSIGHTS_CONNECTION_STRING`; sends with an Entra
  token as the managed identity in `AZURE_CLIENT_ID` (local auth is off);
  `cloud_RoleName` from `OTEL_SERVICE_NAME`, then the Container App's or
  job's name; `/health` not traced (plan A8). The Distro doesn't read
  `OTEL_TRACES_SAMPLER` / `OTEL_TRACES_SAMPLER_ARG`, so `Telemetry.cs`
  applies `microsoft.fixed_percentage` and `microsoft.rate_limited` itself.
  The Dockerfile's build is unchanged.
- To take it: copy `Telemetry.cs` into your project, add the two package
  references, and call `builder.AddPikeTelemetry()` before
  `builder.Build()` (see `Program.cs`).

### v2.0.0 (2026-10-21)

- .NET 8 to .NET 10 (`10.0-noble-chiseled`).

## node

### v1.2.0 (2026-11-16)

- Runnable hello world (`package.json` with its lockfile, `src/index.js`)
  and `src/telemetry.js`, which sends requests, console logs and metrics
  to the tier's App Insights with the Azure Monitor OpenTelemetry Distro
  (`@azure/monitor-opentelemetry` 1.20.1, `@azure/identity` 4.14.1,
  pinned exactly). Same behaviour as the python template (plan A8).
  `index.js` flushes telemetry on SIGTERM, which Container Apps sends
  when it stops a replica. The Dockerfile's build is unchanged.
- To take it: copy `src/telemetry.js`, add the two dependencies, make
  `require("./telemetry").configure()` the first statement of your entry
  point, and call `telemetry.shutdown()` before the process exits.

### v1.1.0 (2026-11-16)

- The final stage applies Azure Linux's updates (`tdnf -y upgrade`).
  `template-image-scan`'s first run found that an app built from v1.0.0
  fails build-deploy's Trivy gate on the base image itself: `curl`
  before 8.11.1-14 (CRITICAL) and `nodejs` before 24.22.3 (HIGH). MDM's
  services already do the same upgrade on their Azure Linux base.
- To take it: copy the final stage's new `RUN` line into your
  `Dockerfile`.

### v1.0.0 (2026-09-16)

- First version.
