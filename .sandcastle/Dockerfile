FROM node:22-bookworm

# Real bug found and fixed: `curl ... | bash` masks a failed curl --
# bash then runs on empty stdin and exits 0, silently no-opping the
# install. Reproduced live: claude.ai's install endpoint hit an SSL
# error specific to this container's network path (aka.ms/npm were
# both fine), and the original Dockerfile reported a successful build
# anyway. pipefail makes any such failure fail the RUN line for real.
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Install system dependencies
RUN apt-get update && apt-get install -y \
  git \
  curl \
  jq \
  bash \
  ca-certificates \
  gnupg \
  lsb-release \
  && rm -rf /var/lib/apt/lists/*

# Azure CLI -- golden-paths/database-request/resolve-request.sh and the
# actual `az deployment group what-if`/`create` calls both need this.
# GitHub CLI -- for opening the real PR after Sandcastle merges the
# agent's commit(s) back to the host branch.
RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash \
  && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
  && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
  && apt-get update && apt-get install -y gh \
  && rm -rf /var/lib/apt/lists/*

# Build-args for UID/GID alignment: sandcastle docker build-image
# defaults these to the host user's UID/GID so image-built files
# and bind-mounted files share an owner without runtime chown.
ARG AGENT_UID=1000
ARG AGENT_GID=1000

# Rename the base image's "node" user to "agent" and align UID/GID.
RUN groupmod -o -g $AGENT_GID node && usermod -o -u $AGENT_UID -g $AGENT_GID -d /home/agent -m -l agent node
USER ${AGENT_UID}:${AGENT_GID}

# Install Claude Code CLI via the official npm package -- more robust
# than the curl|bash installer regardless of the network issue above
# (npm registry access already confirmed working; one less unpinned
# script fetched at build time).
#
# GitNexus (https://github.com/abhigyanpatwari/GitNexus) -- gives the
# developer agent a real code-graph (symbols, calls, imports, blast-radius
# analysis) instead of relying on grep/read alone, so it can check what
# actually calls/depends on something before changing it. Wired as a
# project-level MCP server (../.mcp.json) + a fresh `gitnexus analyze`
# in .sandcastle/develop-prompt.md's onSandboxReady hook, run once per
# sandbox against that exact checked-out commit (no persistent index --
# each sandboxed run is a fresh container, ~/.gitnexus starts empty every
# time, and indexing this repo takes ~3s, so there's no reason to try to
# cache/reuse one across runs).
USER root
RUN npm install -g @anthropic-ai/claude-code gitnexus
USER ${AGENT_UID}:${AGENT_GID}

WORKDIR /home/agent

# In worktree sandbox mode, Sandcastle bind-mounts the git worktree at /home/agent/workspace
# and overrides the working directory to /home/agent/workspace at container start.
# Structure your Dockerfile so that /home/agent/workspace can serve as the project root.
ENTRYPOINT ["sleep", "infinity"]
