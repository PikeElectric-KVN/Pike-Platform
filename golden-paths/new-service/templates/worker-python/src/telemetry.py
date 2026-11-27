# Pike golden path: Python telemetry bootstrap (plan item A8,
# Container-Apps-Implementation-Strategy.md §3.1). The new-service
# api-service-python and worker-python templates ship this same file; keep
# the copies identical. It is containerize-service/python's telemetry.py
# plus shutdown().
#
# Sends the service's traces, logs and metrics to its domain tier's
# Application Insights with the Azure Monitor OpenTelemetry Distro. Call
# configure() first thing in main.py, BEFORE importing the web framework:
# the Distro instruments FastAPI, Flask and Django by patching them, and a
# framework imported earlier escapes it. (FastAPI then falls back to its own
# native tracing, without the /health exclusion; Flask and Django send no
# requests at all.)
#
# Everything comes from the environment the platform sets; nothing is
# hand-wired per app:
#   APPLICATIONINSIGHTS_CONNECTION_STRING  the tier's App Insights (platform
#       bindings, or the `appinsights-connection-string` Key Vault secret).
#       Not set (local runs, tests): telemetry stays off and the service
#       runs normally with console logging only.
#   AZURE_CLIENT_ID  the app's user-assigned managed identity (platform
#       bindings). App Insights has local auth off, so ingestion only
#       accepts an Entra token; the identity has Monitoring Metrics
#       Publisher on the component (modules/app-insights).
#   OTEL_SERVICE_NAME  becomes cloud_RoleName, which the integration
#       workbook and alerts split on. If unset, the Container App's (or
#       Container Apps Job's) own name is used, so it matches the component.
#   OTEL_TRACES_SAMPLER / OTEL_TRACES_SAMPLER_ARG  sampling (the Distro's
#       default is 5 traces a second; see the README for the prod setting).
#
# Call shutdown() before the process exits (main.py does when Container Apps
# stops the replica with SIGTERM) so buffered telemetry is sent.

import logging
import os
import sys

# Modules the Distro instruments by patching at configure time.
_FRAMEWORKS = ("fastapi", "flask", "django")

# Azure SDK loggers that write a line per HTTP call at INFO. Left at INFO
# they'd send every telemetry upload back to App Insights as a trace.
_NOISY_LOGGERS = (
    "azure.core.pipeline.policies.http_logging_policy",
    "azure.identity",
    "azure.monitor.opentelemetry.exporter",
    "azure.servicebus._pyamqp",
)

log = logging.getLogger(__name__)
_started = False


def service_name() -> str | None:
    """The cloud_RoleName this process reports as, or None if unknown."""
    return (
        os.environ.get("OTEL_SERVICE_NAME")
        or os.environ.get("CONTAINER_APP_NAME")
        or os.environ.get("CONTAINER_APP_JOB_NAME")
    )


def configure() -> bool:
    """Set up logging, and telemetry when a connection string is present.

    Returns True when telemetry is on. Safe to call once per process.
    """
    global _started
    logging.basicConfig(level=os.environ.get("LOG_LEVEL", "INFO").upper())
    for name in _NOISY_LOGGERS:
        logging.getLogger(name).setLevel(logging.WARNING)

    connection_string = os.environ.get("APPLICATIONINSIGHTS_CONNECTION_STRING", "").strip()
    if not connection_string:
        log.info("APPLICATIONINSIGHTS_CONNECTION_STRING is not set: telemetry is off")
        return False

    late = [m for m in _FRAMEWORKS if m in sys.modules]
    if late:
        log.warning(
            "%s imported before telemetry.configure(): the Distro can't instrument it, so its "
            "requests are traced without these settings or not at all. "
            "Call configure() before importing the framework.",
            ", ".join(late),
        )

    name = service_name()
    if name:
        os.environ["OTEL_SERVICE_NAME"] = name
    else:
        log.warning("No OTEL_SERVICE_NAME or Container Apps name: cloud_RoleName will be unknown_service")
    # Health probes would otherwise be most of a quiet service's requests.
    os.environ.setdefault("OTEL_PYTHON_EXCLUDED_URLS", "health")

    # Imported here so a run without telemetry doesn't load the Distro.
    from azure.identity import DefaultAzureCredential
    from azure.monitor.opentelemetry import configure_azure_monitor

    configure_azure_monitor(
        connection_string=connection_string,
        # In Azure this resolves to the managed identity named by
        # AZURE_CLIENT_ID; locally, to your own `az login`.
        credential=DefaultAzureCredential(managed_identity_client_id=os.environ.get("AZURE_CLIENT_ID")),
    )
    _started = True
    log.info("Telemetry on: sending to Application Insights as %s", name or "unknown_service")
    return True


def shutdown(timeout_millis: int = 10_000) -> None:
    """Send whatever is buffered (spans, logs, metrics). Safe to call when telemetry is off."""
    global _started
    if not _started:
        return
    _started = False
    from opentelemetry import metrics, trace
    from opentelemetry._logs import get_logger_provider

    # Flush, not shut down: the SDK shuts its providers down itself at exit.
    for provider in (trace.get_tracer_provider(), get_logger_provider(), metrics.get_meter_provider()):
        flush = getattr(provider, "force_flush", None)
        if flush is not None:
            flush(timeout_millis)
