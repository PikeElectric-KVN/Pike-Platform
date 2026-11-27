"""IP address register (new-domain plan A-1): platform/ipam/ipam.json lists
every address block a unit's virtual network uses, so a new domain's block
can be checked against what's taken.

The register is seeded only from what units declare. It isn't tenant
discovery: a VNet that no unit declares isn't in it. The consistency test
runs on this repo, offline:

- every address prefix of every VNet a unit under workloads/ declares is
  covered by a block registered to that unit and VNet;
- every block's unit exists and still declares that VNet inside the block;
- no two blocks overlap if a chain of peerings declared in units connects
  their VNets. VNets nothing connects (an unpeered lab VNet, a peered pair
  off on its own) may reuse addresses, and many adopted ones do;
- every block names its owner: a domain for that domain's band VNet
  (ADR-0005), or "existing" for any other VNet;
- the new-domain pool (D1, 2026-11-23: 10.240.160.0/19) is a set of /22s
  inside its range that don't overlap each other or any registered block,
  except the one block a domain has taken: a registered block that is
  exactly a pool block, owned by a domain, is that block in use.

The rest runs on made-up repos in tmp_path, so the answers don't move when
units do.

The register is in platform/ipam/, not platform/: topology.py reads every
platform/*.json as a band file."""

import ipaddress
import json
import re
from itertools import combinations
from pathlib import Path

import pytest
from jsonschema import Draft202012Validator

REPO = Path(__file__).resolve().parents[2]
REGISTER = "platform/ipam/ipam.json"
SCHEMA = "platform/ipam/ipam.schema.json"

# Modules that create a VNet from the caller's addressPrefixes param, named
# by modules/network's convention, vnet-<workloadName>-<environment>-<region>-<instance>,
# and peered to hubVnetResourceId when it's set. modules/domain-network
# passes all of these to modules/network unchanged.
VNET_MODULES = ("modules/network/main.bicep", "modules/domain-network/main.bicep")

_VNET = re.compile(r"^resource\s+\w+\s+'Microsoft\.Network/virtualNetworks@[^']+'\s*=\s*\{", re.M)
_ANY_VNET = re.compile(r"'Microsoft\.Network/virtualNetworks@[^']+'(?!\s*existing)")
_USING = re.compile(r"^using\s+'([^']+\.bicep)'", re.M)
_VNET_ID = re.compile(r"/subscriptions/([^/]+)/resourceGroups/([^/]+)/providers/Microsoft\.Network/virtualNetworks/([^/']+)", re.I)


def _block(text: str, start: int) -> str:
    """The {...} starting at text[start]."""
    depth = 0
    for i in range(start, len(text)):
        depth += {"{": 1, "}": -1}.get(text[i], 0)
        if depth == 0:
            return text[start:i + 1]
    raise ValueError("unbalanced braces")


def _strings(text: str) -> list[str]:
    return re.findall(r"'([^']*)'", text)


def _param(text: str, name: str):
    """A bicepparam value: a string, a list of strings, or None if unset."""
    m = re.search(rf"^param\s+{name}\s*=\s*(\[[^\]]*\]|'[^']*')", text, re.M)
    if not m:
        return None
    value = m.group(1)
    return _strings(value) if value.startswith("[") else value.strip("'")


def _key(subscription: str, resource_group: str, name: str) -> str:
    """A VNet's identity in the peering graph. Names alone repeat: a dozen
    adopted subscriptions each have rg-migration-test/vnet-migration-test."""
    return f"{subscription}/{resource_group}/{name}".lower()


def _vnet(unit: dict, rel: str, name: str, prefixes: list[str], remote_ids: list[str]) -> dict:
    remotes = [_VNET_ID.search(r).groups() for r in remote_ids]
    return {"unit": rel, "name": name, "prefixes": prefixes,
            "key": _key(unit.get("subscriptionId", rel), unit.get("resourceGroup", ""), name),
            "remotes": [_key(*r) for r in remotes]}


def _module_vnets(root: Path, unit_dir: Path, unit: dict, rel: str, main: str) -> tuple[list[dict], list[str]]:
    """VNets a unit gets from a VNET_MODULES module: called from main.bicep
    with params from its bicepparam, or a bicepparam `using` the module."""
    vnets, found = [], []
    modules = {(root / m).resolve() for m in VNET_MODULES}
    for param_file in sorted(unit_dir.glob("*.bicepparam")):
        text = param_file.read_text()
        using = _USING.search(text)
        target = (unit_dir / using.group(1)).resolve() if using else None
        via_main = target == (unit_dir / "main.bicep").resolve() and any(f"/{m}'" in main for m in VNET_MODULES)
        if not (target in modules or via_main):
            continue
        prefixes = _param(text, "addressPrefixes")
        if not prefixes:
            found.append(f"{rel}/{param_file.name}: creates a VNet but sets no addressPrefixes test_ipam can read")
            continue
        env = _param(text, "networkEnvironment") or _param(text, "environment")
        name = f"vnet-{_param(text, 'workloadName')}-{env}-{_param(text, 'regionCode') or 'eastus2'}-{_param(text, 'instance') or '001'}"
        hub = _param(text, "hubVnetResourceId")
        vnets.append(_vnet(unit, rel, name, prefixes, [hub] if hub else []))
    return vnets, found


def declared_vnets(root: Path) -> tuple[list[dict], list[str]]:
    """Every VNet a unit under workloads/ declares, plus anything test_ipam
    can't read, so a VNet can't hide from the register by being written in
    a shape this parser doesn't know."""
    vnets, found = [], []
    for unit_json in sorted(root.glob("workloads/**/unit.json")):
        unit_dir = unit_json.parent
        unit = json.loads(unit_json.read_text())
        rel = unit_dir.relative_to(root).as_posix()
        main_path = unit_dir / "main.bicep"
        main = main_path.read_text() if main_path.exists() else ""
        parsed = 0
        for m in _VNET.finditer(main):
            block = _block(main, m.end() - 1)
            name = re.search(r"^  name:\s*'([^']+)'", block, re.M)
            space = re.search(r"\baddressSpace\s*:\s*\{\s*addressPrefixes\s*:\s*\[([^\]]*)\]", block)
            remotes = re.findall(r"\bremoteVirtualNetwork\s*:\s*\{\s*id:\s*'([^']+)'", block)
            if not (name and space) or len(remotes) != len(re.findall(r"\bremoteVirtualNetwork\s*:", block)):
                found.append(f"{rel}/main.bicep: a VNet test_ipam can't read a name, addressSpace and peerings from")
                continue
            vnets.append(_vnet(unit, rel, name.group(1), _strings(space.group(1)), remotes))
            parsed += 1
        if len(_ANY_VNET.findall(main)) != parsed:
            found.append(f"{rel}/main.bicep: declares a VNet test_ipam can't read (a loop, or not a top-level resource)")
        module_vnets, module_found = _module_vnets(root, unit_dir, unit, rel, main)
        vnets += module_vnets
        found += module_found
    return vnets, found


def _components(vnets: list[dict]) -> dict[str, str]:
    """Each VNet's connected component in the peering graph (either side
    declaring a peering connects the two)."""
    parent: dict[str, str] = {}

    def find(k: str) -> str:
        parent.setdefault(k, k)
        while parent[k] != k:
            parent[k] = parent[parent[k]]
            k = parent[k]
        return k

    for v in vnets:
        for r in v["remotes"]:
            parent[find(v["key"])] = find(r)
    return {v["key"]: find(v["key"]) for v in vnets}


def _net(cidr: str):
    return ipaddress.ip_network(cidr)


def problems(root) -> list[str]:
    root = Path(root)
    register = json.loads((root / REGISTER).read_text())
    schema = json.loads((root / SCHEMA).read_text())
    errors = sorted(Draft202012Validator(schema).iter_errors(register), key=lambda e: list(e.absolute_path))
    if errors:
        return [f"{REGISTER}: {'.'.join(map(str, e.absolute_path)) or '(root)'}: {e.message}" for e in errors]
    blocks = register["blocks"]
    found: list[str] = []
    for i, b in enumerate(blocks + [{"cidr": c} for c in register["pool"]["blocks"]]):
        try:
            _net(b["cidr"])
        except ValueError as e:
            found.append(f"{REGISTER}: {e}")
    if found:
        return found
    found = pool_problems(register)
    if found:
        return found

    vnets, found = declared_vnets(root)
    component = _components(vnets)

    def registered(b: dict) -> list[dict]:
        return [v for v in vnets if v["unit"] == b["unit"] and v["name"] == b["virtualNetwork"]]

    for v in vnets:
        for prefix in v["prefixes"]:
            if not any(b["unit"] == v["unit"] and b["virtualNetwork"] == v["name"]
                       and _net(prefix).subnet_of(_net(b["cidr"])) for b in blocks):
                found.append(f"{v['unit']}: {v['name']} {prefix} isn't covered by a block in {REGISTER}")

    for b in blocks:
        mine = registered(b)
        if not (root / b["unit"] / "unit.json").exists():
            found.append(f"{REGISTER} {b['cidr']}: unit {b['unit']} doesn't exist")
        elif not any(_net(p).subnet_of(_net(b["cidr"])) for v in mine for p in v["prefixes"]):
            found.append(f"{REGISTER} {b['cidr']}: {b['unit']} declares no VNet {b['virtualNetwork']} inside it")
    if found:
        return found

    for a, b in combinations(blocks, 2):
        if (_net(a["cidr"]).overlaps(_net(b["cidr"]))
                and component[registered(a)[0]["key"]] == component[registered(b)[0]["key"]]):
            found.append(f"{REGISTER}: {a['cidr']} ({a['unit']}) overlaps {b['cidr']} ({b['unit']}), "
                         "and peerings connect them")
    return found


POOL_PREFIX = 22  # ADR-0005: one /22 per domain and band


def pool_problems(register: dict) -> list[str]:
    """The pool's own rules (D1). A registered block may sit in the pool
    only as exactly one pool block owned by a domain: that block is taken."""
    pool = register["pool"]
    whole = _net(pool["range"])
    nets = [_net(c) for c in pool["blocks"]]
    found = [f"{REGISTER}: pool block {n} isn't a /{POOL_PREFIX}" for n in nets if n.prefixlen != POOL_PREFIX]
    found += [f"{REGISTER}: pool block {n} is outside the pool range {whole}" for n in nets if not n.subnet_of(whole)]
    found += [f"{REGISTER}: pool blocks {a} and {b} overlap" for a, b in combinations(nets, 2) if a.overlaps(b)]
    for b in register["blocks"]:
        net = _net(b["cidr"])
        if not net.overlaps(whole):
            continue
        if net in nets and b["owner"] != "existing":
            continue
        why = ("is a pool block but its owner is \"existing\", not a domain" if net in nets
               else "overlaps the new-domain pool without being exactly one of its blocks")
        found.append(f"{REGISTER}: {b['cidr']} ({b['unit']}) {why}")
    return found


def free_pool_blocks(register: dict) -> list[str]:
    """Pool blocks no registered block overlaps, in order."""
    taken = [_net(b["cidr"]) for b in register["blocks"]]
    return [c for c in register["pool"]["blocks"] if not any(_net(c).overlaps(t) for t in taken)]


def test_the_register_matches_the_units():
    assert problems(REPO) == []


def test_the_pool_is_d1s_range_as_eight_22s():
    # D1 in docs/plans/new-domain-golden-path.md, decided 2026-11-23.
    pool = json.loads((REPO / REGISTER).read_text())["pool"]
    assert pool["range"] == "10.240.160.0/19"
    assert pool["blocks"] == [f"10.240.{n}.0/22" for n in range(160, 192, 4)]
    assert list(_net(pool["range"]).subnets(new_prefix=22)) == [_net(c) for c in pool["blocks"]]


def test_no_pool_block_overlaps_a_registered_block_today():
    # No domain has taken a block yet (D5), so all eight are free, and no
    # unit's VNet, peered or not, uses any of the range.
    register = json.loads((REPO / REGISTER).read_text())
    assert free_pool_blocks(register) == register["pool"]["blocks"]
    whole = _net(register["pool"]["range"])
    assert [b["cidr"] for b in register["blocks"] if _net(b["cidr"]).overlaps(whole)] == []


def test_on_prem_isnt_confirmed_yet():
    # The network team confirms on-prem doesn't use the range before the
    # first domain takes a block. That confirmation's PR flips this.
    assert json.loads((REPO / REGISTER).read_text())["pool"]["onPremConfirmed"] is False


def test_the_known_domain_blocks_are_registered():
    blocks = {b["cidr"]: b for b in json.loads((REPO / REGISTER).read_text())["blocks"]}
    for cidr, owner, band in (("10.240.40.0/22", "field-services", "nonprod"),
                              ("10.240.44.0/22", "mdm", "nonprod"),
                              ("10.240.64.0/23", "field-services", "prod")):
        assert (blocks[cidr]["owner"], blocks[cidr]["band"]) == (owner, band)


# ------------------------------------------------------------ made-up repos

SUB = "00000000-0000-0000-0000-000000000001"
HUB_ID = f"/subscriptions/{SUB}/resourceGroups/rg-hub/providers/Microsoft.Network/virtualNetworks/vnet-hub"
INLINE_VNET = """resource vnet 'Microsoft.Network/virtualNetworks@2025-07-01' = {{
  location: 'eastus2'
  name: '{name}'
  properties: {{
    addressSpace: {{
      addressPrefixes: [
{prefixes}
      ]
    }}
    virtualNetworkPeerings: [{peerings}]
  }}
}}
"""
PEERING = """
      {{
        name: 'peer-to-{name}'
        properties: {{
          remoteVirtualNetwork: {{
            id: '{id}'
          }}
        }}
      }}"""


def _unit(root: Path, path: str, bicep: str = "", **param_files: str) -> None:
    """A unit at path (its resource group is the last segment), with
    main.bicep (bicep) and <name>.bicepparam files."""
    unit = root / path
    unit.mkdir(parents=True)
    (unit / "unit.json").write_text(json.dumps({"subscriptionId": SUB, "resourceGroup": unit.name}))
    if bicep:
        (unit / "main.bicep").write_text(bicep)
    for name, text in param_files.items():
        (unit / f"{name}.bicepparam").write_text(text)


def _inline(name: str, *prefixes: str, peers: tuple[str, ...] = (HUB_ID,)) -> str:
    return INLINE_VNET.format(name=name, prefixes="\n".join(f"        '{p}'" for p in prefixes),
                              peerings="".join(PEERING.format(name=p.rsplit("/", 1)[1], id=p) for p in peers))


def _block_for(cidr, unit, vnet, owner="existing", band="prod"):
    return {"cidr": cidr, "owner": owner, "band": band, "unit": unit, "virtualNetwork": vnet}


DEMO_PARAMS = ("using './main.bicep'\nparam workloadName = 'demo'\nparam networkEnvironment = 'dev'\n"
               f"param addressPrefixes = ['10.240.44.0/22']\nparam hubVnetResourceId = '{HUB_ID}'\n")


@pytest.fixture
def root(tmp_path):
    (tmp_path / "platform/ipam").mkdir(parents=True)
    (tmp_path / SCHEMA).write_text((REPO / SCHEMA).read_text())
    (tmp_path / "modules/network").mkdir(parents=True)
    (tmp_path / "modules/network/main.bicep").write_text("// stand-in\n")
    _unit(tmp_path, "workloads/hub/prod/rg-hub", _inline("vnet-hub", "10.240.254.0/23", peers=()))
    _unit(tmp_path, "workloads/demo/nonprod/rg-demo-shared",
          "module network '../../../../modules/network/main.bicep' = {}\n", main=DEMO_PARAMS)
    _unit(tmp_path, "workloads/lab/prod/rg-lab", _inline("vnet-lab", "10.0.0.0/16", peers=()))
    write(tmp_path, [
        _block_for("10.240.254.0/23", "workloads/hub/prod/rg-hub", "vnet-hub"),
        _block_for("10.240.44.0/22", "workloads/demo/nonprod/rg-demo-shared", "vnet-demo-dev-eastus2-001",
                   owner="demo", band="nonprod"),
        _block_for("10.0.0.0/16", "workloads/lab/prod/rg-lab", "vnet-lab"),
    ])
    return tmp_path


def write(root: Path, blocks: list[dict], pool: list[str] = (), pool_range: str = "10.240.128.0/19") -> None:
    (root / REGISTER).write_text(json.dumps({
        "pool": {"decision": "D1", "range": pool_range, "onPremConfirmed": False, "blocks": list(pool)},
        "blocks": blocks}))


def blocks(root: Path) -> list[dict]:
    return json.loads((root / REGISTER).read_text())["blocks"]


def test_the_made_up_repo_is_consistent(root):
    assert problems(root) == []


def test_a_vnet_no_block_covers_is_reported(root):
    _unit(root, "workloads/new/nonprod/rg-new", _inline("vnet-new", "10.240.48.0/22"))
    assert problems(root) == ["workloads/new/nonprod/rg-new: vnet-new 10.240.48.0/22 isn't covered by a block in platform/ipam/ipam.json"]


def test_every_prefix_of_a_multi_prefix_vnet_needs_a_block(root):
    _unit(root, "workloads/two/prod/rg-two", _inline("vnet-two", "10.240.50.0/24", "192.168.53.0/27"))
    write(root, blocks(root) + [_block_for("10.240.50.0/24", "workloads/two/prod/rg-two", "vnet-two")])
    assert problems(root) == ["workloads/two/prod/rg-two: vnet-two 192.168.53.0/27 isn't covered by a block in platform/ipam/ipam.json"]


def test_a_block_registered_to_another_unit_doesnt_cover(root):
    _unit(root, "workloads/new/nonprod/rg-new", _inline("vnet-new", "10.240.48.0/22"))
    write(root, blocks(root) + [_block_for("10.240.48.0/22", "workloads/hub/prod/rg-hub", "vnet-new")])
    assert "workloads/new/nonprod/rg-new: vnet-new 10.240.48.0/22 isn't covered by a block in platform/ipam/ipam.json" in problems(root)


def test_a_larger_block_covers_the_vnet(root):
    b = blocks(root)
    b[1]["cidr"] = "10.240.40.0/21"
    write(root, b)
    assert problems(root) == []


def test_a_block_for_a_vnet_that_s_gone_is_reported(root):
    write(root, blocks(root) + [_block_for("10.240.60.0/23", "workloads/hub/prod/rg-hub", "vnet-gone")])
    assert problems(root) == ["platform/ipam/ipam.json 10.240.60.0/23: workloads/hub/prod/rg-hub declares no VNet vnet-gone inside it"]


def test_a_block_for_a_unit_that_s_gone_is_reported(root):
    write(root, blocks(root) + [_block_for("10.240.60.0/23", "workloads/gone/prod/rg-gone", "vnet-gone")])
    assert problems(root) == ["platform/ipam/ipam.json 10.240.60.0/23: unit workloads/gone/prod/rg-gone doesn't exist"]


def test_overlapping_connected_blocks_are_reported(root):
    _unit(root, "workloads/clash/prod/rg-clash", _inline("vnet-clash", "10.240.46.0/24"))
    write(root, blocks(root) + [_block_for("10.240.46.0/24", "workloads/clash/prod/rg-clash", "vnet-clash")])
    assert problems(root) == ["platform/ipam/ipam.json: 10.240.44.0/22 (workloads/demo/nonprod/rg-demo-shared) overlaps "
                              "10.240.46.0/24 (workloads/clash/prod/rg-clash), and peerings connect them"]


def test_an_unpeered_vnet_may_reuse_addresses(root):
    _unit(root, "workloads/lab2/prod/rg-lab2", _inline("vnet-lab", "10.0.0.0/16", peers=()))
    write(root, blocks(root) + [_block_for("10.0.0.0/16", "workloads/lab2/prod/rg-lab2", "vnet-lab")])
    assert problems(root) == []


def test_a_peered_pair_off_on_its_own_may_reuse_addresses(root):
    pair = f"/subscriptions/{SUB}/resourceGroups/rg-pair/providers/Microsoft.Network/virtualNetworks/vnet2"
    _unit(root, "workloads/pair/prod/rg-pair", _inline("vnet1", "10.0.0.0/16", peers=(pair,)))
    write(root, blocks(root) + [_block_for("10.0.0.0/16", "workloads/pair/prod/rg-pair", "vnet1")])
    assert problems(root) == []


def test_a_chain_of_peerings_connects(root):
    # lab -> mid -> hub <- demo: lab and demo share a component through mid.
    mid = f"/subscriptions/{SUB}/resourceGroups/rg-mid/providers/Microsoft.Network/virtualNetworks/vnet-mid"
    _unit(root, "workloads/mid/prod/rg-mid", _inline("vnet-mid", "10.1.0.0/24"))
    (root / "workloads/lab/prod/rg-lab/main.bicep").write_text(_inline("vnet-lab", "10.240.44.0/24", peers=(mid,)))
    b = blocks(root)
    b[2].update(cidr="10.240.44.0/24")
    write(root, b + [_block_for("10.1.0.0/24", "workloads/mid/prod/rg-mid", "vnet-mid")])
    assert problems(root) == ["platform/ipam/ipam.json: 10.240.44.0/22 (workloads/demo/nonprod/rg-demo-shared) overlaps "
                              "10.240.44.0/24 (workloads/lab/prod/rg-lab), and peerings connect them"]


def test_same_named_vnets_in_different_subscriptions_are_different_vnets(root):
    # Twelve adopted subscriptions each have rg-migration-test/vnet-migration-test.
    for n in ("a", "b"):
        _unit(root, f"workloads/{n}/prod/rg-migration-test", _inline("vnet-migration-test", "10.0.0.0/16", peers=()))
        unit = root / f"workloads/{n}/prod/rg-migration-test/unit.json"
        unit.write_text(json.dumps({"subscriptionId": f"sub-{n}", "resourceGroup": "rg-migration-test"}))
    (root / "workloads/a/prod/rg-migration-test/main.bicep").write_text(_inline("vnet-migration-test", "10.0.0.0/16", peers=(HUB_ID,)))
    write(root, blocks(root) + [
        _block_for("10.0.0.0/16", "workloads/a/prod/rg-migration-test", "vnet-migration-test"),
        _block_for("10.0.0.0/16", "workloads/b/prod/rg-migration-test", "vnet-migration-test"),
    ])
    # a is on the hub; b, its namesake in another subscription, isn't.
    assert problems(root) == []


def test_peering_a_lab_vnet_to_the_hub_makes_its_overlap_count(root):
    (root / "workloads/lab/prod/rg-lab/main.bicep").write_text(_inline("vnet-lab", "10.240.44.0/24"))
    b = blocks(root)
    b[2]["cidr"] = "10.240.44.0/24"
    write(root, b)
    assert problems(root) == ["platform/ipam/ipam.json: 10.240.44.0/22 (workloads/demo/nonprod/rg-demo-shared) overlaps "
                              "10.240.44.0/24 (workloads/lab/prod/rg-lab), and peerings connect them"]


def test_a_module_vnet_is_peered_only_when_hub_vnet_resource_id_is_set(root):
    _unit(root, "workloads/clash/prod/rg-clash", _inline("vnet-clash", "10.240.46.0/24"))
    write(root, blocks(root) + [_block_for("10.240.46.0/24", "workloads/clash/prod/rg-clash", "vnet-clash")])
    param = root / "workloads/demo/nonprod/rg-demo-shared/main.bicepparam"
    param.write_text(param.read_text().replace(f"param hubVnetResourceId = '{HUB_ID}'\n", ""))
    assert problems(root) == []


def test_a_bicepparam_using_the_network_module_directly_is_read(root):
    _unit(root, "workloads/sbx/nonprod/rg-sbx",
          sbx="using '../../../../modules/network/main.bicep'\nparam workloadName = 'sbx'\n"
              "param environment = 'dev'\nparam addressPrefixes = ['10.10.0.0/16']\n")
    assert problems(root) == ["workloads/sbx/nonprod/rg-sbx: vnet-sbx-dev-eastus2-001 10.10.0.0/16 isn't covered by a block in platform/ipam/ipam.json"]


def test_a_vnet_the_parser_cant_read_is_reported_not_skipped(root):
    _unit(root, "workloads/loop/prod/rg-loop",
          "resource vnets 'Microsoft.Network/virtualNetworks@2025-07-01' = [for n in names: {\n  name: n\n}]\n")
    assert problems(root) == ["workloads/loop/prod/rg-loop/main.bicep: declares a VNet test_ipam can't read (a loop, or not a top-level resource)"]


def test_an_existing_vnet_reference_isnt_a_declaration(root):
    _unit(root, "workloads/ref/prod/rg-ref",
          "resource hub 'Microsoft.Network/virtualNetworks@2025-07-01' existing = {\n  name: 'vnet-hub'\n}\n")
    assert problems(root) == []


@pytest.mark.parametrize(
    "change, expected",
    [
        (lambda b: b.update(owner=""), "platform/ipam/ipam.json: blocks.0.owner: '' should be non-empty"),
        (lambda b: b.update(owner="Field Services"), "platform/ipam/ipam.json: blocks.0.owner: 'Field Services' does not match '^[a-z0-9-]+$'"),
        (lambda b: b.pop("unit"), "platform/ipam/ipam.json: blocks.0: 'unit' is a required property"),
        (lambda b: b.update(band="stg"), "platform/ipam/ipam.json: blocks.0.band: 'stg' is not one of ['nonprod', 'prod']"),
        (lambda b: b.update(cidr="10.240.254.1/23"), "platform/ipam/ipam.json: 10.240.254.1/23 has host bits set"),
    ],
)
def test_malformed_blocks_are_reported(root, change, expected):
    b = blocks(root)
    change(b[0])
    write(root, b)
    assert expected in problems(root)


def test_a_pool_block_must_be_a_network(root):
    write(root, blocks(root), pool=["10.240.128.1/22"])
    assert problems(root) == ["platform/ipam/ipam.json: 10.240.128.1/22 has host bits set"]


POOL = ["10.240.128.0/22", "10.240.132.0/22"]


def test_a_pool_that_overlaps_nothing_is_fine(root):
    write(root, blocks(root), pool=POOL)
    assert problems(root) == []


@pytest.mark.parametrize(
    "pool, expected",
    [
        (["10.240.128.0/23"], "platform/ipam/ipam.json: pool block 10.240.128.0/23 isn't a /22"),
        (["10.240.252.0/22"], "platform/ipam/ipam.json: pool block 10.240.252.0/22 is outside the pool range 10.240.128.0/19"),
        (["10.240.128.0/22", "10.240.128.0/22"], "platform/ipam/ipam.json: pool blocks 10.240.128.0/22 and 10.240.128.0/22 overlap"),
    ],
)
def test_malformed_pool_blocks_are_reported(root, pool, expected):
    write(root, blocks(root), pool=pool)
    assert expected in problems(root)


def test_a_registered_block_overlapping_the_pool_is_reported(root):
    # Even an unpeered lab VNet: the pool is meant to be routable from the hub.
    _unit(root, "workloads/lab2/prod/rg-lab2", _inline("vnet-lab2", "10.240.130.0/24", peers=()))
    write(root, blocks(root) + [_block_for("10.240.130.0/24", "workloads/lab2/prod/rg-lab2", "vnet-lab2")], pool=POOL)
    assert problems(root) == ["platform/ipam/ipam.json: 10.240.130.0/24 (workloads/lab2/prod/rg-lab2) "
                              "overlaps the new-domain pool without being exactly one of its blocks"]


def test_a_registered_block_overlapping_the_range_but_no_pool_block_is_reported(root):
    _unit(root, "workloads/lab2/prod/rg-lab2", _inline("vnet-lab2", "10.240.150.0/24", peers=()))
    write(root, blocks(root) + [_block_for("10.240.150.0/24", "workloads/lab2/prod/rg-lab2", "vnet-lab2")], pool=POOL)
    assert problems(root) == ["platform/ipam/ipam.json: 10.240.150.0/24 (workloads/lab2/prod/rg-lab2) "
                              "overlaps the new-domain pool without being exactly one of its blocks"]


def test_a_domain_that_took_a_pool_block_is_fine_and_the_block_isnt_free(root):
    _unit(root, "workloads/newdom/nonprod/rg-newdom-shared", _inline("vnet-newdom", "10.240.128.0/22"))
    b = blocks(root) + [_block_for("10.240.128.0/22", "workloads/newdom/nonprod/rg-newdom-shared", "vnet-newdom",
                                   owner="newdom", band="nonprod")]
    write(root, b, pool=POOL)
    assert problems(root) == []
    assert free_pool_blocks(json.loads((root / REGISTER).read_text())) == ["10.240.132.0/22"]


def test_a_pool_block_taken_by_an_existing_vnet_is_reported(root):
    _unit(root, "workloads/lab2/prod/rg-lab2", _inline("vnet-lab2", "10.240.128.0/22", peers=()))
    write(root, blocks(root) + [_block_for("10.240.128.0/22", "workloads/lab2/prod/rg-lab2", "vnet-lab2")], pool=POOL)
    assert problems(root) == ["platform/ipam/ipam.json: 10.240.128.0/22 (workloads/lab2/prod/rg-lab2) "
                              "is a pool block but its owner is \"existing\", not a domain"]
