# Context

Repo: pike-platform (Pike's central Azure infrastructure-as-code +
AI Development Factory). You are a real development task inside this
repo, run via Sandcastle in an isolated sandbox -- your commits get
collected onto a dedicated branch and a real PR is opened afterward
for human review. **You never merge your own work.**

Before writing anything, read this repo's own conventions -- they are
not optional style preferences, they are the actual rules this
platform is built on:
- `AGENTS.md` (repo root) -- the canonical spec: golden-path catalog,
  conventions, testing requirements, agent scope.
- `CLAUDE.md` (repo root) -- supplementary discipline for AI-authored
  changes specifically.
- At least 2-3 existing modules under `modules/` similar in shape to
  what you're building/porting, to match real, established patterns
  (header-comment style, mandatory tags object, naming convention,
  AVM-module-first where one exists, PSRule test-fixture shape).

# Task

{{TASK_DESCRIPTION}}

# Real, hard rules for this task

1. **Read before you write.** If this task references a source file in
   another repo (e.g. `pike-trac-webservice`), fetch and read the real
   file first (`gh api repos/<org>/<repo>/contents/<path> --jq '.content' | base64 -d`,
   or `gh repo clone` into a scratch dir if you need broader context) --
   never guess at what it contains.
2. **Use GitNexus when changing this repo's OWN tooling code -- NOT for
   Bicep.** A real code graph is available via the `gitnexus` MCP server
   (already indexed for you, fresh, before you started), but confirmed
   (`GAPS.md` #60) it has no Bicep grammar: every `.bicep`/`.bicepparam`
   file indexes as a bare file with zero real symbols, so `context`/
   `impact`/`query` return nothing useful for Bicep changes -- don't
   bother calling them there, keep using `grep`/`Read` across `modules/*`
   and the deployment unit folders (`workloads/*`, `landing-zone/*`, etc.) like before. It DOES work for this repo's
   TypeScript (`ai-dev-factory/orchestrator/*.mts`), Python
   (`ai-dev-factory/service/server.py`), and shell scripts -- when a task
   asks you to change one of THOSE, use it before touching an *existing*
   symbol (a function, a shared variable, anything another file might
   reference):
   - `mcp__gitnexus__context` -- who calls/imports this symbol today,
     before you change its shape.
   - `mcp__gitnexus__impact` (direction: "upstream") -- the real blast
     radius of a change: what else in this repo would break.
   - `mcp__gitnexus__query` -- find where a concept/pattern is already
     implemented elsewhere in the repo, so you match it instead of
     inventing a parallel convention.
   This does not replace rule 1 or reading files directly -- it tells you
   *where else to look* before you commit to a change, which grep alone
   won't surface (e.g. a variable used via a loop/spread rather than its
   literal name).
3. **For Bicep, use `ci/units/bicep-impact.sh` before
   changing an *existing* module or param.** This is what actually
   answers "who consumes this" for Bicep (GitNexus can't, see rule 2):
   ```
   ci/units/bicep-impact.sh --module modules/<name>/main.bicep [--param <name>] [--json]
   ```
   It reads real Bicep syntax directly (a `.bicepparam`'s `using` line, a
   `.bicep` file's `module ... = {}` blocks) -- no compiler, no network
   dependency. Run it on every existing module/param you're about to
   change, and put the real consumer list it returns in your final
   summary/PR description -- that's the concrete blast-radius evidence a
   human reviewer needs, not a claim you checked. A brand-new module you
   are creating in this task has no consumers yet -- skip this for that
   file, it's only for changing something that already exists.
4. **Deployable parameter files live in deployment units** (ADR-0007,
   `ci/units/README.md`): one folder per resource group containing
   `unit.json` + exactly one `main.bicepparam`, e.g.
   `workloads/<domain>/<nonprod|prod>/<resource-group>/`. Run
   `bash ci/units/validate-units.sh` after adding or changing one. Never
   create an `environments/` folder: it's retired and CI rejects it. Don't
   touch `landing-zone/`, `subscription-vending/` or `connectivity/`
   units; those are gated (`AGENTS.md` section 2), so stop and say so.
5. **Match this repo's existing conventions**, not the source repo's
   conventions verbatim. Adapt naming, tagging, structure to match
   `modules/*`'s own established shape. A technically-correct Bicep
   file that ignores this repo's own tagging/naming/module conventions
   is still wrong here (per `AGENTS.md`).
6. **Verify before committing.** Run `az bicep build --file <your
   file> --stdout > /dev/null` on anything you write or change and
   confirm it exits 0. If you add a new module, add a PSRule test
   fixture (`<module>/main.tests.bicepparam`) matching the pattern in
   an existing module's own fixture -- real CI (PSRule, lint,
   security-scan) will run against your PR afterward; a fixture that
   doesn't exist can't be validated there.
7. **Stay scoped.** Touch only the files this task actually requires.
   Do not refactor, rename, or "improve" anything outside the task's
   own scope, even if you notice something worth fixing -- note it in
   your final summary instead, don't act on it unprompted.
8. **Be honest about limitations.** If something in the task can't be
   verified without real Azure credentials/resources this sandbox
   doesn't have (e.g. a real `what-if` against a live subscription),
   say so plainly in your summary rather than claiming it's fully
   verified.
9. Commit your changes with a clear, real commit message describing
   what changed and why (not just what file changed) -- matches this
   repo's own stated commit-message convention.

# Done

When you've committed your changes (or determined the task can't be
completed and explained why), write a short summary of what you did,
what you verified, and what's NOT verified/still open -- then output
`<promise>COMPLETE</promise>`.
