# AI agent access — Tier 0 (observe)

**Status: in development.** Per `docs/ai-agent-access-model.md`: Tier 0
is read-only, has no blast radius, and is meant to ship early — before
or alongside the first golden path opening to self-service. This is
that tier.

## What this is

- `modules/tier0-agent-identity` — a User-Assigned Managed Identity
  with OIDC federation to a GitHub Actions workflow, granted exactly
  three roles at the target subscription(s): `Reader`, `Monitoring
  Reader`, `Log Analytics Reader`. No write role, anywhere, on any
  scope — that's the entire point of this tier.
- `correlate-incident.sh` — the S10.2 capability: given a resource
  group and a Log Analytics workspace, lists recent deployments and
  the error-log rate over the same window side by side, so a human (or
  an agent surfacing this to a human) can correlate a spike with a
  recent deploy. It does not conclude "the deploy caused it" — Tier 0
  surfaces correlated signal, it doesn't diagnose or act.

## Usage

```bash
./correlate-incident.sh <resource-group> <log-analytics-workspace-id> [lookback-hours]
```

Runs under the Tier 0 identity's credentials (or, for local
troubleshooting, whatever identity is already logged into `az` — the
identity only matters for what it's *allowed* to do, not for running
the script itself).

## Access review (`S10.3`) — real findings, not assumed

Deployed the identity for real in a scratch subscription and inspected
the actual granted roles rather than trusting the Bicep alone:

```
Reader                 - /subscriptions/<sub>
Monitoring Reader       - /subscriptions/<sub>
Log Analytics Reader    - /subscriptions/<sub>
```

Checked each role definition's actual `actions`/`dataActions` directly
(`az role definition list`) rather than assuming "Reader-sounding name
= read-only":

- **Reader**: `*/read` only.
- **Monitoring Reader**: `*/read` plus
  `Microsoft.OperationalInsights/workspaces/search/action` and
  `Microsoft.Support/*`.
- **Log Analytics Reader**: `*/read` plus the analytics query/search
  actions, `Microsoft.Support/*`, and one data action
  (`.../jobs/export/action`); explicitly excludes reading workspace
  shared keys.

**One honest caveat, not glossed over**: both `Monitoring Reader` and
`Log Analytics Reader` include `Microsoft.Support/*` — a wildcard
covering Azure Support actions (including creating support tickets).
This is Microsoft's own built-in role definition, not something this
module added, and it's not an infrastructure write — but "prove it
cannot write anywhere" should name this rather than imply a
zero-exception result.

**Not yet done**: a live proof using an actual OIDC-authenticated
token from this identity attempting a real write and being denied —
that needs a real GitHub Actions run from the (not-yet-created)
`pike-org/ai-agent-tooling` repo this identity trusts, the same
"code is done, live proof needs infra that doesn't exist yet" gap as
`E15`'s GitHub App.

## Real finding while building this: Azure CLI + Netskope

Two independent, real issues surfaced building `correlate-incident.sh`
on a Pike-managed laptop — both documented in `GAPS.md` #39:

1. `api.loganalytics.io` is intercepted by Netskope, and Azure CLI's
   own bundled Python trust store (separate from the OS one) doesn't
   trust it by default — same class of issue as `GAPS.md` #37's Java
   finding, but the actual fix needed the **intermediate** CA
   certificate, not the root (the root is missing a `keyUsage`
   extension modern TLS libraries require).
2. `az monitor log-analytics query --workspace` needs the workspace's
   **Customer ID** (a GUID), not its ARM resource ID, unlike nearly
   every other `az` command. The script resolves this internally so
   callers only ever need to pass the ARM ID, consistent with the rest
   of this platform.

## Prerequisites to actually deploy the identity

- A target GitHub repo for the OIDC trust relationship
  (`pike-org/ai-agent-tooling` or similar) — doesn't exist yet.
- Decide which subscription(s) Tier 0 should observe first — start
  narrow (`docs/ai-agent-access-model.md`), not tenant-wide.
