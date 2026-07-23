#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

fail() {
	echo "  FAIL: $1" >&2
	exit 1
}

MAC_LIB="build/libds5_native.dylib"
WIN_LIB="build/libds5_native.dll"
LINUX_LIB="build/libds5_native.so"

for library in "$MAC_LIB" "$WIN_LIB" "$LINUX_LIB"; do
	[ -f "$library" ] || fail "missing native artifact: $library"
done

echo "=== native dependency audit ==="

MAC_DEPS=$(otool -L "$MAC_LIB")
if echo "$MAC_DEPS" | grep -E '/opt/homebrew|/usr/local|/Users/|/home/'; then
	fail "macOS dylib contains a development-machine dependency"
fi
if echo "$MAC_DEPS" | grep -i 'hidapi'; then
	fail "macOS dylib links an external hidapi instead of the vendored source"
fi
MAC_UNEXPECTED=$(echo "$MAC_DEPS" | tail -n +3 | grep -Ev '^[[:space:]]+(/System/Library/|/usr/lib/)' || true)
if [ -n "$MAC_UNEXPECTED" ]; then
	echo "$MAC_UNEXPECTED" >&2
	fail "macOS dylib links a non-system dependency"
fi
MAC_MIN_VERSION=$(otool -l "$MAC_LIB" | awk '
	/LC_BUILD_VERSION/ { in_build_version=1; next }
	in_build_version && $1 == "minos" { print $2; exit }
')
if [ -z "$MAC_MIN_VERSION" ]; then
	fail "macOS dylib has no LC_BUILD_VERSION deployment target"
fi
MAC_MIN_MAJOR=${MAC_MIN_VERSION%%.*}
if [ "$MAC_MIN_MAJOR" -gt 11 ]; then
	fail "macOS deployment target is too new: $MAC_MIN_VERSION"
fi
echo "  OK: macOS uses only packaged code and system frameworks"
echo "  OK: macOS deployment target is $MAC_MIN_VERSION"

if command -v x86_64-w64-mingw32-objdump >/dev/null 2>&1; then
	WIN_DEPS=$(x86_64-w64-mingw32-objdump -p "$WIN_LIB" | grep 'DLL Name:' || true)
elif command -v objdump >/dev/null 2>&1; then
	WIN_DEPS=$(objdump -p "$WIN_LIB" | grep 'DLL Name:' || true)
else
	fail "no objdump available for Windows dependency audit"
fi
if echo "$WIN_DEPS" | grep -i 'hidapi'; then
	fail "Windows DLL links an external hidapi instead of the vendored source"
fi
WIN_UNEXPECTED=$(echo "$WIN_DEPS" | sed -n 's/.*DLL Name:[[:space:]]*//p' \
	| grep -Evi '^(kernel32|api-ms-win-crt-[a-z0-9-]+|winmm|dinput8|hid|setupapi|ole32|cfgmgr32)\.dll$' || true)
if [ -n "$WIN_UNEXPECTED" ]; then
	echo "$WIN_UNEXPECTED" >&2
	fail "Windows DLL links an unexpected runtime dependency"
fi
echo "  OK: Windows uses vendored hidapi"

if command -v readelf >/dev/null 2>&1; then
	LINUX_DEPS=$(readelf -d "$LINUX_LIB" | grep NEEDED || true)
elif command -v llvm-readelf >/dev/null 2>&1; then
	LINUX_DEPS=$(llvm-readelf -d "$LINUX_LIB" | grep NEEDED || true)
elif command -v objdump >/dev/null 2>&1; then
	LINUX_DEPS=$(objdump -p "$LINUX_LIB" | grep NEEDED || true)
else
	fail "no readelf or objdump available for Linux dependency audit"
fi
if echo "$LINUX_DEPS" | grep -i 'hidapi'; then
	fail "Linux shared library links an external hidapi instead of the vendored source"
fi
if echo "$LINUX_DEPS" | grep -E '/opt/|/usr/local|/Users/|/home/'; then
	fail "Linux shared library contains a development-machine dependency"
fi
LINUX_UNEXPECTED=$(echo "$LINUX_DEPS" | sed -n 's/.*NEEDED[[:space:]]*\([^[:space:]]*\).*/\1/p' \
	| grep -Ev '^(libasound\.so\.2|libudev\.so\.1|libc\.so\.6|libpthread\.so\.0|libm\.so\.6|librt\.so\.1|libdl\.so\.2)$' || true)
if [ -n "$LINUX_UNEXPECTED" ]; then
	echo "$LINUX_UNEXPECTED" >&2
	fail "Linux shared library links an unexpected runtime dependency"
fi
echo "  OK: Linux uses vendored hidapi and runtime system libraries"
