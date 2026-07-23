#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SCRIPT_DIR="$(pwd)"

GODOT="${GODOT:-$SCRIPT_DIR/../brotatogether/.tools/godot36/Godot.app/Contents/MacOS/Godot}"
MOD_NAME="wangerry-DualSensePlus"
ZIP="$MOD_NAME.zip"
MOD_FILES="mod_main.gd extensions/player_ext.gd extensions/unit_vibration_ext.gd extensions/weapon_vibration_ext.gd extensions/sound_manager_ext.gd extensions/sound_manager_2d_ext.gd scripts/ds5_vibration_manager.gd scripts/ds5_vibration_bus.gd scripts/ds5_haptic_library.gd scripts/ds5_directional_haptics.gd scripts/ds5_combat_mixer.gd scripts/ds5_weapon_profiles.gd scripts/ds5_config_popup.gd scripts/ds5_settings_tab_manager.gd"
REMOTE_HOST="${REMOTE_HOST:-ecs-user@wangerry.com}"
REMOTE_PORT="${REMOTE_PORT:-27082}"
REMOTE_BASE_DIR="${REMOTE_BASE_DIR:-/home/ecs-user/docker/nginx/data/brotato}"
PUBLIC_BASE_URL="${PUBLIC_BASE_URL:-https://brotato.wangerry.com/brotato}"
REMOTE_MOD_DIR="${REMOTE_BASE_DIR}/DualSensePlus"

echo "=== 1. syntax check ==="
FAIL=0
for f in $MOD_FILES; do
  result=$("$GODOT" --no-window --check-only --script "$f" 2>&1) || true
  # Filter out expected errors (missing base classes, ModLoader stubs)
  real_errors=$(echo "$result" | grep -i "Parse Error\|SCRIPT ERROR") || true
  # Filter out expected errors from missing game stubs (ModLoader, Input, etc.)
  real_errors=$(echo "$real_errors" | grep -v "Couldn't load the base class" | grep -v "ModLoader" | grep -v "isn't declared.*Input\|isn't declared.*OS\.\|isn't declared.*AudioStream\|isn't declared.*Color\|isn't declared.*Vector2\|isn't declared.*Engine\|isn't declared.*Timer\|isn't declared.*File\|isn't declared.*Pool\|isn't declared.*SoundManager\|isn't declared.*Pattern\|isn't declared.*Keys\|isn't declared.*RunData\|ProgressData.*isn't declared") || true
  if [ -n "$real_errors" ]; then
    echo "  FAIL: $f"
    echo "$real_errors"
    FAIL=1
  else
    echo "  OK: $f"
  fi
done

if [ "$FAIL" -eq 1 ]; then
  echo "=== ABORT: parse errors ==="
  exit 1
fi

echo "=== 2. extra checks ==="
# Extending either of these widely inherited game UI classes forces Godot to
# reload their entire compiled-script dependency chains. That previously made
# unrelated screens (notably RerollButton) fail to parse and blocked main.tscn.
if grep -R -nE 'extends "res://(ui/menus/global/my_menu_button_parent|items/global/inventory_element)\.gd"' extensions; then
  echo "  FAIL: UI vibration must observe runtime signals, not extend shared game UI classes"
  FAIL=1
fi

# Check for common Godot 3.x issues
for f in $MOD_FILES; do
  # "not in" operator (Godot 4 syntax)
  if grep -n " not in " "$f" | grep -v "#" > /dev/null 2>&1; then
    echo "  FAIL: $f uses 'not in' (Godot 4 only)"
    grep -n " not in " "$f"
    FAIL=1
  fi
  # var declarations after executable code (sometimes problematic)
done

if [ "$FAIL" -eq 1 ]; then
  echo "=== ABORT: checks failed ==="
  exit 1
fi

./tests/run_all.sh "$GODOT"

./gdnative/audit_dependencies.sh

echo "=== 3. package ==="
rm -rf _build "$ZIP"
mkdir -p "_build/mods-unpacked/$MOD_NAME/gdnative/build"

cp mod_main.gd manifest.json ds5_native.gdnlib ds5_native.gdns THIRD_PARTY_NOTICES.md "_build/mods-unpacked/$MOD_NAME/"
cp -r extensions scripts "_build/mods-unpacked/$MOD_NAME/"
cp gdnative/build/libds5_native.dll "_build/mods-unpacked/$MOD_NAME/gdnative/build/" 2>/dev/null || true
cp gdnative/build/libds5_native.dylib "_build/mods-unpacked/$MOD_NAME/gdnative/build/" 2>/dev/null || true
cp gdnative/build/libds5_native.so "_build/mods-unpacked/$MOD_NAME/gdnative/build/" 2>/dev/null || true

cd _build
zip -rq "../$ZIP" mods-unpacked/ -x "*.DS_Store"
cd ..
rm -rf _build
echo "  $ZIP ($(wc -c < "$ZIP" | tr -d ' ') bytes)"

if [ "${PACKAGE_ONLY:-0}" = "1" ]; then
  echo "=== PACKAGE ONLY: upload skipped ==="
  exit 0
fi

echo "=== 4. upload to CDN ==="
scp -P "$REMOTE_PORT" "$ZIP" "$REMOTE_HOST:/tmp/"
ssh -p "$REMOTE_PORT" "$REMOTE_HOST" \
  "set -euo pipefail
   sudo mkdir -p '$REMOTE_MOD_DIR' && \
   sudo cp /tmp/$ZIP '$REMOTE_MOD_DIR/' && \
   md5sum '$REMOTE_MOD_DIR/$ZIP' | cut -d' ' -f1 | sudo tee '$REMOTE_MOD_DIR/$MOD_NAME.md5' > /dev/null && \
   sudo chmod -R a+rX '$REMOTE_MOD_DIR' && \
   rm -f /tmp/$ZIP && \
   echo done"

echo "  URL: $PUBLIC_BASE_URL/DualSensePlus/$ZIP"

echo "=== ALL OK ==="
