"""Entra ID sign-in for the hosted server (P5-2, docs/plans/p5-hosted-platform-mcp.md §5).

The server is an OAuth protected resource; Microsoft Entra ID is the
authorization server. Claude's connectors and the ops-request-assistant send
an Entra v2 access token for the API registration (pike-platform-mcp-api-<tier>),
and every request to /mcp is checked here before any tool runs:

  - signature, against Entra's published keys for the Pike tenant (PyJWT);
  - iss is the tenant's v2.0 issuer, tid is the tenant, aud is the API's
    client ID, exp/nbf/iat;
  - then who may call (D5): a person through Claude needs the delegated
    scope (scp Platform.Read) AND the app role Platform.User, which only the
    pilot group holds; the assistant needs an app-only token (idtyp app)
    with the app role Platform.Assistant.

A token that fails the first part is a 401 (sign in again). A valid token
without the role or scope is a 403. Both write a platform_mcp.auth_failure
audit event; the token itself is never logged.

The SDK serves the protected resource metadata (RFC 9728) at
/.well-known/oauth-protected-resource/mcp and puts its URL in each 401's
WWW-Authenticate header, which is how Claude finds Entra.
"""

from __future__ import annotations

import os
from dataclasses import dataclass
from typing import Any

import anyio
import jwt
from mcp.server.auth.provider import AccessToken
from mcp.server.auth.settings import AuthSettings
from pydantic import AnyHttpUrl

from . import hosted

USER_ROLE = "Platform.User"
ASSISTANT_ROLE = "Platform.Assistant"
SCOPE = "Platform.Read"
# Claims kept on the validated token, for the audit event. Never the token.
KEPT_CLAIMS = ("oid", "tid", "upn", "preferred_username", "azp", "appid", "idtyp", "roles", "scp", "iss")


@dataclass(frozen=True)
class EntraSettings:
    tenant_id: str
    api_client_id: str
    # The URL people add as the connector, e.g. https://<fqdn>/mcp. It's the
    # API registration's Application ID URI and the metadata's `resource`.
    public_url: str

    @classmethod
    def from_env(cls, env: dict[str, str] | None = None) -> "EntraSettings | None":
        """None when none of the three is set (local use). Some but not all is an error."""
        env = os.environ if env is None else env
        values = {k: env.get(f"PIKE_MCP_{k.upper()}", "").strip() for k in ("tenant_id", "api_client_id", "public_url")}
        if not any(values.values()):
            return None
        missing = [f"PIKE_MCP_{k.upper()}" for k, v in values.items() if not v]
        if missing:
            raise ValueError(f"Entra sign-in is half configured: set {', '.join(missing)}.")
        if not values["public_url"].startswith("https://") or values["public_url"].endswith("/"):
            raise ValueError("PIKE_MCP_PUBLIC_URL must be https:// and have no trailing slash (it must equal the "
                             "Application ID URI exactly).")
        return cls(**values)

    @property
    def issuer(self) -> str:
        return f"https://login.microsoftonline.com/{self.tenant_id}/v2.0"

    @property
    def jwks_uri(self) -> str:
        return f"https://login.microsoftonline.com/{self.tenant_id}/discovery/v2.0/keys"

    @property
    def scope(self) -> str:
        """The fully qualified delegated scope, on the same registration as `resource`."""
        return f"{self.public_url}/{SCOPE}"

    def auth_settings(self) -> AuthSettings:
        return AuthSettings(
            issuer_url=AnyHttpUrl(self.issuer),
            resource_server_url=AnyHttpUrl(self.public_url),
            required_scopes=[self.scope],
            # Entra v2 tokens carry the API's client ID as aud, not this URL;
            # the verifier checks aud itself.
            validate_token_resource=False,
        )


class EntraTokenVerifier:
    """The SDK's TokenVerifier for Entra v2 access tokens (see the module docstring)."""

    def __init__(self, settings: EntraSettings, jwk_client: Any | None = None):
        self.settings = settings
        # PyJWKClient caches the keys and refetches when it meets a new kid.
        self.jwk_client = jwk_client or jwt.PyJWKClient(settings.jwks_uri, cache_keys=True, lifespan=3600)

    def _decode(self, token: str) -> dict[str, Any]:
        key = self.jwk_client.get_signing_key_from_jwt(token).key
        return jwt.decode(
            token, key, algorithms=["RS256"], audience=self.settings.api_client_id, issuer=self.settings.issuer,
            options={"require": ["exp", "iat", "nbf", "iss", "aud", "tid", "oid"]}, leeway=60,
        )

    def _permitted(self, claims: dict[str, Any]) -> bool:
        roles = set(claims.get("roles") or [])
        scopes = set((claims.get("scp") or "").split())
        if claims.get("idtyp") == "app":
            return "scp" not in claims and ASSISTANT_ROLE in roles
        return SCOPE in scopes and USER_ROLE in roles

    def check(self, token: str) -> AccessToken | None:
        """The validated token, or None (401). A valid token without the role
        or scope comes back with no scopes, which the SDK answers with 403."""
        try:
            claims = self._decode(token)
            if claims.get("tid") != self.settings.tenant_id:
                raise jwt.InvalidTokenError("wrong tenant")
        except (jwt.PyJWTError, jwt.PyJWKClientError) as e:
            _failure(token, 401, type(e).__name__)
            return None
        permitted = self._permitted(claims)
        if not permitted:
            _failure(token, 403, "missing role or scope", claims)
        return AccessToken(
            token=token,
            client_id=claims.get("azp") or claims.get("appid") or "",
            scopes=[self.settings.scope] if permitted else [],
            expires_at=claims.get("exp"),
            resource=self.settings.public_url,
            subject=claims.get("oid"),
            claims={k: claims[k] for k in KEPT_CLAIMS if k in claims},
        )

    async def verify_token(self, token: str) -> AccessToken | None:
        # Fetching keys is blocking I/O; keep it off the event loop.
        return await anyio.to_thread.run_sync(self.check, token)


def _failure(token: str, status: int, reason: str, claims: dict[str, Any] | None = None) -> None:
    """Audit a refused token: who it claims to be (unverified when it didn't
    validate), never the token."""
    if claims is None:
        try:
            claims = jwt.decode(token, options={"verify_signature": False})
        except jwt.PyJWTError:
            claims = {}
    hosted.emit({"event": "platform_mcp.auth_failure", "status": status, "reason": reason,
                 "oid": claims.get("oid"), "tid": claims.get("tid"),
                 "client": claims.get("azp") or claims.get("appid"), "verified": status == 403})


def protect(server, settings: EntraSettings, verifier: EntraTokenVerifier | None = None) -> None:
    """Turn on sign-in for a server built without it. MCPServer takes auth
    only in its constructor, which just stores these two fields; the tools
    are registered on the module-level server before hosting is configured."""
    server.settings.auth = settings.auth_settings()
    server._token_verifier = verifier or EntraTokenVerifier(settings)
