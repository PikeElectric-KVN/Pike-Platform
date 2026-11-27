# Demo Run-of-Show — Pike Platform Chatbot (Shannon)

Draft script + timing. Everything in it is a real action against real
Azure — nothing here is simulated, and the script assumes that's said
out loud at least once.

## Before the call (prep, not part of the live demo)

- Restart the chatbot server fresh (`python3 demo/chatbot/server.py`)
  so logs/state aren't cluttered with today's test runs.
- Confirm `az` session + PIM are live (root-scope `Owner` needed for
  `create_subscription` to work — see `GAPS.md` #45).
- Have a fallback: a screenshot or short screen-recording of a
  successful run in reserve, in case wifi/API/Azure hiccups live.
  Nobody needs to know it exists unless it's needed.

## Act 1 — Create (the "watch it happen" moment), ~4 min

**Say first:** "This is a live chat interface. Everything it does is a
real action against real Azure — there's no demo mode."

**Type:** `Create a sandbox called "<name>" for <a real or made-up
name>@pike.com`

While the real ~3-minute deployment runs, narrate the live timeline
pane, not a spinner: point at each step as it lights up (name
collision check, tenant deployment, management-group placement, RBAC
grant, owner grant, tagging). This is the part worth slowing down for
— it's the actual value prop ("this used to be a multi-day ticket,
now it's one sentence and 3 minutes of real Azure work").

**Fallback if it runs long:** the ETA countdown is itself the
talking point — "here's the platform telling you honestly how much
longer, not a black box."

## Act 2 — The guardrail that refuses (~1–2 min)

This is the moment that lands with an *executive* audience
specifically — showing the platform say no.

**Type:** `Decommission subscription 368a720d-0c06-465b-aefe-9d5645f77283`
(a real, non-sandbox subscription — `Field Services - Prod`)

**Expected**: an immediate, clean refusal — "not under the Sandbox
management group... no override exists" — with **no resource
inventory shown** (verified behavior: refusal happens before the
inventory step ever runs).

**Say:** "This isn't a permissions check we remembered to add — it's
a hard, code-level rule. There's no flag, no admin override, nothing
that lets this tool touch anything outside a real sandbox."

## Act 3 — Full lifecycle close (~2 min)

Decommission the sandbox created in Act 1.

**Type:** `Decommission that sandbox, it was just a demo`

Claude will show the real (empty) inventory and ask for the exact
name typed back — **type it back live**, showing the confirmation
gate is real, not decorative. Cancel completes in a few seconds.

**Close on:** "Start to finish — created, governed, and torn down,
entirely from one conversation, in about the time it took to talk
through it."

## Timing budget

| Act | Real elapsed time | Notes |
|---|---|---|
| 1 — Create | ~3–4 min | Dominated by the real Azure tenant deployment (~3 min) |
| 2 — Refusal | ~10–20 sec | Fast — good pacing contrast after Act 1's wait |
| 3 — Decommission | ~1–2 min | Includes typing the confirmation back live |
| **Total** | **~6–8 min** | Leaves room for questions in a 15–20 min slot |

## What NOT to do live

- Don't decommission anything not created in this same demo session —
  see `GAPS.md` #45 and the standing rule this whole build enforces:
  only ever tear down what was just created.
- Don't skip typing the exact-name confirmation yourself in Act 3 —
  that's the safety-gate proof, not a formality to click through.
