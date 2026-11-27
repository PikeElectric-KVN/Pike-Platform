# Pike golden path: containerize-service / python starter (v2.1.0).
# A hello-world HTTP service: replace the routes with your own. Keep the
# first two lines as they are: telemetry must be configured before the
# web framework is imported (see telemetry.py). The Dockerfile runs this
# file; listen on $PORT (default 8080, build-deploy's target-port
# default) and answer GET /health with 200 for Container Apps' probes.

import telemetry

telemetry.configure()

import logging  # noqa: E402  (imports after configure() on purpose)
import os  # noqa: E402

import uvicorn  # noqa: E402
from fastapi import FastAPI  # noqa: E402

log = logging.getLogger("app")
app = FastAPI()


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.get("/")
def hello() -> dict:
    name = telemetry.service_name() or "python-service"
    log.info("hello requested")
    return {"message": f"Hello from {name}"}


if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=int(os.environ.get("PORT", "8080")))
