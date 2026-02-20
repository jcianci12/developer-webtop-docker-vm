#!/usr/bin/env bash
set -e

install -d -m 0755 /var/run/tailscale
install -d -m 0755 /config/tailscale

if ! pgrep -x tailscaled >/dev/null 2>&1; then
  nohup tailscaled \
    --state=/config/tailscale/tailscaled.state \
    --socket=/var/run/tailscale/tailscaled.sock \
    --tun=userspace-networking \
    >/config/tailscale/tailscaled.log 2>&1 &
fi
