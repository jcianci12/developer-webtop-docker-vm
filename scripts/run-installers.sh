#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="${1:?install dir required}"
SELECTION="${2:-all}"

if [ ! -d "$INSTALL_DIR" ]; then
  echo "No installer directory found at $INSTALL_DIR"
  exit 0
fi

run_installer() {
  local script="$1"
  if [ -x "$script" ]; then
    echo "Running installer: $(basename "$script")"
    "$script"
  else
    echo "Skipping non-executable installer: $(basename "$script")"
  fi
}

if [ "$SELECTION" = "all" ]; then
  for script in "$INSTALL_DIR"/*.sh; do
    [ -e "$script" ] || continue
    run_installer "$script"
  done
else
  OLDIFS="$IFS"
  IFS=','
  for name in $SELECTION; do
    script="$INSTALL_DIR/${name}.sh"
    if [ -f "$script" ]; then
      run_installer "$script"
    else
      echo "Installer not found: ${name}.sh"
    fi
  done
  IFS="$OLDIFS"
fi
