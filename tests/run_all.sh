#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
GODOT="${1:-${GODOT:-../brotatogether/.tools/godot36/Godot.app/Contents/MacOS/Godot}}"
TESTS=(
  tests/test_weapon_profiles.gd
  tests/test_directional_haptics.gd
  tests/test_steamdeck_haptics.gd
  tests/test_combat_mixer.gd
  tests/test_combat_combinations.gd
  tests/test_weapon_character_matrix.gd
  tests/test_settings_navigation_contract.gd
  tests/test_platform_extension_contract.gd
  tests/test_native_device_routing.gd
  tests/test_vibration_bus.gd
  tests/test_combat_bus_combinations.gd
  tests/test_combat_pipeline.gd
  tests/test_haptic_library.gd
)

echo "=== Godot haptic tests ==="
for test_file in "${TESTS[@]}"; do
  if ! output=$("$GODOT" --no-window --path . --script "$test_file" 2>&1); then
    echo "$output"
    echo "  FAIL: $test_file returned a non-zero status"
    exit 1
  fi
  echo "$output"
  if echo "$output" | grep -E "SCRIPT ERROR:|Assertion failed|tests failed:" > /dev/null; then
    echo "  FAIL: $test_file reported a test failure"
    exit 1
  fi
  echo "  OK: $test_file"
done
