"""Test harness for the dotnet, node and container python telemetry
bootstraps (plan item A8).

Runs a template's real image and prints one JSON object describing what
happened. Called by containerize-service.tests.ps1 for containerize-service
dotnet and node, and the new-service api-service, worker,
api-service-python and worker-python templates.
Never touches Azure. Needs Docker and the openssl CLI; Python stdlib only.

- "off": no connection string. The app must serve (or tick) normally.
- "on": the environment Container Apps and build-deploy's platform
  bindings give an app, pointed at stand-ins on this machine:
  - APPLICATIONINSIGHTS_CONNECTION_STRING at a local HTTPS stand-in for
    App Insights ingestion (HTTPS because the Azure SDKs send a bearer
    token only over TLS; the container trusts its self-signed cert);
  - IDENTITY_ENDPOINT / IDENTITY_HEADER, the variables Container Apps sets
    for its managed identity endpoint, at a local stand-in that issues a
    fake Entra token;
  - AZURE_CLIENT_ID, which DefaultAzureCredential must pass on as the
    user-assigned identity to ask for;
  - CONTAINER_APP_NAME, which must become cloud_RoleName.
  The app is stopped with SIGTERM (as Container Apps does), so whatever it
  buffered is flushed on the way out.

Usage: python3 container-telemetry-harness.py <image> <off|on> <http|worker> <dotnet|node|python> [ratio]

ratio (dotnet only, default 1.0) is passed as microsoft.fixed_percentage's
OTEL_TRACES_SAMPLER_ARG, which Telemetry.cs applies.
"""

import gzip
import http.client
import http.server
import json
import os
import subprocess
import sys
import tempfile
import threading
import time
import urllib.parse

IMAGE, SCENARIO, KIND, STACK = sys.argv[1:5]
RATIO = sys.argv[5] if len(sys.argv) > 5 else "1.0"
# The Distros' default sampler is rate-limited (5 traces a second), and it
# counts the readiness probes too, so it drops some of the requests that
# follow them: keep every trace here. The names differ by stack: .NET's
# Distro 1.6.0 reads neither variable (Telemetry.cs applies the microsoft.*
# ones), and Node's 1.20.1 ignores microsoft.fixed_percentage (its default
# rate limit wins) but honours the standard OpenTelemetry ones.
SAMPLER = {
    "dotnet": {"OTEL_TRACES_SAMPLER": "microsoft.fixed_percentage", "OTEL_TRACES_SAMPLER_ARG": RATIO},
    "node": {"OTEL_TRACES_SAMPLER": "always_on"},
    "python": {"OTEL_TRACES_SAMPLER": "always_on"},
}[STACK]
TOKEN = "pike-harness-token"
CLIENT_ID = "11111111-2222-3333-4444-555555555555"
IDENTITY_HEADER = "pike-harness-identity-header"
APP_NAME = "hello-harness"
HOST = "host.docker.internal"

received = {"envelopes": [], "auth": set(), "paths": set(), "tokens": []}
lock = threading.Lock()


def self_signed_cert(directory):
    """A cert for host.docker.internal that is its own CA, so the container
    can trust it with SSL_CERT_FILE (.NET), NODE_EXTRA_CA_CERTS (Node) or
    REQUESTS_CA_BUNDLE (Python)."""
    cert, key = os.path.join(directory, "cert.pem"), os.path.join(directory, "key.pem")
    subprocess.run(
        ["openssl", "req", "-x509", "-newkey", "ec", "-pkeyopt", "ec_paramgen_curve:prime256v1",
         "-nodes", "-keyout", key, "-out", cert, "-days", "1", "-subj", f"/CN={HOST}",
         "-addext", f"subjectAltName=DNS:{HOST},DNS:localhost,IP:127.0.0.1",
         "-addext", "basicConstraints=critical,CA:TRUE"],
        check=True, capture_output=True)
    os.chmod(directory, 0o755)
    os.chmod(cert, 0o644)
    return cert, key


class Ingestion(http.server.BaseHTTPRequestHandler):
    """Accepts whatever the exporter posts, the way /v2.1/track does."""

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        if self.headers.get("Content-Encoding") == "gzip":
            body = gzip.decompress(body)
        items = []
        if self.path.startswith("/v2.1/track") or self.path.startswith("/v2/track"):
            text = body.decode("utf-8").strip()
            # A JSON array, or newline-delimited JSON (both are accepted).
            items = json.loads(text) if text.startswith("[") else [json.loads(l) for l in text.splitlines() if l]
        with lock:
            received["paths"].add(self.path.split("?")[0])
            received["auth"].add(self.headers.get("Authorization", ""))
            received["envelopes"].extend(items)
        reply = json.dumps({"itemsReceived": len(items), "itemsAccepted": len(items), "errors": []}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(reply)))
        self.end_headers()
        self.wfile.write(reply)

    do_GET = do_POST

    def log_message(self, *args):
        pass


class ManagedIdentity(http.server.BaseHTTPRequestHandler):
    """Container Apps' managed identity endpoint (the App Service protocol)."""

    def do_GET(self):
        query = dict(urllib.parse.parse_qsl(urllib.parse.urlsplit(self.path).query))
        with lock:
            received["tokens"].append({
                "clientId": query.get("client_id"),
                "resource": query.get("resource"),
                "header": self.headers.get("X-IDENTITY-HEADER") == IDENTITY_HEADER,
            })
        reply = json.dumps({
            "access_token": TOKEN,
            "expires_on": str(int(time.time()) + 3600),
            "resource": query.get("resource", ""),
            "token_type": "Bearer",
            "client_id": query.get("client_id", ""),
        }).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(reply)))
        self.end_headers()
        self.wfile.write(reply)

    def log_message(self, *args):
        pass


def serve(handler, cert=None, key=None):
    server = http.server.ThreadingHTTPServer(("0.0.0.0", 0), handler)
    if cert:
        import ssl
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        ctx.minimum_version = ssl.TLSVersion.TLSv1_2
        ctx.load_cert_chain(cert, key)
        server.socket = ctx.wrap_socket(server.socket, server_side=True)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server.server_address[1]


def docker(*args, check=True):
    return subprocess.run(["docker", *args], check=check, capture_output=True, text=True)


def logs_of(container):
    """Both streams: Python's logging writes to stderr."""
    logs = docker("logs", container)
    return logs.stdout + logs.stderr


def get(port, path):
    conn = http.client.HTTPConnection("127.0.0.1", port, timeout=10)
    try:
        conn.request("GET", path)
        r = conn.getresponse()
        return [r.status, json.loads(r.read() or b"null")]
    finally:
        conn.close()


def wait_for(predicate, seconds):
    deadline = time.time() + seconds
    while time.time() < deadline:
        try:
            if predicate():
                return True
        except (OSError, http.client.HTTPException, ValueError):
            pass
        time.sleep(0.5)
    return False


def main():
    env = {
        # No calls to Microsoft's own endpoints from a test.
        "APPLICATIONINSIGHTS_STATSBEAT_DISABLED": "true",
        "APPLICATIONINSIGHTS_STATSBEAT_DISABLED_ALL": "true",
        "APPLICATION_INSIGHTS_NO_STATSBEAT": "true",
        "APPLICATIONINSIGHTS_SDKSTATS_DISABLED": "true",
        "CONTAINER_APP_NAME": APP_NAME,
        **SAMPLER,
    }
    run = ["run", "--detach", "--add-host", f"{HOST}:host-gateway"]
    if SCENARIO == "on":
        directory = tempfile.mkdtemp()
        cert, key = self_signed_cert(directory)
        ingestion = f"https://{HOST}:{serve(Ingestion, cert, key)}/"
        env.update({
            "APPLICATIONINSIGHTS_CONNECTION_STRING": (
                "InstrumentationKey=00000000-0000-0000-0000-000000000000;"
                f"IngestionEndpoint={ingestion};LiveEndpoint={ingestion}"),
            "AZURE_CLIENT_ID": CLIENT_ID,
            "IDENTITY_ENDPOINT": f"http://{HOST}:{serve(ManagedIdentity)}/msi/token",
            "IDENTITY_HEADER": IDENTITY_HEADER,
            "SSL_CERT_FILE": "/harness/cert.pem",
            "NODE_EXTRA_CA_CERTS": "/harness/cert.pem",
            # Python's Azure SDK sends with requests, which trusts certifi's
            # bundle, not SSL_CERT_FILE.
            "REQUESTS_CA_BUNDLE": "/harness/cert.pem",
        })
        run += ["--volume", f"{directory}:/harness:ro"]
    if KIND == "http":
        run += ["--publish", "127.0.0.1::8080"]
    for k, v in env.items():
        run += ["--env", f"{k}={v}"]
    container = docker(*run, IMAGE).stdout.strip()

    result = {"scenario": SCENARIO}
    try:
        if KIND == "http":
            port = int(docker("port", container, "8080").stdout.splitlines()[0].rsplit(":", 1)[1])
            result["ready"] = wait_for(lambda: get(port, "/health")[0] == 200, 60)
            if SCENARIO == "on":
                # ASP.NET Core listens before the Distro's hosted service has
                # built its providers, so a request in the first moments after
                # start isn't traced. Both bootstraps log their status line
                # once telemetry is running (.NET at ApplicationStarted).
                result["ready"] = result["ready"] and wait_for(
                    lambda: "Telemetry on" in logs_of(container), 30)
            result["health"] = get(port, "/health")
            result["hello"] = get(port, "/")
        else:
            # A worker has no ingress: wait for its first tick's log line.
            result["ready"] = wait_for(lambda: "heartbeat" in logs_of(container), 60)
        time.sleep(2)  # spans end just after the response; give the exporter a beat
        # Chiseled images have no `id`; the user the image runs as is in its config.
        result["user"] = docker("inspect", "--format", "{{.Config.User}}", container).stdout.strip()
        started = time.time()
        docker("stop", "--time", "30", container)
        result["stopSeconds"] = round(time.time() - started, 1)
        result["exitCode"] = int(docker("inspect", "--format", "{{.State.ExitCode}}", container).stdout.strip())
        logs = docker("logs", container)
        result["logs"] = (logs.stdout + logs.stderr).splitlines()[-40:]
    finally:
        docker("rm", "--force", container, check=False)

    with lock:
        envelopes = received["envelopes"]
        base = [(e["data"]["baseType"], e["data"]["baseData"]) for e in envelopes]
        result.update({
            "requests": sorted(d.get("name") or "" for t, d in base if t == "RequestData"),
            "requestUrls": sorted({urllib.parse.urlsplit(d.get("url") or "").path for t, d in base if t == "RequestData"}),
            "roles": sorted({e.get("tags", {}).get("ai.cloud.role") for e in envelopes}),
            "types": sorted({t for t, _ in base}),
            "messages": [d["message"] for t, d in base if t == "MessageData"],
            "auth": sorted(received["auth"]),
            "paths": sorted(received["paths"]),
            "tokens": received["tokens"][:3],
            "tokenClientIds": sorted({t["clientId"] or "" for t in received["tokens"]}),
        })
    print(json.dumps(result))


if __name__ == "__main__":
    main()
