#!/usr/bin/env python3
"""Apply ci/pim/*.json access files: PIM eligibility for groups, and each
role's activation policy, on Azure scopes.

Why a reconciler and not Bicep (confirmed live 2026-11-20, MDM Non-Prod):
Azure rejects a second PUT of an existing roleEligibilityScheduleRequests
name, even after its scope is deleted, so an eligibility in a unit breaks
every redeploy after the first; and roleManagementPolicies can't be
deployed ("Not implemented"; Bicep types mark it existing-only). This reads
live state first and only sends what's missing.

Additive by design (drift is codified, never reverted): a live eligibility
that isn't in a file is reported as drift and left alone. Nothing here ever
removes an eligibility.

Usage:
  reconcile.py plan  [files...]   read-only; prints what apply would do
  reconcile.py apply [files...]   makes the changes (run as id-iac-pim)
  reconcile.py validate [files...]  checks the files, no Azure calls
With no files, every ci/pim/*.json is used.
"""
from __future__ import annotations

import argparse
import datetime
import json
import pathlib
import re
import subprocess
import sys
import uuid

API = "2020-10-01"
GUID = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$")
DURATION = re.compile(r"^PT([1-9]|1[0-9]|2[0-4])H$")
SCOPE = re.compile(r"^/subscriptions/[0-9a-f-]{36}(/resourceGroups/[A-Za-z0-9._()-]+)?$")
HERE = pathlib.Path(__file__).resolve().parent

FILE_KEYS = {"$comment", "scope", "scopeName", "approvers", "roles"}
APPROVER_KEYS = {"objectId", "displayName"}
ROLE_KEYS = {"role", "roleDefinitionGuid", "eligibleGroups", "activation"}
GROUP_KEYS = {"objectId", "displayName"}
ACTIVATION_KEYS = {"maximumDuration", "requireJustification", "requireMfa", "requireApproval"}


class Invalid(Exception):
    pass


def _keys(obj, allowed, where):
    if not isinstance(obj, dict):
        raise Invalid(f"{where}: must be an object")
    extra = set(obj) - allowed
    if extra:
        raise Invalid(f"{where}: unknown keys {sorted(extra)}")


def _guid(value, where):
    if not isinstance(value, str) or not GUID.match(value):
        raise Invalid(f"{where}: must be a lowercase GUID")


def validate(doc: dict, name: str) -> None:
    _keys(doc, FILE_KEYS, name)
    if not isinstance(doc.get("scope"), str) or not SCOPE.match(doc["scope"]):
        raise Invalid(f"{name}: scope must be /subscriptions/<id> or /subscriptions/<id>/resourceGroups/<name>")
    if not isinstance(doc.get("scopeName"), str) or not doc["scopeName"]:
        raise Invalid(f"{name}: scopeName is required (the subscription or RG display name)")
    approvers = doc.get("approvers", [])
    if not isinstance(approvers, list):
        raise Invalid(f"{name}: approvers must be a list")
    for i, a in enumerate(approvers):
        _keys(a, APPROVER_KEYS, f"{name}: approvers[{i}]")
        _guid(a.get("objectId"), f"{name}: approvers[{i}].objectId")
    roles = doc.get("roles")
    if not isinstance(roles, list) or not roles:
        raise Invalid(f"{name}: roles must be a non-empty list")
    seen = set()
    for i, r in enumerate(roles):
        where = f"{name}: roles[{i}]"
        _keys(r, ROLE_KEYS, where)
        _guid(r.get("roleDefinitionGuid"), f"{where}.roleDefinitionGuid")
        if r["roleDefinitionGuid"] in seen:
            raise Invalid(f"{where}: role listed twice")
        seen.add(r["roleDefinitionGuid"])
        if not isinstance(r.get("role"), str) or not r["role"]:
            raise Invalid(f"{where}.role: the role's display name is required")
        groups = r.get("eligibleGroups")
        if not isinstance(groups, list) or not groups:
            raise Invalid(f"{where}.eligibleGroups must be a non-empty list")
        for j, g in enumerate(groups):
            _keys(g, GROUP_KEYS, f"{where}.eligibleGroups[{j}]")
            _guid(g.get("objectId"), f"{where}.eligibleGroups[{j}].objectId")
            if not g.get("displayName"):
                raise Invalid(f"{where}.eligibleGroups[{j}].displayName is required")
        act = r.get("activation")
        _keys(act, ACTIVATION_KEYS, f"{where}.activation")
        if not isinstance(act.get("maximumDuration"), str) or not DURATION.match(act["maximumDuration"]):
            raise Invalid(f"{where}.activation.maximumDuration must be PT1H..PT24H")
        for k in ("requireJustification", "requireMfa", "requireApproval"):
            if not isinstance(act.get(k), bool):
                raise Invalid(f"{where}.activation.{k} must be true or false")
        if act["requireApproval"] and not approvers:
            raise Invalid(f"{where}: requireApproval needs at least one approver")


class Az:
    """Thin wrapper over `az rest`, so tests can swap it out."""

    def call(self, method: str, url: str, body: dict | None = None) -> dict:
        cmd = ["az", "rest", "--method", method, "--url", url]
        if body is not None:
            cmd += ["--body", json.dumps(body), "--headers", "Content-Type=application/json"]
        out = subprocess.run(cmd, capture_output=True, text=True)
        if out.returncode != 0:
            raise RuntimeError(f"{method} {url} failed: {out.stderr.strip()}")
        return json.loads(out.stdout) if out.stdout.strip() else {}


def _url(scope: str, path: str, query: str = "") -> str:
    q = f"api-version={API}" + (f"&{query}" if query else "")
    return f"https://management.azure.com{scope}/providers/Microsoft.Authorization/{path}?{q}"


def _sub_scope(scope: str) -> str:
    return "/".join(scope.split("/")[:3])


def _rule(rules: list, rule_id: str) -> dict:
    for r in rules:
        if r.get("id") == rule_id:
            return r
    raise RuntimeError(f"live policy has no {rule_id} rule")


def desired_rule_changes(live_rules: list, act: dict, approvers: list) -> list[dict]:
    """Full rule objects (live rule + desired fields) for every rule that differs."""
    changes = []

    elig = dict(_rule(live_rules, "Expiration_Admin_Eligibility"))
    if elig.get("isExpirationRequired") is not False:
        elig["isExpirationRequired"] = False  # permanent eligibility; membership is reviewed instead
        changes.append(elig)

    exp = dict(_rule(live_rules, "Expiration_EndUser_Assignment"))
    if exp.get("isExpirationRequired") is not True or exp.get("maximumDuration") != act["maximumDuration"]:
        exp["isExpirationRequired"] = True
        exp["maximumDuration"] = act["maximumDuration"]
        changes.append(exp)

    want = []
    if act["requireJustification"]:
        want.append("Justification")
    if act["requireMfa"]:
        want.append("MultiFactorAuthentication")
    en = dict(_rule(live_rules, "Enablement_EndUser_Assignment"))
    if sorted(en.get("enabledRules") or []) != sorted(want):
        en["enabledRules"] = want
        changes.append(en)

    ap = dict(_rule(live_rules, "Approval_EndUser_Assignment"))
    setting = dict(ap.get("setting") or {})
    live_ids = sorted(
        p.get("id") for st in (setting.get("approvalStages") or []) for p in (st.get("primaryApprovers") or [])
    )
    want_ids = sorted(a["objectId"] for a in approvers) if act["requireApproval"] else []
    if bool(setting.get("isApprovalRequired")) != act["requireApproval"] or (act["requireApproval"] and live_ids != want_ids):
        setting["isApprovalRequired"] = act["requireApproval"]
        setting["isApprovalRequiredForExtension"] = False
        setting["isRequestorJustificationRequired"] = act["requireJustification"]
        setting["approvalMode"] = "SingleStage"
        setting["approvalStages"] = [
            {
                "approvalStageTimeOutInDays": 1,
                "isApproverJustificationRequired": True,
                "escalationTimeInMinutes": 0,
                "isEscalationEnabled": False,
                "primaryApprovers": [
                    {"id": a["objectId"], "userType": "User", "description": a.get("displayName", ""), "isBackup": False}
                    for a in (approvers if act["requireApproval"] else [])
                ],
            }
        ]
        ap["setting"] = setting
        changes.append(ap)
    return changes


def plan_file(az: Az, doc: dict, name: str) -> list[dict]:
    """Actions for one file. Each: {kind, role, detail, ...payload}."""
    scope = doc["scope"]
    actions: list[dict] = []
    live = az.call("GET", _url(scope, "roleEligibilitySchedules", "$filter=atScope()")).get("value", [])
    direct = [
        s["properties"] for s in live
        if s.get("properties", {}).get("scope", "").lower() == scope.lower()
        and s["properties"].get("memberType", "Direct") == "Direct"
    ]
    for r in doc["roles"]:
        guid = r["roleDefinitionGuid"]
        policy = az.call("GET", _url(scope, f"roleManagementPolicies/{guid}"))
        rules = policy.get("properties", {}).get("rules", [])
        for rule in desired_rule_changes(rules, r["activation"], doc.get("approvers", [])):
            actions.append({"kind": "policy", "role": r["role"], "guid": guid, "rule": rule,
                            "detail": f"update {rule['id']}"})
        on_role = {p["principalId"] for p in direct if p.get("roleDefinitionId", "").lower().endswith(guid)}
        wanted = {g["objectId"]: g["displayName"] for g in r["eligibleGroups"]}
        for oid, dn in wanted.items():
            if oid not in on_role:
                actions.append({"kind": "eligible", "role": r["role"], "guid": guid, "principalId": oid,
                                "detail": f"make '{dn}' eligible"})
        for oid in sorted(on_role - set(wanted)):
            actions.append({"kind": "drift", "role": r["role"], "guid": guid, "principalId": oid,
                            "detail": f"live eligibility for {oid} is not in {name}: codify it or remove it by hand"})
    # Policy first: eligibility without expiry fails until the policy allows it.
    order = {"policy": 0, "eligible": 1, "drift": 2}
    return sorted(actions, key=lambda a: order[a["kind"]])


def apply_actions(az: Az, doc: dict, name: str, actions: list[dict], commit: str) -> None:
    scope = doc["scope"]
    rules_by_role: dict[str, list] = {}
    for a in actions:
        if a["kind"] == "policy":
            rules_by_role.setdefault(a["guid"], []).append(a["rule"])
    for guid, rules in rules_by_role.items():
        az.call("PATCH", _url(scope, f"roleManagementPolicies/{guid}"), {"properties": {"rules": rules}})
    for a in actions:
        if a["kind"] != "eligible":
            continue
        role_def = f"{_sub_scope(scope)}/providers/Microsoft.Authorization/roleDefinitions/{a['guid']}"
        body = {
            "properties": {
                "principalId": a["principalId"],
                "roleDefinitionId": role_def,
                "requestType": "AdminAssign",
                "justification": f"pike-platform ci/pim/{name} @ {commit}",
                "scheduleInfo": {
                    "startDateTime": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
                    "expiration": {"type": "NoExpiration"},
                },
            }
        }
        az.call("PUT", _url(scope, f"roleEligibilityScheduleRequests/{uuid.uuid4()}"), body)


def load(paths: list[str]) -> list[tuple[str, dict]]:
    files = [pathlib.Path(p) for p in paths] or sorted(HERE.glob("*.json"))
    out = []
    for f in files:
        doc = json.loads(f.read_text())
        validate(doc, f.name)
        out.append((f.name, doc))
    scopes = [d["scope"].lower() for _, d in out]
    if len(scopes) != len(set(scopes)):
        raise Invalid("two access files share a scope")
    return out


def main(argv: list[str] | None = None, az: Az | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("mode", choices=["validate", "plan", "apply"])
    ap.add_argument("files", nargs="*")
    ap.add_argument("--commit", default="local")
    args = ap.parse_args(argv)
    try:
        docs = load(args.files)
    except (Invalid, json.JSONDecodeError) as e:
        print(f"invalid: {e}", file=sys.stderr)
        return 2
    if args.mode == "validate":
        print(f"{len(docs)} access file(s) valid")
        return 0
    az = az or Az()
    total = 0
    for name, doc in docs:
        actions = plan_file(az, doc, name)
        print(f"## {name} ({doc['scopeName']})")
        if not actions:
            print("- no changes")
        for a in actions:
            print(f"- [{a['kind']}] {a['role']}: {a['detail']}")
        total += sum(1 for a in actions if a["kind"] != "drift")
        if args.mode == "apply":
            apply_actions(az, doc, name, actions, args.commit)
    print(f"\n{total} change(s) {'applied' if args.mode == 'apply' else 'planned'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
