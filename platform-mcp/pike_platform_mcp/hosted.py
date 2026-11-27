"""Hosted mode for the pike-platform MCP server (P5-1, docs/plans/p5-hosted-platform-mcp.md).

The same tools as stdio, served over streamable HTTP for Claude's connectors
and the ops-request-assistant. This module holds what only matters once other
people call the server:

  audited(fn)    every tool call writes one audit event (platform_mcp.tool_call)
                 to stderr; over HTTP it also rate-limits per caller and refuses
                 results too large for Claude's connectors
  app()          the Starlette app: stateless streamable HTTP at /mcp, /healthz
  serve()        runs app() with uvicorn

Settings come from the environment (PIKE_MCP_*), so the Container App sets them
and the image stays the same in every tier. With Entra configured (auth.py,
P5-2) every /mcp request needs a valid token; without it the server only
listens on localhost.
"""

from __future__ import annotations

import functools
import inspect
import json
import logging
import os
import sys
import threading
import time
import uuid
from collections import deque
from dataclasses import dataclass, field
from typing import Any, Callable

from mcp.server.auth.middleware.auth_context import get_access_token
from mcp.server.transport_security import TransportSecuritySettings
from mcp.types import ToolAnnotations

from pike_request_engine.check import RULES_VERSION

# Every tool only reads (the server stops at 'ready'), so clients can let
# people choose "always allow".
READ_ONLY = ToolAnnotations(readOnlyHint=True, destructiveHint=False, idempotentHint=True, openWorldHint=True)

ARGS_LIMIT = 4096
# claude.ai and Desktop cap a tool result at about 150,000 characters; stay under it.
RESULT_LIMIT = 140_000
RATE_PER_MINUTE = 60

audit_log = logging.getLogger("platform_mcp.audit")


@dataclass
class Settings:
    """Hosted settings, read from the environment."""

    host: str = "127.0.0.1"
    port: int = 8000
    # Host header values the server answers to (DNS-rebinding protection).
    # Empty means local only: 127.0.0.1 and localhost on any port.
    allowed_hosts: list[str] = field(default_factory=list)
    rate_per_minute: int = RATE_PER_MINUTE
    result_limit: int = RESULT_LIMIT

    @classmethod
    def from_env(cls, env: dict[str, str] | None = None) -> "Settings":
        env = os.environ if env is None else env
        hosts = [h.strip() for h in env.get("PIKE_MCP_ALLOWED_HOSTS", "").split(",") if h.strip()]
        return cls(
            host=env.get("PIKE_MCP_HOST", cls.host),
            port=int(env.get("PIKE_MCP_PORT", cls.port)),
            allowed_hosts=hosts,
            rate_per_minute=int(env.get("PIKE_MCP_RATE_PER_MINUTE", cls.rate_per_minute)),
            result_limit=int(env.get("PIKE_MCP_RESULT_LIMIT", cls.result_limit)),
        )

    def transport_security(self) -> TransportSecuritySettings:
        hosts = self.allowed_hosts or ["127.0.0.1:*", "localhost:*", "127.0.0.1", "localhost"]
        return TransportSecuritySettings(enable_dns_rebinding_protection=True, allowed_hosts=hosts)


# Set by app(); None means stdio, where the caller is the person running it.
_hosted: Settings | None = None


class RateLimiter:
    """At most `limit` calls per caller in any 60 seconds."""

    def __init__(self, limit: int, clock: Callable[[], float] = time.monotonic):
        self.limit, self.clock = limit, clock
        self.calls: dict[str, deque[float]] = {}
        self.lock = threading.Lock()

    def allow(self, caller: str) -> bool:
        now = self.clock()
        with self.lock:
            q = self.calls.setdefault(caller, deque())
            while q and now - q[0] >= 60:
                q.popleft()
            if len(q) >= self.limit:
                return False
            q.append(now)
            return True


_limiter = RateLimiter(RATE_PER_MINUTE)


def caller() -> dict[str, Any]:
    """Who is calling, from the validated token (P5-2). Null fields without one."""
    token = get_access_token()
    claims = (token.claims or {}) if token else {}
    return {
        "oid": claims.get("oid") or (token.subject if token else None),
        "upn": claims.get("upn") or claims.get("preferred_username"),
        "tid": claims.get("tid"),
        "client": token.client_id if token else None,
    }


def _args(kwargs: dict[str, Any]) -> str:
    text = json.dumps(kwargs, sort_keys=True, default=str)
    return text if len(text) <= ARGS_LIMIT else text[:ARGS_LIMIT] + "…"


def _outcome(result: Any) -> str | None:
    if isinstance(result, dict):
        return result.get("status") or result.get("stage") or (None if result.get("available", True) else "unavailable")
    return None


def emit(event: dict[str, Any]) -> None:
    audit_log.info(json.dumps(event, sort_keys=True, default=str))


def audited(fn: Callable[..., dict[str, Any]]) -> Callable[..., dict[str, Any]]:
    """Wrap a tool: one audit event per call; over HTTP, a per-caller rate
    limit and a result-size guard. Never logs tokens or headers."""

    signature = inspect.signature(fn)

    @functools.wraps(fn)
    def wrapper(*args: Any, **kwargs: Any) -> dict[str, Any]:
        who = caller()
        bound = signature.bind(*args, **kwargs)
        event = {"event": "platform_mcp.tool_call", "id": uuid.uuid4().hex, "tool": fn.__name__,
                 "args": _args(bound.arguments), "caller": who, "rulesVersion": RULES_VERSION,
                 "transport": "http" if _hosted else "stdio"}
        start = time.monotonic()
        try:
            if _hosted and not _limiter.allow(who["oid"] or "anonymous"):
                event["result"] = "rate_limited"
                return {"available": False, "reason": f"Too many calls: the limit is {_limiter.limit} a minute. Wait a minute and try again."}
            result = fn(*args, **kwargs)
            event["result"], event["outcome"] = "ok", _outcome(result)
            if isinstance(result, dict) and "data" in result and isinstance(result["data"], dict):
                event["dataCommit"] = result["data"].get("commit")
            if _hosted:
                size = len(json.dumps(result, default=str))
                if size > _hosted.result_limit:
                    event["result"], event["size"] = "too_large", size
                    return {"available": False, "reason": f"The answer is too large to return ({size} characters). "
                            "Ask about one domain at a time."}
            return result
        except Exception as e:
            event["result"], event["error"] = "error", type(e).__name__
            raise
        finally:
            event["durationMs"] = round((time.monotonic() - start) * 1000)
            emit(event)

    return wrapper


def _configure_logging() -> None:
    # stderr in both modes: stdout is the protocol channel under stdio, and
    # Container Apps collects both streams into ContainerAppConsoleLogs.
    if not audit_log.handlers:
        handler = logging.StreamHandler(sys.stderr)
        handler.setFormatter(logging.Formatter("%(message)s"))
        audit_log.addHandler(handler)
        audit_log.setLevel(logging.INFO)
        audit_log.propagate = False


LOCAL = ("127.0.0.1", "localhost", "::1")


def app(server, settings: Settings | None = None, entra=None, verifier=None):
    """The hosted Starlette app: stateless streamable HTTP at /mcp, and /healthz.
    entra (auth.EntraSettings) turns on sign-in; without it the app refuses to
    listen anywhere but localhost."""
    from urllib.parse import urlparse

    from starlette.requests import Request
    from starlette.responses import JSONResponse

    from . import auth

    global _hosted, _limiter
    settings = settings or Settings.from_env()
    if entra is None and settings.host not in LOCAL:
        raise SystemExit(f"Refusing to listen on {settings.host} without Entra sign-in: set PIKE_MCP_TENANT_ID, "
                         "PIKE_MCP_API_CLIENT_ID and PIKE_MCP_PUBLIC_URL.")
    if entra is not None:
        auth.protect(server, entra, verifier)
        if not settings.allowed_hosts:
            settings.allowed_hosts = [urlparse(entra.public_url).netloc]
    _hosted = settings
    _limiter = RateLimiter(_hosted.rate_per_minute)
    _configure_logging()

    if not any(getattr(r, "path", None) == "/healthz" for r in server._custom_starlette_routes):
        @server.custom_route("/healthz", methods=["GET"], include_in_schema=False)
        async def healthz(request: Request) -> JSONResponse:
            from . import github

            return JSONResponse({"status": "ok", "rulesVersion": RULES_VERSION, **(github.mirror_status() or {})})

    return server.streamable_http_app(
        streamable_http_path="/mcp",
        stateless_http=True,
        json_response=True,
        transport_security=_hosted.transport_security(),
        host=_hosted.host,
    )


def serve(server, settings: Settings | None = None) -> None:
    import uvicorn

    from . import auth, github, rules

    settings = settings or Settings.from_env()
    # Hosted data: a clone of main, refreshed in the background (P5-3b).
    # Capabilities are cached per process, so a refresh clears them.
    github.start(github.GitHubSettings.from_env(), on_refresh=rules._caps.cache_clear)
    uvicorn.run(app(server, settings, auth.EntraSettings.from_env()), host=settings.host, port=settings.port,
                log_level="info")
