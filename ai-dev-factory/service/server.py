#!/usr/bin/env python3
"""
pike-platform :: ai-dev-factory/service/server.py

BACKLOG.md E23/E24 -- the AI Development Factory's intake agent, running
as a real, standing service (not a local demo process, not an ephemeral
GitHub-Actions container -- Joel's explicit requirement, 2026-09-25).
Deliberately stdlib-only, same convention as demo/chatbot/server.py,
whose Anthropic-calling pattern this reuses rather than reinventing.

Scope (E23's own decided boundary): existing golden paths only
(request-schema.json's "database" kind is real today; "new-service"
waits on S22.4). This service does NOT execute arbitrary code changes.

Flow:
  GitHub Issue event (real webhook, or POSTed locally for dev/test)
    -> parse the issue body into request-schema.json's shape
    -> validate against golden-paths/database-request/catalog.json via
       resolve-request.sh (reused, not reimplemented)
    -> valid: label ready-to-implement, Claude drafts a plain-English
       confirmation of what will be built
    -> invalid/incomplete: label needs-info, Claude drafts a specific,
       targeted comment naming exactly what's missing
    -> every transition updates in-memory job state, which /  (the
       tracking UI) and /status read from directly

Local dev, no GitHub App needed yet (S22.4 not built): POST a synthetic
issue payload to /dev/simulate-issue. See ai-dev-factory/README.md.

Real GitHub webhook delivery (once GITHUB_WEBHOOK_SECRET/GITHUB_TOKEN
are set) verifies the HMAC signature and posts real comments/labels
back via the GitHub REST API.
"""

import hashlib
import hmac
import json
import os
import re
import shutil
import subprocess
import threading
import time
import urllib.request
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

# REPO_ROOT is THIS service's own repo root (ai-dev-factory/service/server.py
# -> parents[2]) -- it stays local-filesystem-relative because it's used
# for things that travel WITH this service (the orchestrator scripts
# under ai-dev-factory/orchestrator/, scratch temp files for in-flight
# jobs), not for pike-platform's golden-paths/ assets. Those are a
# separate, external dependency -- see PLATFORM_ROOT below.
REPO_ROOT = Path(__file__).resolve().parents[2]

# ---------------------------------------------------------------------------
# pike-platform golden-paths dependency (BACKLOG.md story A2) -- this
# service is being extracted into its own standalone repo later (separate
# work), so it can no longer assume it's physically checked out inside
# pike-platform. CATALOG_FILE/RESOLVE_SCRIPT/SCHEMA_FILE are this
# service's real interface contract with pike-platform (see
# ai-dev-factory/README.md's "Dependency on pike-platform" section) and
# are resolved against a pinned, versioned copy of pike-platform instead
# of the local tree -- the same platform-ref pattern
# .github/workflows/database-request.yml already uses for its own
# reusable-workflow callers (pin a tag, never track main live).
#
# PLATFORM_REPO_LOCAL_PATH is the dev/test escape hatch: no network, or
# testing against uncommitted pike-platform changes. Set it to a local
# pike-platform checkout path and it's used directly -- PLATFORM_REPO_REF/
# PLATFORM_REPO_CACHE_DIR/PLATFORM_REPO_URL are ignored entirely. See
# .env.example.
PLATFORM_REPO_URL = os.environ.get("PLATFORM_REPO_URL", "https://github.com/PikeElectric/pike-platform")
PLATFORM_REPO_REF = os.environ.get("PLATFORM_REPO_REF", "v1")
PLATFORM_REPO_CACHE_DIR = os.environ.get("PLATFORM_REPO_CACHE_DIR", "/tmp/pike-platform-ref")
PLATFORM_REPO_LOCAL_PATH = os.environ.get("PLATFORM_REPO_LOCAL_PATH", "")

# Populated by ensure_platform_repo(), called from main() before the HTTP
# server starts serving -- None until then is intentional: nothing should
# read these before startup has resolved them.
PLATFORM_ROOT = None
CATALOG_FILE = None
RESOLVE_SCRIPT = None
SCHEMA_FILE = None


def _set_platform_paths(platform_root):
    global PLATFORM_ROOT, CATALOG_FILE, RESOLVE_SCRIPT, SCHEMA_FILE
    PLATFORM_ROOT = platform_root
    CATALOG_FILE = platform_root / "golden-paths/database-request/catalog.json"
    RESOLVE_SCRIPT = platform_root / "golden-paths/database-request/resolve-request.sh"
    SCHEMA_FILE = platform_root / "golden-paths/ai-agent-factory/request-schema.json"


def _mask_token(text):
    if GITHUB_TOKEN:
        return text.replace(GITHUB_TOKEN, "***")
    return text


def ensure_platform_repo():
    """Makes pike-platform's golden-path files available locally -- either
    from PLATFORM_REPO_LOCAL_PATH (dev/test escape hatch) or by shallow-
    cloning the pinned PLATFORM_REPO_REF tag into PLATFORM_REPO_CACHE_DIR.
    Must run before the HTTP server starts serving (see main()) -- every
    request handler that touches CATALOG_FILE/RESOLVE_SCRIPT/SCHEMA_FILE
    assumes this has already run.

    Design choice: re-clones fresh on every startup rather than reusing
    or `git fetch`-updating a prior clone. This is a low-frequency,
    startup-only operation (not per-request), so the simplicity of
    "always a known-clean checkout of exactly PLATFORM_REPO_REF" beats
    the small savings of a fetch-and-reuse path that also has to handle
    a stale, partial, or corrupt prior clone correctly.
    """
    if PLATFORM_REPO_LOCAL_PATH:
        platform_root = Path(PLATFORM_REPO_LOCAL_PATH).resolve()
        if not (platform_root / "golden-paths").is_dir():
            raise RuntimeError(
                f"PLATFORM_REPO_LOCAL_PATH={platform_root} does not look like a "
                "pike-platform checkout (no golden-paths/ directory found)."
            )
        print(f"Using local pike-platform checkout at {platform_root} (PLATFORM_REPO_LOCAL_PATH is set).")
        _set_platform_paths(platform_root)
        return

    cache_dir = Path(PLATFORM_REPO_CACHE_DIR)
    if cache_dir.exists():
        shutil.rmtree(cache_dir)
    cache_dir.parent.mkdir(parents=True, exist_ok=True)

    # Reuse GITHUB_TOKEN (already configured for posting issue comments/
    # labels) to authenticate the clone if pike-platform isn't publicly
    # readable -- avoids introducing a second credential just for this.
    clone_url = PLATFORM_REPO_URL
    if GITHUB_TOKEN and clone_url.startswith("https://"):
        clone_url = clone_url.replace("https://", f"https://x-access-token:{GITHUB_TOKEN}@", 1)

    print(f"Cloning pike-platform@{PLATFORM_REPO_REF} into {cache_dir}...")
    result = subprocess.run(
        ["git", "clone", "--depth", "1", "--branch", PLATFORM_REPO_REF, clone_url, str(cache_dir)],
        capture_output=True,
        text=True,
        timeout=120,
    )
    if result.returncode != 0:
        raise RuntimeError(
            f"Failed to clone pike-platform@{PLATFORM_REPO_REF}: {_mask_token(result.stderr.strip())}"
        )
    print(f"Cloned pike-platform@{PLATFORM_REPO_REF} into {cache_dir}.")
    _set_platform_paths(cache_dir)


def load_dotenv(path):
    """Minimal .env loader -- stdlib only, matching demo/chatbot's own
    convention. Local dev only; real deployment uses real secrets."""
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
PORT = int(os.environ.get("PORT", "8080"))

# Local-dev-only escape hatch -- lets S23.2's logic be fully exercised
# without a real GitHub App/webhook/token existing yet (S22.4 not built).
# Real deployment (E24) must NOT set this.
DEV_MODE = os.environ.get("DEV_MODE", "false").lower() == "true"

GITHUB_WEBHOOK_SECRET = os.environ.get("GITHUB_WEBHOOK_SECRET", "")
GITHUB_TOKEN = os.environ.get("GITHUB_TOKEN", "")
GITHUB_REPO = os.environ.get("GITHUB_REPO", "PikeElectric/pike-platform")

JOBS = {}
JOBS_LOCK = threading.Lock()


def new_job(issue_number, title, body):
    job_id = str(uuid.uuid4())
    with JOBS_LOCK:
        JOBS[job_id] = {
            "id": job_id,
            "kind": "intake",
            "issue_number": issue_number,
            "title": title,
            "raw_body": body,
            "status": "received",
            "log": [],
            "request": None,
            "comment_posted": None,
            "created_at": time.time(),
            "updated_at": time.time(),
        }
    return job_id


def new_agent_run(run_type, title, model=None, prompt=None):
    """Tracks a Sandcastle-orchestrated agent run (ai-dev-factory/
    orchestrator/develop.mts or implement.mts) -- a genuinely different
    kind of job than /webhook/github's intake flow above, but shown in
    the same live status UI (BACKLOG.md E24's own stated goal: one
    place to see what every agent is doing, not just the intake path).
    `model`/`prompt` are real, caller-reported values (the orchestrator
    already knows the exact resolved prompt text and model string before
    the sandbox even starts) -- `usage` is filled in later, at /finish,
    once the run has real token counts to report. Real gap, not yet
    closed: this endpoint has no auth of its own -- fine for local
    dogfooding on one machine, not fine once E24 deploys this service
    somewhere shared. Track before relying on this in a real, multi-user
    deployment."""
    job_id = str(uuid.uuid4())
    with JOBS_LOCK:
        JOBS[job_id] = {
            "id": job_id,
            "kind": "agent-run",
            "run_type": run_type,
            "title": title,
            "model": model,
            "prompt": prompt,
            "usage": None,
            "status": "running",
            "log": [],
            "pr_url": None,
            "created_at": time.time(),
            "updated_at": time.time(),
        }
    return job_id


def update_job(job_id, **fields):
    with JOBS_LOCK:
        JOBS[job_id].update(fields)
        JOBS[job_id]["updated_at"] = time.time()


def log_job(job_id, message):
    with JOBS_LOCK:
        JOBS[job_id]["log"].append({"t": time.time(), "message": message})


# ---------------------------------------------------------------------------
# Anthropic Messages API -- same calling pattern as demo/chatbot/server.py,
# reused rather than reinvented. No tool-use here: this call's only job is
# to turn a validation result into a well-phrased comment, not to take
# actions itself (S23.2's actions -- label, comment -- happen in Python,
# not via a tool the model chooses to call).
# ---------------------------------------------------------------------------


def call_claude(system_prompt, user_message):
    body = json.dumps(
        {
            "model": ANTHROPIC_MODEL,
            "max_tokens": 512,
            "system": system_prompt,
            "messages": [{"role": "user", "content": user_message}],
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
        result = json.loads(resp.read().decode("utf-8"))
    return "".join(block.get("text", "") for block in result.get("content", []))


# ---------------------------------------------------------------------------
# GitHub Issue Form parsing -- a GitHub issue form (S23.1) renders its
# fields as "### Label\n\nvalue" blocks in the issue body. Parse that
# shape directly; fall back to asking Claude to extract fields from free
# text only when the body doesn't look like a rendered form (e.g. someone
# edited it by hand, or the issue wasn't created from the template).
# ---------------------------------------------------------------------------

_FORM_FIELD_RE = re.compile(r"^### (.+?)\n+(.+?)(?=^### |\Z)", re.MULTILINE | re.DOTALL)

_FORM_LABEL_TO_FIELD = {
    "Request kind": "kind",
    "Workload name": "workloadName",
    "Environment": "environment",
    "Application name": "applicationName",
    "Owner (team)": "owner",
    "Cost center": "costCenter",
    "Database engine": "database.engine",
    "Database tier": "database.tier",
    "Domain name": "newDomainSubscription.domainName",
    "Environments": "newDomainSubscription.environments",
    "On-prem required": "newDomainSubscription.onPremRequired",
    "Reference pattern": "newDomainSubscription.referencePattern",
}


def parse_issue_form(body):
    """Returns a partial request dict from a rendered GitHub issue form
    body, or None if the body doesn't look like one at all."""
    matches = _FORM_FIELD_RE.findall(body)
    if not matches:
        return None
    request = {"database": {}, "newDomainSubscription": {}}
    for label, raw_value in matches:
        label = label.strip()
        value = raw_value.strip()
        if value.lower() in ("_no response_", ""):
            continue
        field = _FORM_LABEL_TO_FIELD.get(label)
        if field is None:
            continue
        if "." in field:
            prefix, sub_field = field.split(".", 1)
            if sub_field == "environments":
                value = [v.strip() for v in re.split(r"[,\s]+", value) if v.strip()]
            elif sub_field == "onPremRequired":
                value = value.strip().lower() in ("true", "yes", "1")
            request[prefix][sub_field] = value
        else:
            request[field] = value
    for sub in ("database", "newDomainSubscription"):
        if not request[sub]:
            del request[sub]
    return request


def _load_catalog_summary():
    """Builds a plain-text list of the real, exact catalog keys -- fed
    into the extraction prompt so free-text intent ("small postgres for
    testing") maps onto real keys ("postgresql-flexible-server"/
    "dev-small") instead of a plausible-but-wrong invented one (found
    live: "postgres"/"small" bounced a perfectly satisfiable request as
    needs-info, when the actual catalog had an exact match for the
    stated intent)."""
    catalog = json.loads(CATALOG_FILE.read_text())
    lines = []
    for engine, spec in catalog.items():
        tiers = ", ".join(spec["tiers"].keys())
        lines.append(f"- engine=\"{engine}\": tiers [{tiers}] -- {spec['description']}")
    return "\n".join(lines)


EXTRACT_SYSTEM_PROMPT = """You extract structured fields from a raw GitHub \
issue description for Pike's AI Development Factory. Output ONLY a single \
JSON object (no prose, no markdown fences) with any of these keys you can \
confidently determine from the text -- omit keys you cannot determine, \
never guess a value:

kind (must be exactly "database", "new-service", or \
"new-domain-subscription"), workloadName, environment (must be exactly one \
of dev/qa/uat/stg/prod), applicationName, owner, costCenter, database (an \
object with engine and tier, only when kind is "database"), \
newDomainSubscription (an object with domainName (string), environments \
(array, subset of dev/qa/uat, never "prod"), onPremRequired (boolean, only \
if the requester explicitly says they need to reach an on-prem/legacy \
system -- default is no on-prem reach, don't infer it), and \
referencePattern (string, only if the requester names a different existing \
domain to mirror -- otherwise omit it and it defaults to \
field-services-nonprod); only include this object when kind is \
"new-domain-subscription". workloadName/environment do not apply to this \
kind -- use domainName/environments instead.

The real, exact approved catalog (database.engine/database.tier MUST be one \
of these exact strings, never a plausible-sounding variant like "postgres" \
or "small" -- map the requester's intent onto the closest real entry):
{catalog_summary}

If the text is too vague to determine a field, omit it -- do not invent \
plausible-sounding values for anything NOT in the catalog above (workload \
name, owner, etc.). This output is validated against the real catalog \
afterward; a wrong guess there just becomes a wrong guess flagged later, so \
there is no benefit to filling those gaps -- but engine/tier specifically \
should be resolved to the real catalog key whenever the requester's intent \
clearly maps to one, not left as their own looser phrasing."""


_CODE_FENCE_RE = re.compile(r"^```(?:json)?\s*\n(.*)\n```\s*$", re.DOTALL)


def extract_request_via_claude(body):
    if not ANTHROPIC_API_KEY:
        return {}
    system_prompt = EXTRACT_SYSTEM_PROMPT.format(catalog_summary=_load_catalog_summary())
    raw = call_claude(system_prompt, body).strip()
    # The prompt says "no markdown fences" but reproduced live: the model
    # wraps the JSON in one anyway sometimes -- don't trust instruction-
    # following alone for something this easy to strip defensively.
    fence_match = _CODE_FENCE_RE.match(raw)
    if fence_match:
        raw = fence_match.group(1)
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        return {}


def resolve_new_domain_subscription_request(request):
    """Deterministic validation for kind: new-domain-subscription --
    no catalog to check against (there's no fixed template the way
    database provisioning has one), so this checks structural
    correctness only. The actual design work (real CIDR allocation,
    which existing modules to compose, what pike-trac-webservice's
    real reference domain looks like) is deliberately NOT done here --
    that's develop.mts's job (real exploration), not the intake
    agent's. This function's whole point is the same one
    resolve-request.sh already proves for databases: a deterministic
    gate the requester's own wording can't talk its way around."""
    problems = []
    nds = request.get("newDomainSubscription") or {}

    domain_name = nds.get("domainName")
    if not domain_name:
        problems.append("`newDomainSubscription.domainName` is required.")
    elif not re.match(r"^[a-z][a-z0-9-]{2,30}$", domain_name):
        problems.append(
            f"`newDomainSubscription.domainName` ({domain_name!r}) must be lowercase "
            "alphanumeric-with-hyphens, 3-31 characters, starting with a letter -- "
            "it becomes a naming prefix for every resource this creates."
        )

    environments = nds.get("environments")
    allowed_envs = {"dev", "qa", "uat"}
    if not environments or not isinstance(environments, list):
        problems.append("`newDomainSubscription.environments` is required and must be a non-empty array.")
    elif not set(environments) <= allowed_envs:
        problems.append(
            f"`newDomainSubscription.environments` ({environments!r}) must be a subset of "
            f"{sorted(allowed_envs)} -- 'prod' is deliberately excluded from an initial "
            "domain-onboarding request; that's a separate, later decision."
        )

    for field in ("owner", "costCenter", "applicationName"):
        if not request.get(field):
            problems.append(f"`{field}` is required and wasn't provided.")

    if problems:
        return "needs-info", problems

    return "ready", {
        "domainName": domain_name,
        "environments": environments,
        "onPremRequired": bool(nds.get("onPremRequired", False)),
        "referencePattern": nds.get("referencePattern", "field-services-nonprod"),
        "owner": request["owner"],
        "costCenter": request["costCenter"],
        "applicationName": request["applicationName"],
    }


def build_domain_subscription_task(resolved):
    """Renders resolve_new_domain_subscription_request's validated,
    structured output into the real task-description text develop.mts
    expects -- the actual hand-off artifact from intake to the
    developer agent. Deliberately references real files/ADRs for the
    agent to read rather than restating their content here, matching
    .sandcastle/develop-prompt.md's own "read before you write" rule."""
    envs = ", ".join(resolved["environments"])
    onprem_line = (
        "This domain DOES need on-prem connectivity -- also build the hub "
        "peering + GatewaySubnet return route (modules/hub-network/"
        "gateway-return-route.bicep), matching docs/adr/0005's pattern in full."
        if resolved["onPremRequired"]
        else "This domain does NOT need on-prem connectivity -- skip hub "
        "peering and the GatewaySubnet return route entirely. Do not touch "
        "rg-hub-network or any shared hub resource for this task."
    )
    return f"""Provision the Bicep/IaC for a brand-new domain, "{resolved['domainName']}",
mirroring the real, adopted network + platform pattern of the reference
domain "{resolved['referencePattern']}" (read docs/adr/0005-shared-nonprod-vnet-pattern.md
and ADR-0001 Rule 3 first -- that pattern, not a re-derived one).

## Real scope for this request

- Environments to build: {envs} (one shared non-prod VNet, one subnet per
  environment listed -- never a separate VNet per tier, per the adopted pattern).
- {onprem_line}
- Container Apps environment per environment listed (modules/container-apps,
  already supports the no-subnet/no-VNet path if genuinely not needed here --
  but this domain DOES get real subnets per the pattern above, so use them).
- One shared container registry for this domain (modules/container-registry).
- This is a NEW domain being onboarded, not an existing one -- there is no
  live Azure reference to fetch for THIS domain specifically (unlike S25.3/
  S25.4's pike-trac-webservice source files); the reference is the pattern
  documented in the ADRs and the real, already-deployed Field Services shape
  those ADRs describe.

## Deliberately explicit safety constraints

- This is a throwaway capability test, not a production build -- name
  everything clearly as a test (e.g. tag `Purpose: capability-test` in
  addition to the mandatory tags) so it's unambiguous to anyone who sees it
  in Azure later, and easy to find for teardown.
- Do NOT create or modify anything in Field Services' own subscriptions
  (Field Services - Non-Prod / Prod) -- this is a NEW, separate domain.
  Reference those ADRs/modules for the pattern only, never as a deploy target.
- Do NOT attempt real Azure deployment or subscription creation yourself --
  no Azure credentials are available in this sandbox, on purpose. Produce
  the real Bicep + parameter files; a human runs the actual subscription
  vending and deployment as a separate, later step.

## Acceptance criteria

- `az bicep build` passes clean on every file you create.
- Parameter files go in deployment units (ADR-0007, ci/units/README.md),
  one unit per resource group, following the target model for a NEW
  subscription: `workloads/{resolved['domainName']}/nonprod/rg-{resolved['domainName']}-shared/`
  (shared VNet + registry, composed by a unit-local main.bicep) and one
  `workloads/{resolved['domainName']}/nonprod/rg-{resolved['domainName']}-<env>/` per
  environment (its Container Apps environment). Each unit folder holds
  exactly one main.bicepparam plus a unit.json with `"status": "planned"`
  and NO subscriptionId (the subscription doesn't exist yet), and the
  per-environment units `dependsOn` the shared unit.
  workloads/acme-services/nonprod/ is the worked example to copy. Never
  create an environments/ folder: it's retired and CI rejects it.
- `bash ci/units/validate-units.sh` passes, and `az bicep build-params` passes
  on every main.bicepparam you create.
- Tags on every resource: `CostCenter={resolved['costCenter']}`,
  `Owner={resolved['owner']}`, `Application={resolved['applicationName']}`,
  plus `Purpose=capability-test`.
- Update `BACKLOG.md` with a real completion note (what you built, what
  pattern you followed, what a human still needs to do to actually deploy
  and later tear this down).
"""


def resolve_request(request):
    """Merge issue-form parsing with a Claude-based extraction pass for
    any fields the form didn't capture, then validate.

    Returns (status, detail) where status is one of:
      "ready"     -- detail is the resolved Bicep params (JSON)
      "needs-info" -- detail is a list of specific problems
      "refused"   -- detail is a human-readable reason (kind not supported yet)
    """
    problems = []

    kind = request.get("kind")
    if kind not in ("database", "new-service", "new-domain-subscription"):
        problems.append(
            "`kind` must be exactly \"database\", \"new-service\", or "
            f"\"new-domain-subscription\" (got: {kind!r})."
        )
        return "needs-info", problems

    if kind == "new-service":
        return "refused", (
            "`new-service` requests aren't fulfillable yet -- the GitHub App "
            "registration this needs (BACKLOG.md S22.4) hasn't landed. This "
            "isn't a rejection of the request, just an honest \"not yet\"."
        )

    if kind == "new-domain-subscription":
        return resolve_new_domain_subscription_request(request)

    required = ["workloadName", "environment", "applicationName", "owner", "costCenter"]
    for field in required:
        if not request.get(field):
            problems.append(f"`{field}` is required and wasn't provided.")

    db = request.get("database") or {}
    engine = db.get("engine")
    tier = db.get("tier")
    if not engine or not tier:
        problems.append("`database.engine` and `database.tier` are both required for a database request.")

    if problems:
        return "needs-info", problems

    config = {
        "engine": engine,
        "tier": tier,
        "workloadName": request["workloadName"],
        "environment": request["environment"],
        "applicationName": request["applicationName"],
        "owner": request["owner"],
        "costCenter": request["costCenter"],
    }
    config_file = REPO_ROOT / f".tmp-intake-{uuid.uuid4()}.json"
    try:
        config_file.write_text(json.dumps(config))
        result = subprocess.run(
            [str(RESOLVE_SCRIPT), str(config_file), str(CATALOG_FILE)],
            capture_output=True,
            text=True,
            timeout=30,
        )
    finally:
        config_file.unlink(missing_ok=True)

    if result.returncode != 0:
        # resolve-request.sh's own ::error:: lines are the real, specific
        # reason (e.g. engine/tier not in the catalog) -- surface that
        # directly rather than a generic failure.
        reason = result.stderr.strip() or "resolve-request.sh failed with no stderr output."
        return "needs-info", [reason]

    try:
        resolved_params = json.loads(result.stdout)
    except json.JSONDecodeError:
        return "needs-info", ["resolve-request.sh produced unparseable output -- this is a real bug, not a request problem."]

    return "ready", resolved_params


CONFIRM_SYSTEM_PROMPT = """You write a short, plain-English GitHub issue \
comment confirming exactly what the AI Development Factory is about to \
build, given a resolved, validated request. State the workload name, \
engine/tier, and target environment plainly. End by telling the requester \
a maintainer needs to comment "/implement" to actually deploy it -- nothing \
happens automatically. Keep it under 6 sentences. No preamble like "Sure!" \
or "Here's a summary" -- just the comment itself."""

NEEDS_INFO_SYSTEM_PROMPT = """You write a short, specific GitHub issue \
comment asking for exactly what's missing from a platform capability \
request, given a list of validation problems. Be concrete about what to \
provide -- don't just say "please clarify." If a problem already names \
the exact issue, state it plainly rather than rephrasing it vaguely. Keep \
it under 6 sentences. No preamble -- just the comment itself."""


def post_github_comment(issue_number, body):
    if DEV_MODE or not GITHUB_TOKEN:
        return {"dev_mode": True, "would_post": body}
    req = urllib.request.Request(
        f"https://api.github.com/repos/{GITHUB_REPO}/issues/{issue_number}/comments",
        data=json.dumps({"body": body}).encode("utf-8"),
        headers={
            "Authorization": f"Bearer {GITHUB_TOKEN}",
            "Accept": "application/vnd.github+json",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode("utf-8"))


def add_github_label(issue_number, label):
    if DEV_MODE or not GITHUB_TOKEN:
        return {"dev_mode": True, "would_label": label}
    req = urllib.request.Request(
        f"https://api.github.com/repos/{GITHUB_REPO}/issues/{issue_number}/labels",
        data=json.dumps({"labels": [label]}).encode("utf-8"),
        headers={
            "Authorization": f"Bearer {GITHUB_TOKEN}",
            "Accept": "application/vnd.github+json",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode("utf-8"))


def process_issue(job_id, issue_number, title, body):
    # Runs on a bare daemon thread (see do_POST) -- with no top-level
    # guard here, any uncaught exception (a Claude API timeout, a
    # subprocess error inside resolve_request, a KeyError from a
    # malformed request) silently kills the thread and leaves the job
    # stuck at status "received" forever: no GitHub comment, nothing
    # actionable in /status. Found in review, 2026-09-26 -- never
    # observed live, but every call_claude()/resolve_request() call
    # below can throw. try/except here is the one place that can
    # guarantee every job reaches a terminal status.
    try:
        _process_issue_inner(job_id, issue_number, title, body)
    except Exception as exc:
        log_job(job_id, f"Unhandled error while processing this request: {exc}")
        update_job(job_id, status="failed")


def _process_issue_inner(job_id, issue_number, title, body):
    log_job(job_id, "Parsing issue body...")
    request = parse_issue_form(body) or {}
    # workloadName only applies to kind=="database" -- a new-domain-
    # subscription request is correctly "core-complete" with just
    # kind + newDomainSubscription.domainName, never a workloadName.
    missing_core = not request.get("kind") or (
        request.get("kind") == "database" and not request.get("workloadName")
    ) or (
        request.get("kind") == "new-domain-subscription"
        and not (request.get("newDomainSubscription") or {}).get("domainName")
    )
    if missing_core:
        log_job(job_id, "Issue form fields incomplete/absent -- asking Claude to extract from free text.")
        extracted = extract_request_via_claude(body)
        merged_db = {**request.get("database", {}), **extracted.get("database", {})}
        request = {**extracted, **request}
        if merged_db:
            request["database"] = merged_db

    update_job(job_id, request=request)
    status, detail = resolve_request(request)

    if status == "refused":
        log_job(job_id, f"Refused: {detail}")
        comment = detail
        add_github_label(issue_number, "wont-implement-yet")
        posted = post_github_comment(issue_number, comment)
        update_job(job_id, status="refused", comment_posted=comment)
        log_job(job_id, "Posted refusal comment.")
        return

    if status == "needs-info":
        log_job(job_id, f"Needs info: {detail}")
        problems_text = "\n".join(f"- {p}" for p in detail)
        comment = call_claude(
            NEEDS_INFO_SYSTEM_PROMPT,
            f"Issue title: {title}\n\nValidation problems:\n{problems_text}",
        ) if ANTHROPIC_API_KEY else "Missing/invalid fields:\n" + problems_text
        add_github_label(issue_number, "needs-info")
        post_github_comment(issue_number, comment)
        update_job(job_id, status="needs-info", comment_posted=comment)
        log_job(job_id, "Posted needs-info comment.")
        return

    # status == "ready"
    if request.get("kind") == "new-domain-subscription":
        log_job(job_id, "Validated -- structurally correct, ready to hand off to the developer agent.")
        summary = (
            f"domain={detail['domainName']}, environments={','.join(detail['environments'])}, "
            f"onPrem={detail['onPremRequired']}, pattern={detail['referencePattern']}"
        )
        comment = call_claude(
            CONFIRM_SYSTEM_PROMPT,
            f"Issue title: {title}\n\nResolved request: {summary}. This will be built by a "
            "developer agent (real exploration/authorship), not a deterministic script -- "
            "it produces real Bicep + a real PR for human review, it does not deploy anything itself.",
        ) if ANTHROPIC_API_KEY else f"Ready -- dispatching developer agent: {summary}."
        add_github_label(issue_number, "ready-to-implement")
        post_github_comment(issue_number, comment)
        update_job(job_id, status="dispatched-to-developer-agent", comment_posted=comment, resolved=detail)
        log_job(job_id, "Posted confirmation comment. Dispatching the developer agent (develop.mts)...")
        task_text = build_domain_subscription_task(detail)
        dispatch_develop_agent(job_id, task_text)
        return

    log_job(job_id, "Validated against the real catalog -- ready to implement.")
    summary = (
        f"workload={request.get('workloadName')}, engine={request['database']['engine']}, "
        f"tier={request['database']['tier']}, environment={request.get('environment')}"
    )
    comment = call_claude(
        CONFIRM_SYSTEM_PROMPT,
        f"Issue title: {title}\n\nResolved request: {summary}",
    ) if ANTHROPIC_API_KEY else f"Ready to implement: {summary}. Comment /implement to deploy."
    add_github_label(issue_number, "ready-to-implement")
    post_github_comment(issue_number, comment)
    update_job(job_id, status="ready-to-implement", comment_posted=comment)
    log_job(job_id, "Posted ready-to-implement comment.")


def dispatch_develop_agent(intake_job_id, task_text):
    """Hands a validated new-domain-subscription request off to
    ai-dev-factory/orchestrator/develop.mts -- fire-and-forget from
    this intake job's own perspective: develop.mts reports its OWN
    live progress into a separate agent-run job via the /agent-run/*
    endpoints already wired (a real, deliberate design choice, not an
    oversight -- it keeps the deterministic intake-validation step and
    the real developer-agent-authorship step as two distinct, honestly
    labeled things in the tracking UI, not one blurred together)."""
    task_file = REPO_ROOT / f".tmp-task-{uuid.uuid4()}.md"
    task_file.write_text(task_text)

    def run():
        try:
            tsx_bin = REPO_ROOT / "ai-dev-factory/orchestrator/node_modules/.bin/tsx"
            develop_script = REPO_ROOT / "ai-dev-factory/orchestrator/develop.mts"
            result = subprocess.run(
                ["node", str(tsx_bin), str(develop_script), str(task_file)],
                cwd=REPO_ROOT,
                capture_output=True,
                text=True,
                timeout=1800,
            )
            if result.returncode == 0:
                log_job(intake_job_id, "Developer agent finished -- see the agent-run entry above for the real PR link.")
                update_job(intake_job_id, status="delivered")
            else:
                log_job(intake_job_id, f"Developer agent failed (exit {result.returncode}): {result.stderr[-500:]}")
                update_job(intake_job_id, status="delivery-failed")
        except subprocess.TimeoutExpired:
            log_job(intake_job_id, "Developer agent timed out after 30 minutes -- killed, no PR produced.")
            update_job(intake_job_id, status="delivery-failed")
        except Exception as exc:
            # Anything else (tsx/node missing, OSError, ...) -- only
            # returncode!=0 was handled above; an exception here used to
            # propagate past this function silently (caught by nothing,
            # since this runs on its own daemon thread) and leave the
            # intake job stuck at "dispatched-to-developer-agent" forever.
            # Found in review, 2026-09-26.
            log_job(intake_job_id, f"Developer agent dispatch failed before it could run: {exc}")
            update_job(intake_job_id, status="delivery-failed")
        finally:
            task_file.unlink(missing_ok=True)

    threading.Thread(target=run, daemon=True).start()


def verify_webhook_signature(payload_bytes, signature_header):
    if not GITHUB_WEBHOOK_SECRET:
        return DEV_MODE  # only allowed unsigned in local dev
    if not signature_header or not signature_header.startswith("sha256="):
        return False
    expected = hmac.new(GITHUB_WEBHOOK_SECRET.encode(), payload_bytes, hashlib.sha256).hexdigest()
    return hmac.compare_digest(f"sha256={expected}", signature_header)


class Handler(BaseHTTPRequestHandler):
    def _send_json(self, obj, status=200):
        body = json.dumps(obj).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/" or self.path == "/index.html":
            static_file = Path(__file__).parent / "static" / "index.html"
            body = static_file.read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "text/html")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        if self.path == "/status":
            with JOBS_LOCK:
                jobs = sorted(JOBS.values(), key=lambda j: j["created_at"], reverse=True)
            self._send_json({"jobs": jobs, "dev_mode": DEV_MODE})
            return
        if self.path == "/healthz":
            self._send_json({"status": "ok"})
            return
        self._send_json({"error": "not found"}, status=404)

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        raw_body = self.rfile.read(length) if length else b""

        if self.path == "/webhook/github":
            signature = self.headers.get("X-Hub-Signature-256", "")
            if not verify_webhook_signature(raw_body, signature):
                self._send_json({"error": "invalid signature"}, status=401)
                return
            payload = json.loads(raw_body)
            if payload.get("action") not in ("opened", "edited"):
                self._send_json({"status": "ignored", "action": payload.get("action")})
                return
            issue = payload["issue"]
            job_id = new_job(issue["number"], issue["title"], issue["body"] or "")
            threading.Thread(
                target=process_issue,
                args=(job_id, issue["number"], issue["title"], issue["body"] or ""),
                daemon=True,
            ).start()
            self._send_json({"job_id": job_id})
            return

        if self.path == "/dev/simulate-issue":
            if not DEV_MODE:
                self._send_json({"error": "DEV_MODE is not enabled"}, status=403)
                return
            payload = json.loads(raw_body)
            issue_number = payload.get("issue_number", 0)
            title = payload.get("title", "")
            body = payload.get("body", "")
            job_id = new_job(issue_number, title, body)
            threading.Thread(
                target=process_issue,
                args=(job_id, issue_number, title, body),
                daemon=True,
            ).start()
            self._send_json({"job_id": job_id})
            return

        # Tests resolve_request()/dispatch precisely, bypassing
        # parse_issue_form/extract_request_via_claude's text-extraction
        # heuristics entirely -- for verifying the new-request-kind
        # validation+hand-off logic itself, separate from whether raw
        # text gets parsed into it correctly (that's /dev/simulate-issue's
        # job). Payload: {issue_number, title, request: <full structured
        # request dict, matching request-schema.json>}.
        if self.path == "/dev/simulate-request":
            if not DEV_MODE:
                self._send_json({"error": "DEV_MODE is not enabled"}, status=403)
                return
            payload = json.loads(raw_body)
            issue_number = payload.get("issue_number", 0)
            title = payload.get("title", "")
            request = payload.get("request", {})
            job_id = new_job(issue_number, title, json.dumps(request, indent=2))

            def run_direct():
                update_job(job_id, request=request)
                status, detail = resolve_request(request)
                if status == "refused":
                    log_job(job_id, f"Refused: {detail}")
                    update_job(job_id, status="refused", comment_posted=detail)
                    return
                if status == "needs-info":
                    log_job(job_id, f"Needs info: {detail}")
                    update_job(job_id, status="needs-info", comment_posted="\n".join(f"- {p}" for p in detail))
                    return
                log_job(job_id, "Validated -- ready.")
                if request.get("kind") == "new-domain-subscription":
                    update_job(job_id, status="dispatched-to-developer-agent", resolved=detail)
                    task_text = build_domain_subscription_task(detail)
                    dispatch_develop_agent(job_id, task_text)
                else:
                    update_job(job_id, status="ready-to-implement", resolved=detail)

            threading.Thread(target=run_direct, daemon=True).start()
            self._send_json({"job_id": job_id})
            return

        # ai-dev-factory/orchestrator/{develop,implement}.mts report their
        # own progress here, live, so this UI shows every agent's work in
        # one place -- not just the GitHub-Issue intake flow above.
        if self.path == "/agent-run/start":
            payload = json.loads(raw_body)
            job_id = new_agent_run(
                payload.get("run_type", "unknown"),
                payload.get("title", ""),
                model=payload.get("model"),
                prompt=payload.get("prompt"),
            )
            self._send_json({"job_id": job_id})
            return

        if self.path.startswith("/agent-run/") and self.path.endswith("/log"):
            job_id = self.path.split("/")[2]
            payload = json.loads(raw_body)
            with JOBS_LOCK:
                if job_id in JOBS:
                    JOBS[job_id]["log"].append({"t": time.time(), "message": payload.get("message", "")})
                    JOBS[job_id]["updated_at"] = time.time()
            self._send_json({"ok": True})
            return

        if self.path.startswith("/agent-run/") and self.path.endswith("/finish"):
            job_id = self.path.split("/")[2]
            payload = json.loads(raw_body)
            with JOBS_LOCK:
                if job_id in JOBS:
                    JOBS[job_id]["status"] = payload.get("status", "done")
                    JOBS[job_id]["pr_url"] = payload.get("pr_url")
                    JOBS[job_id]["usage"] = payload.get("usage")
                    JOBS[job_id]["updated_at"] = time.time()
            self._send_json({"ok": True})
            return

        self._send_json({"error": "not found"}, status=404)

    def log_message(self, fmt, *args):
        pass


def main():
    ensure_platform_repo()
    if not DEV_MODE and not GITHUB_WEBHOOK_SECRET:
        print("WARNING: GITHUB_WEBHOOK_SECRET is not set and DEV_MODE is false -- "
              "real webhook requests will be rejected. Set one or the other.")
    server = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    print(f"AI Development Factory intake agent listening on :{PORT} (DEV_MODE={DEV_MODE})")
    server.serve_forever()


if __name__ == "__main__":
    main()
