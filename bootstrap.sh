#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

list_installers() {
  for f in installers/*.sh; do
    [ -e "$f" ] || continue
    basename "$f" .sh
  done
}

set_env_value() {
  local key="$1"
  local value="$2"
  if grep -q "^${key}=" .env; then
    sed -i "s|^${key}=.*|${key}=${value}|" .env
  else
    echo "${key}=${value}" >> .env
  fi
}

if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: docker is not installed or not in PATH."
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "ERROR: docker compose plugin is required."
  exit 1
fi

mkdir -p overrides/custom-cont-init.d installers data
chmod +x overrides/custom-cont-init.d/*.sh
chmod +x installers/*.sh 2>/dev/null || true

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
  echo "Edit .env and set a strong RDP_PASSWORD."
fi

MODE="${1:-interactive}"
case "$MODE" in
  --list)
    echo "Available installers:"
    list_installers
    exit 0
    ;;
  --all)
    set_env_value "INSTALL_SCRIPTS" "all"
    ;;
  --select)
    if [ -z "${2:-}" ]; then
      echo "ERROR: --select requires comma-separated installer names."
      echo "Example: ./bootstrap.sh --select core-tools,tailscale,rdp"
      exit 1
    fi
    set_env_value "INSTALL_SCRIPTS" "$2"
    ;;
  interactive|"")
    if [ -t 0 ]; then
      selected=()
      while IFS= read -r name; do
        [ -n "$name" ] || continue
        read -r -p "Enable installer '${name}'? [Y/n] " ans
        ans="${ans:-Y}"
        if [[ "$ans" =~ ^[Yy]$ ]]; then
          selected+=("$name")
        fi
      done < <(list_installers)

      if [ "${#selected[@]}" -eq 0 ]; then
        set_env_value "INSTALL_SCRIPTS" ""
      else
        joined="$(IFS=,; echo "${selected[*]}")"
        set_env_value "INSTALL_SCRIPTS" "$joined"
      fi
    fi
    ;;
  *)
    echo "ERROR: Unknown option '$MODE'"
    echo "Usage:"
    echo "  ./bootstrap.sh"
    echo "  ./bootstrap.sh --list"
    echo "  ./bootstrap.sh --all"
    echo "  ./bootstrap.sh --select core-tools,tailscale,rdp"
    exit 1
    ;;
esac

docker compose up -d --build

echo
echo "Webtop is starting."
echo "Check status: docker compose ps"
echo "Follow logs:  docker compose logs -f webtop"
