# Curated base image registry (S5.1)

Every image below was checked against its registry's own tags API on
2026-10-29: the exact repos and tags exist as written, none guessed.
Same discipline this repo already applies to AVM module versions (see
`CLAUDE.md`). Support dates come from each language's own release
schedule (Microsoft's .NET release index, the Node.js Release WG
schedule, python.org's release cycle), checked the same day.

**Two versions per stack: Recommended and Latest.** Recommended is the
default for new services: the version with the longest track record
that still has long support ahead of it. Latest is the newest stable
release, for teams that want its features. Nothing older is approved
for new builds. This is the platform's gold standard
(`docs/dependency-version-policy.md`).

**Source order: MCR first, Docker Official Images where MCR lags.**
Pike already trusts Microsoft's supply chain elsewhere in this platform
(AVM modules, PSRule for Azure), and the .NET "chiseled" images are
purpose-built for a minimal attack surface (no shell, no package
manager, non-root by default). But Microsoft's Azure Linux images trail
upstream: on 2026-10-29 `azurelinux/base/nodejs` had only `20` (out of
support since 2026-04-30) and `24`, and `azurelinux/base/python` had
only `3.12` (security fixes only). Where MCR has no image for an
approved version, the Docker Official Image (`docker.io/library/...`,
built and maintained by Docker with the language's upstream) is used
instead. Either way the image is imported into each domain's own ACR
and apps build only from there (see "How this list is actually
enforced" below), so a Docker Hub source doesn't mean pulling from
Docker Hub at build time.

| Stack | Version | Build-stage image (has SDK/toolchain) | Runtime-stage image (what ships) | Supported upstream until | Why this image |
|---|---|---|---|---|---|
| .NET | **Recommended: 10** (LTS) | `mcr.microsoft.com/dotnet/sdk:10.0` | `mcr.microsoft.com/dotnet/aspnet:10.0-noble-chiseled` | 2028-11-14 | Chiseled: Canonical/Microsoft's minimal Ubuntu variant, no shell, no package manager, non-root by default (confirmed via `docker inspect`: UID 1654). `noble` is Ubuntu 24.04 LTS. |
| .NET | **Latest: 11** (STS), pending GA | `dotnet/sdk:11.0` | `dotnet/aspnet:11.0-resolute-chiseled` | Not yet published | Not approved until GA, expected November 2026. On 2026-10-29 MCR's bare `11.0` tags already float on 11.0.0-rc.3, so they are deliberately written here without a registry prefix, which keeps `import-base-images.sh` from importing an RC. On GA: add the `mcr.microsoft.com/` prefix and the support date. `resolute` is Ubuntu 26.04 LTS. |
| Node.js | **Recommended: 24** (maintenance LTS) | `mcr.microsoft.com/azurelinux/base/nodejs:24` | `mcr.microsoft.com/azurelinux/base/nodejs:24` | 2028-04-30 | Microsoft-maintained Azure Linux image. No distroless Node variant on MCR (verified). |
| Node.js | **Latest: 26** (active LTS since 2026-10-28) | `docker.io/library/node:26-slim` | `docker.io/library/node:26-slim` | 2029-04-30 | Not on MCR. Docker Official Image, Debian slim variant (no compilers or docs). |
| Python | **Recommended: 3.14** | `docker.io/library/python:3.14-slim` | `docker.io/library/python:3.14-slim` | 2030-10 | Not on MCR. Docker Official Image, Debian slim variant. |
| Python | **Latest: 3.15** (released 2026-10-09) | `docker.io/library/python:3.15-slim` | `docker.io/library/python:3.15-slim` | 2031-10 | Not on MCR. Docker Official Image, Debian slim variant. |

The templates in this folder (`dotnet/`, `node/`, `python/`) use the
Recommended version. To use Latest, change both `FROM` lines to the
Latest row's images; nothing else in the template changes.

Java was removed on 2026-10-29: it is not part of the gold standard,
and no service had adopted the template.

**Known gap**: no distroless option for Node.js or Python from MCR or
Docker. `gcr.io/distroless/nodejs` and `gcr.io/distroless/python3`
exist if a team wants that tradeoff; that would be a documented
exception, not a default.

## Pinning policy

- Pin to the **exact tag** shown above (e.g., `10.0-noble-chiseled`,
  `3.14-slim`), never `latest`. These tags float at the patch level by
  the publisher's own convention, so security patches arrive without a
  tag change; Trivy in CI (`S5.3`) catches a new CVE in whatever patch a
  tag currently resolves to.
- **The Debian slim images lag Debian's security updates**, so Trivy
  can fail on a finding that's already fixed even right after an
  import. The `python/` template's final stage runs `apt-get -y
  upgrade` (and drops pip) for that reason (v2.2.0, 2026-11-14). MDM's
  own services, on Azure Linux, do the same with `tdnf -y upgrade`.
- **When a new version ships** (a new .NET or Python release, a new
  Node.js LTS): it becomes Latest, the old Latest becomes Recommended,
  and the old Recommended is deprecated per `AGENTS.md` §5 (version
  bump, 6-month notice before it leaves this table), unless its
  upstream end-of-support date leaves less runway than that.
  `check-base-image-majors.py` (weekly) opens a tracking issue when one
  appears; adopting it is a deliberate change to this file, never
  automatic.

## Version bump history

- **2026-10-29**: Two-version model (Recommended + Latest) adopted as
  the gold standard. Python `3.12` (Azure Linux) → `3.14-slim`
  (Recommended) and `3.15-slim` (Latest), from Docker Official Images
  because MCR has no newer Python. Node.js `26-slim` added as Latest.
  .NET 11 listed as Latest pending GA. Java removed. Python 3.12 had
  no adopters of this template; anything already built on it stays
  supported until 2028-10 but is no longer approved for new builds.
- **2026-10-21**: .NET `8.0` → `10.0` (`8.0-jammy-chiseled` →
  `10.0-noble-chiseled`). Driven by .NET 8 and .NET 9 both reaching
  upstream end-of-support 2026-11-10 (confirmed via Microsoft's own
  .NET blog, not assumed) — .NET 10 is the current LTS, supported
  through 2028-11. This repo has no visibility into who already
  copied the old Dockerfile into their own app repo (this template is
  copy-once, not centrally referenced) — existing consumers need
  separate, explicit outreach to re-copy this file before 2026-11-10,
  tracked as an open item in `GAPS.md`, not something this PR alone
  resolves.

## Revisit if

- MCR ships current Node.js or Python images (Azure Linux or
  distroless) — prefer them over the Docker Official Images.
- A stack not listed here becomes a real, recurring request — add it
  here with the same verification discipline, not before.

## How this list is actually enforced (revised, 2026-10-20)

Not via a CI step that fetches this file from a consuming repo — every
consuming repo's default `GITHUB_TOKEN` has no read access to this
private repo at all, found the first time any real app
(`pike-master-data`'s `hcm-extractor`) reached that check and got
`Repository not found`. Fetching cross-repo would need a GitHub App or
a stored PAT, against this platform's own no-standing-secrets
preference, for a check this small.

Enforced structurally instead: every image above with a full registry
prefix is imported into each domain's own ACR via
`import-base-images.sh` (run manually via
`.github/workflows/import-base-images.yml`, once per domain ACR at
onboarding and again whenever this file changes). MCR images keep their
path (`<acr-login-server>/dotnet/sdk:10.0`); Docker Official Images land
under `library/` (`<acr-login-server>/library/python:3.14-slim`). A
consuming Dockerfile's `FROM` line should pull from its own domain ACR,
never `mcr.microsoft.com` or Docker Hub directly — an unapproved image
then simply isn't there to pull, no separate check needed. The three
`build-deploy-*` archetypes no longer check this at all; `docker build`
fails on its own if a Dockerfile tries an image this ACR doesn't have.

This file stays the authored source of truth (why each image was
chosen) and the input `import-base-images.sh` reads — it just isn't
fetched live by CI anymore.
