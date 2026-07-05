# ================================================================
# Makefile for libds5_native — DualSense GDNative Plugin
# ================================================================
# Targets:
#   make windows   — cross-compile 64-bit Windows DLL (via mingw-w64)
#   make macos     — compile macOS dylib (for local testing)
#   make clean
# ================================================================

# ---- Paths ----
GODOT_HEADERS = ../godot_headers
HIDAPI_DIR    = hidapi
SRC_DIR       = src
BUILD_DIR     = build

# ---- Sources ----
SRC_C   = $(SRC_DIR)/ds5_native.c
HID_C   = $(HIDAPI_DIR)/windows/hid.c
SRCS    = $(SRC_C) $(HID_C)

# ---- Windows (cross-compile via mingw-w64) ----
WIN_CC       = x86_64-w64-mingw32-gcc
WIN_CFLAGS   = -O2 -Wall -std=c11 \
               -D_WIN32 -D_WIN32_WINNT=0x0601 \
               -DGDN_EXPORT="__declspec(dllexport)" \
               -I$(GODOT_HEADERS) -I$(HIDAPI_DIR)/hidapi
WIN_LDFLAGS  = -shared -static-libgcc \
               -lhid -lsetupapi -lwinmm
WIN_TARGET   = $(BUILD_DIR)/libds5_native.dll

windows: $(BUILD_DIR)
	$(WIN_CC) $(WIN_CFLAGS) $(SRCS) -o $(WIN_TARGET) $(WIN_LDFLAGS)
	@echo "=== Windows DLL built: $(WIN_TARGET) ==="

# ---- macOS (native, for local testing) ----
MAC_CC       = gcc
MAC_CFLAGS   = -O2 -Wall -std=c11 \
               -DGDN_EXPORT="__attribute__((visibility(\"default\")))" \
               -I$(GODOT_HEADERS) -I$(HIDAPI_DIR)/hidapi \
               -I/opt/homebrew/include/hidapi
MAC_LDFLAGS  = -shared -L/opt/homebrew/lib -lhidapi -framework IOKit -framework CoreFoundation
MAC_TARGET   = $(BUILD_DIR)/libds5_native.dylib

macos: $(BUILD_DIR)
	$(MAC_CC) $(MAC_CFLAGS) $(SRC_C) -o $(MAC_TARGET) $(MAC_LDFLAGS)
	@echo "=== macOS dylib built: $(MAC_TARGET) ==="

# ---- Directories ----
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# ---- Clean ----
clean:
	rm -rf $(BUILD_DIR)/*.dll $(BUILD_DIR)/*.dylib $(BUILD_DIR)/*.so
	@echo "=== Cleaned ==="

.PHONY: windows macos clean
