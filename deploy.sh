#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-${TARGET_DIR:-}}"

if [[ -z "$TARGET_DIR" ]]; then
  echo "Usage: $0 <target_folder>"
  echo "Example: $0 /var/www/shortyurl/dist"
  echo "Or set TARGET_DIR in your environment."
  exit 1
fi

if [[ "$TARGET_DIR" == "/" ]]; then
  echo "Error: refusing to overwrite /"
  exit 1
fi

if docker compose version >/dev/null 2>&1; then
  COMPOSE_CMD=(docker compose)
elif command -v docker-compose >/dev/null 2>&1; then
  COMPOSE_CMD=(docker-compose)
else
  echo "Error: docker compose is not installed."
  exit 1
fi

echo "Building production bundle with Docker..."
"${COMPOSE_CMD[@]}" build frontend
"${COMPOSE_CMD[@]}" run --rm frontend

mkdir -p "$TARGET_DIR"
SRC_REAL="$(cd dist && pwd -P)"
DST_REAL="$(cd "$TARGET_DIR" && pwd -P)"

if [[ "$SRC_REAL" == "$DST_REAL" ]]; then
  echo "Target folder is already dist/. Done."
  exit 0
fi

echo "Copying dist/ to ${TARGET_DIR}..."
if command -v rsync >/dev/null 2>&1; then
  rsync -a --delete dist/ "${TARGET_DIR}/"
else
  rm -rf "${TARGET_DIR:?}"/*
  cp -a dist/. "${TARGET_DIR}/"
fi

echo "Done."
