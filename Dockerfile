# Use a lightweight Node.js base
FROM node:22-bookworm-slim

# Install system dependencies (Git, GH CLI, etc.)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    curl \
    unzip \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
    && apt-get update && apt-get install -y gh \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN useradd -m -s /bin/bash claude

# Install Bun (required for Claude Code channel plugins)
RUN su claude -c "curl -fsSL https://bun.sh/install | bash"
ENV PATH="/home/claude/.bun/bin:${PATH}"

# Install Claude Code CLI globally
RUN npm install -g @anthropic-ai/claude-code@2.1.81

# Set working directory
RUN mkdir -p /workspace && chown claude:claude /workspace
WORKDIR /workspace

# Copy the startup script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER claude
ENTRYPOINT ["/entrypoint.sh"]
