// Pike golden path: Node telemetry bootstrap (plan item A8,
// Container-Apps-Implementation-Strategy.md §3.1). The same file ships in
// containerize-service/node and the new-service api-service and worker
// templates; keep the copies identical.
//
// Sends the service's requests, dependencies, console logs and metrics to
// its domain tier's Application Insights with the Azure Monitor
// OpenTelemetry Distro. Call configure() on the first line of index.js,
// BEFORE requiring anything else: the Distro instruments http, pg and the
// rest by patching them as they're loaded, and a module loaded earlier
// escapes it.
//
// Everything comes from the environment the platform sets; nothing is
// hand-wired per app:
//   APPLICATIONINSIGHTS_CONNECTION_STRING  the tier's App Insights (platform
//       bindings, or the `appinsights-connection-string` Key Vault secret).
//       Not set (local runs, tests): telemetry stays off and the service
//       runs normally with console logging only.
//   AZURE_CLIENT_ID  the app's user-assigned managed identity (platform
//       bindings). App Insights has local auth off, so ingestion only
//       accepts an Entra token; the identity has Monitoring Metrics
//       Publisher on the component (modules/app-insights).
//   OTEL_SERVICE_NAME  becomes cloud_RoleName, which the integration
//       workbook and alerts split on. If unset, the Container App's (or
//       Container Apps Job's) own name is used, so it matches the component.
//   OTEL_TRACES_SAMPLER / OTEL_TRACES_SAMPLER_ARG  sampling (the Distro's
//       default is 5 traces a second; see the README for the prod setting).
//
// Call shutdown() before the process exits (index.js does on SIGTERM, which
// Container Apps sends when it stops a replica) so buffered telemetry is sent.

"use strict";

let started = false;

/** The cloud_RoleName this process reports as, or undefined if unknown. */
function serviceName() {
  return process.env.OTEL_SERVICE_NAME || process.env.CONTAINER_APP_NAME || process.env.CONTAINER_APP_JOB_NAME || undefined;
}

/** Turns telemetry on when a connection string is present. Returns whether it did. */
function configure() {
  const connectionString = (process.env.APPLICATIONINSIGHTS_CONNECTION_STRING || "").trim();
  if (!connectionString) {
    console.info("APPLICATIONINSIGHTS_CONNECTION_STRING is not set: telemetry is off");
    return false;
  }

  const name = serviceName();
  if (name) {
    process.env.OTEL_SERVICE_NAME = name;
  } else {
    console.warn("No OTEL_SERVICE_NAME or Container Apps name: cloud_RoleName will be unknown_service");
  }

  // Required here so a run without telemetry doesn't load the Distro.
  const { DefaultAzureCredential } = require("@azure/identity");
  const { useAzureMonitor } = require("@azure/monitor-opentelemetry");
  useAzureMonitor({
    azureMonitorExporterOptions: {
      connectionString,
      // In Azure this resolves to the managed identity named by
      // AZURE_CLIENT_ID; locally, to your own `az login`.
      credential: new DefaultAzureCredential({ managedIdentityClientId: process.env.AZURE_CLIENT_ID }),
    },
    // Each entry replaces the Distro's default for that instrumentation, so
    // `enabled: true` must be repeated.
    instrumentationOptions: {
      // Health probes would otherwise be most of a quiet service's requests.
      http: { enabled: true, ignoreIncomingRequestHook: (req) => (req.url || "").split("?")[0] === "/health" },
      // console.* calls become App Insights traces, like Python's logging.
      console: { enabled: true },
    },
  });
  started = true;
  console.info(`Telemetry on: sending to Application Insights as ${name || "unknown_service"}`);
  return true;
}

/** Sends whatever is buffered and stops telemetry. Safe to call when it's off. */
async function shutdown() {
  if (!started) return;
  started = false;
  const { shutdownAzureMonitor } = require("@azure/monitor-opentelemetry");
  await shutdownAzureMonitor();
}

module.exports = { configure, serviceName, shutdown };
