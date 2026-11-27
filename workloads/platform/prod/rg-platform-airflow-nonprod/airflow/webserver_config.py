"""Airflow sign-in: Entra ID only, roles from Entra app roles (ADR-0013 D6).

Read by the FAB auth manager in the api-server. The Airflow UI is public
(Joel, 2026-11-19), so Entra is the gate: the app registration
(modules/entra-app-registration/instances/platform-airflow-nonprod.bicepparam)
requires assignment, so only people in its groups can sign in at all, and
each group carries one app role. The roles claim in the ID token maps to
Airflow roles here, and is re-read at every sign-in:

  Admin            -> Admin (the cloud team: every DAG, settings, users)
  <domain>-op      -> <domain>-op (trigger, clear and re-run that domain's DAGs)
  <domain>-viewer  -> <domain>-viewer (read that domain's DAGs)

Anyone else lands on Public, which can see nothing. There are no Airflow
passwords: no user is ever created in Airflow's own database.

Until the registration exists (PIKE_SSO_CLIENT_ID empty) nobody can sign in.
"""

from __future__ import annotations

import json
import os

from flask_appbuilder.const import AUTH_OAUTH

TENANT_ID = os.environ.get("PIKE_SSO_TENANT_ID", "")
CLIENT_ID = os.environ.get("PIKE_SSO_CLIENT_ID", "")
DOMAINS = [d for d in json.loads(os.environ.get("PIKE_AIRFLOW_DOMAINS", "[]")) if isinstance(d, str) and d]

AUTH_TYPE = AUTH_OAUTH
AUTH_USER_REGISTRATION = True
AUTH_USER_REGISTRATION_ROLE = "Public"
AUTH_ROLES_SYNC_AT_LOGIN = True
AUTH_ROLES_MAPPING = {"Admin": ["Admin"]} | {
    f"{d}-{kind}": [f"{d}-{kind}"] for d in DOMAINS for kind in ("op", "viewer")
}
AUTH_OAUTH_ROLE_KEYS = {"azure": "roles"}
# The FAB login page offers only Entra.
OAUTH_PROVIDERS = [] if not (TENANT_ID and CLIENT_ID) else [
    {
        "name": "azure",
        "icon": "fa-windows",
        "token_key": "access_token",
        "remote_app": {
            "client_id": CLIENT_ID,
            "client_secret": os.environ.get("PIKE_SSO_CLIENT_SECRET", ""),
            "api_base_url": f"https://login.microsoftonline.com/{TENANT_ID}/oauth2",
            "access_token_url": f"https://login.microsoftonline.com/{TENANT_ID}/oauth2/v2.0/token",
            "authorize_url": f"https://login.microsoftonline.com/{TENANT_ID}/oauth2/v2.0/authorize",
            "request_token_url": None,
            "client_kwargs": {"scope": "openid email profile", "tenant_id": TENANT_ID},
            "jwks_uri": f"https://login.microsoftonline.com/{TENANT_ID}/discovery/v2.0/keys",
        },
    }
]
