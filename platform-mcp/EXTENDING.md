# Growing the pike-platform MCP server

The server only knows what the platform supports. When the platform gains a
capability, or a developer conversation goes wrong, update the server in the
same change. Every change below adds a test in `tests/test_check_request.py`
(or `tests/test_rules.py` for capabilities and domains) that shows the
developer-visible outcome.

## Common changes

| What happened | Change | Test that proves it |
|---|---|---|
| A new golden path or module is ready for self-service (e.g. Service Bus after PR #220 merges) | Move its entry from `unsupported` to `supported` in `pike_platform_mcp/capabilities.json`. Its request fields belong in the request file: give its capability folder a request section (`capabilities/README.md`), and `check_request` checks it with the engine. Add a question for a required field to `QUESTIONS` in `pike_request_engine/check.py` if the schema description doesn't read as one | A complete request is `ready`; a request missing a field asks for it (`tests/test_check_request.py`) |
| A new database engine or tier | Nothing here. It's read live from pike-platform's `capabilities/<engine>/catalog.json` (keep `golden-paths/database-request/catalog.json`, database-request v1's copy, in step) | `tests/test_capabilities.py` covers every folder |
| A capability folder becomes self-service | Set its `status` to `supported` in `capabilities/<name>/catalog.json`, with its request section | A complete request is `ready` |
| A rule in the request changes | Change `workload-requests/request.schema.json` or the engine (`pike_request_engine`), never a copy here, and bump `version` in `pyproject.toml`: it's the `rulesVersion` every answer carries | The engine tests and `tests/test_check_request.py` |
| The old check_request shape is retired (rules version 0.2.0) | Delete `pike_platform_mcp/legacy.py`, its branch in `rules.py` (`check_request`), the old-shape tests in `tests/test_rules.py` and the old shape in `server.py`'s tool description | The adapter tests in `tests/test_check_request.py` go too |
| Someone asked for something we don't support and got a vague answer | Add its words to an `unsupported` entry's `aliases`, or add a new entry with a `reason` that names the source (ADR, GAPS #, PR) | The request comes back `out_of_scope` with that reason |
| A new domain is onboarded | Its topology file, `domains/<domain>.json` (cloud team). Domains are listed from `workloads/`; `tests/test_topology.py` fails if the file names anything no unit declares | `describe_domain` reports its platform pieces |
| The AI does something it shouldn't (guesses values, offers a workaround) | Tighten `INSTRUCTIONS` in `server.py` | Try it manually in a fresh session; note the prompt in the backlog below |
| A new tool | Register it with `@mcp.tool(annotations=READ_ONLY)` then `@audited` (`pike_platform_mcp/hosted.py`), so it's audited, rate-limited and size-guarded when hosted. A tool that takes a path confines it to the repo, as `request_status` does. Text from Azure or GitHub goes through `untrusted_text` | `tests/test_hosted.py` lists every tool; add it there |

Run before committing:

```bash
uv run --group dev pytest -q
```

Claude Code starts the server with `uv run`, so it always runs your latest
code. Start a new session to pick up a change.

## Backlog

In rough order. Each item is one small, separately useful change.

1. ~~**Live tenant visibility.**~~ Done: `describe_domain`'s `live` section.
   A possible follow-up is to match drift against deployment stack membership
   instead of names and tags.
2. ~~**Write the request.**~~ Done (F6): a `ready` answer carries the
   request file and the units it renders, from the request engine.
3. **Open the PR.** Open the pull request with those files, using the
   developer's own GitHub identity. CI stays the decider (ADR-0011).
4. **One catalog for the server and CI.** Move `capabilities.json` to a
   platform-level location so the merge-policy check reads the same rules.
   This needs an ADR (ADR-0012), since it changes what CI enforces.
5. **Own repo and distribution.** Once it works and app teams use it, move
   it into its own repo and publish it, so app teams can install it without
   cloning pike-platform (internal package or `uvx` from a git URL). The
   catalog from item 4 stays in pike-platform; the server reads it from there.
6. **Prompts from real use.** Keep a list of developer prompts that went
   badly and turn each into a test.

### Prompts that went badly

_None yet. Add the prompt, what happened, and what should have happened._
