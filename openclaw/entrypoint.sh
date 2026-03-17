#!/bin/sh
set -e

CONFIG="$HOME/.openclaw/openclaw.json"

# Only write config on first start (no config yet)
if [ ! -f "$CONFIG" ]; then
  mkdir -p "$HOME/.openclaw"
  cat > "$CONFIG" <<EOF
{
  "agents": {
    "defaults": {
      "model": {
        "primary": "custom/${LLM_MODEL}"
      },
      "workspace": "/home/node/.openclaw/workspace",
      "compaction": { "mode": "safeguard" },
      "maxConcurrent": 4,
      "subagents": { "maxConcurrent": 8 },
      "sandbox": { "mode": "off" }
    }
  },
  "models": {
    "providers": {
      "custom": {
        "baseUrl": "${LLM_BASE_URL}",
        "apiKey": "${LLM_API_KEY}",
        "api": "openai-completions",
        "models": [
          {
            "id": "${LLM_MODEL}",
            "name": "${LLM_MODEL}",
            "contextWindow": 65536,
            "maxTokens": 8192,
            "cost": { "input": 0, "output": 0 }
          }
        ]
      }
    }
  },
  "gateway": {
    "port": 18789,
    "mode": "local",
    "bind": "lan",
    "auth": {
      "mode": "token",
      "token": "${OPENCLAW_GATEWAY_TOKEN}"
    },
    "tailscale": {
      "mode": "off",
      "resetOnExit": false
    }
  }
}
EOF
  echo "Config written to $CONFIG"
fi

exec docker-entrypoint.sh node openclaw.mjs gateway --allow-unconfigured
