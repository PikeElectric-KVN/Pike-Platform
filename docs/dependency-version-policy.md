# Dependency version policy

What "supported" means for the runtime/engine versions this platform
pins — container base images (`golden-paths/containerize-service/
base-images.md`) and database engine versions (`modules/postgresql-
flexible-server`, `modules/sql-database`) — and how staying current is
actually checked, not just hoped for.

This does not cover AVM module versions (`br/public:avm/...` pins
across `modules/`) — that's a real, related gap, not addressed here;
see "Not yet covered" below.

## Support window: two versions

Each pinned stack supports **two versions** for new builds — e.g.
PostgreSQL 18 (current) + PostgreSQL 17 (previous). Anything older is
not supported for new provisioning; a consumer still on it should
already be migrating.

For container base images the two are named (adopted 2026-10-29 as the
platform's gold standard): **Recommended**, the default for new
services, and **Latest**, the newest stable release — .NET 10 / 11
(11 from its GA), Node.js 24 / 26 (LTS lines only), Python 3.14 /
3.15. When a newer version ships it becomes Latest, the old Latest
becomes Recommended, and the old Recommended is deprecated.

This is deliberately pegged to **upstream vendor support**, not a fixed
calendar cadence this platform invents independently — a stack stays
on the N-1 list until its own vendor (Microsoft for .NET, the
PostgreSQL Global Development Group for Postgres) actually drops
support for it, at which point dropping it here goes through
`AGENTS.md` §5's existing deprecation process (version bump, dual-
version test, 6-month notice) — **except** when the vendor's own
end-of-support date doesn't leave 6 months of runway, in which case the
bump happens immediately and is flagged explicitly (see `GAPS.md`'s
.NET 8/9 entry for a real instance of this).

## Freshness: automated major-version detection only

Patch currency needs no automation: every tag this platform pins
(`10.0-noble-chiseled`, `24`, `26-slim`, `3.14-slim`, `3.15-slim`)
is itself a **floating major-level alias** by the publisher's own
convention for these repos (MCR, and Docker Official Images) — confirmed directly by checking that each pinned tag
string is still present in MCR's tags list, not a separate
patch-specific tag (e.g. there is no `10.0.13-noble-chiseled`-shaped
tag we pin to instead of `10.0-noble-chiseled`). Pulling the pinned tag
today vs. next month can resolve to a different, newer patch digest
automatically — that's upstream's publishing model, not a gap in this
platform's pinning discipline, and Trivy in CI (`S5.3`) is what catches
a new CVE in whatever patch a tag currently resolves to. There is
nothing for a scheduled job to bump here.

What a scheduled check *can* usefully do is flag when a **new
version** is released before `base-images.md` has adopted it —
`.github/workflows/check-base-image-freshness.yml` (weekly) checks MCR
(.NET GA tags), the Node.js Release WG schedule (a new LTS line) and
Docker Official Images (a new Python minor) for each of the 3 stacks,
and opens a **tracking issue** (never an automatic PR) when it finds a
version newer than the approved Latest. A major bump is a deliberate `AGENTS.md` §5
decision (dual-version testing, deprecation notice for the one being
dropped) — the .NET 8→10 bump in this same change is the concrete
example of what that decision looks like in practice, including the
case where upstream's own end-of-support date doesn't leave room for
the usual 6-month notice.

PostgreSQL's engine version has no equivalent automated check yet —
Azure doesn't version-bump a running Flexible Server automatically
(the version is a deploy-time choice baked into
`modules/postgresql-flexible-server`'s `postgresVersion` param), so
there's nothing for a scheduled job to detect drift against. Staying
current here means periodically checking PostgreSQL's own release
schedule against the N-1 policy above and updating
`postgresVersion`'s `@allowed` range and default when the window
shifts — a manual, infrequent check (PostgreSQL ships one major a
year), not worth automating yet.

## Libraries in templates

A golden-path template that ships application code (the Python
template's `requirements.txt`, plan A8) pins each **direct** dependency
to one exact version (`==`), not a range, so every service scaffolded
from a template version starts from the same, tested set. The pinned
release should be at least two weeks old when it's adopted, so a
broken release has time to be yanked. A library's own pins cover its
transitive dependencies (the Azure Monitor Distro pins its OpenTelemetry
packages to one release line).

Bumping a pin is a template version bump (`AGENTS.md` §5) and runs the
template's tests. Once scaffolded, the service owns its copy and keeps
it current with its own Dependabot; the template doesn't reach existing
services. Nothing checks template library freshness on a schedule yet.

## Not yet covered

- **AVM module versions** (`br/public:avm/...` pins throughout
  `modules/`) — the same "is this pin current, and how far back do we
  support" questions apply here too, but scoped out of this pass
  deliberately to keep this a small, reviewable change. Worth its own
  follow-up once this process has run for a cycle or two on base
  images/Postgres.
- **Node.js and Python major-version N-1 specifics** — not yet spelled
  out per-stack (which majors are "current" and "previous" today);
  `base-images.md`'s own table is the source of truth for what's
  currently pinned, this doc only defines the *policy*, not a live
  snapshot of every stack's current/previous major.
