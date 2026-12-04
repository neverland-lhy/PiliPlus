#!/usr/bin/env bash
# Applies the Linux native dependency patches to the pub cache.
# Run after `flutter pub get` (or `flutter pub upgrade`) and before building.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PUB_CACHE="${PUB_CACHE:-$HOME/.pub-cache}"

# cnativeapi: emit the SNI NewMenu signal so Plasma exports the tray menu.
CNATIVEAPI_DIR="$(find "$PUB_CACHE/hosted/pub.dev" -maxdepth 1 -type d -name 'cnativeapi-*' 2>/dev/null | sort -V | tail -n 1)"
if [ -z "$CNATIVEAPI_DIR" ]; then
  echo "error: cnativeapi not found in $PUB_CACHE; run 'flutter pub get' first" >&2
  exit 1
fi
CNATIVEAPI_FILE="$CNATIVEAPI_DIR/cxx_impl/src/platform/linux/tray_icon_linux.cpp"
if [ ! -f "$CNATIVEAPI_FILE" ]; then
  echo "error: cnativeapi tray implementation not found" >&2
  exit 1
fi
# Cached checkouts may carry an older patch revision; start from the pristine
# dependency revision so the patch always matches this repository.
(cd "$CNATIVEAPI_DIR" && git reset --hard -q HEAD && git apply "$ROOT/lib/scripts/cnativeapi_newmenu.patch")
echo "cnativeapi: NewMenu patch applied"

# media_kit_video: early GL init from the platform thread (raster fallback)
# + non-blocking render.
# Two media-kit forks are present in the pub cache; pick the one used for
# media_kit_video (it contains the EGLImage export texture).
MEDIAKIT_FILE=""
MEDIAKIT_ROOT=""
while IFS= read -r -d '' candidate; do
  root="$(dirname "$(dirname "$(dirname "$candidate")")")"
  if grep -q 'export_texture' "$root/media_kit_video/linux/texture_gl.cc" 2>/dev/null; then
    MEDIAKIT_FILE="$candidate"
    MEDIAKIT_ROOT="$root"
    break
  fi
done < <(find "$PUB_CACHE/git" -maxdepth 5 -type f -path '*/media_kit_video/linux/video_output.cc' -print0 2>/dev/null)

if [ -z "$MEDIAKIT_FILE" ]; then
  echo "error: media_kit_video checkout not found in $PUB_CACHE/git; run 'flutter pub get' first" >&2
  exit 1
fi
(cd "$MEDIAKIT_ROOT" && git reset --hard -q HEAD && git apply "$ROOT/lib/scripts/media_kit_video_linux.patch")
echo "media_kit_video: Linux render patch applied"
