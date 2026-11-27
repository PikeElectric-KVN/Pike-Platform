# AI Development Factory — intake agent

BACKLOG.md `E23`/`E24`. Takes a real GitHub Issue (or, for local dev, a
synthetic payload), validates it against the real database-provisioning
catalog (`golden-paths/database-request/`, reused, not reimplemented),
and either asks for what's missing or confirms it's ready to implement.
Fulfillment itself (`/implement`, `S23.3`) is not in this service yet —
this is the intake/requirements-clarification piece only.

Scope, deliberately narrow (per `E23`'s own decided boundary): existing
golden paths only. `kind: "database"` is real today; `kind: "new-service"`
is refused with an honest "not yet" until `S22.4` lands.

## Dependency on pike-platform (story A2)

This service is slated for extraction into its own standalone repo
later (separate work from story A2). It no longer assumes it's
physically checked out inside `pike-platform` — instead it treats
`pike-platform` as a pinned, versioned external dependency, mirroring
the same `platform-ref` pattern `.github/workflows/database-request.yml`
already uses for its own reusable-workflow callers (pin a tag, never
track `main` live).

The real, exact interface contract with `pike-platform` is these three
files, read from `pike-platform@<PLATFORM_REPO_REF>`:

- `golden-paths/database-request/catalog.json` — the approved
  engine/tier catalog a request is validated against.
- `golden-paths/database-request/resolve-request.sh` — the same
  deterministic resolution script `database-request.yml`'s own
  `resolve-and-plan` job runs, invoked here via `subprocess` so both
  paths exercise identical logic.
- `golden-paths/ai-agent-factory/request-schema.json` — the request
  shape this service parses issues into.

At startup (`ensure_platform_repo()` in `service/server.py`, run before
the HTTP server starts serving), the service either:

- shallow-clones `PLATFORM_REPO_URL` at the pinned `PLATFORM_REPO_REF`
  tag into `PLATFORM_REPO_CACHE_DIR` (re-cloned fresh on every startup
  — see that function's docstring for why), or
- if `PLATFORM_REPO_LOCAL_PATH` is set, uses that local checkout
  directly instead — the dev/test escape hatch for working without
  network access or against uncommitted `pike-platform` changes. See
  `service/.env.example` for all four env vars
  (`PLATFORM_REPO_URL`/`PLATFORM_REPO_REF`/`PLATFORM_REPO_CACHE_DIR`/
  `PLATFORM_REPO_LOCAL_PATH`). `docker-compose.yml` sets
  `PLATFORM_REPO_LOCAL_PATH=/app` so local compose testing still picks
  up live edits to the bind-mounted `catalog.json`/`resolve-request.sh`
  without a rebuild, same as before this change.

`bash ai-dev-factory/service/test_ensure_platform_repo.sh` exercises
`ensure_platform_repo()` directly (clone path, the local-path escape
hatch, and the invalid-local-path error) against a real throwaway git
repo — no pytest harness exists for this stdlib-only service (see its
own header comment for why), so this is a real, re-runnable script
rather than a hand-wave.

## Local dev (`S24.0`) — no Azure, no GitHub App needed yet

```bash
cp ai-dev-factory/service/.env.example ai-dev-factory/service/.env
# edit .env: set ANTHROPIC_API_KEY at minimum
cd ai-dev-factory
docker compose up --build
```

Open http://localhost:8080 — the live status UI. Empty until you send
it something.

### Test the agent logic without any GitHub dependency

```bash
curl -X POST http://localhost:8080/dev/simulate-issue \
  -H "Content-Type: application/json" \
  -d '{
    "issue_number": 1,
    "title": "Need a database for the crewboard app",
    "body": "### Request kind\n\ndatabase\n\n### Workload name\n\ncrewboard\n\n### Environment\n\ndev\n\n### Application name\n\ncrewboard\n\n### Owner (team)\n\nfield-services-team\n\n### Cost center\n\nCC-FieldServices\n\n### Database engine\n\npostgresql-flexible-server\n\n### Database tier\n\ndev-small"
  }'
```

Watch it resolve in the UI. Try an incomplete or garbled body too —
confirms the `needs-info` path and Claude's free-text extraction
fallback (`parse_issue_form` returns `None`/partial, so it asks Claude
to extract from prose).

`GET /status` returns the same job state as JSON, if you want to script
against it instead of watching the UI.

### Testing real GitHub webhook delivery (optional, before deployment)

Needs a real GitHub webhook pointed at this container. Use a tunnel:

```bash
ngrok http 8080
# or: npx smee-client --url <smee-channel> --target http://localhost:8080/webhook/github
```

Then configure a webhook on a real (or test) repo pointed at the
tunnel's public URL + `/webhook/github`, set `GITHUB_WEBHOOK_SECRET`/
`GITHUB_TOKEN` in `.env`, restart, and open a real issue. This is the
one thing that can't be fully exercised without *some* real GitHub
delivery mechanism — a tunnel gets you that without deploying to Azure
first.

## What ships to Azure later (`S24.3`), unchanged

Same `Dockerfile`, same `server.py` — deployed as an Azure Container
App instead of run via `docker compose`. `DEV_MODE` must be `false` in
that deployment (`/dev/simulate-issue` is local-dev-only and refuses to
run otherwise); the real GitHub App's webhook (once `S22.4` lands)
replaces the tunnel.
