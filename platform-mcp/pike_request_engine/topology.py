"""Domain topology (plan F5): domains/<domain>.json per domain, the only
per-domain source, and platform/<band>.json for the pieces every domain in a
band shares.

  domains(root)    every domain file, by name
  bands(root)      every platform band file, by name
  references(...)  what one domain or band file names: subscriptions, resource
                   groups, resources, units and onboarding IDs
  problems(root)   schema errors, and anything a domain or band file names
                   that nothing in the repo declares; empty means consistent

Offline: units are read from the repo (units.py), never from Azure.
"""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path

from jsonschema import Draft202012Validator

from . import units as _units

DOMAINS = "domains"
PLATFORM = "platform"
# Where the onboarding IDs (principals, role definitions, the live Grantor
# assignments) are declared: the grant instances that assign them.
INSTANCES = "modules/*/instances/*.bicepparam"

_RESOURCE_ID = re.compile(r"^/subscriptions/([^/]+)/resourceGroups/([^/]+)/providers/([^/]+/[^/]+)/([^/]+)$", re.IGNORECASE)


@dataclass(frozen=True)
class Ref:
    """One thing a topology file names. kind is subscription, resourceGroup,
    resource, unit or onboarding; the rest is what identifies it."""

    where: str
    kind: str
    subscription: str | None = None
    resource_group: str | None = None
    type: str | None = None
    name: str | None = None

    def describe(self) -> str:
        if self.kind == "subscription":
            return f"subscription {self.subscription}"
        if self.kind == "resourceGroup":
            return f"resource group {self.resource_group} in subscription {self.subscription}"
        if self.kind == "resource":
            return f"{self.type} {self.name} in {self.resource_group} (subscription {self.subscription})"
        if self.kind == "unit":
            return f"unit {self.name}"
        return f"onboarding ID {self.name}"


def _load(path: Path):
    return json.loads(path.read_text())


def _files(root: Path, folder: str) -> dict[str, Path]:
    return {p.stem: p for p in sorted((Path(root) / folder).glob("*.json")) if not p.name.endswith(".schema.json")}


def domains(root) -> dict[str, dict]:
    return {name: _load(p) for name, p in _files(root, DOMAINS).items()}


def bands(root) -> dict[str, dict]:
    return {name: _load(p) for name, p in _files(root, PLATFORM).items()}


def resource_id(where: str, value: str) -> Ref:
    m = _RESOURCE_ID.match(value or "")
    if not m:
        return Ref(where, "resource", name=value)
    sub, rg, rtype, name = m.groups()
    return Ref(where, "resource", sub, rg, rtype, name)


def references(file: str, data: dict) -> list[Ref]:
    """What a domain file (domains/<d>.json) or band file (platform/<b>.json)
    names. file is its repo-relative path, for the messages."""
    refs: list[Ref] = []
    if file.startswith(f"{PLATFORM}/"):
        hub = data.get("hubVirtualNetwork")
        if hub:
            refs.append(Ref(f"{file} hubVirtualNetwork", "resource", hub["subscriptionId"], hub["resourceGroupName"],
                            "Microsoft.Network/virtualNetworks", hub["name"]))
        fw = data.get("hubFirewall")
        if fw:
            refs.append(Ref(f"{file} hubFirewall", "resource", fw["subscriptionId"], fw["resourceGroupName"],
                            "Microsoft.Network/azureFirewalls", fw["name"]))
        law = data.get("logAnalyticsWorkspace")
        if law:
            refs.append(Ref(f"{file} logAnalyticsWorkspace", "resource", law["subscriptionId"], law["resourceGroupName"],
                            "Microsoft.OperationalInsights/workspaces", law["name"]))
        dns = data.get("privateDnsZones")
        if dns:
            refs.append(Ref(f"{file} privateDnsZones", "resourceGroup", dns["subscriptionId"], dns["resourceGroupName"]))
            for zone, z in (dns.get("zones") or {}).items():
                refs.append(Ref(f"{file} privateDnsZones.zones.{zone}", "resource", z["subscriptionId"], z["resourceGroupName"],
                                "Microsoft.Network/privateDnsZones", zone))
        return refs

    for key, value in (data.get("onboarding") or {}).items():
        # Not IDs: a name prefix and the developer-read switch, which
        # tests/test_developers.py checks against the onboarding instance.
        if key not in ("repoNamePrefix", "developerRead"):
            refs.append(Ref(f"{file} onboarding.{key}", "onboarding", name=value))
    for band, b in (data.get("bands") or {}).items():
        at = f"{file} bands.{band}"
        sub = b["subscriptionId"]
        refs.append(Ref(f"{at}.subscriptionId", "subscription", sub))
        if b.get("resourceGroupName"):
            refs.append(Ref(f"{at}.resourceGroupName", "resourceGroup", sub, b["resourceGroupName"]))
        if b.get("logAnalyticsWorkspaceId"):
            refs.append(resource_id(f"{at}.logAnalyticsWorkspaceId", b["logAnalyticsWorkspaceId"]))
        for i, v in enumerate(b.get("virtualNetworks") or []):
            refs.append(Ref(f"{at}.virtualNetworks[{i}]", "resource", sub, v["resourceGroupName"],
                            "Microsoft.Network/virtualNetworks", v["name"]))
    for tier, t in (data.get("tiers") or {}).items():
        at = f"{file} tiers.{tier}"
        sub = t["subscriptionId"]
        refs.append(Ref(f"{at}.subscriptionId", "subscription", sub))
        refs += [Ref(f"{at}.dependsOn", "unit", name=u) for u in t.get("dependsOn", [])]
        refs.append(resource_id(f"{at}.logAnalyticsWorkspaceId", t["logAnalyticsWorkspaceId"]))
        refs.append(Ref(f"{at}.sharedAcrName", "resource", sub, t["sharedAcrResourceGroupName"],
                        "Microsoft.ContainerRegistry/registries", t["sharedAcrName"]))
        refs.append(Ref(f"{at}.containerAppsEnvironmentName", "resource", sub, t["containerAppsEnvironmentResourceGroupName"],
                        "Microsoft.App/managedEnvironments", t["containerAppsEnvironmentName"]))
        pg = t.get("postgres")
        if pg:
            # The subnet is declared inside its VNet's resource, so the VNet
            # is what a unit must declare.
            vnet = pg["delegatedSubnetId"].split("/subnets/")[0]
            refs.append(resource_id(f"{at}.postgres.delegatedSubnetId", vnet))
            refs.append(resource_id(f"{at}.postgres.privateDnsZoneId", pg["privateDnsZoneId"]))
        sb = t.get("serviceBus")
        if sb:
            refs.append(Ref(f"{at}.serviceBus", "resource", sub, sb["resourceGroupName"],
                            "Microsoft.ServiceBus/namespaces", sb["namespaceName"]))
        st = t.get("storage")
        if st:
            refs.append(Ref(f"{at}.storage", "resource", sub, st["resourceGroupName"],
                            "Microsoft.Storage/storageAccounts", st["accountName"]))
        ar = t.get("archive")
        if ar:
            refs.append(Ref(f"{at}.archive", "resource", sub, ar["resourceGroupName"],
                            "Microsoft.Storage/storageAccounts", ar["accountName"]))
        kv = t.get("keyVault")
        if kv:
            refs.append(resource_id(f"{at}.keyVault.privateEndpointSubnetId", kv["privateEndpointSubnetId"].split("/subnets/")[0]))
            refs.append(resource_id(f"{at}.keyVault.privateDnsZoneId", kv["privateDnsZoneId"]))
        for block in ("onboarding", "prodGrant"):
            for key, value in (t.get(block) or {}).items():
                if key != "resourceGroupLocation":
                    refs.append(Ref(f"{at}.{block}.{key}", "onboarding", name=value))
    return refs


class _Declared:
    """What the repo's units (and grant instances) declare."""

    def __init__(self, root: Path):
        self.units = _units.read(root)
        self.names = {u.unit.get("name") for u in self.units}
        self.subscriptions = {
            str(u.unit.get("subscriptionId", "")).lower() for u in self.units if u.unit.get("scope") == "subscription"
        }
        self.by_rg: dict[tuple[str, str], list[_units.UnitFile]] = {}
        for u in self.units:
            if u.unit.get("scope") == "resourceGroup" and u.unit.get("resourceGroup"):
                key = (str(u.unit.get("subscriptionId", "")).lower(), u.unit["resourceGroup"].lower())
                self.by_rg.setdefault(key, []).append(u)
        self.instances = "\n".join(p.read_text(errors="replace") for p in sorted(Path(root).glob(INSTANCES))).lower()

    def has(self, ref: Ref) -> bool:
        if ref.kind == "subscription":
            return ref.subscription.lower() in self.subscriptions
        if ref.kind == "unit":
            return ref.name in self.names
        if ref.kind == "onboarding":
            return bool(ref.name) and ref.name.lower() in self.instances
        if ref.subscription is None:
            return False
        found = self.by_rg.get((ref.subscription.lower(), ref.resource_group.lower()), [])
        if ref.kind == "resourceGroup":
            return bool(found)
        return any(self._declares(u, ref) for u in found)

    @staticmethod
    def _declares(unit: _units.UnitFile, ref: Ref) -> bool:
        """A literal resource of that type and name, or (module units, which
        compute their resources) the name as a literal param or as a name
        the unit's module calls compute from its params (units.module_names)."""
        name = ref.name.lower()
        for r in unit.resources:
            if r.type.lower() == ref.type.lower() and (r.name or "").lower() == name:
                return True
        if name in {str(v).lower() for v in unit.params.values()}:
            return True
        return name in {n.lower() for n in unit.module_names}


def problems(root) -> list[str]:
    """Every domain and band file against its schema, its file name, and the
    units: each subscription, resource group, resource and unit it names
    must be declared by a unit, and each onboarding ID by a grant instance."""
    root = Path(root)
    declared = _Declared(root)
    found: list[str] = []
    for folder, schema_file, key in ((DOMAINS, "domain.schema.json", "domain"), (PLATFORM, "band.schema.json", "band")):
        validator = Draft202012Validator(_load(root / folder / schema_file))
        for name, path in _files(root, folder).items():
            rel = f"{folder}/{path.name}"
            try:
                data = _load(path)
            except ValueError as e:
                found.append(f"{rel}: can't be read as JSON ({e})")
                continue
            errors = sorted(validator.iter_errors(data), key=lambda e: list(e.absolute_path))
            found += [f"{rel}: {'.'.join(map(str, e.absolute_path)) or '(root)'}: {e.message}" for e in errors]
            if errors:
                continue
            if data.get(key) != name:
                found.append(f'{rel}: {key} must be "{name}", the file name')
            for ref in references(rel, data):
                if not declared.has(ref):
                    found.append(f"{ref.where}: {ref.describe()} isn't declared by any unit"
                                 + (" or grant instance" if ref.kind == "onboarding" else ""))
    return found
