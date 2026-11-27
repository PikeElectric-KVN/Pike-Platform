// Pike golden path: containerize-service / dotnet starter (v2.1.0).
// A hello-world HTTP service: replace the endpoints with your own. Keep
// builder.AddPikeTelemetry() before builder.Build() (see Telemetry.cs).
// Listen on $PORT (default 8080, build-deploy's target-port default) and
// answer GET /health with 200 for Container Apps' probes.

var builder = WebApplication.CreateBuilder(args);
// The aspnet image already listens on 8080 (ASPNETCORE_HTTP_PORTS).
if (Environment.GetEnvironmentVariable("PORT") is { Length: > 0 } port)
{
    builder.WebHost.UseUrls($"http://0.0.0.0:{port}");
}
var telemetryOn = builder.AddPikeTelemetry();

var app = builder.Build();
// Once the host has started, so the line reaches App Insights too.
app.Lifetime.ApplicationStarted.Register(() => Telemetry.LogStatus(app.Logger, telemetryOn));

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));

app.MapGet("/", (ILogger<Program> log) =>
{
    log.LogInformation("hello requested");
    return Results.Ok(new { message = $"Hello from {Telemetry.ServiceName() ?? "dotnet-service"}" });
});

app.Run();
