"""Behaviour tests for Entra sign-in (P5-2, docs/plans/p5-hosted-platform-mcp.md §5).

Tokens are signed in the test with a throwaway RSA key, and the verifier gets
a fake key client in place of Entra's JWKS endpoint, so nothing calls Entra.
Over HTTP the tests drive the real Starlette app in process."""

import json
import logging
import time
from types import SimpleNamespace

import jwt
import pytest
from cryptography.hazmat.primitives.asymmetric import rsa
from starlette.testclient import TestClient

from pike_platform_mcp import auth, hosted, server
from test_hosted import ACCEPT, INIT, rpc
from test_request_status import root  # noqa: F401 (fixture)

TENANT = "11111111-1111-1111-1111-111111111111"
API = "22222222-2222-2222-2222-222222222222"
URL = "https://ca-platform-mcp-dev.example.eastus2.azurecontainerapps.io/mcp"
ENTRA = auth.EntraSettings(tenant_id=TENANT, api_client_id=API, public_url=URL)
KEY = rsa.generate_private_key(public_exponent=65537, key_size=2048)
OTHER_KEY = rsa.generate_private_key(public_exponent=65537, key_size=2048)


class FakeKeys:
    """Stands in for PyJWKClient: always the test key's public half."""

    def get_signing_key_from_jwt(self, token):
        return SimpleNamespace(key=KEY.public_key())


def token(key=KEY, **overrides):
    now = int(time.time())
    claims = {"iss": f"https://login.microsoftonline.com/{TENANT}/v2.0", "aud": API, "tid": TENANT,
              "oid": "33333333-3333-3333-3333-333333333333", "preferred_username": "dev@pike.com",
              "azp": "44444444-4444-4444-4444-444444444444", "scp": "Platform.Read", "roles": ["Platform.User"],
              "iat": now, "nbf": now, "exp": now + 3600}
    claims.update(overrides)
    claims = {k: v for k, v in claims.items() if v is not None}
    return jwt.encode(claims, key, algorithm="RS256", headers={"kid": "test"})


def app_token(**overrides):
    return token(**{"scp": None, "idtyp": "app", "roles": ["Platform.Assistant"], "preferred_username": None,
                    **overrides})


@pytest.fixture
def audit():
    events = []

    class Capture(logging.Handler):
        def emit(self, record):
            events.append(json.loads(record.getMessage()))

    handler = Capture()
    hosted.audit_log.addHandler(handler)
    hosted.audit_log.setLevel(logging.INFO)
    yield events
    hosted.audit_log.removeHandler(handler)


@pytest.fixture
def verifier():
    return auth.EntraTokenVerifier(ENTRA, jwk_client=FakeKeys())


@pytest.fixture
def client(root, monkeypatch, verifier):
    monkeypatch.setenv("PIKE_PLATFORM_REPO", str(root))
    app = hosted.app(server.mcp, hosted.Settings(), entra=ENTRA, verifier=verifier)
    with TestClient(app, base_url="https://ca-platform-mcp-dev.example.eastus2.azurecontainerapps.io") as c:
        yield c
    server.mcp.settings.auth, server.mcp._token_verifier = None, None
    hosted._hosted = None
    hosted._limiter = hosted.RateLimiter(hosted.RATE_PER_MINUTE)


def post(client, body, bearer=None):
    headers = {**ACCEPT, **({"Authorization": f"Bearer {bearer}"} if bearer else {})}
    return client.post("/mcp", json=body, headers=headers)


class TestVerifier:
    def test_a_person_with_scope_and_role(self, verifier):
        t = verifier.check(token())
        assert t.scopes == [ENTRA.scope] and t.subject == "33333333-3333-3333-3333-333333333333"
        assert t.claims["preferred_username"] == "dev@pike.com" and t.resource == URL
        assert "token" not in t.claims

    def test_the_assistant_with_its_app_role(self, verifier):
        assert verifier.check(app_token()).scopes == [ENTRA.scope]

    @pytest.mark.parametrize("bad", [
        {"iss": "https://login.microsoftonline.com/other/v2.0"},
        {"iss": f"https://sts.windows.net/{TENANT}/"},          # a v1 token
        {"aud": "api://someone-else"},
        {"aud": URL},                                           # v2 aud is the client ID
        {"tid": "99999999-9999-9999-9999-999999999999"},
        {"exp": int(time.time()) - 3600},
        {"nbf": int(time.time()) + 3600},
        {"oid": None},
    ])
    def test_invalid_tokens_are_refused(self, verifier, bad):
        assert verifier.check(token(**bad)) is None

    def test_wrong_signature_is_refused(self, verifier):
        assert verifier.check(token(key=OTHER_KEY)) is None

    def test_not_a_jwt_is_refused(self, verifier):
        assert verifier.check("not-a-token") is None

    @pytest.mark.parametrize("claims", [
        {"roles": None},                                        # not in the pilot group
        {"roles": ["Platform.Assistant"]},                      # a person can't use the assistant's role
        {"scp": "User.Read"},                                   # role but not the scope
        {"scp": None},                                          # role, no scope, not an app token
    ])
    def test_valid_people_without_role_and_scope_get_no_scopes(self, verifier, claims):
        t = verifier.check(token(**claims))
        assert t is not None and t.scopes == []

    @pytest.mark.parametrize("claims", [{"roles": ["Platform.User"]}, {"scp": "Platform.Read"}])
    def test_app_tokens_need_the_assistant_role_and_no_scope(self, verifier, claims):
        assert verifier.check(app_token(**claims)).scopes == []

    def test_failures_are_audited_without_the_token(self, verifier, audit):
        bad = token(aud="api://someone-else")
        verifier.check(bad)
        verifier.check(token(roles=None))
        assert [(e["status"], e["verified"]) for e in audit] == [(401, False), (403, True)]
        assert audit[0]["oid"] == "33333333-3333-3333-3333-333333333333"
        assert bad not in json.dumps(audit)


class TestSettings:
    def test_none_when_unset(self):
        assert auth.EntraSettings.from_env({}) is None

    def test_from_env(self):
        env = {"PIKE_MCP_TENANT_ID": TENANT, "PIKE_MCP_API_CLIENT_ID": API, "PIKE_MCP_PUBLIC_URL": URL}
        assert auth.EntraSettings.from_env(env) == ENTRA
        assert ENTRA.scope == URL + "/Platform.Read"

    def test_half_configured_is_an_error(self):
        with pytest.raises(ValueError, match="PIKE_MCP_PUBLIC_URL"):
            auth.EntraSettings.from_env({"PIKE_MCP_TENANT_ID": TENANT, "PIKE_MCP_API_CLIENT_ID": API})

    @pytest.mark.parametrize("url", [URL + "/", "http://x.example/mcp"])
    def test_public_url_must_match_the_application_id_uri_form(self, url):
        env = {"PIKE_MCP_TENANT_ID": TENANT, "PIKE_MCP_API_CLIENT_ID": API, "PIKE_MCP_PUBLIC_URL": url}
        with pytest.raises(ValueError):
            auth.EntraSettings.from_env(env)

    def test_refuses_to_listen_publicly_without_sign_in(self):
        with pytest.raises(SystemExit, match="without Entra"):
            hosted.app(server.mcp, hosted.Settings(host="0.0.0.0"))


class TestHttp:
    def test_no_token_is_401_pointing_at_the_metadata(self, client):
        r = post(client, INIT)
        assert r.status_code == 401
        assert ('resource_metadata="https://ca-platform-mcp-dev.example.eastus2.azurecontainerapps.io'
                '/.well-known/oauth-protected-resource/mcp"') in r.headers["www-authenticate"]

    def test_protected_resource_metadata(self, client):
        r = client.get("/.well-known/oauth-protected-resource/mcp")
        assert r.status_code == 200
        meta = r.json()
        assert meta["resource"] == URL
        assert meta["authorization_servers"] == [f"https://login.microsoftonline.com/{TENANT}/v2.0"]
        assert meta["scopes_supported"] == [URL + "/Platform.Read"]

    def test_invalid_token_is_401(self, client):
        assert post(client, INIT, token(aud="api://someone-else")).status_code == 401

    def test_valid_token_without_role_is_403(self, client):
        r = post(client, INIT, token(roles=None))
        assert r.status_code == 403 and "insufficient_scope" in r.headers["www-authenticate"]

    def test_signed_in_call_is_audited_with_the_caller(self, client, audit):
        r = post(client, rpc("tools/call", {"name": "find_existing", "arguments": {"name": "crewboard"}}), token())
        assert r.status_code == 200 and not r.json()["result"]["isError"]
        [e] = [e for e in audit if e["event"] == "platform_mcp.tool_call"]
        assert e["caller"] == {"oid": "33333333-3333-3333-3333-333333333333", "upn": "dev@pike.com",
                               "tid": TENANT, "client": "44444444-4444-4444-4444-444444444444"}

    def test_the_assistant_can_call(self, client):
        assert post(client, INIT, app_token()).status_code == 200

    def test_healthz_needs_no_token(self, client):
        assert client.get("/healthz").status_code == 200

    def test_host_header_defaults_to_the_public_url(self, client):
        assert hosted._hosted.allowed_hosts == ["ca-platform-mcp-dev.example.eastus2.azurecontainerapps.io"]
