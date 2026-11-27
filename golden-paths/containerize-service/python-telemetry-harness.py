"""Test harness for python/telemetry.py and python/main.py (plan item A8).

Run by containerize-service.tests.ps1 with a venv that has python/
requirements.txt installed. It starts the template's app in-process and
prints one JSON object describing what happened. Never touches Azure:

- "off": no connection string. The app must serve requests with no
  OpenTelemetry SDK installed.
- "on": a connection string pointing at a local HTTPS stand-in for App
  Insights ingestion, and a fake Entra credential in place of
  DefaultAzureCredential. Reports the envelopes the Distro sent and the
  Authorization headers it used.
- "late": imports FastAPI before telemetry.configure(), the mistake the
  bootstrap warns about.

Usage: python python-telemetry-harness.py <off|on|late> <python-dir>
"""

import datetime
import gzip
import http.client
import http.server
import json
import logging
import os
import ssl
import sys
import tempfile
import threading
import time

SCENARIO, APP_DIR = sys.argv[1], sys.argv[2]
TOKEN = "pike-harness-token"
received = {"envelopes": [], "auth": set(), "paths": set()}
scopes = []


def self_signed_cert(directory):
    """A localhost certificate, so the exporter's bearer-token policy
    (HTTPS only) talks to the stub."""
    from cryptography import x509
    from cryptography.hazmat.primitives import hashes, serialization
    from cryptography.hazmat.primitives.asymmetric import ec
    from cryptography.x509.oid import NameOID
    import ipaddress

    key = ec.generate_private_key(ec.SECP256R1())
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "localhost")])
    now = datetime.datetime.now(datetime.timezone.utc)
    cert = (
        x509.CertificateBuilder()
        .subject_name(name).issuer_name(name).public_key(key.public_key())
        .serial_number(x509.random_serial_number())
        .not_valid_before(now - datetime.timedelta(minutes=5))
        .not_valid_after(now + datetime.timedelta(hours=1))
        .add_extension(x509.SubjectAlternativeName(
            [x509.DNSName("localhost"), x509.IPAddress(ipaddress.ip_address("127.0.0.1"))]), critical=False)
        .add_extension(x509.BasicConstraints(ca=True, path_length=None), critical=True)
        .sign(key, hashes.SHA256())
    )
    cert_path, key_path = os.path.join(directory, "cert.pem"), os.path.join(directory, "key.pem")
    with open(cert_path, "wb") as f:
        f.write(cert.public_bytes(serialization.Encoding.PEM))
    with open(key_path, "wb") as f:
        f.write(key.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8,
                                  serialization.NoEncryption()))
    return cert_path, key_path


class Ingestion(http.server.BaseHTTPRequestHandler):
    """Accepts whatever the exporter posts, the way /v2.1/track does."""

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        if self.headers.get("Content-Encoding") == "gzip":
            body = gzip.decompress(body)
        received["paths"].add(self.path.split("?")[0])
        received["auth"].add(self.headers.get("Authorization", ""))
        items = []
        if self.path.startswith("/v2.1/track"):
            items = json.loads(body)
            received["envelopes"].extend(items)
        reply = json.dumps({"itemsReceived": len(items), "itemsAccepted": len(items), "errors": []}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(reply)))
        self.end_headers()
        self.wfile.write(reply)

    def log_message(self, *args):
        pass


def start_ingestion():
    directory = tempfile.mkdtemp()
    cert, key = self_signed_cert(directory)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Ingestion)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.minimum_version = ssl.TLSVersion.TLSv1_2
    ctx.load_cert_chain(cert, key)
    server.socket = ctx.wrap_socket(server.socket, server_side=True)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return f"https://localhost:{server.server_address[1]}/", cert


class FakeCredential:
    """Stands in for DefaultAzureCredential: a static Entra token."""

    def __init__(self, *args, **kwargs):
        pass

    def get_token(self, *requested, **kwargs):
        from azure.core.credentials import AccessToken
        scopes.extend(requested)
        return AccessToken(TOKEN, int(time.time()) + 3600)

    def get_token_info(self, *requested, options=None):
        from azure.core.credentials import AccessTokenInfo
        scopes.extend(requested)
        return AccessTokenInfo(TOKEN, int(time.time()) + 3600)

    def close(self):
        pass


class Captured(logging.Handler):
    def __init__(self):
        super().__init__(logging.WARNING)
        self.messages = []

    def emit(self, record):
        self.messages.append(record.getMessage())


def get(port, path):
    # http.client isn't instrumented, so the request arrives like an outside
    # caller's: the server span is the root of its trace.
    conn = http.client.HTTPConnection("127.0.0.1", port, timeout=10)
    try:
        conn.request("GET", path)
        r = conn.getresponse()
        return r.status, json.loads(r.read())
    finally:
        conn.close()


def main():
    # No calls to Microsoft's own endpoints from a test.
    for var in ("APPLICATIONINSIGHTS_STATSBEAT_DISABLED_ALL", "APPLICATIONINSIGHTS_CONTROLPLANE_DISABLED",
                "APPLICATIONINSIGHTS_SDKSTATS_DISABLED"):
        os.environ[var] = "true"
    os.environ.pop("APPLICATIONINSIGHTS_CONNECTION_STRING", None)
    os.environ.pop("OTEL_SERVICE_NAME", None)
    os.environ["CONTAINER_APP_NAME"] = "hello-harness"
    # The Distro's default sampler is rate-limited (5 traces a second) and
    # drops some of a burst of test requests; keep every trace here.
    os.environ["OTEL_TRACES_SAMPLER"] = "always_on"

    if SCENARIO in ("on", "late"):
        endpoint, cert = start_ingestion()
        os.environ["REQUESTS_CA_BUNDLE"] = cert
        os.environ["APPLICATIONINSIGHTS_CONNECTION_STRING"] = (
            "InstrumentationKey=00000000-0000-0000-0000-000000000000;"
            f"IngestionEndpoint={endpoint};LiveEndpoint={endpoint}"
        )
        import azure.identity
        azure.identity.DefaultAzureCredential = FakeCredential

    # On the bootstrap's own logger: a root handler would turn
    # configure()'s logging.basicConfig() into a no-op.
    captured = Captured()
    logging.getLogger("telemetry").addHandler(captured)
    sys.path.insert(0, APP_DIR)
    if SCENARIO == "late":
        import fastapi  # noqa: F401  (the mistake under test)
        import telemetry
        on = telemetry.configure()
        print(json.dumps({"configured": on, "warnings": captured.messages}))
        return

    framework_loaded_before = "fastapi" in sys.modules
    import main as app_module  # runs telemetry.configure(), then imports FastAPI
    import telemetry
    import uvicorn

    config = uvicorn.Config(app_module.app, host="127.0.0.1", port=0, log_level="warning")
    server = uvicorn.Server(config)
    threading.Thread(target=server.run, daemon=True).start()
    while not server.started:
        time.sleep(0.05)
    port = server.servers[0].sockets[0].getsockname()[1]
    health, hello = get(port, "/health"), get(port, "/")
    time.sleep(1)  # the server span ends just after the client has its response

    from opentelemetry import metrics, trace
    from opentelemetry._logs import get_logger_provider
    providers = (trace.get_tracer_provider(), get_logger_provider(), metrics.get_meter_provider())
    sdk = [type(p).__module__.startswith("opentelemetry.sdk") for p in providers]
    for p in providers:
        if hasattr(p, "force_flush"):
            p.force_flush()
    server.should_exit = True

    envelopes = received["envelopes"]
    requests_seen = [e["data"]["baseData"] for e in envelopes if e["data"]["baseType"] == "RequestData"]
    print(json.dumps({
        "configured": os.environ.get("APPLICATIONINSIGHTS_CONNECTION_STRING") is not None,
        "frameworkLoadedBefore": framework_loaded_before,
        "sdkProviders": sdk,
        "health": health,
        "hello": hello,
        "serviceName": telemetry.service_name(),
        "requests": sorted(r["name"] for r in requests_seen),
        "roles": sorted({e["tags"].get("ai.cloud.role") for e in envelopes}),
        "types": sorted({e["data"]["baseType"] for e in envelopes}),
        "messages": [e["data"]["baseData"]["message"] for e in envelopes if e["data"]["baseType"] == "MessageData"],
        "auth": sorted(received["auth"]),
        "paths": sorted(received["paths"]),
        "scopes": sorted(set(scopes)),
        "warnings": captured.messages,
    }))


if __name__ == "__main__":
    main()
