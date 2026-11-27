const telemetry = require("./telemetry");
telemetry.configure();

// Pike golden path: containerize-service / node starter (v1.2.0).
// A dependency-free hello-world HTTP service: replace it with your own,
// framework included. Keep the first two lines as they are: telemetry must
// be configured before anything else is required (see telemetry.js). The
// Dockerfile runs dist/index.js (`npm run build` copies src/ there); listen
// on $PORT (default 8080, build-deploy's target-port default) and answer
// GET /health with 200 for Container Apps' probes.

const http = require("node:http");

const port = Number(process.env.PORT || 8080);

const server = http.createServer((req, res) => {
  const path = (req.url || "").split("?")[0];
  res.setHeader("Content-Type", "application/json");
  if (path === "/health") {
    res.end(JSON.stringify({ status: "ok" }));
    return;
  }
  console.info("hello requested");
  res.end(JSON.stringify({ message: `Hello from ${telemetry.serviceName() || "node-service"}` }));
});

server.listen(port, () => console.info(`listening on port ${port}`));

// Container Apps sends SIGTERM when it stops a replica: finish in-flight
// requests, send buffered telemetry, then exit.
process.once("SIGTERM", () => {
  server.close();
  telemetry.shutdown().finally(() => process.exit(0));
});
