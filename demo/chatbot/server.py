#!/usr/bin/env python3
"""
pike-platform :: demo/chatbot/server.py

Shannon-demo chatbot backend. Deliberately stdlib-only (no pip
install) so the demo has zero setup friction beyond `ANTHROPIC_API_KEY`
and an authenticated `az`/`gh` CLI session — the same real credentials
already used to validate every golden path this session.

This is a demo wrapper, not a new intake mechanism — it calls the
exact same real scripts already built and tested this session
(golden-paths/sandbox-decommission/*.sh, subscription-vending/
demo-create-and-grant.sh), the same way a human running them from a
terminal would. Nothing here re-implements platform logic; it composes
what already exists and narrates it to a human via Claude.

Safety, enforced here in code, not just prompted for: a destructive
action (sandbox decommission) is always a two-step tool call —
`decommission_sandbox` only ever proposes (verify + dry-run, real but
non-destructive), and a second, separate tool
(`confirm_and_execute_decommission`) performs the actual cancellation,
and ONLY if the caller's `exact_name_confirmation` matches the real
subscription display name byte-for-byte, checked server-side. Claude
cannot bypass this by being convinced the user "really means it" —
the check happens in this file, not in the model.

Run:
  export ANTHROPIC_API_KEY=...
  python3 demo/chatbot/server.py
Then open http://localhost:8787
"""

import datetime
import json
import os
import re
import subprocess
import tempfile
import threading
import time
import urllib.request
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]


def load_dotenv(path):
    """Minimal .env loader -- stdlib only, no python-dotenv dependency.
    Never overrides a value already set in the real environment."""
    if not path.exists():
        return
    for line in path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, _, value = line.partition("=")
        key, value = key.strip(), value.strip().strip('"').strip("'")
        os.environ.setdefault(key, value)


load_dotenv(Path(__file__).parent / ".env")

ANTHROPIC_API_KEY = os.environ.get("ANTHROPIC_API_KEY", "")
ANTHROPIC_MODEL = os.environ.get("ANTHROPIC_MODEL", "claude-sonnet-5")
PORT = int(os.environ.get("PORT", "8787"))

# In-memory job store — this is a live demo tool, not a production
# service; state doesn't need to survive a restart.
JOBS = {}
JOBS_LOCK = threading.Lock()

# ---------------------------------------------------------------------------
# Step plans -- one ordered list per tool, each entry a real sub-operation
# with a rough duration estimate. These drive the UI's timeline + ETA
# countdown. Estimates are rounded, real-world figures gathered from this
# session's own test runs against real Azure (subscription creation is the
# only genuinely slow one; everything else is a few seconds), not guesses.
# ---------------------------------------------------------------------------

STEP_PLANS = {
    "create_subscription": [
        {"key": "collision-check", "label": "Checking the name isn't already in use", "estimate_seconds": 5},
        {"key": "create", "label": "Creating the subscription (Azure tenant deployment)", "estimate_seconds": 180},
        {"key": "placement", "label": "Placing it under the right management group", "estimate_seconds": 15},
        {"key": "rbac", "label": "Granting the demo identity access -- this subscription only", "estimate_seconds": 20},
        {"key": "owner-grant", "label": "Granting the named owner standing access", "estimate_seconds": 10},
        {"key": "tag", "label": "Tagging for cost tracking + ownership", "estimate_seconds": 5},
    ],
    "propose_sandbox_decommission": [
        {"key": "verify", "label": "Confirming this is really a sandbox (no override exists)", "estimate_seconds": 5},
        {"key": "inventory", "label": "Scanning what's actually inside it", "estimate_seconds": 15},
    ],
    "confirm_and_execute_decommission": [
        {"key": "reverify", "label": "Re-checking scope + exact name match", "estimate_seconds": 5},
        {"key": "cancel", "label": "Cancelling the subscription", "estimate_seconds": 10},
    ],
    "provision_database": [
        # Runs as a real GitHub Actions workflow under a dedicated
        # identity (BACKLOG.md S22.5/S22.6), not a local subprocess --
        # estimates include real queue/runner-startup/checkout/OIDC-login
        # overhead observed on this workflow's own real runs (~90s just
        # to reach the what-if step), not just the Azure operations
        # themselves.
        {"key": "resolve", "label": "Resolving against the approved database catalog", "estimate_seconds": 60},
        {"key": "whatif", "label": "Running a real what-if plan", "estimate_seconds": 30},
        {"key": "deploy", "label": "Deploying the real database into Field Services - Non-Prod", "estimate_seconds": 180},
        {"key": "pr", "label": "Opening a PR documenting what was built", "estimate_seconds": 10},
    ],
}


def init_steps(job_id, tool_name):
    plan = STEP_PLANS.get(tool_name, [])
    with JOBS_LOCK:
        JOBS[job_id]["steps"] = [
            {
                "tool": tool_name,
                "key": s["key"],
                "label": s["label"],
                "estimate_seconds": s["estimate_seconds"],
                "status": "pending",
                "started_at": None,
                "ended_at": None,
                "detail": None,
            }
            for s in plan
        ]


def step_start(job_id, key):
    with JOBS_LOCK:
        for s in JOBS[job_id]["steps"]:
            if s["key"] == key:
                s["status"] = "running"
                s["started_at"] = time.time()


def step_finish(job_id, key, status="done", detail=None):
    with JOBS_LOCK:
        for s in JOBS[job_id]["steps"]:
            if s["key"] == key:
                s["status"] = status
                s["ended_at"] = time.time()
                s["detail"] = detail

# ---------------------------------------------------------------------------
# Tool definitions — one per real platform capability this demo exposes.
# Every tool's actual execution shells out to a real, already-tested script.
# ---------------------------------------------------------------------------

TOOLS = [
    {
        "name": "create_subscription",
        "description": (
            "Create a real Azure subscription with a chosen display name. "
            "Refuses if the name is already in use (checked live, not assumed). "
            "Always call this to START a create request -- it runs for real "
            "immediately, there is no separate confirm step for creation "
            "(unlike decommission, creation is not destructive). If the user "
            "wants this sandbox/subscription for a specific person (e.g. "
            "'spin up a sandbox for jsmith@pike.com'), always pass their "
            "owner_upn -- without it, nobody but the platform's own automation "
            "identity gets access, which is almost never what someone asking "
            "for 'a sandbox for X' actually wants."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "display_name": {
                    "type": "string",
                    "description": "The subscription's display name, e.g. 'Marketing Demo Sandbox'",
                },
                "subscription_type": {
                    "type": "string",
                    "enum": ["sandbox-individual", "sandbox-team", "landing-zone"],
                    "description": (
                        "sandbox-individual/sandbox-team land under the real Sandbox "
                        "management group (decommissionable later); landing-zone does not."
                    ),
                },
                "owner_upn": {
                    "type": "string",
                    "description": (
                        "Optional: the email/UPN of the specific person this is for. "
                        "If given, they're granted real standing access (Owner for "
                        "sandbox types, Contributor for landing-zone) and tagged as "
                        "the Owner. Omit only if nobody specific asked for this."
                    ),
                },
            },
            "required": ["display_name", "subscription_type"],
        },
    },
    {
        "name": "propose_sandbox_decommission",
        "description": (
            "Step 1 of 2 for tearing down a sandbox. Verifies the subscription "
            "is actually under the Sandbox management group (refuses otherwise, "
            "no override exists) and shows a real inventory of what's in it. "
            "NEVER destructive. Always call this first -- never skip to "
            "confirm_and_execute_decommission without having shown this result "
            "to the user and gotten them to explicitly restate the exact "
            "subscription name back."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "subscription_id": {"type": "string", "description": "The subscription's ID"},
            },
            "required": ["subscription_id"],
        },
    },
    {
        "name": "confirm_and_execute_decommission",
        "description": (
            "Step 2 of 2 -- ACTUALLY cancels the subscription. Only call this "
            "after propose_sandbox_decommission has run AND the user has "
            "explicitly typed/confirmed the exact subscription display name "
            "back to you in this conversation. exact_name_confirmation is "
            "checked server-side against the real display name -- a mismatch "
            "is refused regardless of what you believe the user intended."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "subscription_id": {"type": "string"},
                "exact_name_confirmation": {
                    "type": "string",
                    "description": "The exact display name the user confirmed, verbatim",
                },
                "reason": {"type": "string", "description": "Why this is being decommissioned"},
            },
            "required": ["subscription_id", "exact_name_confirmation", "reason"],
        },
    },
    {
        "name": "provision_database",
        "description": (
            "Provision a real database (BACKLOG.md E22, the AI Development "
            "Factory's first real capability) into Field Services - Non-Prod -- "
            "the only subscription this tool targets, per E22's stated demo "
            "scope. Like create_subscription, this is additive, not "
            "destructive -- always call this to START a request, it runs for "
            "real immediately, there is no separate confirm step. Resolves "
            "against golden-paths/database-request's real, approved catalog "
            "(sql-database / postgresql-flexible-server, each with a "
            "dev-small/prod-standard tier) -- refuses anything not in that "
            "catalog rather than guessing. Runs a real what-if plan first, "
            "then deploys for real, then opens a real PR documenting what was "
            "built -- a human still has to review and merge that PR, this "
            "tool never merges its own work."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "workload_name": {
                    "type": "string",
                    "description": "Short workload identifier, e.g. 'crewboard' -- used in every resource name.",
                },
                "environment": {
                    "type": "string",
                    "enum": ["dev", "qa", "uat", "stg", "prod"],
                    "description": "Affects naming/tagging only -- the target subscription is always Field Services - Non-Prod for this demo tool.",
                },
                "application_name": {"type": "string", "description": "As it appears in the portal catalog."},
                "owner": {"type": "string", "description": "Owning team, not an individual."},
                "cost_center": {"type": "string", "description": "Drives FinOps chargeback."},
                "engine": {
                    "type": "string",
                    "enum": ["sql-database", "postgresql-flexible-server"],
                    "description": "Must be one of these two -- the only engines in the approved catalog today.",
                },
                "tier": {
                    "type": "string",
                    "enum": ["dev-small", "prod-standard"],
                    "description": "Must be a real tier for the chosen engine -- see golden-paths/database-request/catalog.json.",
                },
            },
            "required": ["workload_name", "environment", "application_name", "owner", "cost_center", "engine", "tier"],
        },
    },
]

SYSTEM_PROMPT = """You are the Pike Platform demo assistant. You help people \
provision and tear down real Azure infrastructure through Pike's self-service \
golden paths, entirely by having a conversation.

Real rules, not suggestions:
- Every action you take is real. There is no simulation mode. Say so plainly \
when you're about to do something.
- Decommissioning is ALWAYS two steps: propose_sandbox_decommission (safe, \
just shows what's there), then you must ask the user to type back the exact \
subscription name shown, and only THEN call confirm_and_execute_decommission. \
Never skip the confirmation. Never paraphrase the name back yourself -- the \
user must state it.
- If a tool call fails (e.g. a name collision, or a subscription that isn't a \
real sandbox), explain the real reason plainly, don't retry with a workaround.
- If someone asks for a sandbox/subscription "for" a specific person, always \
pass that person's email as owner_upn on create_subscription -- if you're not \
sure of their exact email, ask before calling the tool rather than guessing.
- provision_database only ever targets Field Services - Non-Prod, and only \
ever the engines/tiers in the real approved catalog (sql-database or \
postgresql-flexible-server, dev-small or prod-standard). If someone asks for \
a different engine, tier, or subscription, say plainly that it isn't in the \
self-service catalog rather than trying to force the tool call. Like \
create_subscription, this runs for real immediately -- it's additive, not \
destructive, so there's no separate confirm step. It opens a real PR at the \
end; a human still has to review and merge it before the code-of-record \
reflects what was deployed.
- Keep responses short. This is a live demo -- narrate what's happening, don't \
lecture.
- Every tool result also renders as a structured card in the chat (subscription \
ID, owner, management group, expiry, etc.) -- don't repeat that data yourself. \
Add one short line of commentary instead (what it means, what's next), not a \
restated list.
"""


def call_claude(messages):
    body = json.dumps(
        {
            "model": ANTHROPIC_MODEL,
            "max_tokens": 1024,
            "system": SYSTEM_PROMPT,
            "tools": TOOLS,
            "messages": messages,
        }
    ).encode("utf-8")
    req = urllib.request.Request(
        "https://api.anthropic.com/v1/messages",
        data=body,
        headers={
            "x-api-key": ANTHROPIC_API_KEY,
            "anthropic-version": "2023-06-01",
            "content-type": "application/json",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        return json.loads(resp.read().decode("utf-8"))


# ---------------------------------------------------------------------------
# Tool execution -- real subprocess calls to real, already-tested scripts.
# ---------------------------------------------------------------------------


def run(cmd, cwd=REPO_ROOT):
    # 2100s (35min), not the original 600s -- a subscription created via
    # subscription-alias.bicep can take a long, HIGHLY VARIABLE time
    # before it's usable for ARM operations (management-group placement,
    # RBAC, tagging). Measured live 2026-09-25 across three separate real
    # runs: ~13 minutes, still not ready when killed at 10 minutes (this
    # exact 600s timeout, confirmed as the cause), and still not ready
    # after 29 minutes. subscription-vending/demo-create-and-grant.sh's
    # own wait loop caps at 30 real minutes (40 * 45s) -- this timeout
    # must exceed that or the fix there is moot. Real, demo-relevant risk
    # this doesn't solve: create_subscription can legitimately take up to
    # ~30 minutes with no stronger guarantee than that. Do not run it
    # live in front of an audience expecting a quick result -- pre-create
    # any subscription needed for a live demo well beforehand.
    result = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=2100)
    return result.returncode, result.stdout, result.stderr


# ---------------------------------------------------------------------------
# BACKLOG.md E22 (S22.5) -- dispatching a real GitHub Actions workflow run
# instead of running a script locally under this session's own credentials.
# provision_database is the one tool that needs this: it runs under
# modules/ai-agent-factory-identity's dedicated OIDC identity, which can
# only authenticate from within a real GitHub Actions run, never from an
# arbitrary local process.
# ---------------------------------------------------------------------------

AI_FACTORY_REPO = "PikeElectric/pike-platform"
AI_FACTORY_WORKFLOW = "ai-agent-factory-implement.yml"
_RUN_URL_RE = re.compile(r"https://github\.com/[\w.-]+/[\w.-]+/actions/runs/(\d+)")


def dispatch_workflow(workflow_file, inputs):
    """Triggers a workflow_dispatch run for real. Returns the run's URL.

    gh workflow run prints the new run's URL directly on success (recent
    gh CLI versions, confirmed live) -- but that's not guaranteed across
    every gh version, so fall back to listing this workflow's most recent
    run if no URL comes back on stdout.
    """
    cmd = ["gh", "workflow", "run", workflow_file, "--repo", AI_FACTORY_REPO]
    for key, value in inputs.items():
        cmd += ["-f", f"{key}={value}"]
    code, out, err = run(cmd)
    if code != 0:
        raise RuntimeError(clean_message(err or out) or "gh workflow run failed")

    match = _RUN_URL_RE.search(out)
    if match:
        return match.group(0)

    # Fallback: dispatch is async and gh didn't hand back a URL -- find
    # the newest run for this workflow instead.
    time.sleep(3)
    code, out, err = run(
        ["gh", "run", "list", "--repo", AI_FACTORY_REPO, "--workflow", workflow_file, "--limit", "1", "--json", "url"]
    )
    if code != 0 or not out.strip():
        raise RuntimeError("Dispatched, but couldn't find the resulting run -- check GitHub Actions directly.")
    runs = json.loads(out)
    if not runs:
        raise RuntimeError("Dispatched, but no run showed up yet -- check GitHub Actions directly.")
    return runs[0]["url"]


def poll_workflow_run(run_id, timeout_seconds=600, interval_seconds=10):
    """Blocks until the given run completes. Returns its conclusion."""
    deadline = time.time() + timeout_seconds
    while time.time() < deadline:
        code, out, err = run(
            ["gh", "run", "view", run_id, "--repo", AI_FACTORY_REPO, "--json", "status,conclusion"]
        )
        if code == 0 and out.strip():
            data = json.loads(out)
            if data.get("status") == "completed":
                return data.get("conclusion")
        time.sleep(interval_seconds)
    raise TimeoutError(f"Run {run_id} did not complete within {timeout_seconds}s")


def download_workflow_result(run_id):
    """Downloads the `result` artifact the workflow always uploads (even
    on failure) and returns its parsed JSON, or None if no artifact
    exists at all (the run failed before implement-request.sh's own step
    could produce one)."""
    with tempfile.TemporaryDirectory() as tmpdir:
        code, out, err = run(
            ["gh", "run", "download", run_id, "--repo", AI_FACTORY_REPO, "--name", "result", "--dir", tmpdir]
        )
        if code != 0:
            return None
        result_path = Path(tmpdir) / "result.json"
        if not result_path.exists():
            return None
        try:
            return json.loads(result_path.read_text())
        except ValueError:
            return None


def clean_message(text):
    """Strip GitHub Actions-style ::error:: annotations before showing
    a message in the UI -- the raw prefix is log syntax, not for users."""
    return re.sub(r"^::error::", "", text.strip().splitlines()[-1] if text.strip() else "").strip()


def add_card(job_id, card):
    """A settled, structured result -- rendered as a card in the chat
    column (success/info/error), distinct from the live step timeline."""
    with JOBS_LOCK:
        JOBS[job_id].setdefault("result_cards", []).append(card)


def execute_tool(name, tool_input, job_id):
    init_steps(job_id, name)
    log(job_id, f"Running: {name}({tool_input})")

    if name == "create_subscription":
        owner_upn = tool_input.get("owner_upn", "").strip()
        # The underlying script runs these sub-steps as one shell-out, so we
        # can't get a callback between them -- start every step as "running"
        # up front and resolve them together once the script returns. The
        # ETA countdown still ticks correctly because each step's own
        # estimate drives it, not a callback.
        for s in STEP_PLANS["create_subscription"]:
            if s["key"] == "owner-grant" and not owner_upn:
                continue  # left pending -> marked skipped below, never "running"
            step_start(job_id, s["key"])
        cmd = [
            "bash",
            "subscription-vending/demo-create-and-grant.sh",
            tool_input["display_name"],
            tool_input["subscription_type"],
        ]
        if owner_upn:
            cmd.append(owner_upn)
        code, out, err = run(cmd)
        log(job_id, out)
        if code != 0:
            # Collision check is the only step that can fail fast and
            # identifiably; treat everything else as not-reached.
            failed_key = "collision-check" if "already exists" in (err + out) else "create"
            for s in STEP_PLANS["create_subscription"]:
                step_finish(job_id, s["key"], status="error" if s["key"] == failed_key else "skipped")
            log(job_id, f"FAILED: {err}")
            add_card(
                job_id,
                {
                    "type": "error",
                    "title": "Can't create this one",
                    "message": clean_message(err or out) or "Unknown error",
                },
            )
            return {"success": False, "error": err.strip() or out.strip()}
        for s in STEP_PLANS["create_subscription"]:
            if s["key"] == "owner-grant" and not owner_upn:
                step_finish(job_id, s["key"], status="skipped", detail="No specific owner requested")
            else:
                step_finish(job_id, s["key"], status="done")

        sub_id_match = re.search(r"Subscription ID:\s*(\S+)", out)
        sub_id = sub_id_match.group(1) if sub_id_match else "?"
        mg = "mg-pikeroot" if tool_input["subscription_type"] == "landing-zone" else "mg-sandbox"
        fields = [["Subscription ID", sub_id], ["Owner", owner_upn or "— (none requested)"], ["Management group", mg]]
        if tool_input["subscription_type"] != "landing-zone":
            expiry = (datetime.date.today() + datetime.timedelta(days=90)).isoformat()
            fields.append(["Expires", expiry])
        add_card(
            job_id,
            {
                "type": "success",
                "title": tool_input["display_name"],
                "badge": "active",
                "fields": fields,
            },
        )
        return {"success": True, "output": out.strip()}

    if name == "propose_sandbox_decommission":
        step_start(job_id, "verify")
        code, out, err = run(
            ["bash", "golden-paths/sandbox-decommission/verify-sandbox.sh", tool_input["subscription_id"]]
        )
        if code != 0:
            step_finish(job_id, "verify", status="error", detail=err.strip())
            step_finish(job_id, "inventory", status="skipped")
            log(job_id, f"Verification failed: {err}")
            add_card(job_id, {"type": "error", "title": "Couldn't check that subscription", "message": clean_message(err)})
            return {"success": False, "error": err.strip()}
        verify_result = json.loads(out)
        if not verify_result.get("isSandbox"):
            step_finish(job_id, "verify", status="refused", detail=verify_result.get("reason"))
            step_finish(job_id, "inventory", status="skipped")
            log(job_id, f"Refused: {verify_result.get('reason')}")
            add_card(
                job_id,
                {
                    "type": "error",
                    "title": "Can't decommission this one",
                    "message": verify_result.get("reason"),
                },
            )
            return {"success": False, "error": verify_result.get("reason"), "details": verify_result}
        step_finish(job_id, "verify", status="done", detail=verify_result.get("displayName"))

        step_start(job_id, "inventory")
        code2, out2, err2 = run(
            ["bash", "golden-paths/sandbox-decommission/dry-run-summary.sh", tool_input["subscription_id"]]
        )
        inventory = json.loads(out2) if code2 == 0 else {"error": err2}
        step_finish(
            job_id,
            "inventory",
            status="done" if code2 == 0 else "error",
            detail=f"{inventory.get('totalResourceCount', '?')} resources found" if code2 == 0 else err2,
        )
        log(job_id, json.dumps({"verify": verify_result, "inventory": inventory}, indent=2))
        add_card(
            job_id,
            {
                "type": "info",
                "title": verify_result.get("displayName"),
                "badge": "pending confirmation",
                "fields": [
                    ["Subscription ID", tool_input["subscription_id"]],
                    ["Resources found", inventory.get("totalResourceCount", "?")],
                    ["Management group", "mg-sandbox"],
                ],
            },
        )
        return {"success": True, "verify": verify_result, "inventory": inventory}

    if name == "confirm_and_execute_decommission":
        step_start(job_id, "reverify")
        code, out, err = run(
            ["bash", "golden-paths/sandbox-decommission/verify-sandbox.sh", tool_input["subscription_id"]]
        )
        verify_result = json.loads(out) if code == 0 else {}
        real_name = verify_result.get("displayName", "")
        provided = tool_input.get("exact_name_confirmation", "")

        # The one check that must never be bypassable -- enforced here in
        # Python, not left to the model's judgment.
        if not verify_result.get("isSandbox") or provided != real_name:
            step_finish(job_id, "reverify", status="refused", detail="Name confirmation did not match")
            step_finish(job_id, "cancel", status="skipped")
            log(
                job_id,
                f"REFUSED: name confirmation '{provided}' did not exactly match "
                f"real display name '{real_name}', or this isn't a sandbox.",
            )
            add_card(
                job_id,
                {
                    "type": "error",
                    "title": "Refused",
                    "message": f"'{provided}' didn't match the real name exactly, or this isn't a sandbox.",
                },
            )
            return {"success": False, "error": "Name confirmation did not match exactly, or not a sandbox. Refused."}
        step_finish(job_id, "reverify", status="done")

        step_start(job_id, "cancel")
        log(job_id, f"Confirmed. Cancelling subscription {tool_input['subscription_id']}...")
        code2, out2, err2 = run(
            ["az", "account", "subscription", "cancel", "--id", tool_input["subscription_id"], "--yes"]
        )
        if code2 != 0:
            step_finish(job_id, "cancel", status="error", detail=err2.strip())
            log(job_id, f"Cancellation failed: {err2}")
            add_card(job_id, {"type": "error", "title": "Cancellation failed", "message": clean_message(err2)})
            return {"success": False, "error": err2.strip()}
        step_finish(job_id, "cancel", status="done", detail="~90-day grace period before permanent deletion")
        log(job_id, f"Cancelled. Azure holds a ~90-day grace period before permanent deletion.")
        add_card(
            job_id,
            {
                "type": "success",
                "title": real_name,
                "badge": "decommissioned",
                "fields": [
                    ["Subscription ID", tool_input["subscription_id"]],
                    ["Grace period", "~90 days before permanent deletion"],
                ],
            },
        )
        return {"success": True, "output": "Subscription cancelled."}

    if name == "provision_database":
        # Every STEP_PLANS entry starts "running" up front and resolves
        # together at the end, same precedent as create_subscription --
        # the workflow's own single implement-request.sh step does
        # resolve+what-if+deploy+PR as one shell-out, so there is no
        # callback between them to report finer-grained progress from.
        for s in STEP_PLANS["provision_database"]:
            step_start(job_id, s["key"])

        request = {
            "kind": "database",
            "workloadName": tool_input["workload_name"],
            "environment": tool_input["environment"],
            "applicationName": tool_input["application_name"],
            "owner": tool_input["owner"],
            "costCenter": tool_input["cost_center"],
            "database": {"engine": tool_input["engine"], "tier": tool_input["tier"]},
        }

        try:
            run_url = dispatch_workflow(
                "ai-agent-factory-implement.yml",
                {"request_json": json.dumps(request), "apply": "true"},
            )
        except RuntimeError as e:
            for s in STEP_PLANS["provision_database"]:
                step_finish(job_id, s["key"], status="error")
            log(job_id, f"FAILED to dispatch workflow: {e}")
            add_card(job_id, {"type": "error", "title": "Couldn't start the real deploy", "message": str(e)})
            return {"success": False, "error": str(e)}

        log(job_id, f"Dispatched: {run_url}")
        run_id = run_url.rstrip("/").rsplit("/", 1)[-1]

        try:
            conclusion = poll_workflow_run(run_id)
        except TimeoutError as e:
            for s in STEP_PLANS["provision_database"]:
                step_finish(job_id, s["key"], status="error")
            add_card(job_id, {"type": "error", "title": "Timed out waiting on the real run", "message": f"{e} — check {run_url} directly."})
            return {"success": False, "error": str(e)}

        result = download_workflow_result(run_id)

        if result is None:
            # The workflow failed before implement-request.sh's own step
            # ever ran (e.g. Azure login itself failed) -- no artifact
            # exists to explain why. Point at the real run rather than
            # inventing a reason.
            for s in STEP_PLANS["provision_database"]:
                step_finish(job_id, s["key"], status="error")
            log(job_id, f"No result artifact -- run failed before implement-request.sh ran. See {run_url}")
            add_card(job_id, {"type": "error", "title": "Run failed before deploying anything", "message": f"See the real run: {run_url}"})
            return {"success": False, "error": f"Workflow {conclusion}, no result artifact. See {run_url}"}

        step_finish(job_id, "resolve", status="done" if result.get("status") != "refused" else "refused")
        # implement-request.sh only echoes a "whatIf" object back on the
        # dry-run and what-if-failed paths -- on a real --apply success
        # (status "deployed-and-pr-opened") there is no "whatIf" key at
        # all, since the script only prints the final envelope. Deriving
        # from the object's presence (as this used to) meant every real
        # successful deploy showed this step as failed, even though
        # implement-request.sh's own control flow guarantees what-if
        # succeeded whenever a later step ran at all (found watching a
        # real deploy render in the chat UI; GAPS.md #55).
        _RESULT_STATUS_TO_WHATIF_STEP = {
            "refused": "skipped",  # never reached -- refused before what-if runs
            "what-if-failed": "error",
            "dry-run": "done",
            "deployed-and-pr-opened": "done",
        }
        step_finish(job_id, "whatif", status=_RESULT_STATUS_TO_WHATIF_STEP.get(result.get("status"), "error"))

        if result.get("status") != "deployed-and-pr-opened":
            step_finish(job_id, "deploy", status="error")
            step_finish(job_id, "pr", status="skipped")
            reason = result.get("reason") or result.get("stderr") or json.dumps(result)
            log(job_id, f"Unexpected result: {json.dumps(result, indent=2)}")
            add_card(job_id, {"type": "error", "title": "Deploy didn't complete as expected", "message": clean_message(reason)})
            return {"success": False, "error": reason, "runUrl": run_url}

        step_finish(job_id, "deploy", status="done")
        step_finish(job_id, "pr", status="done", detail=result.get("prUrl"))
        log(job_id, json.dumps(result, indent=2))
        add_card(
            job_id,
            {
                "type": "success",
                "title": f"{tool_input['workload_name']} ({tool_input['engine']})",
                "badge": "deployed -- PR open",
                "fields": [
                    ["Subscription", "Field Services - Non-Prod"],
                    ["Tier", tool_input["tier"]],
                    ["Review PR", result.get("prUrl", "?")],
                ],
            },
        )
        return {"success": True, "output": result}

    return {"success": False, "error": f"Unknown tool: {name}"}


def log(job_id, message):
    with JOBS_LOCK:
        JOBS.setdefault(job_id, {"log": [], "steps": [], "result_cards": [], "done": False})["log"].append(
            {"t": time.time(), "message": message}
        )


# ---------------------------------------------------------------------------
# Conversation loop -- runs the tool-use round-trip, streaming progress via
# the job log so the frontend can poll and show real-time status.
# ---------------------------------------------------------------------------


def run_conversation(job_id, messages):
    try:
        while True:
            response = call_claude(messages)
            text_parts = [b["text"] for b in response.get("content", []) if b["type"] == "text"]
            if text_parts:
                log(job_id, "\n".join(text_parts))

            tool_uses = [b for b in response.get("content", []) if b["type"] == "tool_use"]
            if not tool_uses:
                with JOBS_LOCK:
                    JOBS[job_id]["done"] = True
                    JOBS[job_id]["final_text"] = "\n".join(text_parts)
                    JOBS[job_id]["messages"] = messages + [{"role": "assistant", "content": response["content"]}]
                return

            messages.append({"role": "assistant", "content": response["content"]})
            tool_results = []
            for tu in tool_uses:
                result = execute_tool(tu["name"], tu["input"], job_id)
                tool_results.append(
                    {"type": "tool_result", "tool_use_id": tu["id"], "content": json.dumps(result)}
                )
            messages.append({"role": "user", "content": tool_results})
    except Exception as exc:  # noqa: BLE001 -- demo tool, surface everything to the log
        log(job_id, f"ERROR: {exc}")
        with JOBS_LOCK:
            JOBS[job_id]["done"] = True
            JOBS[job_id]["final_text"] = f"Something went wrong: {exc}"


# ---------------------------------------------------------------------------
# HTTP server -- stdlib only.
# ---------------------------------------------------------------------------

STATIC_DIR = Path(__file__).parent / "static"


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass  # keep terminal clean during the demo

    def _send_json(self, obj, status=200):
        body = json.dumps(obj).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/" or self.path == "/index.html":
            html = (STATIC_DIR / "index.html").read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "text/html")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
            return

        if self.path.startswith("/status/"):
            job_id = self.path.split("/status/")[1]
            with JOBS_LOCK:
                job = JOBS.get(job_id, {"log": [], "steps": [], "result_cards": [], "done": False})
                self._send_json(job)
            return

        self.send_response(404)
        self.end_headers()

    def do_POST(self):
        if self.path == "/chat":
            length = int(self.headers.get("Content-Length", 0))
            payload = json.loads(self.rfile.read(length))
            if not ANTHROPIC_API_KEY:
                self._send_json({"error": "ANTHROPIC_API_KEY is not set on the server"}, status=500)
                return

            job_id = str(uuid.uuid4())
            with JOBS_LOCK:
                JOBS[job_id] = {"log": [], "steps": [], "result_cards": [], "done": False}

            existing_messages = payload.get("history", [])
            messages = existing_messages + [{"role": "user", "content": payload["message"]}]

            thread = threading.Thread(target=run_conversation, args=(job_id, messages), daemon=True)
            thread.start()
            self._send_json({"job_id": job_id})
            return

        self.send_response(404)
        self.end_headers()


if __name__ == "__main__":
    if not ANTHROPIC_API_KEY:
        print("WARNING: ANTHROPIC_API_KEY is not set. The chat won't work until it is.")
    print(f"Pike Platform demo chatbot: http://localhost:{PORT}")
    ThreadingHTTPServer(("localhost", PORT), Handler).serve_forever()
