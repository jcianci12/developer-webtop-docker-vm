#!/usr/bin/env bash
set -e
export DEBIAN_FRONTEND=noninteractive

if ! command -v tailscale >/dev/null 2>&1; then
  ARCH="$(dpkg --print-architecture)"
  apt-get update
  apt-get install -y --no-install-recommends curl ca-certificates gpg apt-transport-https

  if [ ! -f /usr/share/keyrings/tailscale-archive-keyring.gpg ]; then
    curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/noble.noarmor.gpg | gpg --dearmor > /usr/share/keyrings/tailscale-archive-keyring.gpg
  fi
  echo "deb [arch=${ARCH} signed-by=/usr/share/keyrings/tailscale-archive-keyring.gpg] https://pkgs.tailscale.com/stable/ubuntu noble main" > /etc/apt/sources.list.d/tailscale.list
  apt-get update
  apt-get install -y --no-install-recommends tailscale
fi

apt-get clean
rm -rf /var/lib/apt/lists/*
