import telemetry

telemetry.configure()

# Pike new-service golden path: worker-python starter.
# A worker has no inbound ingress (build-deploy-worker.yml configures
# none): replace do_work() and the loop in run() with your real queue or
# event consumer. Keep the first two statements as they are: telemetry must
# be configured before anything else is imported (see telemetry.py).
# Kept alive with a heartbeat log so `az containerapp logs` shows
# something meaningful before you've written real logic.

import logging  # noqa: E402  (imports after configure() on purpose)
import signal  # noqa: E402
import threading  # noqa: E402
from datetime import datetime, timezone  # noqa: E402

from opentelemetry import trace  # noqa: E402
from opentelemetry.trace import SpanKind  # noqa: E402

HEARTBEAT_SECONDS = 30
log = logging.getLogger("__APP_NAME__")
tracer = trace.get_tracer("__APP_NAME__")


def do_work() -> None:
    """One unit of work. Replace with real work: a message, a batch."""
    log.info("__APP_NAME__ heartbeat: %s", datetime.now(timezone.utc).isoformat())


def tick() -> None:
    """Runs one unit of work as one span. App Insights shows each as a
    request named after the span, so the worker's throughput, failures and
    duration show up the way an API's do. SERVER, not CONSUMER: the exporter
    leaves a CONSUMER span's request name empty. An exception marks the span
    failed and records it, then propagates."""
    with tracer.start_as_current_span("heartbeat", kind=SpanKind.SERVER):
        do_work()


def run(stop: threading.Event, interval: float = HEARTBEAT_SECONDS) -> None:
    """Works until stop is set. A failed unit is logged and the loop goes on."""
    while not stop.is_set():
        try:
            tick()
        except Exception:
            log.exception("heartbeat failed")
        stop.wait(interval)


def main() -> None:
    # Container Apps sends SIGTERM when it stops a replica: stop taking work,
    # send buffered telemetry, then exit.
    stop = threading.Event()
    signal.signal(signal.SIGTERM, lambda *_: stop.set())
    run(stop)
    telemetry.shutdown()


if __name__ == "__main__":
    main()
