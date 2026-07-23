# DS5VibrationAndAudio

[![ModLoader](https://img.shields.io/badge/ModLoader-6.2.0-blue)](https://github.com/GodotModding/mod-loader)
[![Brotato](https://img.shields.io/badge/Brotato-1.1.15.4-green)](https://store.steampowered.com/app/1942280/Brotato/)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux-lightgrey)]()

为 Brotato 添加 PS5 DualSense 手柄的 **事件驱动震动**、**自适应灯条**和 **手柄扬声器音效**支持。
在设置页新增独立配置 tab，支持中文和英文。

## 功能

### 🎮 事件驱动震动
- **独立震动总线**：震动由武器、实际伤害、玩家和 UI 事件触发，不再依赖音效文件名
- **Windows 高级触觉**：每个 USB DualSense 通过自己的 WASAPI 四声道端点驱动左右触觉执行器；多手柄按 Windows Container ID 精确关联 HID 与音频设备
- **精细波形**：菜单、近战、枪械、火焰、爆炸和落地使用不同的振幅/频率包络，而不是只切换两个电机强度
- **命中聚合**：同一次攻击命中的伤害、敌人数和击杀数合并计算；近战横扫命中一群敌人会产生更强反馈
- **成长归一化**：按当前伤害、暴击期望、弹丸数和完整攻击周期计算理论 DPS，再用本次伤害占一次攻击预算的比例决定冲击强度；不使用会在后期失效的固定伤害阈值
- **按玩家归属**：战斗事件携带真实 `player_index`，只震发起攻击或受到伤害的玩家手柄
- **武器分类**：近战、远程、火焰和爆炸使用不同震动模式
- **多阶段序列**：降落伞着陆、游泳着陆等定制序列
- **智能冷却**：5ms 冷却 + 动态破冷却机制，防止震动堆叠
- **直接伤害震动**：强度按 DPS 归一化后的实际伤害占比、命中人数系数和击杀数缩放
- **事件定位**：命中事件按相对玩家的左右位置分配触觉能量，与声音定位完全解耦

### 💡 自适应灯条
- **HP 颜色渐变**：满血绿色 → 半血黄色 → 低血红色
- **心跳脉冲**：HP ≤ 25% 启动，频率随血量变化（1Hz → 4Hz）
- **呼吸灯**：待机时 0.5Hz 正弦波微变
- **效果叠加**：受伤闪白、护盾闪黄、闪避闪蓝，带 alpha 衰减
- **水熊虫检测**：持有水熊虫时灯条变紫色，丢失后恢复
- **平滑过渡**：所有颜色 5x lerp，无瞬间跳变

### 🔊 手柄扬声器音效
- 通过 AudioEffectCapture 挂载到游戏 "Sound" 音频总线
- Godot 引擎自动混音，48kHz 重采样输出到 DualSense 扬声器
- 流式 waveOut 播放，低延迟

## 安装

### 通过 Steam Workshop（推荐）

1. 安装 [Brotato ModLoader](https://github.com/GodotModding/mod-loader) (≥ 6.2.0)
2. 在 [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3758164899) 订阅本 Mod
3. 启动游戏，ModLoader 会自动加载

### 手动安装

1. 安装 [Brotato ModLoader](https://github.com/GodotModding/mod-loader) (≥ 6.2.0)
2. 从 [GitHub Releases](https://github.com/wangerry/brotato-dualsense-plus/releases) 下载 `wangerry-DualSensePlus.zip`
3. 将 zip 放入 Brotato 的 `mods` 目录
4. 启动游戏

> **注意：** 支持 Windows / macOS / Linux。需通过 USB 连接 PS5 DualSense 手柄（蓝牙不支持扬声器）。

## 项目结构

```
├── mod_main.gd                    # 入口：安装脚本扩展
├── manifest.json                  # Mod 元数据
├── ds5_native.gdns/.gdnlib        # GDNative 绑定
├── extensions/
│   ├── player_ext.gd              # Player 扩展：HP、受伤、闪避、落地
│   ├── unit_vibration_ext.gd      # Unit 扩展：实际伤害事件
│   ├── weapon_vibration_ext.gd    # Weapon 扩展：真实攻击事件
│   ├── sound_manager_ext.gd       # 非定位声音的补充震动事件
│   └── sound_manager_2d_ext.gd    # 定位声音的补充震动事件
├── scripts/
│   ├── ds5_vibration_bus.gd       # 震动事件聚合与分发
│   ├── ds5_haptic_library.gd      # 高级触觉振幅/频率包络
│   └── ds5_vibration_manager.gd   # 震动播放/灯条/扬声器管理
└── gdnative/
    ├── Makefile                   # 编译脚本
    └── src/
        ├── ds5_native.c           # C 层：HID 灯条控制 + 扬声器音频
        └── ds5_haptics_win.cpp    # Windows WASAPI 四声道触觉合成
```

## 震动模式

| 模式 | weak | strong | 时长 | 用途 |
|------|------|--------|------|------|
| MENU_TICK | 0.15 | 0.45 | 0.06s | UI 交互 |
| SHORT_PULSE | 0.10 | 0.35 | 0.02s | 轻击 |
| MEDIUM_IMPACT | 0.20 | 0.55 | 0.06s | 近战/中击 |
| HEAVY_IMPACT | 0.30 | 0.80 | 0.12s | 暴击/重击 |
| RAMP_UP | 0.20 | 0.65 | 0.20s | 升级/拾取 |
| LOW_RUMBLE | 0.10 | 0.40 | 0.30s | 持续效果 |
| EXPLOSION | 0.40 | 0.90 | 0.10s | 爆炸 |
| RHYTHMIC | 0.20 | 0.55 | 0.05s | 波次结束 |
| NOTIFICATION | 0.05 | 0.30 | 0.005s | 提示 |
| BURST_FIRE | 0.15 | 0.25 | 0.015s | 枪械连射 |
| FLAME | 0.05 | 0.10 | 0.08s | 燃烧效果 |

## 开发

### 编译 GDNative

```bash
cd gdnative
make windows
make macos
make linux
```

### 打包部署

```bash
bash deploy.sh
```

Linux 版现在也支持扬声器音效，底层走 ALSA；Windows 版继续使用 waveOut。

### Steam Workshop 命令行发布

```bash
./publish_workshop.sh "v1.2.16: 本次更新说明"
```

脚本会先运行完整测试并重新打包，再通过 SteamCMD 更新现有 Workshop 项目。首次运行可能要求输入 Steam 密码和 Steam Guard 验证码，凭据不会写入仓库。可通过 `STEAM_USERNAME=账户名` 指定账号；已确认包无变化时可加 `SKIP_PACKAGE=1` 跳过测试和打包。

## 技术要点

- **采样率重采样**：Godot Mix Rate → 48kHz（DualSense 扬声器原生采样率）
- **HID 灯条控制**：通过 hidapi 发送 63 字节 USB Output Report
- **waveOut / ALSA 流式播放**：Windows 走 waveOut，Linux 走 ALSA，都是直排播放
- **AudioEffectCapture**：挂载到游戏 "Sound" 音频总线，引擎自动混音
- **WASAPI 共享模式**：Windows 高级触觉只写 DualSense 端点的后置左/右声道，不改动现有手柄扬声器链路
- **脚本扩展**：通过 ModLoader 的 `install_script_extension` 钩住游戏脚本

## 许可证

MIT

## 致谢

- [Brotato ModLoader](https://github.com/GodotModding/mod-loader)
- [hidapi](https://github.com/libusb/hidapi)
- [Godot Engine](https://godotengine.org/)
- [Nice Vibrations](https://github.com/iDreamsOfGame/NiceVibrations) 触觉包络样本（MIT，详见 `THIRD_PARTY_NOTICES.md`）
