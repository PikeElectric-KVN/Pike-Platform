"""Hosted Azure reads (P5-3a, docs/plans/p5-hosted-platform-mcp.md §6.1, D3).

Locally, describe_domain's live view and whats_running run Resource Graph as
the person's own `az login`. Hosted, there's no az and no person's login:
they run as the platform's read-only managed identity, id-platform-mcp-reader-<tier>,
which has Reader on the Field Services and MDM subscriptions only.

  reader()             the hosted Resource Graph reader, or None locally
                       (PIKE_MCP_READER_CLIENT_ID unset)
  ResourceGraph        one read-only query, every page, over REST
    .readable(subs)    which of these subscriptions the identity can read

The credential is always ManagedIdentityCredential with that client ID, never
DefaultAzureCredential: the Container App also carries its deploy identity,
which has Contributor on its own resource group, and a default chain could
pick it up (plan §2, R6).
"""

from __future__ import annotations

import json
import os
import urllib.error
import urllib.request
from functools import lru_cache
from typing import Any, Callable

RESOURCE_GRAPH = "https://management.azure.com/providers/Microsoft.ResourceGraph/resources?api-version=2022-10-01"
ARM_SCOPE = "https://management.azure.com/.default"
TIMEOUT = 90


def reader_client_id(env: dict[str, str] | None = None) -> str | None:
    env = os.environ if env is None else env
    return env.get("PIKE_MCP_READER_CLIENT_ID", "").strip() or None


def _post(url: str, body: dict, token: str) -> dict:
    request = urllib.request.Request(
        url, data=json.dumps(body).encode(), method="POST",
        headers={"Authorization": f"Bearer {token}", "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
            return json.loads(response.read())
    except urllib.error.HTTPError as e:
        try:
            detail = json.loads(e.read()).get("error", {}).get("message", "")
        except (ValueError, AttributeError):
            detail = ""
        raise RuntimeError(f"Resource Graph returned {e.code}" + (f": {detail}" if detail else "")) from None
    except urllib.error.URLError as e:
        raise RuntimeError(f"Resource Graph unreachable: {e.reason}") from None


class ResourceGraph:
    """Read-only Resource Graph queries as one managed identity."""

    def __init__(self, client_id: str, credential: Any | None = None,
                 post: Callable[[str, dict, str], dict] = _post):
        if credential is None:
            from azure.identity import ManagedIdentityCredential

            credential = ManagedIdentityCredential(client_id=client_id)
        self.client_id, self.credential, self.post = client_id, credential, post

    def __call__(self, query: str, subscriptions: list[str] | None = None,
                 management_group: str | None = None) -> list[dict]:
        rows: list[dict] = []
        skip: str | None = None
        while True:
            options: dict[str, Any] = {"$top": 1000, "resultFormat": "objectArray"}
            if skip:
                options["$skipToken"] = skip
            body: dict[str, Any] = {"query": query, "options": options}
            if subscriptions:
                body["subscriptions"] = subscriptions
            if management_group:
                body["managementGroups"] = [management_group]
            try:
                token = self.credential.get_token(ARM_SCOPE).token
            except Exception as e:  # azure-identity raises its own types; never echo a token
                raise RuntimeError(f"Couldn't get a token for the read-only identity: {type(e).__name__}") from None
            page = self.post(RESOURCE_GRAPH, body, token)
            rows.extend(page.get("data", []))
            skip = page.get("$skipToken")
            if not skip:
                return rows

    def readable(self, subscriptions: list[str]) -> set[str]:
        """The subscriptions (lower case) this identity can read. Reader on a
        subscription makes the subscription itself visible to Resource Graph."""
        rows = self("resourcecontainers | where type =~ 'microsoft.resources/subscriptions' | project subscriptionId",
                    subscriptions)
        return {r["subscriptionId"].lower() for r in rows if r.get("subscriptionId")}


@lru_cache(maxsize=1)
def _reader(client_id: str) -> ResourceGraph:
    return ResourceGraph(client_id)


def reader() -> ResourceGraph | None:
    """The hosted reader, or None when running locally (use az)."""
    client_id = reader_client_id()
    return _reader(client_id) if client_id else None


UNREADABLE = ("The hosted platform server's read-only identity can't read {what}. It reads the Field Services "
              "and MDM subscriptions only (plan decision D3); widening it is cloud-team work.")
