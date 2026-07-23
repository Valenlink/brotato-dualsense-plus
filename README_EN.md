# DS5VibrationAndAudio

[![ModLoader](https://img.shields.io/badge/ModLoader-6.2.0-blue)](https://github.com/GodotModding/mod-loader)
[![Brotato](https://img.shields.io/badge/Brotato-1.1.15.4-green)](https://store.steampowered.com/app/1942280/Brotato/)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux-lightgrey)]()

Adds PS5 DualSense controller support to Brotato: **event-driven vibration**, **adaptive lightbar**, and **controller speaker audio**.
Adds a dedicated settings tab with English and Chinese support.

## Features

### 🎮 Event-Driven Vibration
- **Independent vibration bus**: Weapon, real damage, player, and UI events drive vibration; sound filenames are no longer involved
- **Windows advanced haptics**: Each USB DualSense drives its left/right haptic actuators through its own four-channel WASAPI endpoint; multi-controller HID and audio interfaces are paired by Windows Container ID
- **Detailed waveforms**: Menus, melee, firearms, flames, explosions, and landings use distinct amplitude/frequency envelopes instead of only changing two motor strengths
- **Hit aggregation**: Damage, enemy count, and kills from one attack are combined, so a melee sweep into a crowd produces a stronger impact
- **Progression normalization**: Theoretical DPS is derived from current damage, expected critical damage, projectile count, and the complete attack cycle. Impact follows the attack's realized damage share instead of a fixed threshold that breaks under late-game scaling
- **Per-player ownership**: Combat events carry the real `player_index` and vibrate only the attacking or damaged player's controller
- **Weapon categorization**: Melee, ranged, fire, and explosions use distinct vibration patterns
- **Multi-stage sequences**: Parachute landing, swim landing, and more
- **Smart cooldown**: 5ms cooldown with dynamic bypass for priority vibrations
- **Direct damage vibration**: Feedback scales with DPS-normalized realized damage share, hit-count coefficient, and kill count
- **Event positioning**: Hit events distribute haptic energy left/right relative to the player, fully decoupled from sound positioning

### 💡 Adaptive Lightbar
- **HP color gradient**: Green (full) → Yellow (half) → Red (low)
- **Heartbeat pulse**: Activates at HP ≤ 25%, frequency scales with HP (1Hz → 4Hz)
- **Breathing idle**: Subtle 0.5Hz sine wave modulation
- **Effect overlays**: Damage flash (white), shield flash (yellow), dodge flash (blue) with alpha decay
- **Tardigrade detection**: Purple lightbar while protected, reverts on loss
- **Smooth transitions**: 5x lerp on all color changes, no instant snapping

### 🔊 Controller Speaker Audio
- Hooks into game's "Sound" audio bus via AudioEffectCapture
- Godot engine handles all audio mixing natively
- 48kHz resampled output to DualSense speaker
- WaveOut streaming with low latency

## Installation

### Via Steam Workshop (Recommended)

1. Install [Brotato ModLoader](https://github.com/GodotModding/mod-loader) (≥ 6.2.0)
2. Subscribe on [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3758164899)
3. Launch the game — ModLoader loads it automatically

### Manual Installation

1. Install [Brotato ModLoader](https://github.com/GodotModding/mod-loader) (≥ 6.2.0)
2. Download `wangerry-DualSensePlus.zip` from [GitHub Releases](https://github.com/wangerry/brotato-dualsense-plus/releases)
3. Place the zip in Brotato's `mods` directory
4. Launch the game

> **Note:** Windows / macOS / Linux supported. PS5 DualSense controller must be connected via USB (Bluetooth does not support speaker audio).

## Project Structure

```
├── mod_main.gd                    # Entry point: installs script extensions
├── manifest.json                  # Mod metadata
├── ds5_native.gdns/.gdnlib        # GDNative bindings
├── extensions/
│   ├── player_ext.gd              # Player extension: HP, damage, dodge, landing
│   ├── unit_vibration_ext.gd      # Unit extension: actual damage events
│   ├── weapon_vibration_ext.gd    # Weapon extension: real attack events
│   ├── sound_manager_ext.gd       # Supplemental non-positional vibration events
│   └── sound_manager_2d_ext.gd    # Supplemental positional vibration events
├── scripts/
│   ├── ds5_vibration_bus.gd       # Vibration event aggregation and routing
│   ├── ds5_haptic_library.gd      # Advanced amplitude/frequency envelopes
│   └── ds5_vibration_manager.gd   # Vibration playback/lightbar/speaker
└── gdnative/
    ├── Makefile                   # Build script
    └── src/
        ├── ds5_native.c           # C layer: HID lightbar + speaker audio
        └── ds5_haptics_win.cpp    # Windows WASAPI 4-channel haptic synthesis
```

## Vibration Patterns

| Pattern | Weak | Strong | Duration | Use Case |
|---------|------|--------|----------|----------|
| MENU_TICK | 0.15 | 0.45 | 0.06s | UI interactions |
| SHORT_PULSE | 0.10 | 0.35 | 0.02s | Light taps |
| MEDIUM_IMPACT | 0.20 | 0.55 | 0.06s | Melee / medium hits |
| HEAVY_IMPACT | 0.30 | 0.80 | 0.12s | Crits / heavy hits |
| RAMP_UP | 0.20 | 0.65 | 0.20s | Level up / pickups |
| LOW_RUMBLE | 0.10 | 0.40 | 0.30s | Sustained effects |
| EXPLOSION | 0.40 | 0.90 | 0.10s | Explosions |
| RHYTHMIC | 0.20 | 0.55 | 0.05s | Wave end |
| NOTIFICATION | 0.05 | 0.30 | 0.005s | Minor alerts |
| BURST_FIRE | 0.15 | 0.25 | 0.015s | Gun fire |
| FLAME | 0.05 | 0.10 | 0.08s | Burn effects |

## Development

### Build GDNative

```bash
cd gdnative
make windows
make macos
make linux
```

### Package & Deploy

```bash
bash deploy.sh
```

Linux builds now include speaker audio support via ALSA; Windows keeps using waveOut.

### Publish to Steam Workshop from the command line

```bash
./publish_workshop.sh "v1.2.16: release notes"
```

The script runs the full test/package pipeline first, then updates the existing Workshop item through SteamCMD. The first run may prompt for the Steam password and Steam Guard code; credentials are never stored in the repository. Override the account with `STEAM_USERNAME=account`, or use `SKIP_PACKAGE=1` when the package has already been verified.

## Technical Notes

- **Sample rate resampling**: Godot Mix Rate → 48kHz (DualSense speaker native)
- **HID lightbar control**: 63-byte USB Output Report via hidapi
- **WaveOut / ALSA streaming**: Windows uses waveOut, Linux uses ALSA, both without a ring buffer
- **AudioEffectCapture**: Attached to game's "Sound" bus for engine-side mixing
- **WASAPI shared mode**: Windows advanced haptics writes only the DualSense endpoint's rear-left/rear-right channels and leaves the existing controller-speaker path unchanged
- **Script extensions**: Hook into game scripts via ModLoader's `install_script_extension`

## License

MIT

## Acknowledgments

- [Brotato ModLoader](https://github.com/GodotModding/mod-loader)
- [hidapi](https://github.com/libusb/hidapi)
- [Godot Engine](https://godotengine.org/)
- [Nice Vibrations](https://github.com/iDreamsOfGame/NiceVibrations) haptic envelope samples (MIT; see `THIRD_PARTY_NOTICES.md`)
