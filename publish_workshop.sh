#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
SCRIPT_DIR="$(pwd)"

APP_ID="1942280"
PUBLISHED_FILE_ID="3758164899"
MOD_NAME="wangerry-DualSensePlus"
ZIP="$SCRIPT_DIR/$MOD_NAME.zip"
STEAM_USERNAME="${STEAM_USERNAME:-wangerry}"
CHANGE_NOTE="${1:-v1.2.16: Steam Deck haptic impact boost, multi-controller routing, and stability fixes / Steam Deck 触觉冲击增强、多手柄路由与稳定性修复}"

if [ "${SKIP_PACKAGE:-0}" != "1" ]; then
  PACKAGE_ONLY=1 "$SCRIPT_DIR/deploy.sh"
fi

if [ ! -f "$ZIP" ]; then
  echo "Missing package: $ZIP" >&2
  exit 1
fi

if [ -n "${STEAMCMD:-}" ]; then
  STEAMCMD_BIN="$STEAMCMD"
else
  STEAMCMD_BIN="$(command -v steamcmd || true)"
fi

if [ -z "$STEAMCMD_BIN" ]; then
  echo "steamcmd was not found. Install it with: brew install steamcmd" >&2
  exit 1
fi

case "$CHANGE_NOTE" in
  *$'\n'*|*$'\r'*)
    echo "The Workshop change note must be a single line." >&2
    exit 1
    ;;
esac

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dualsenseplus-workshop.XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT
CONTENT_DIR="$WORK_DIR/content"
VDF="$WORK_DIR/workshop_item.vdf"
mkdir -p "$CONTENT_DIR"
cp "$ZIP" "$CONTENT_DIR/"

escaped_note="${CHANGE_NOTE//\\/\\\\}"
escaped_note="${escaped_note//\"/\\\"}"
escaped_content="${CONTENT_DIR//\\/\\\\}"

printf '"workshopitem"\n{\n\t"appid"\t"%s"\n\t"publishedfileid"\t"%s"\n\t"contentfolder"\t"%s"\n\t"changenote"\t"%s"\n}\n' \
  "$APP_ID" "$PUBLISHED_FILE_ID" "$escaped_content" "$escaped_note" > "$VDF"

echo "Publishing $MOD_NAME to Workshop item $PUBLISHED_FILE_ID"
echo "Account: $STEAM_USERNAME"
echo "Change note: $CHANGE_NOTE"
"$STEAMCMD_BIN" \
  +login "$STEAM_USERNAME" \
  +workshop_build_item "$VDF" \
  +quit

