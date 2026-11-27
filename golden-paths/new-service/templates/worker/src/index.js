const telemetry = require("./telemetry");
telemetry.configure();

// Pike new-service golden path: worker starter.
// A worker has no inbound ingress (build-deploy-worker.yml configures
// none) — replace this loop with your real queue/event consumer. Keep
// the first two lines as they are: telemetry must be configured before
// anything else is required (see telemetry.js).
// Kept alive with a heartbeat log so `az containerapp logs` shows
// something meaningful before you've written real logic.

const { trace, SpanKind, SpanStatusCode } = require("@opentelemetry/api");

const HEARTBEAT_MS = 30_000;
const tracer = trace.getTracer("__APP_NAME__");

// One span per unit of work (a message, a batch): App Insights shows each
// as a request named after the span, so the worker's throughput, failures
// and duration show up the way an API's do. SERVER, not CONSUMER: the
// exporter leaves a CONSUMER span's request name empty.
async function tick() {
  await tracer.startActiveSpan("heartbeat", { kind: SpanKind.SERVER }, async (span) => {
    try {
      console.log(`__APP_NAME__ heartbeat: ${new Date().toISOString()}`);
      // Replace with real work: poll a queue, process a batch, etc.
    } catch (err) {
      span.recordException(err);
      span.setStatus({ code: SpanStatusCode.ERROR });
      console.error(err);
    } finally {
      span.end();
    }
  });
}

const timer = setInterval(tick, HEARTBEAT_MS);
tick();

// Container Apps sends SIGTERM when it stops a replica: stop taking work,
// send buffered telemetry, then exit.
process.once("SIGTERM", () => {
  clearInterval(timer);
  telemetry.shutdown().finally(() => process.exit(0));
});
