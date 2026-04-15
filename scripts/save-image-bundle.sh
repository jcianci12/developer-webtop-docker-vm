#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "$REPO_DIR"

IMAGE_NAME="${IMAGE_NAME:-dev-webtop:local}"
BUNDLE_PATH="${BUNDLE_PATH:-image-bundles/dev-webtop-local.tar.gz}"

mkdir -p "$(dirname "$BUNDLE_PATH")"

if [ ! -f .env ]; then
  cp .env.example .env
fi

docker compose build webtop
docker save "$IMAGE_NAME" | gzip -c > "$BUNDLE_PATH"
sha256sum "$BUNDLE_PATH" > "${BUNDLE_PATH}.sha256"

echo "Saved ${IMAGE_NAME} to ${BUNDLE_PATH}"
echo "Wrote checksum to ${BUNDLE_PATH}.sha256"
