const telemetry = require("./telemetry");
telemetry.configure();

// Pike new-service golden path: api-service starter.
// Minimal, dependency-free HTTP server — replace with your real
// framework of choice. Keep the first two lines as they are: telemetry
// must be configured before anything else is required (see
// telemetry.js). The only other hard requirements this template's
// Dockerfile/deploy workflow depends on: listen on process.env.PORT
// (defaults to 8080, matching build-deploy-api-service.yml's
// target-port default) and answer GET /health with 200 for Container
// Apps' liveness/readiness probing.

const http = require("node:http");

const port = process.env.PORT || 8080;

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ status: "ok" }));
    return;
  }

  res.writeHead(200, { "Content-Type": "application/json" });
  res.end(JSON.stringify({ message: "Hello from __APP_NAME__" }));
});

server.listen(port, () => {
  console.log(`__APP_NAME__ listening on port ${port}`);
});

// Container Apps sends SIGTERM when it stops a replica: finish in-flight
// requests, send buffered telemetry, then exit.
process.once("SIGTERM", () => {
  server.close();
  telemetry.shutdown().finally(() => process.exit(0));
});
