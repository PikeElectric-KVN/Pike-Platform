"""Behaviour tests for the request engine (ADR-0012, implementation plan F2),
at its interface: Engine.validate / render / generate / check / resolve.

Throwaway repo roots get the real request schema and domain topology, so a
schema or topology change that breaks requests fails here. The equivalence
tests compare against the real hand-written units in workloads/. The CLI
contract (flags, report shape, exit codes) stays covered by
ci/units/generate-from-request.tests.ps1, which must pass unchanged."""

import json
import shutil
from pathlib import Path

import pytest

from pike_request_engine import GRANT_INSTANCES, GRANTED, MARKER, Engine, LookupFailed, NotRenderable, components

REPO = Path(__file__).resolve().parents[2]
FIXTURES = REPO / "ci/units/fixtures/requests/field-services"
COMPONENT_FIXTURES = REPO / "ci/units/fixtures/requests/components/field-services"
NONPROD = "workloads/field-services/nonprod"


@pytest.fixture
def root(tmp_path):
    (tmp_path / "workload-requests/field-services").mkdir(parents=True)
    (tmp_path / "workloads").mkdir()
    shutil.copytree(REPO / "domains", tmp_path / "domains")
    shutil.copy(REPO / "workload-requests/request.schema.json", tmp_path / "workload-requests/")
    return tmp_path


def write_request(root, name="crewboard", **changes):
    req = json.loads((FIXTURES / "pdf-extractor.json").read_text())
    req.update(workload=name, githubRepo=name)
    for k, v in changes.items():
        if v is None:
            req.pop(k, None)
        else:
            req[k] = v
    path = root / "workload-requests/field-services" / f"{name}.json"
    path.write_text(json.dumps(req, indent=2))
    return path


def params(text):
    """param/using lines without comments: what Bicep sees."""
    return [l.split(" //")[0].rstrip() for l in text.splitlines() if l.startswith(("param ", "using "))]


class TestEquivalence:
    @pytest.mark.parametrize("app", ["pdf-extractor", "ops-request-assistant"])
    def test_renders_the_hand_written_units(self, app):
        # The fixture's folder name (field-services) is its domain, as in workload-requests/.
        units = {u.path: u for u in Engine(REPO).render(FIXTURES / f"{app}.json")}
        assert sorted(units) == [f"{NONPROD}/rg-{app}-{e}" for e in ("dev", "qa", "uat")]
        for path, unit in units.items():
            live = REPO / path
            assert json.loads(unit.files["unit.json"]) == json.loads((live / "unit.json").read_text()), path
            rendered, written = params(unit.files["main.bicepparam"]), params((live / "main.bicepparam").read_text())
            # Some units wrap app-platform-stack in their own main.bicep beside a
            # resource a request doesn't render: ops-request-assistant's adopted
            # Postgres server (D4, 2026-11-10), pdf-extractor's non-prod session
            # share (#349 SS-5). Same params and module, plus that resource's own.
            if written[0] == "using './main.bicep'":
                assert "module stack '../../../../modules/app-platform-stack/main.bicep'" in (live / "main.bicep").read_text(), path
                rendered = rendered[1:]
                extra = ("param adoptedServerAdminLogin ", "param sessionShareSubnetId ")
                written = [l for l in written[1:] if not l.startswith(extra)]
            assert rendered == written, path

    def test_fixtures_validate(self):
        engine = Engine(REPO)
        for request in FIXTURES.glob("*.json"):
            assert engine.validate(request) == [], request.name


class TestValidation:
    @pytest.mark.parametrize("changes, expected", [
        ({"environments": ["dev", "stg"]}, 'environment "stg" is not set up for field-services'),
        ({"environments": []}, "request.environments: must list at least one entry"),
        ({"environments": ["dev", "dev"]}, "request.environments: has duplicate entries"),
        ({"costCenter": "1234"}, "request.costCenter: '1234' does not match"),
        ({"owner": "Field_Services"}, "request.owner: 'Field_Services' does not match"),
        ({"skuName": "P1v3"}, "request: unknown property 'skuName'"),
        ({"applicationName": None}, "request: missing required property 'applicationName'"),
        ({"applicationName": ""}, "request.applicationName:"),
        ({"githubRepoId": None}, "githubRepoId is missing; run generate-from-request.sh --resolve"),
        ({"secretsOfficers": [{"name": "X"}]}, 'secretsOfficers "X" has no objectId'),
        ({"secretsOfficers": [{"name": "X", "objectId": "nope"}]}, "request.secretsOfficers[0].objectId: 'nope' does not match"),
        ({"secretsOfficers": [
            {"name": "G", "objectId": "11111111-2222-3333-4444-555555555555"},
            {"name": "u@pike.com", "type": "User", "objectId": "11111111-2222-3333-4444-555555555556"},
        ]}, "secretsOfficers must all be the same type"),
    ])
    def test_refuses(self, root, changes, expected):
        problems = Engine(root).validate(write_request(root, **changes))
        assert any(expected in p for p in problems), problems

    def test_workload_must_match_file_name(self, root):
        path = write_request(root)
        req = json.loads(path.read_text())
        req["workload"] = "other"
        path.write_text(json.dumps(req))
        assert any('must match the file name "crewboard.json"' in p for p in Engine(root).validate(path))

    def test_domain_without_topology_is_cloud_team_setup(self, root):
        path = write_request(root)
        (root / "domains/field-services.json").unlink()
        assert any("cloud-team setup" in p for p in Engine(root).validate(path))

    def test_topology_is_validated_with_refs(self, root):
        dom = root / "domains/field-services.json"
        topology = json.loads(dom.read_text())
        topology["tiers"]["dev"]["stage"] = "staging"
        dom.write_text(json.dumps(topology))
        problems = Engine(root).validate(write_request(root))
        assert any(p.startswith("domains/field-services.json.tiers.dev.stage:") for p in problems), problems

    def test_unreadable_request(self, root):
        path = root / "workload-requests/field-services/crewboard.json"
        path.write_text("{not json")
        assert any("can't be read as JSON" in p for p in Engine(root).validate(path))


class TestRender:
    def test_user_officers_set_the_principal_type(self, root):
        path = write_request(root, environments=["dev"], secretsOfficers=[
            {"name": "u@pike.com", "type": "User", "objectId": "11111111-2222-3333-4444-555555555555"}])
        text = Engine(root).render(path)[0].files["main.bicepparam"]
        assert "param officerPrincipalType = 'User'" in text

    def test_quotes_are_escaped_for_bicep(self, root):
        path = write_request(root, environments=["dev"], applicationName="Crew's Board")
        assert "param applicationName = 'Crew\\'s Board'" in Engine(root).render(path)[0].files["main.bicepparam"]

    def test_header_names_the_request(self, root):
        unit = Engine(root).render(write_request(root, environments=["dev"]))[0]
        first, second = unit.files["main.bicepparam"].splitlines()[:2]
        assert first == f"{MARKER} from"
        assert second == "// workload-requests/field-services/crewboard.json."


class TestGenerateAndCheck:
    def test_generate_then_check_passes(self, root):
        write_request(root, environments=["dev", "qa"])
        engine = Engine(root)
        report = engine.generate(engine.requests())
        assert report.ok and len(report.units) == 2
        assert engine.check().ok

    def test_invalid_request_writes_nothing(self, root):
        engine = Engine(root)
        report = engine.generate([write_request(root, costCenter="1234")])
        assert not report.ok
        assert not (root / "workloads/field-services").exists()

    def test_never_overwrites_a_hand_written_unit(self, root):
        unit = root / NONPROD / "rg-crewboard-dev"
        unit.mkdir(parents=True)
        (unit / "main.bicepparam").write_text("using 'hand-written.bicep'\n")
        report = Engine(root).generate([write_request(root, environments=["dev"])])
        assert any("hand-written unit" in p for p in report.problems)
        assert (unit / "main.bicepparam").read_text() == "using 'hand-written.bicep'\n"

    def test_out_dir_leaves_the_checkout_alone(self, root, tmp_path_factory):
        out = tmp_path_factory.mktemp("out")
        Engine(root).generate([write_request(root, environments=["dev"])], out)
        assert (out / NONPROD / "rg-crewboard-dev/unit.json").is_file()
        assert not (root / "workloads/field-services").exists()

    @pytest.fixture
    def generated(self, root):
        path = write_request(root, environments=["dev", "qa"])
        engine = Engine(root)
        assert engine.generate([path]).ok
        return engine, path

    def test_check_finds_a_hand_edit(self, root, generated):
        engine, _ = generated
        with open(root / NONPROD / "rg-crewboard-dev/main.bicepparam", "a") as f:
            f.write("param owner = 'someone-else'\n")
        assert any("stale or hand-edited" in p for p in engine.check().problems)

    def test_check_finds_a_stale_unit(self, root, generated):
        _, path = generated
        req = json.loads(path.read_text())
        req["costCenter"] = "CC-OTHER"
        path.write_text(json.dumps(req))
        problems = Engine(root).check().problems
        assert any("rg-crewboard-dev/main.bicepparam doesn't match" in p for p in problems)

    def test_check_finds_an_orphaned_unit(self, root, generated):
        _, path = generated
        req = json.loads(path.read_text())
        req["environments"] = ["dev"]
        path.write_text(json.dumps(req))
        assert any("rg-crewboard-qa is a generated unit with no request" in p for p in Engine(root).check().problems)

    def test_check_finds_a_missing_unit(self, root, generated):
        engine, _ = generated
        shutil.rmtree(root / NONPROD / "rg-crewboard-dev")
        assert any("unit.json is missing" in p for p in engine.check().problems)

    def test_the_real_repo_checks_clean(self):
        assert Engine(REPO).check().problems == []


class TestOnboarding:
    """A new non-prod unit comes with what the pipeline needs to deploy it:
    its grant instance and its line in the granted list's generated block,
    rendered from the domain file, never from the request."""

    DEV = f"{GRANT_INSTANCES}/field-services-nonprod-rg-crewboard-dev.bicepparam"

    def test_each_non_prod_unit_carries_its_grant_instance(self, root):
        units = Engine(root).render(write_request(root, environments=["dev", "qa"]))
        assert [list(u.onboarding) for u in units] == [
            [self.DEV], [f"{GRANT_INSTANCES}/field-services-nonprod-rg-crewboard-qa.bicepparam"]]
        text = units[0].onboarding[self.DEV]
        assert text.startswith(MARKER)
        assert "param appResourceGroupName = 'rg-crewboard-dev'" in text
        dom = json.loads((root / "domains/field-services.json").read_text())
        for key, value in dom["onboarding"].items():
            if key == "networkJoinerRoleGuid":
                # Only a unit with a database joins a VNet (tests/test_database.py).
                assert "networkJoinerRoleGuid" not in text
                continue
            if key in ("deploymentRecordsRoleGuid", "blobContainersRoleGuid"):
                # Only a unit with storage reaches the account (tests/test_storage.py).
                assert value not in text
                continue
            if key == "developerRead":
                # Only a request with developers grants them read (tests/test_developers.py).
                assert "developer" not in text
                continue
            assert f"= '{value}'" in text
        assert f"grantor: '{dom['tiers']['dev']['onboarding']['environmentGrantorAssignmentName']}'" in text

    def test_the_request_cannot_choose_roles_principals_or_scopes(self, root):
        # Everything but the RG's name and tags comes from the domain file and the engine.
        a = Engine(root).render(write_request(root, environments=["dev"]))[0].onboarding[self.DEV]
        b = Engine(root).render(write_request(root, name="other", environments=["dev"], owner="other-team",
                                              costCenter="CC-OTHER", applicationName="Other"))[0].onboarding
        b = next(iter(b.values()))
        def strip(t):
            grants = t.split("param appResourceGroupTags")[0] + t.split("param appGrantableRoleIds")[1]
            return [l for l in grants.replace("crewboard", "X").replace("other", "X").splitlines() if not l.startswith("//")]
        assert strip(a) == strip(b)

    def test_creates_the_resource_group_with_the_stack_s_mandatory_tags(self, root):
        text = Engine(root).render(write_request(root, environments=["qa"], owner="crew-team"))[0].onboarding
        text = next(iter(text.values()))
        assert "param createAppResourceGroup = true" in text
        assert "param appResourceGroupLocation = 'eastus2'" in text
        tags = text.split("param appResourceGroupTags = {")[1].split("}")[0]
        assert [l.split(":")[0].strip() for l in tags.strip().splitlines()] == [
            "CostCenter", "Environment", "Owner", "Application", "ManagedBy"]
        assert "Environment: 'qa'" in tags and "Owner: 'crew-team'" in tags
        # The same keys as the stack's own mandatoryTags.
        stack = (REPO / "modules/app-platform-stack/main.bicep").read_text().split("var mandatoryTags = {")[1].split("}")[0]
        assert [l.split(":")[0].strip() for l in stack.strip().splitlines()] == [
            "CostCenter", "Environment", "Owner", "Application", "ManagedBy"]

    def test_never_allows_owner_uaa_rbac_admin_or_the_grantor_itself(self, root):
        text = Engine(root).render(write_request(root, environments=["dev"]))[0].onboarding[self.DEV]
        grantor = json.loads((root / "domains/field-services.json").read_text())["onboarding"]["grantorRoleGuid"]
        allowlists = text.split("param appGrantableRoleIds")[1]
        for forbidden in ("8e3af657-a8ff-443c-a75c-2fe8c4bcb635", "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9",
                          "f58310d9-a9f6-439a-9e8d-f62e7b41a168", grantor):
            assert forbidden not in allowlists

    def test_a_domain_without_onboarding_renders_none(self, root):
        dom = root / "domains/field-services.json"
        topology = json.loads(dom.read_text())
        del topology["onboarding"]
        dom.write_text(json.dumps(topology))
        engine = Engine(root)
        path = write_request(root, environments=["dev"])
        assert engine.render(path)[0].onboarding == {}
        assert engine.generate([path]).ok
        assert not (root / GRANTED).exists()
        assert engine.check().ok

    def test_a_prod_unit_has_no_grant_instance(self, root):
        dom = root / "domains/field-services.json"
        topology = json.loads(dom.read_text())
        topology["tiers"]["prod"] = {**topology["tiers"]["dev"], "stage": "prod"}
        del topology["tiers"]["prod"]["onboarding"]
        dom.write_text(json.dumps(topology))
        units = Engine(root).render(write_request(root, environments=["prod"]))
        assert units[0].onboarding == {}

    def test_a_non_prod_tier_without_its_onboarding_block_is_cloud_team_setup(self, root):
        dom = root / "domains/field-services.json"
        topology = json.loads(dom.read_text())
        del topology["tiers"]["qa"]["onboarding"]
        dom.write_text(json.dumps(topology))
        problems = Engine(root).validate(write_request(root, environments=["dev", "qa"]))
        assert any('tier "qa" has no onboarding block' in p for p in problems), problems

    def test_generate_writes_the_instance_and_the_granted_block_then_check_passes(self, root):
        engine = Engine(root)
        report = engine.generate([write_request(root, environments=["dev", "qa"])])
        assert report.ok and report.onboarding == [self.DEV, self.DEV.replace("-dev.", "-qa.")]
        assert (root / self.DEV).read_text().startswith(MARKER)
        lines = (root / GRANTED).read_text().splitlines()
        assert lines[1:] == [
            "# request-generated non-prod unit, granted by its rendered instance in",
            f"# {GRANT_INSTANCES}/.",
            "# Do not edit: change the request and regenerate.",
            "field-services-nonprod-rg-crewboard-dev",
            "field-services-nonprod-rg-crewboard-qa",
            "# END GENERATED",
        ]
        assert engine.check().ok

    def test_the_block_keeps_hand_granted_lines_and_lists_every_request(self, root):
        (root / GRANTED).parent.mkdir(parents=True)
        (root / GRANTED).write_text("# header\nfield-services-nonprod-rg-pdf-extractor-dev\n")
        engine = Engine(root)
        assert engine.generate([write_request(root, name="alpha", environments=["dev"])]).ok
        # Generating one request rewrites the whole block, keeping alpha's line.
        assert engine.generate([write_request(root, environments=["dev"])]).ok
        text = (root / GRANTED).read_text()
        assert text.startswith("# header\nfield-services-nonprod-rg-pdf-extractor-dev\n\n# BEGIN GENERATED")
        assert "field-services-nonprod-rg-alpha-dev\nfield-services-nonprod-rg-crewboard-dev\n# END GENERATED\n" in text
        assert engine.check().ok

    def test_never_overwrites_a_hand_written_grant_instance(self, root):
        instance = root / self.DEV
        instance.parent.mkdir(parents=True)
        instance.write_text("using '../main.bicep'\n")
        report = Engine(root).generate([write_request(root, environments=["dev"])])
        assert any("hand-written grant instance" in p for p in report.problems)
        assert instance.read_text() == "using '../main.bicep'\n"
        assert not (root / NONPROD / "rg-crewboard-dev").exists()

    @pytest.fixture
    def generated(self, root):
        path = write_request(root, environments=["dev", "qa"])
        engine = Engine(root)
        assert engine.generate([path]).ok
        return engine, path

    def test_check_finds_a_hand_edited_instance(self, root, generated):
        engine, _ = generated
        with open(root / self.DEV, "a") as f:
            f.write("param planPrincipalId = ''\n")
        assert any(f"{self.DEV} doesn't match its request" in p for p in engine.check().problems)

    def test_check_finds_a_missing_instance(self, root, generated):
        engine, _ = generated
        (root / self.DEV).unlink()
        assert any(f"{self.DEV} is missing" in p for p in engine.check().problems)

    def test_check_finds_a_hand_edited_granted_block(self, root, generated):
        engine, _ = generated
        text = (root / GRANTED).read_text()
        (root / GRANTED).write_text(text.replace("# END GENERATED", "field-services-nonprod-rg-x-dev\n# END GENERATED"))
        assert any("generated block doesn't match" in p for p in engine.check().problems)

    def test_check_finds_a_removed_granted_block(self, root, generated):
        engine, _ = generated
        (root / GRANTED).write_text("# hand-written only\n")
        assert any("has no generated block" in p for p in engine.check().problems)

    def test_check_finds_an_orphaned_instance(self, root, generated):
        _, path = generated
        req = json.loads(path.read_text())
        req["environments"] = ["dev"]
        path.write_text(json.dumps(req))
        problems = Engine(root).check().problems
        assert any("crewboard-qa.bicepparam is a generated grant instance with no request" in p for p in problems)

    def test_regenerating_after_removing_an_environment_drops_its_line(self, root, generated):
        _, path = generated
        req = json.loads(path.read_text())
        req["environments"] = ["dev"]
        path.write_text(json.dumps(req))
        engine = Engine(root)
        assert engine.generate(engine.requests()).ok
        assert "field-services-nonprod-rg-crewboard-qa" not in (root / GRANTED).read_text()


class TestComponents:
    """D-COMPONENTS: a request lists components; without the list it's one
    implicit component named after the workload, and renders as before."""

    def test_no_list_is_one_implicit_component(self):
        req = json.loads((FIXTURES / "pdf-extractor.json").read_text())
        assert components(req) == [{"name": "pdf-extractor", "archetype": None, "secrets": "read", "alerts": False}]

    def test_listing_the_implicit_component_renders_identically(self, root):
        engine = Engine(root)
        before = engine.render(write_request(root))
        after = engine.render(write_request(root, components=[{"name": "crewboard", "archetype": "worker"}]))
        assert [(u.path, u.files) for u in after] == [(u.path, u.files) for u in before]

    def test_fixtures_validate(self):
        engine = Engine(REPO)
        for request in COMPONENT_FIXTURES.glob("*.json"):
            assert engine.validate(request) == [], request.name

    def test_one_component_names_the_stack(self):
        units = Engine(REPO).render(COMPONENT_FIXTURES / "crew-portal.json")
        assert [u.path for u in units] == [f"{NONPROD}/rg-crew-portal-{e}" for e in ("dev", "qa")]
        lines = params(units[0].files["main.bicepparam"])
        assert "param appName = 'crew-portal-api'" in lines
        assert lines[-1] == "param identityWritesSecrets = true"
        assert json.loads(units[0].files["unit.json"])["resourceGroup"] == "rg-crew-portal-dev"

    def test_read_access_adds_no_param(self, root):
        path = write_request(root, environments=["dev"], components=[{"name": "crewboard-api", "archetype": "api-service", "secrets": "read"}])
        assert "identityWritesSecrets" not in Engine(root).render(path)[0].files["main.bicepparam"]

    def test_several_components_validate_but_do_not_render(self):
        engine = Engine(REPO)
        path = COMPONENT_FIXTURES / "crew-sync.json"
        assert [c["archetype"] for c in components(json.loads(path.read_text()))] == [
            "api-service", "worker", "container-apps-job", "static-frontend"]
        with pytest.raises(NotRenderable, match="4 components can't be rendered yet"):
            engine.render(path)

    def test_generate_reports_several_components_and_writes_nothing(self, root):
        sync = json.loads((COMPONENT_FIXTURES / "crew-sync.json").read_text())
        path = write_request(root, components=sync["components"])
        report = Engine(root).generate([path])
        assert not report.ok and report.units == []
        assert any("crewboard.json: request: 4 components can't be rendered yet" in p for p in report.problems)
        assert not (root / "workloads/field-services").exists()

    @pytest.mark.parametrize("comps, expected", [
        ([], "request.components: must list at least one entry"),
        ([{"name": "api"}], "request.components[0]: missing required property 'archetype'"),
        ([{"name": "api", "archetype": "function-app"}], "request.components[0].archetype: 'function-app' is not one of"),
        ([{"name": "Api", "archetype": "worker"}], "request.components[0].name: 'Api' does not match"),
        ([{"name": "api", "archetype": "worker", "secrets": "admin"}], "request.components[0].secrets: 'admin' is not one of"),
        ([{"name": "api", "archetype": "worker", "maxReplicas": 3}], "request.components[0]: unknown property 'maxReplicas'"),
        ([{"name": "api", "archetype": "worker"}, {"name": "api", "archetype": "api-service"}], 'component "api" is listed more than once'),
    ])
    def test_refuses(self, root, comps, expected):
        problems = Engine(root).validate(write_request(root, components=comps))
        assert any(expected in p for p in problems), problems

    def test_archetypes_match_the_mcp_catalog(self):
        schema = json.loads((REPO / "workload-requests/request.schema.json").read_text())
        catalog = json.loads((REPO / "platform-mcp/pike_platform_mcp/capabilities.json").read_text())
        archetypes = schema["properties"]["components"]["items"]["properties"]["archetype"]["enum"]
        assert archetypes == catalog["supported"]["container-app"]["archetypes"]


class TestResolve:
    def test_fills_ids_through_the_lookup(self, root):
        path = write_request(root, githubRepoId=None, secretsOfficers=[{"name": "Azure - Crewboard Secrets Officers"}])
        calls = []

        def lookup(cmd, error):
            calls.append(cmd)
            return "987654" if cmd[0] == "gh" else "11111111-2222-3333-4444-555555555555"

        Engine(root).resolve(path, lookup)
        req = json.loads(path.read_text())
        assert req["githubRepoId"] == "987654"
        assert req["secretsOfficers"][0]["objectId"] == "11111111-2222-3333-4444-555555555555"
        assert calls[0] == ["gh", "api", "repos/PikeElectric/crewboard", "--jq", ".id"]
        assert calls[1][:5] == ["az", "ad", "group", "show", "--group"]
        assert Engine(root).validate(path) == []

    def test_leaves_filled_ids_alone(self, root):
        path = write_request(root)

        def lookup(cmd, error):
            raise AssertionError(f"unexpected lookup {cmd}")

        Engine(root).resolve(path, lookup)

    def test_reports_a_failed_lookup(self, root):
        path = write_request(root, githubRepoId=None)

        def lookup(cmd, error):
            raise LookupFailed(error)

        with pytest.raises(LookupFailed, match="Couldn't look up GitHub repo PikeElectric/crewboard"):
            Engine(root).resolve(path, lookup)
