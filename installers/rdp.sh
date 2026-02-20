#!/usr/bin/env bash
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends xrdp xorgxrdp dbus-x11
apt-get clean
rm -rf /var/lib/apt/lists/*
