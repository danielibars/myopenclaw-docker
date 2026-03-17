# OpenClaw Docker Runner

Runs [OpenClaw](https://openclaw.ai) in Docker with any OpenAI-compatible LLM provider (DeepSeek, OpenRouter, Groq, Ollama, OpenAI, etc.).

## Requirements

- [Docker](https://docs.docker.com/get-docker/) with Docker Compose

## Quick start

### 1. Clone and configure

```bash
git clone <this-repo>
cd openclaw-docker-runner
cp .env.example .env
```

Edit `.env` and fill in your values:

```env
OPENCLAW_GATEWAY_TOKEN=any-long-random-string

# Pick one provider and uncomment it:

# DeepSeek
LLM_BASE_URL=https://api.deepseek.com
LLM_API_KEY=sk-your-key
LLM_MODEL=deepseek-chat

# OpenRouter
# LLM_BASE_URL=https://openrouter.ai/api/v1
# LLM_API_KEY=sk-or-your-key
# LLM_MODEL=deepseek/deepseek-chat

# Groq
# LLM_BASE_URL=https://api.groq.com/openai/v1
# LLM_API_KEY=gsk_your-key
# LLM_MODEL=llama-3.3-70b-versatile

# OpenAI
# LLM_BASE_URL=https://api.openai.com/v1
# LLM_API_KEY=sk-your-key
# LLM_MODEL=gpt-4o

# Ollama (local)
# LLM_BASE_URL=http://host.docker.internal:11434
# LLM_API_KEY=ollama
# LLM_MODEL=qwen2.5-coder:7b
```

### 2. Start

```bash
docker compose up -d
```

The gateway starts on **http://localhost:18789**.

---

## Connecting the Control UI

Open **http://localhost:18789** in your browser. On first visit it asks for the gateway token — paste the value of `OPENCLAW_GATEWAY_TOKEN` from your `.env`.

### Approving a new device (browser)

After entering the token the browser registers itself as a device. If it shows a "device pending approval" screen, approve it from the container:

```bash
# See pending devices
docker exec openclaw node openclaw.mjs devices list --token YOUR_GATEWAY_TOKEN

# Approve the latest pending request
docker exec openclaw node openclaw.mjs devices approve --latest --token YOUR_GATEWAY_TOKEN

# Or approve by ID
docker exec openclaw node openclaw.mjs devices approve <requestId> --token YOUR_GATEWAY_TOKEN
```

To revoke or remove a device later:

```bash
docker exec openclaw node openclaw.mjs devices remove <deviceId> --token YOUR_GATEWAY_TOKEN
```

---

## Connecting Telegram

### 1. Create a bot

1. Open [@BotFather](https://t.me/BotFather) on Telegram
2. Send `/newbot` and follow the prompts
3. Copy the bot token (format: `123456789:ABC-...`)

### 2. Get your Telegram user ID

Send any message to [@userinfobot](https://t.me/userinfobot) — it replies with your numeric user ID.

### 3. Add the channel to OpenClaw

```bash
docker exec openclaw node openclaw.mjs channels add \
  --channel telegram \
  --token YOUR_BOT_TOKEN \
  --token YOUR_GATEWAY_TOKEN
```

Then configure access (replace `YOUR_TELEGRAM_USER_ID` with your numeric ID):

```bash
# Allow your user to DM the bot
docker exec -it openclaw node openclaw.mjs config set channels.telegram.allowFrom '["YOUR_TELEGRAM_USER_ID"]'

# Set DM policy
docker exec -it openclaw node openclaw.mjs config set channels.telegram.dmPolicy '"pairing"'
```

### 4. Restart to apply

```bash
docker compose restart
```

Now open your bot on Telegram and send `/start`.

### Checking Telegram status

```bash
docker exec openclaw node openclaw.mjs channels status --token YOUR_GATEWAY_TOKEN
```

---

## Useful commands

```bash
# View live logs
docker logs -f openclaw

# Open a shell inside the container
docker exec -it openclaw sh

# Install a Node.js package globally (available to the agent)
docker exec openclaw npm install -g <package>

# Install a Python package (available to the agent)
docker exec openclaw pip install <package>

# Restart
docker compose restart

# Stop
docker compose down

# Rebuild after Dockerfile changes
docker compose up -d --build
```

## Data persistence

All OpenClaw state (memory, sessions, workspace, credentials) is stored in `./openclaw_data/`, which is mounted into the container. This folder is gitignored — back it up manually if needed.

## Upgrading OpenClaw

```bash
docker compose down
docker compose pull   # if using a pre-built image
docker compose up -d --build
```
