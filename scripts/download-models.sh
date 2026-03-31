#!/usr/bin/env bash
set -euo pipefail

MODELS_DIR="$(dirname "$0")/../public/models"
SHOE_URL="https://stackblitz.com/storage/blobs/redirect/eyJfcmFpbHMiOnsiZGF0YSI6MTEwNTg2MTU4LCJwdXIiOiJibG9iX2lkIn19--abdd1f48b65a1af924c744d95c5513544510782b/shoe.glb"
SHOE_FILE="$MODELS_DIR/shoe.glb"

if [ -f "$SHOE_FILE" ] && [ "$(wc -c < "$SHOE_FILE")" -gt 1000 ]; then
  echo "shoe.glb already exists, skipping download"
  exit 0
fi

echo "Downloading shoe.glb..."
mkdir -p "$MODELS_DIR"
curl -fSL -o "$SHOE_FILE" "$SHOE_URL"
echo "Done ($(wc -c < "$SHOE_FILE") bytes)"
