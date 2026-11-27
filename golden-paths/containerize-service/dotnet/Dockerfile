# Pike golden path: containerize-service / dotnet (v2.1.0)
# Base images pinned per golden-paths/containerize-service/base-images.md —
# do not change the FROM tags here without updating that file first
# (AGENTS.md §5: a base-image bump is a golden-path version bump).
#
# v2.0.0 (2026-10-21): bumped .NET 8 -> .NET 10. Major version bump,
# made ahead of the usual 6-month deprecation notice (AGENTS.md §5) —
# .NET 8 and .NET 9 both reach end-of-support 2026-11-10 (confirmed via
# Microsoft's own .NET blog), leaving no runway for the normal notice
# period. This repo has no visibility into who already copied the old
# .NET 8 Dockerfile into their own repo (this template is copy-once,
# not centrally referenced) — existing consumers need separate,
# explicit outreach to re-copy this file before 2026-11-10, tracked in
# GAPS.md.
#
# This is .NET 10, the Recommended version. .NET 11 becomes Latest at
# its GA (November 2026); see base-images.md.
#
# v2.1.0 (2026-11-16, plan A8): adds a starter app (YourApp.csproj,
# Program.cs, appsettings.json) and Telemetry.cs, which sends requests,
# logs and metrics to the tier's App Insights when the platform sets
# APPLICATIONINSIGHTS_CONNECTION_STRING. This file's build is unchanged.
#
# Replace YourApp.csproj / YourApp.dll below with your project's actual
# name. If your service genuinely can't fit this shape, document why in
# your own README under an "## Exceptions" heading — see this golden
# path's README.md "Escape hatch" section.

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY *.csproj .
RUN dotnet restore "YourApp.csproj"
COPY . .
RUN dotnet publish "YourApp.csproj" -c Release -o /app/publish --no-restore

# Chiseled: no shell, no package manager. Verified via the image's own
# config (not assumed): it still defaults to non-root UID 1654 on .NET
# 10 (confirmed via `docker inspect`, unchanged from .NET 8) — no
# /etc/passwd entry to resolve a name against, so USER is set
# numerically and explicitly here rather than relying on an inherited
# default a reader can't otherwise see. See base-images.md for why.
FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble-chiseled AS final
WORKDIR /app
COPY --from=build /app/publish .
USER 1654
ENTRYPOINT ["dotnet", "YourApp.dll"]
