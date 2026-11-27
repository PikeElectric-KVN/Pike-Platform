"""Start one Airflow component in its container app (ADR-0013 Phase 3).

main.bicep runs this as each container's command, after writing this unit's
airflow/ files (the DAG factory, dags.json, the ARM client, the sign-in config,
the role setup and this) into AIRFLOW_HOME from PIKE_AIRFLOW_FILES. So the
image is the stock apache/airflow one, mirrored, and everything Pike-specific
comes from git through the unit's deploy.

  api-server     migrate the metadata database, create the domain roles,
                 read the Entra sign-in secret from Key Vault, then serve
  scheduler      wait for the database, then schedule (and run tasks, with
                 LocalExecutor: each task only starts a job and waits)
  dag-processor  wait for the database, then parse dags/

The sign-in secret is read here rather than referenced by the container app,
so the app deploys before anyone has created it; until it's in the vault
nobody can sign in (webserver_config.py).
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request

COMPONENTS = {"api-server", "scheduler", "dag-processor"}
SSO_VAULT_ENTRY = "airflow-sso-client-secret"


def _token(scope: str) -> str:
    from azure.identity import ManagedIdentityCredential

    return ManagedIdentityCredential(client_id=os.environ["AZURE_CLIENT_ID"]).get_token(scope).token


def read_secret(vault_uri: str, name: str, token=_token, urlopen=urllib.request.urlopen) -> str:
    """The secret's current value, or "" if it doesn't exist yet."""
    url = f"{vault_uri.rstrip('/')}/secrets/{name}?api-version=7.4"
    req = urllib.request.Request(url, headers={"Authorization": f"Bearer {token('https://vault.azure.net/.default')}"})
    try:
        with urlopen(req, timeout=30) as resp:
            return json.loads(resp.read()).get("value", "")
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return ""
        raise


def wait_for_db(run=subprocess.run, sleep=time.sleep, tries: int = 60) -> None:
    for _ in range(tries):
        if run(["airflow", "db", "check-migrations", "-t", "60"], check=False).returncode == 0:
            return
        sleep(10)
    sys.exit("pike_bootstrap: the metadata database isn't migrated after 10 minutes")


def main(component: str, run=subprocess.run, execvp=os.execvp, env=os.environ) -> None:
    if component not in COMPONENTS:
        sys.exit(f"pike_bootstrap: unknown component {component!r}")
    home = env["AIRFLOW_HOME"]
    if component == "api-server":
        run(["airflow", "db", "migrate"], check=True)
        run([sys.executable, f"{home}/pike_roles.py"], check=True)
        if env.get("PIKE_SSO_CLIENT_ID") and env.get("PIKE_KEY_VAULT_URI"):
            secret = read_secret(env["PIKE_KEY_VAULT_URI"], SSO_VAULT_ENTRY)
            if secret:
                env["PIKE_SSO_CLIENT_SECRET"] = secret
            else:
                print(f"pike_bootstrap: {SSO_VAULT_ENTRY} isn't in the vault yet; nobody can sign in until it is "
                      "(docs/runbooks/airflow.md), then restart this app", flush=True)
                env.pop("PIKE_SSO_CLIENT_ID", None)
    else:
        wait_for_db(run=run)
    # Behind Container Apps' ingress, which ends TLS: trust its forwarded
    # headers so sign-in redirects are https (FORWARDED_ALLOW_IPS, main.bicep).
    execvp("airflow", ["airflow", component] + (["--proxy-headers"] if component == "api-server" else []))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "")
