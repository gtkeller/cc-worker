#!/bin/bash
set -euo pipefail

# Validate required env vars
if [ -z "$GH_TOKEN" ] || [ -z "$REPO_URL" ]; then
    echo "Error: GH_TOKEN and REPO_URL must be set."
    exit 1
fi

if [ -z "$CLAUDE_CODE_OAUTH_TOKEN" ]; then
    echo "Error: CLAUDE_CODE_OAUTH_TOKEN must be set. Run 'claude setup-token' to get it."
    exit 1
fi

# Configure git to use the token for auth
git config --global url."https://x-access-token:${GH_TOKEN}@github.com/".insteadOf "https://github.com/"

# GH_TOKEN env var is automatically used by gh CLI — no explicit login needed

# Clone the repo if the directory is empty
if [ -z "$(ls -A /workspace)" ]; then
    echo "Cloning repository..."
    git clone "https://github.com/${REPO_URL}.git" .
else
    echo "Repo already exists, pulling latest..."
    git pull --ff-only
fi

# Configure git identity for PRs
git config user.email "claude-worker@bot"
git config user.name "Claude Worker"

# Start Claude Code with dangerously skip permissions (safe inside Docker sandbox)
# and Discord channel for remote control
# If DISCORD_BOT_TOKEN is not set, keep container alive for initial setup
if [ -z "${DISCORD_BOT_TOKEN:-}" ]; then
    echo "DISCORD_BOT_TOKEN not set. Container is ready for Discord setup."
    echo "Attach to this container and run: claude --allow-dangerously-skip-permissions"
    echo "Then run /discord:configure <bot-token> and /discord:access pair <code>"
    exec tail -f /dev/null
else
    exec claude \
        --allow-dangerously-skip-permissions \
        --channels plugin:discord@claude-plugins-official
fi
