# Context

Repo: pike-platform. This mirrors `golden-paths/ai-agent-factory/
implement-request.sh`'s own proven command sequence exactly -- you are
not designing a new process, you are executing an already-validated one
under Sandcastle's sandboxing/branch/commit-collection instead of that
script's own manual git steps. Read that script first (`cat golden-
paths/ai-agent-factory/implement-request.sh`) to confirm the exact
commands before running them -- do not improvise a different sequence.

APPLY_MODE for this run: `{{APPLY_MODE}}`

# Task

Fulfill exactly ONE structured, already-validated platform-capability
request. Do not explore the repo beyond what's needed, do not modify
anything outside what's listed below.

Request (already validated against `request-schema.json` and the real
catalog before you were invoked -- do not re-interpret or second-guess
its fields, just use them):

```json
{{REQUEST_JSON}}
```

Do exactly these steps, in this exact order:

1. Build a config JSON matching `resolve-request.sh`'s expected shape
   from the request's `database.engine`, `database.tier`,
   `workloadName`, `environment`, `applicationName`, `owner`,
   `costCenter` fields.
2. Run `golden-paths/database-request/resolve-request.sh <config>
   golden-paths/database-request/catalog.json` -- capture stdout (the
   resolved Bicep parameters).
3. Look up the module path via `jq -r '.[$engine].module'
   golden-paths/database-request/catalog.json` (same lookup
   `implement-request.sh` itself does).
4. Run `az deployment group what-if --name
   ai-factory-{{WORKLOAD_NAME}}-$(date +%s) --resource-group
   rg-fieldservices-dev --subscription
   03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 --template-file
   <module-path>/main.bicep --parameters @<step 2's output file>
   --no-pretty-print -o json`.

5. **If APPLY_MODE is `false`: STOP HERE.** Do NOT run `az deployment
   group create` or any other mutating Azure command, no matter what.
   Go straight to step 7 with a what-if-only record.

   **If APPLY_MODE is `true` AND step 4's what-if succeeded**: run
   `az deployment group create` with the exact same `--resource-group`,
   `--subscription`, `--template-file`, and `--parameters` as step 4
   (same deployment name convention as implement-request.sh:
   `ai-factory-{{WORKLOAD_NAME}}-$(date +%s)`). If the what-if in step 4
   failed, do NOT apply -- go to step 7 with the what-if failure
   recorded instead. If asked to apply when APPLY_MODE is `false`,
   refuse and say this run is scoped to what-if only.

6. If you just ran a real apply, note that a new real Azure resource
   now exists -- do not attempt to delete it, roll it back, or "clean
   up" in any way. That is a human decision, not yours.

7. Write a record file. If APPLY_MODE is `false`, write it to
   `ai-dev-factory/orchestrator/.sandcastle-test-output/
   {{WORKLOAD_NAME}}-whatif.json` containing `{"status": "dry-run",
   "request": <the original request above>, "resolvedParams": <step
   2's output>, "whatIf": <step 4's output>}`. If APPLY_MODE is `true`
   and you applied for real, write it to `golden-paths/ai-agent-factory/
   requests/{{WORKLOAD_NAME}}-{{ENVIRONMENT}}-$(date +%s).json`
   containing `{"status": "deployed", "request": <the original request
   above>, "resolvedParams": <step 2's output>, "deployment": <step
   5's real apply output>}` (matching `implement-request.sh`'s own
   record shape). If the what-if failed, write `{"status":
   "what-if-failed", "request": ..., "whatIf": <the failure output>}`
   to the same what-if-only path regardless of APPLY_MODE.

8. `git add` only that one record file and commit it. If APPLY_MODE is
   `true` and you deployed for real, use message "AI Development
   Factory: provision {{WORKLOAD_NAME}} (real deploy)". Otherwise use
   "Sandcastle test: what-if record for {{WORKLOAD_NAME}}". Do not stage
   or commit anything else, including the temp config file from step 1.

# Done

When the commit is made, output `<promise>COMPLETE</promise>`.
