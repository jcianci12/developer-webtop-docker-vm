#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "$REPO_DIR"

BUNDLE_PATH="${BUNDLE_PATH:-image-bundles/dev-webtop-local.tar.gz}"

if [ ! -f "$BUNDLE_PATH" ]; then
  echo "ERROR: Missing image bundle: ${BUNDLE_PATH}"
  echo "Create it with ./scripts/save-image-bundle.sh on a machine with Docker access."
  exit 1
fi

if [ -f "${BUNDLE_PATH}.sha256" ]; then
  sha256sum -c "${BUNDLE_PATH}.sha256"
fi

docker load -i "$BUNDLE_PATH"

echo "Loaded image bundle from ${BUNDLE_PATH}"
echo "Run it with: docker compose -f docker-compose.image.yml up -d"
