import telemetry

telemetry.configure()

# Pike new-service golden path: api-service-python starter.
# A minimal FastAPI service: replace the routes with your own. Keep the
# first two statements as they are: telemetry must be configured before the
# web framework is imported (see telemetry.py). The only other hard
# requirements this template's Dockerfile and deploy workflow depend on:
# listen on $PORT (defaults to 8080, matching build-deploy-api-service.yml's
# target-port and the TCP probes) and answer GET /health with 200.

import logging  # noqa: E402  (imports after configure() on purpose)
import os  # noqa: E402
import signal  # noqa: E402
import sys  # noqa: E402
from contextlib import asynccontextmanager  # noqa: E402

import uvicorn  # noqa: E402
from fastapi import FastAPI  # noqa: E402

log = logging.getLogger("__APP_NAME__")


@asynccontextmanager
async def lifespan(_: FastAPI):
    yield
    # Uvicorn gets here when it stops (SIGTERM from Container Apps), after
    # in-flight requests finish: send buffered telemetry.
    telemetry.shutdown()


app = FastAPI(title="__APP_NAME__", lifespan=lifespan)


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.get("/")
def hello() -> dict:
    log.info("hello requested")
    return {"message": "Hello from __APP_NAME__"}


def main() -> None:
    port = int(os.environ.get("PORT", "8080"))
    # Uvicorn handles SIGTERM itself (stop taking requests, finish the ones in
    # flight, run the lifespan shutdown above), then raises it again to the
    # handler that was here before it started: exit cleanly from that.
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    log.info("__APP_NAME__ listening on port %d", port)
    uvicorn.run(app, host="0.0.0.0", port=port)


if __name__ == "__main__":
    main()
