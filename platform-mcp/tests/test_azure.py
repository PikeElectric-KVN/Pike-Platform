"""Behaviour tests for hosted Azure reads (P5-3a, docs/plans/p5-hosted-platform-mcp.md
§6.1): Resource Graph over REST as the read-only managed identity, and what
describe_domain and whats_running say about subscriptions it can't read.
Nothing calls Azure: the credential and the HTTP post are fakes."""

import io
import json
import urllib.error
from types import SimpleNamespace

import pytest

from pike_platform_mcp import azure, rules
from pike_request_engine import live

NONPROD_SUB = "03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"  # Field Services - Non-Prod, from its unit.json


class FakeCredential:
    def __init__(self, fail=False):
        self.scopes, self.fail = [], fail

    def get_token(self, scope):
        if self.fail:
            raise ValueError("no identity endpoint")
        self.scopes.append(scope)
        return SimpleNamespace(token="secret-token")


def pages(*data):
    """A fake post that returns these pages in turn and records the bodies."""
    sent = []

    def post(url, body, token):
        sent.append((url, body, token))
        i = len(sent) - 1
        page = {"data": data[i]}
        if i + 1 < len(data):
            page["$skipToken"] = f"skip{i + 1}"
        return page

    return post, sent


class TestResourceGraph:
    def test_every_page_as_the_identity(self):
        post, sent = pages([{"id": "a"}], [{"id": "b"}])
        cred = FakeCredential()
        rg = azure.ResourceGraph("reader-id", credential=cred, post=post)
        assert rg("resources | take 1", ["sub-1"]) == [{"id": "a"}, {"id": "b"}]
        assert cred.scopes == ["https://management.azure.com/.default"] * 2
        url, first, token = sent[0]
        assert url.startswith("https://management.azure.com/providers/Microsoft.ResourceGraph/resources?api-version=")
        assert first == {"query": "resources | take 1", "subscriptions": ["sub-1"],
                         "options": {"$top": 1000, "resultFormat": "objectArray"}}
        assert sent[1][1]["options"]["$skipToken"] == "skip1" and token == "secret-token"

    def test_management_group_scope(self):
        post, sent = pages([])
        azure.ResourceGraph("r", credential=FakeCredential(), post=post)("q", management_group="mg-pike")
        assert sent[0][1]["managementGroups"] == ["mg-pike"] and "subscriptions" not in sent[0][1]

    def test_readable_subscriptions(self):
        post, sent = pages([{"subscriptionId": NONPROD_SUB.upper()}])
        rg = azure.ResourceGraph("r", credential=FakeCredential(), post=post)
        assert rg.readable([NONPROD_SUB, "other"]) == {NONPROD_SUB}
        assert sent[0][1]["query"].startswith("resourcecontainers | where type =~ 'microsoft.resources/subscriptions'")

    def test_token_failure_is_a_runtime_error_without_details(self):
        rg = azure.ResourceGraph("r", credential=FakeCredential(fail=True), post=pages([])[0])
        with pytest.raises(RuntimeError, match="read-only identity: ValueError"):
            rg("q", ["s"])

    def test_http_error_never_echoes_the_token(self, monkeypatch):
        def refuse(request, timeout):
            assert request.get_header("Authorization") == "Bearer secret-token"
            raise urllib.error.HTTPError(request.full_url, 403, "Forbidden", {},
                                         io.BytesIO(b'{"error": {"message": "AuthorizationFailed"}}'))

        monkeypatch.setattr(azure.urllib.request, "urlopen", refuse)
        with pytest.raises(RuntimeError) as e:
            azure.ResourceGraph("r", credential=FakeCredential())("q", ["s"])
        assert str(e.value) == "Resource Graph returned 403: AuthorizationFailed"

    def test_unreachable(self, monkeypatch):
        def down(request, timeout):
            raise urllib.error.URLError("timed out")

        monkeypatch.setattr(azure.urllib.request, "urlopen", down)
        with pytest.raises(RuntimeError, match="unreachable"):
            azure.ResourceGraph("r", credential=FakeCredential())("q", ["s"])


class TestReader:
    def test_none_locally(self, monkeypatch):
        monkeypatch.delenv("PIKE_MCP_READER_CLIENT_ID", raising=False)
        assert azure.reader() is None

    def test_hosted_uses_that_managed_identity_only(self, monkeypatch):
        from azure.identity import DefaultAzureCredential, ManagedIdentityCredential

        monkeypatch.setenv("PIKE_MCP_READER_CLIENT_ID", "55555555-5555-5555-5555-555555555555")
        azure._reader.cache_clear()
        r = azure.reader()
        assert r.client_id == "55555555-5555-5555-5555-555555555555"
        assert isinstance(r.credential, ManagedIdentityCredential)
        assert not isinstance(r.credential, DefaultAzureCredential)
        azure._reader.cache_clear()


class FakeReader:
    """The hosted reader, reading only some subscriptions."""

    def __init__(self, readable, rows=()):
        self.ok, self.rows, self.queries = {s.lower() for s in readable}, list(rows), []

    def readable(self, subs):
        return {s.lower() for s in subs if s.lower() in self.ok}

    def __call__(self, query, subscriptions):
        self.queries.append((query, subscriptions))
        assert all(s.lower() in self.ok for s in subscriptions), "queried a subscription it can't read"
        return [] if query.startswith("resourcecontainers") else self.rows


@pytest.fixture
def hosted(monkeypatch):
    def use(reader):
        monkeypatch.setattr(azure, "reader", lambda: reader)
        monkeypatch.setattr(rules.shutil, "which", lambda _: None)  # no az in the image
        return reader
    return use


class TestDescribeDomainHosted:
    def test_reads_only_what_the_identity_can_and_says_so(self, hosted):
        reader = hosted(FakeReader([NONPROD_SUB]))
        v = rules.live_view("field-services")
        assert v["available"] is True and v["subscriptions"] == [NONPROD_SUB]
        assert v["unreadableSubscriptions"] and NONPROD_SUB not in v["unreadableSubscriptions"]
        assert "read-only identity" in v["note"] and "D3" in v["note"]
        assert all(q[1] == [NONPROD_SUB] for q in reader.queries)
        # Units in subscriptions it can't read aren't reported as missing.
        readable_units = [u for u, _ in rules._domain_units("field-services")
                          if u.get("subscriptionId") == NONPROD_SUB and u.get("resourceGroup")]
        assert len(v["unitsNotFoundInAzure"]) == len({u["resourceGroup"].lower() for u in readable_units})

    def test_a_domain_it_cannot_read_is_unavailable(self, hosted):
        hosted(FakeReader([]))
        v = rules.live_view("field-services")
        assert v["available"] is False and "Field Services and MDM" in v["reason"]

    def test_no_az_needed_when_hosted(self, hosted):
        hosted(FakeReader([NONPROD_SUB]))
        assert rules._live_unavailable() is None

    def test_local_behaviour_is_unchanged(self, monkeypatch):
        monkeypatch.setattr(azure, "reader", lambda: None)
        assert rules._readable(["a", "b"]) == (["a", "b"], [], None)


class TestWhatsRunningHosted:
    def test_declared_apps_in_unread_subscriptions_are_not_missing(self, hosted):
        hosted(FakeReader([NONPROD_SUB]))
        r = rules.whats_running("field-services")
        assert r["available"] is True and r["subscriptions"] == [NONPROD_SUB]
        assert r["unreadableSubscriptions"]
        assert all(x["subscriptionId"].lower() == NONPROD_SUB for x in r["declaredNotLive"])
        assert r["summary"]["declaredNotLive"] == len(r["declaredNotLive"])

    def test_nothing_readable(self, hosted):
        hosted(FakeReader([]))
        r = rules.whats_running("field-services")
        assert r["available"] is False and r["unreadableSubscriptions"]

    def test_query_is_still_the_export_allowlist(self, hosted):
        reader = hosted(FakeReader([NONPROD_SUB]))
        rules.whats_running("field-services")
        assert reader.queries[-1][0] == live.QUERY
