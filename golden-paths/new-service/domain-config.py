#!/usr/bin/env python3
"""One domain's values for a new-service request (BACKLOG.md S19.3/S19.4),
read from its topology file, domains/<domain>.json (plan F5).

github-repo-request-fulfillment.yml substitutes these into the new repo's
deploy.yml and passes them to generate-addon-requests.py as domainConfig.
Values come from the domain file's band for the environment (prod, or
nonprod for dev/qa/uat): its subscription, and where the band has them, its
platform resource group and workspace. Everything the domain file doesn't
record is null, and substitute-tokens.py leaves a null's __TOKEN__ visible
rather than guessing it. See golden-paths/new-service/domains.md.

Usage:
  domain-config.py <domain-slug> <environment> [--root <repo>]

Prints the values as JSON to stdout. Exit: 0 with the values, 2 if the
domain has no topology file or no band for the environment (prints {}).
"""

import json
import sys
from pathlib import Path

# The keys the fulfillment workflow and generate-addon-requests.py read. The
# domain file doesn't record the last six for any band yet.
KEYS = (
    "subscriptionId",
    "resourceGroup",
    "containerAppsEnvironmentName",
    "logAnalyticsWorkspaceId",
    "acrLoginServer",
    "costCenter",
    "owner",
    "dbAdminGroupId",
    "dbAdminGroupName",
)


def domain_config(root: Path, slug: str, environment: str) -> dict | None:
    path = root / "domains" / f"{slug}.json"
    if not path.is_file():
        return None
    band = json.loads(path.read_text()).get("bands", {}).get("prod" if environment == "prod" else "nonprod")
    if band is None:
        return None
    config = dict.fromkeys(KEYS)
    config["subscriptionId"] = band.get("subscriptionId")
    config["resourceGroup"] = band.get("resourceGroupName")
    config["logAnalyticsWorkspaceId"] = band.get("logAnalyticsWorkspaceId")
    return config


def main(argv: list[str]) -> int:
    root = Path(__file__).resolve().parent.parent.parent
    if "--root" in argv:
        i = argv.index("--root")
        root = Path(argv[i + 1])
        argv = argv[:i] + argv[i + 2:]
    if len(argv) != 2:
        print(__doc__, file=sys.stderr)
        return 1
    config = domain_config(root, *argv)
    print(json.dumps(config or {}))
    return 0 if config is not None else 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
