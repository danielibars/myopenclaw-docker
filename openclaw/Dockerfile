FROM ghcr.io/openclaw/openclaw:latest

USER root

# Install Python and pip
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

# Create npm global dir owned by node user (avoids needing root for npm/pnpm install -g)
RUN mkdir -p /home/node/.npm-global /home/node/.local/bin \
    && chown -R node:node /home/node/.npm-global /home/node/.local

USER node

# Set npm global prefix to user-writable dir
RUN npm config set prefix '/home/node/.npm-global'

# pip installs go to ~/.local; disable externally-managed restriction on Debian bookworm
ENV PIP_BREAK_SYSTEM_PACKAGES=1
ENV PNPM_HOME="/home/node/.npm-global"
ENV PATH="/home/node/.npm-global/bin:/home/node/.local/bin:$PATH"

COPY --chmod=755 entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
