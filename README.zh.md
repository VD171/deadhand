<!--
  ======================================================================
   DEADHAND  ::  panic wipe
   Crypto-shred of the FBE keys + factory reset on a configurable key-hold gesture. Ships DISARMED and in DRY_RUN.

   Copyright (C) 2026  VD171
   SPDX-License-Identifier: MIT

   Fork of nedorazrab0/abootloop (MIT). Free software under the MIT license;
   see LICENSE. NO WARRANTY: use is entirely at your own risk.

   Site           : https://vd171.ru
   Site           : https://vd.priv8.ru
   Site           : https://vd171.github.io/VD-Modules/
   Source         : https://github.com/VD171/deadhand
   GitHub         : @VD171 https://github.com/VD171
   XDA-Developers : @VD171 https://xdaforums.com/m/vd171.4699873/
   Telegram       : @VD_Priv8 https://t.me/VD_Priv8
   Channel        : @Priv8_VD https://t.me/Priv8_VD
   Discord        : @VD.Priv8 https://discord.com/users/1296831918989639721
   E-mail         : vd.priv8@pm.me
  ======================================================================
-->

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · 中文

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT) 的复刻。
> KernelSU / APatch / Magisk 模块。只有一个功能：当你**同时按住音量减 + 音量加 5 秒**时，
> **清除整台设备**。

---

## 警告, 在做任何事之前先阅读此内容

**此模块会摧毁设备上的所有数据。后果是灾难性且不可逆的。**

- 没有“撤销”。
- 触发之后无法恢复数据：加密密钥被摧毁，因此内容变成数学噪声。即便是取证也无法把它找回来。
- 一次意外触发的代价与真正触发完全相同：**一台被清空的设备**。
- 请以对待擦除磁盘工具的同等敬畏来对待此模块。因为它正是这样一个工具。

如果你并非**绝对确定**想要这样，**请不要启用它，也不要将它切换到实弹模式。**
你是对设备所发生的一切负责的唯一一人。

**在启用之前，备份一切重要的东西。** 之后你将无法再备份。

---

## 它做什么

当**已启用**且处于**实弹模式**时，一旦检测到**音量减与音量加被同时按住达 HOLD_SECONDS**
（默认 5 秒），deadhand 会：

1. **密码学粉碎（crypto-shred）**：覆写并删除 Android 的加密密钥材料
   （`/data/misc/vold` 中的 FBE、`/metadata` 中的元数据密钥、keystore、gatekeeper）。
   这会使 `userdata` **瞬间**且不可逆地变得不可读。
2. **恢复出厂设置**：将 `--wipe_data` 命令写入 BCB（bootloader control block，`misc` 分区）
   并重启进入 recovery，由其格式化 `userdata`。

在时间结束前松开任一按键都会**取消**它。按住本身就是让你改变主意的窗口。

### 为什么采用这种方式，而不是“用 dd 覆写”

在现代存储（带有磨损均衡和预留空间的 eMMC/UFS）上，覆写分区**并不能**保证擦除：物理副本仍
处于 `dd` 够不到的地方，而且既慢又会磨损闪存。在 Android 10+（FBE / 元数据加密）上，**高质量**
的途径是**密码学粉碎**：摧毁由 TEE 封装的 AES 密钥。没有了密钥，密文在同一瞬间即无法恢复。
恢复出厂设置作为第二套机制介入（也就是系统所称的“清除一切”）。双重保险。

### 为什么采用双键按住，而不是电源键

触发器特意采用音量组合键。在 Android 12+ 上，操作系统会抢占**快速按下电源键**来用于其
**紧急 SOS** 功能：快速多次按下电源键会弹出紧急拨号器（并可能拨打紧急电话）。因此系统会争抢
这些按键，电源键作为清除触发器既不可靠又危险。音量键不会被拦截，不会熄灭屏幕，并且读取干净。
持续的**双键按住**也比任何单键手势远远更难被意外触发。

---

## 安全护栏（默认全部开启）

由于该操作不可逆，模块出厂时处于**锁定**状态，需要刻意的步骤才会变得危险：

| 护栏 | 默认 | 它做什么 |
|---|---|---|
| **已停用**（`ARMED=0`） | 开 | 按住组合键**什么也不做**。你必须刻意启用它。 |
| **模拟**（`DRY_RUN=1`） | 开 | 即使已启用，组合键也只会**震动并记录日志** “WOULD WIPE NOW”。不会清除。 |
| **双键按住**（`HOLD_SECONDS=5`） | 开 | 需要**两个**音量键在整段时间内**一起**按住。松开任一键即取消。 |

要让模块真正执行清除，你必须**刻意**地：启用它**并**设置 `DRY_RUN=0`。
两个独立的开关，这样任何单一的意外都不足以触发。

当设备看到两个按键都被按下时会震动一次（提示你按住已经开始）。如果你持续按住整段时间，它会
再次震动并触发。松开即取消。

---

## 安装

1. 通过 KernelSU、APatch 或 Magisk 安装该 zip（Modules > Install from storage）。
2. 重启。守护进程会在开机时自行启动（但处于**已停用**且**模拟**状态）。

它在安装时不会询问任何内容，在被启用之前不会触碰任何东西。

---

## 使用方法（按顺序进行，不要跳过任何一步）

### 1. 在模拟中测试（切换到实弹模式之前必做）

1. 用管理器（KernelSU/APatch/Magisk）中模块界面上的 **Action** 按钮启用它。
   由于 `DRY_RUN=1`，这是安全的。
2. 同时按住音量减 + 音量加 5 秒。
3. 检查日志：

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   你应当看到 `WOULD WIPE NOW (no action taken)`。如果它出现了，说明检测在**你的**设备上有效。
   如果没有出现，请在日志中查找 “hold ... to trigger” 这一行并调整 `HOLD_SECONDS`，然后再次测试。
   在模拟中没有看到日志里出现触发之前，**绝不要**切换到实弹模式。

### 2. 切换到实弹模式（危险）

仅在模拟中验证通过之后：

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

从此以后，在模块**已启用**的情况下，按住组合键达 HOLD_SECONDS 就会**清除设备**。

### 3. 日常的启用 / 停用

使用模块界面（KernelSU/APatch/Magisk）上的 **Action** 按钮。它在已启用/已停用之间切换，并显示当前状态 +
最近的日志行。只要你并未处于值得冒此风险的情境，就让它保持**已停用**。

---

## 配置

文件：`/data/adb/deadhand/config`

| 键 | 默认 | 说明 |
|---|---|---|
| `ARMED` | `0` | `1` 表示启用。推荐使用 Action 按钮。 |
| `DRY_RUN` | `1` | `1` 为模拟（只记录日志）。`0` = **实弹模式，执行清除**。 |
| `HOLD_SECONDS` | `5` (≥ 3) | 两个音量键必须一起按住多久才会触发。 |
| `WIPE_REASON` | `deadhand` | 写入 recovery 命令中的标签。 |

`ARMED` 和 `DRY_RUN` 即时生效。更改了 `HOLD_SECONDS`？请重启（守护进程在开机时读取它）。

---

## 如何取消

在 HOLD_SECONDS 结束前松开**任一**音量键。只有当两个键都一起按住了整段时间之后，清除才会开始；
过了那一刻之后它**无法被停止**。

---

## 卸载

从管理器中移除该模块并重启。可选地，清除其状态：

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## 限制与责任

- 按键检测依赖 `getevent`；在切换到实弹之前，**务必**在你的设备上以模拟方式测试。守护进程
  会读取所有输入节点，因此它不依赖于猜测哪个节点承载音量键。
- 熄屏深度睡眠可能会延迟用户空间守护进程；在你自己的设备上以 DRY_RUN 验证该手势（包括在熄屏
  状态下）是确认它在那里能正常运作的办法。
- BCB 写入与密码学粉碎因厂商/ROM 而异。即便 recovery 的恢复出厂设置失败，密码学粉碎也已使
  数据无法恢复。
- 不提供任何形式的保证（见 LICENSE）。使用**风险自负**。作者不对数据丢失、滥用或意外触发负责。
- 不要把它安装在不属于你的设备上，也不要在未经他人明确、知情同意的情况下安装到他人的设备上。

---

## 致谢

[nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop) 所作 **abootloop** 的复刻，
采用 MIT 许可证。基于 `getevent` 的按键检测框架源自那里；双键按住触发器、密码学粉碎、
恢复出厂设置以及各项安全护栏则属于本复刻。

## 另见

- **[COPG-VD](https://github.com/VD171/COPG-VD)**：全局设备指纹 / Play Integrity 伪装，面向整台设备并支持按应用范围与 WebUI。
- **[VDBackup](https://github.com/VD171/VD-Backup)**：以 root 身份完整备份与恢复应用和数据，完全从 WebUI 驱动。
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**：一个独立的 root SSH 守护进程（Dropbear）。
- **[VD-Installer](https://github.com/VD171/VD-Installer)**：一个顺畅的 root 旁加载 APK 安装器（单个/批量/split），KernelSU/APatch/Magisk WebUI。
- **[VDGoogle](https://github.com/VD171/VD-Google)**：你的 Google 服务（RCS、Wallet、Play Integrity 认证），在你的设备上无需联网即可读取。
- **[VDInfos](https://github.com/VD171/VD-Infos)**：一个设备方法调试器，通过每一种能够读取某项内容的方法来读取它，并将它们并排比较。
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**：一个无需刷机的增量自更新引擎，内嵌于 KernelSU/APatch/Magisk 模块中。
- **[VD-Modules](https://github.com/VD171/VD-Modules)**：我们的 MMRL/WebUI-X 模块仓库（从你的 root 管理器一并安装这些）。
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**：一个 Pixel `build.prop` 指纹数据集（[@T3SL4](https://github.com/0x11DFE) 的复刻）。
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**：通过一个小巧的 Go CLI 把 Telegram 当作对象存储来使用。

## 联系方式

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## 许可证

deadhand 采用 MIT 许可证授权，继承自上游 abootloop。见 [LICENSE](LICENSE)。
它按原样提供，不附带任何形式的保证；使用完全风险自负。

## 商标

Android、KernelSU、APatch 和 Magisk 归其各自所有者所有。本项目是独立的，与它们无关联，
也未获其背书。

## 标签

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **加入频道以获取更新：** @Priv8_VD https://t.me/Priv8_VD
