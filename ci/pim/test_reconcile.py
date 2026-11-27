"""Tests for ci/pim/reconcile.py. Run: python3 -m unittest ci/pim/test_reconcile.py"""
import copy
import json
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import reconcile  # noqa: E402

SUB = "/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283"
CONTRIB = "b24988ac-6180-42a0-ab88-20f7382dd24c"
GROUP = "11111111-1111-1111-1111-111111111111"
JOEL = "22222222-2222-2222-2222-222222222222"


def doc(**over):
    d = {
        "scope": SUB,
        "scopeName": "Field Services - Prod",
        "approvers": [{"objectId": JOEL, "displayName": "Joel"}],
        "roles": [{
            "role": "Contributor",
            "roleDefinitionGuid": CONTRIB,
            "eligibleGroups": [{"objectId": GROUP, "displayName": "Azure - Field Services Prod Contributor"}],
            "activation": {"maximumDuration": "PT8H", "requireJustification": True, "requireMfa": True, "requireApproval": True},
        }],
    }
    d.update(over)
    return d


def live_policy(compliant=False):
    t = lambda caller, level: {"caller": caller, "operations": ["All"], "level": level}
    rules = [
        {"id": "Expiration_Admin_Eligibility", "ruleType": "RoleManagementPolicyExpirationRule",
         "isExpirationRequired": not compliant, "maximumDuration": "P365D", "target": t("Admin", "Eligibility")},
        {"id": "Expiration_EndUser_Assignment", "ruleType": "RoleManagementPolicyExpirationRule",
         "isExpirationRequired": True, "maximumDuration": "PT8H", "target": t("EndUser", "Assignment")},
        {"id": "Enablement_EndUser_Assignment", "ruleType": "RoleManagementPolicyEnablementRule",
         "enabledRules": ["MultiFactorAuthentication", "Justification"] if compliant else ["Justification"],
         "target": t("EndUser", "Assignment")},
        {"id": "Approval_EndUser_Assignment", "ruleType": "RoleManagementPolicyApprovalRule",
         "setting": {"isApprovalRequired": compliant, "approvalStages": [
             {"primaryApprovers": [{"id": JOEL}] if compliant else []}]},
         "target": t("EndUser", "Assignment")},
    ]
    return {"properties": {"rules": rules}}


def schedule(principal, scope=SUB, member="Direct", role=CONTRIB):
    return {"properties": {"principalId": principal, "scope": scope, "memberType": member,
                           "roleDefinitionId": f"{scope}/providers/Microsoft.Authorization/roleDefinitions/{role}"}}


class FakeAz:
    def __init__(self, schedules=(), policy=None):
        self.schedules = list(schedules)
        self.policy = policy or live_policy()
        self.calls = []

    def call(self, method, url, body=None):
        self.calls.append((method, url, copy.deepcopy(body)))
        if method == "GET" and "roleEligibilitySchedules" in url:
            return {"value": self.schedules}
        if method == "GET" and "roleManagementPolicies" in url:
            return self.policy
        return {}


class Validate(unittest.TestCase):
    def ok(self, d):
        reconcile.validate(d, "t.json")

    def bad(self, d, match):
        with self.assertRaisesRegex(reconcile.Invalid, match):
            reconcile.validate(d, "t.json")

    def test_good_file(self):
        self.ok(doc())

    def test_unknown_keys_rejected(self):
        self.bad(doc(extra=1), "unknown keys")
        d = doc(); d["roles"][0]["eligibleGroups"][0]["type"] = "User"
        self.bad(d, "unknown keys")

    def test_bad_scope_and_guids(self):
        self.bad(doc(scope="/providers/Microsoft.Management/managementGroups/x"), "scope must be")
        d = doc(); d["roles"][0]["roleDefinitionGuid"] = "Contributor"
        self.bad(d, "GUID")

    def test_approval_needs_an_approver(self):
        self.bad(doc(approvers=[]), "needs at least one approver")

    def test_activation_limits(self):
        d = doc(); d["roles"][0]["activation"]["maximumDuration"] = "P1D"
        self.bad(d, "PT1H..PT24H")

    def test_committed_files_are_valid(self):
        for f in sorted(pathlib.Path(reconcile.HERE).glob("*.json")):
            reconcile.validate(json.loads(f.read_text()), f.name)


class Plan(unittest.TestCase):
    def test_noncompliant_policy_and_missing_group(self):
        az = FakeAz()
        actions = reconcile.plan_file(az, doc(), "t.json")
        kinds = [a["kind"] for a in actions]
        self.assertEqual(kinds.count("policy"), 3)  # eligibility expiry, MFA, approval; duration already PT8H
        self.assertIn("eligible", kinds)
        self.assertLess(kinds.index("policy"), kinds.index("eligible"))
        self.assertTrue(all(m == "GET" for m, _, _ in az.calls), "plan must be read-only")

    def test_already_compliant_means_no_changes(self):
        az = FakeAz(schedules=[schedule(GROUP)], policy=live_policy(compliant=True))
        self.assertEqual(reconcile.plan_file(az, doc(), "t.json"), [])

    def test_inherited_or_other_scope_eligibility_does_not_count(self):
        az = FakeAz(schedules=[schedule(GROUP, member="Inherited"), schedule(GROUP, scope=SUB + "/resourceGroups/x")],
                    policy=live_policy(compliant=True))
        kinds = [a["kind"] for a in reconcile.plan_file(az, doc(), "t.json")]
        self.assertEqual(kinds, ["eligible"])

    def test_unlisted_live_eligibility_is_drift_not_removal(self):
        other = "33333333-3333-3333-3333-333333333333"
        az = FakeAz(schedules=[schedule(GROUP), schedule(other)], policy=live_policy(compliant=True))
        actions = reconcile.plan_file(az, doc(), "t.json")
        self.assertEqual([a["kind"] for a in actions], ["drift"])
        self.assertEqual(actions[0]["principalId"], other)


class Apply(unittest.TestCase):
    def test_patches_policy_then_creates_eligibility_and_never_removes(self):
        other = "33333333-3333-3333-3333-333333333333"
        az = FakeAz(schedules=[schedule(other)])
        d = doc()
        reconcile.apply_actions(az, d, "t.json", reconcile.plan_file(az, d, "t.json"), "abc123")
        writes = [(m, u, b) for m, u, b in az.calls if m != "GET"]
        self.assertEqual([m for m, _, _ in writes], ["PATCH", "PUT"])
        patch = writes[0][2]["properties"]["rules"]
        ids = {r["id"] for r in patch}
        self.assertEqual(ids, {"Expiration_Admin_Eligibility", "Enablement_EndUser_Assignment", "Approval_EndUser_Assignment"})
        elig = next(r for r in patch if r["id"] == "Expiration_Admin_Eligibility")
        self.assertIs(elig["isExpirationRequired"], False)
        appr = next(r for r in patch if r["id"] == "Approval_EndUser_Assignment")
        self.assertEqual([p["id"] for p in appr["setting"]["approvalStages"][0]["primaryApprovers"]], [JOEL])
        self.assertTrue(all("target" in r and "ruleType" in r for r in patch), "rules keep live target/ruleType")
        put = writes[1][2]["properties"]
        self.assertEqual(put["principalId"], GROUP)
        self.assertEqual(put["requestType"], "AdminAssign")
        self.assertEqual(put["scheduleInfo"]["expiration"], {"type": "NoExpiration"})
        self.assertEqual(put["roleDefinitionId"], f"{SUB}/providers/Microsoft.Authorization/roleDefinitions/{CONTRIB}")
        self.assertIn("abc123", put["justification"])
        for m, _, b in writes:
            self.assertNotEqual(m, "DELETE")
            if b and "requestType" in b.get("properties", {}):
                self.assertEqual(b["properties"]["requestType"], "AdminAssign")

    def test_rg_scope_uses_subscription_role_definition(self):
        az = FakeAz(policy=live_policy(compliant=True))
        d = doc(scope=SUB + "/resourceGroups/rg-x", scopeName="rg-x")
        reconcile.apply_actions(az, d, "t.json", reconcile.plan_file(az, d, "t.json"), "c")
        put = next(b for m, _, b in az.calls if m == "PUT")["properties"]
        self.assertEqual(put["roleDefinitionId"], f"{SUB}/providers/Microsoft.Authorization/roleDefinitions/{CONTRIB}")


class Cli(unittest.TestCase):
    def test_invalid_file_exits_2(self, ):
        tmp = pathlib.Path(self.id().replace(".", "_") + ".json")
        tmp.write_text(json.dumps(doc(approvers=[])))
        try:
            self.assertEqual(reconcile.main(["validate", str(tmp)]), 2)
        finally:
            tmp.unlink()


if __name__ == "__main__":
    unittest.main()
