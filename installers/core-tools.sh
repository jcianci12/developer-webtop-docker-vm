#!/usr/bin/env bash
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends curl ca-certificates gpg apt-transport-https

# Node.js + npm
if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
  apt-get install -y --no-install-recommends nodejs
fi

# VS Code
if ! command -v code >/dev/null 2>&1; then
  ARCH="$(dpkg --print-architecture)"
  if [ ! -f /usr/share/keyrings/packages.microsoft.gpg ]; then
    curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /usr/share/keyrings/packages.microsoft.gpg
  fi
  echo "deb [arch=${ARCH} signed-by=/usr/share/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list
  apt-get update
  apt-get install -y --no-install-recommends code
fi

# OpenAI Codex CLI
if command -v npm >/dev/null 2>&1; then
  npm list -g --depth=0 2>/dev/null | grep -q '@openai/codex@' || npm install -g @openai/codex
fi

apt-get clean
rm -rf /var/lib/apt/lists/*
