// Pike golden path: containerize-service / dotnet telemetry bootstrap
// (v2.1.0, plan item A8, Container-Apps-Implementation-Strategy.md §3.1).
//
// Sends the service's requests, dependencies, logs and metrics to its
// domain tier's Application Insights with the Azure Monitor OpenTelemetry
// Distro. Call builder.AddPikeTelemetry() in Program.cs before
// builder.Build().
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
//   OTEL_TRACES_SAMPLER / OTEL_TRACES_SAMPLER_ARG  sampling: either
//       microsoft.fixed_percentage with a ratio (0.25 keeps a quarter of
//       traces) or microsoft.rate_limited with traces a second. Unset: the
//       Distro's default, 5 traces a second. The Distro (1.6.0) doesn't read
//       these itself, so ApplySampling does (see the README for prod).

using System.Globalization;
using Azure.Identity;
using Azure.Monitor.OpenTelemetry.AspNetCore;
using OpenTelemetry.Instrumentation.AspNetCore;
using OpenTelemetry.Resources;

public static class Telemetry
{
    /// <summary>The cloud_RoleName this process reports as, or null if unknown.</summary>
    public static string? ServiceName() =>
        new[] { "OTEL_SERVICE_NAME", "CONTAINER_APP_NAME", "CONTAINER_APP_JOB_NAME" }
            .Select(Environment.GetEnvironmentVariable)
            .FirstOrDefault(v => !string.IsNullOrWhiteSpace(v));

    /// <summary>Turns telemetry on when a connection string is present. Returns whether it did.</summary>
    public static bool AddPikeTelemetry(this WebApplicationBuilder builder)
    {
        // Azure SDK clients log a line per HTTP call at Information. Left
        // there they'd send every telemetry upload back to App Insights.
        builder.Logging.AddFilter("Azure", LogLevel.Warning);

        var connectionString = Environment.GetEnvironmentVariable("APPLICATIONINSIGHTS_CONNECTION_STRING")?.Trim();
        if (string.IsNullOrEmpty(connectionString))
        {
            return false;
        }

        var name = ServiceName();
        var otel = builder.Services.AddOpenTelemetry();
        if (name is not null)
        {
            otel.ConfigureResource(r => r.AddService(name));
        }
        otel.UseAzureMonitor(o =>
        {
            o.ConnectionString = connectionString;
            // In Azure this resolves to the managed identity named by
            // AZURE_CLIENT_ID; locally, to your own `az login`.
            o.Credential = new DefaultAzureCredential(new DefaultAzureCredentialOptions
            {
                ManagedIdentityClientId = Environment.GetEnvironmentVariable("AZURE_CLIENT_ID"),
            });
            ApplySampling(o);
        });
        // Health probes would otherwise be most of a quiet service's requests.
        builder.Services.Configure<AspNetCoreTraceInstrumentationOptions>(o =>
            o.Filter = context => !context.Request.Path.StartsWithSegments("/health"));
        return true;
    }

    static void ApplySampling(AzureMonitorOptions options)
    {
        var sampler = Environment.GetEnvironmentVariable("OTEL_TRACES_SAMPLER")?.Trim().ToLowerInvariant();
        if (!double.TryParse(Environment.GetEnvironmentVariable("OTEL_TRACES_SAMPLER_ARG"),
                NumberStyles.Float, CultureInfo.InvariantCulture, out var value))
        {
            return;
        }
        if (sampler == "microsoft.fixed_percentage")
        {
            options.TracesPerSecond = null;
            options.SamplingRatio = (float)value;
        }
        else if (sampler == "microsoft.rate_limited")
        {
            options.TracesPerSecond = value;
        }
    }

    public static void LogStatus(ILogger log, bool on)
    {
        if (!on)
        {
            log.LogInformation("APPLICATIONINSIGHTS_CONNECTION_STRING is not set: telemetry is off");
        }
        else if (ServiceName() is { } name)
        {
            log.LogInformation("Telemetry on: sending to Application Insights as {RoleName}", name);
        }
        else
        {
            log.LogWarning("No OTEL_SERVICE_NAME or Container Apps name: cloud_RoleName will be unknown_service");
        }
    }
}
