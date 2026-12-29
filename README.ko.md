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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · 한국어 · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT)의 포크입니다.
> KernelSU / APatch / Magisk 모듈. 단 하나의 기능: **볼륨 다운 + 볼륨 업을 동시에 5초간 누르면**
> **기기를 완전히 삭제(wipe)**합니다.

---

## 경고 / WARNING, 다른 무엇보다 먼저 이것을 읽으십시오

**이 모듈은 기기의 모든 데이터를 파괴합니다. 그 결과는 파국적이며 되돌릴 수 없습니다.**

- "실행 취소"는 없습니다.
- 작동한 뒤에는 데이터 복구가 불가능합니다: 암호화 키가 파괴되어 내용이 수학적 잡음이 됩니다. 포렌식으로도 되살릴 수 없습니다.
- 실수로 작동시키는 것은 실제로 작동시키는 것과 정확히 같은 대가를 치릅니다: **삭제된 기기**.
- 이 모듈을 디스크를 지우는 도구와 똑같은 존중으로 다루십시오. 실제로 그런 것이기 때문입니다.

이것을 원한다고 **절대적으로 확신**하지 못한다면, **무장(arm)하지 말고 라이브 모드로 전환하지 마십시오.** 당신의 기기에 일어나는 일에 대한 책임은 오직 당신에게 있습니다.

**무장하기 전에 중요한 모든 것을 백업하십시오.** 그 후에는 할 수 없습니다.

---

## 하는 일

**무장(armed)** 상태이고 **라이브 모드(live mode)**일 때, **볼륨 다운과 볼륨 업이 HOLD_SECONDS(기본 5초) 동안 함께 눌린 것**을 감지하면 deadhand는:

1. **크립토-슈레드(Crypto-shred)**: 안드로이드 암호화 키 자료(`/data/misc/vold`의 FBE, `/metadata`의 메타데이터 키, keystore, gatekeeper)를 덮어쓰고 삭제합니다. 이로써 `userdata`는 **즉시**, 되돌릴 수 없게 읽을 수 없게 됩니다.
2. **공장 초기화(Factory reset)**: `--wipe_data` 명령을 BCB(부트로더 제어 블록, `misc` 파티션)에 기록하고 복구 모드로 재부팅하여 `userdata`를 포맷합니다.

시간이 다 되기 전에 두 키 중 하나라도 놓으면 **취소**됩니다. 누르고 있는 그 자체가 마음을 바꿀 수 있는 시간입니다.

### 왜 이 방식이고 "dd로 덮어쓰기"가 아닌가

최신 저장장치(웨어 레벨링과 오버프로비저닝이 있는 eMMC/UFS)에서는 파티션을 덮어써도 삭제가 **보장되지 않습니다**: 물리적 복사본이 `dd`의 손이 닿지 않는 곳에 남고, 느리며, 플래시를 마모시킵니다. 안드로이드 10+ (FBE / 메타데이터 암호화)에서 **고품질** 경로는 **크립토-슈레드**입니다: TEE로 감싼 AES 키를 파괴하는 것입니다. 키가 없으면 암호문은 바로 그 순간에 복구 불가능해집니다. 공장 초기화는 두 번째 메커니즘(시스템이 "모두 지우기"라 부르는 것)으로 들어옵니다. 이중 안전장치입니다.

### 왜 두 키를 누르는 방식이고 전원 버튼이 아닌가

트리거가 볼륨 조합인 것은 의도적입니다. 안드로이드 12+에서는 OS가 **전원 버튼 빠른 연타**를 **긴급 SOS** 기능에 사용합니다: 전원을 여러 번 빠르게 누르면 긴급 전화 화면이 뜹니다(그리고 긴급 전화를 걸 수 있습니다). 따라서 시스템이 누름 입력을 두고 경쟁하며, 전원 버튼은 삭제 트리거로서 신뢰할 수 없고 위험합니다. 볼륨 키는 가로채이지 않고, 화면을 끄지 않으며, 깨끗하게 읽힙니다. 지속적인 **두 버튼 누름**은 또한 어떤 단일 버튼 동작보다도 실수로 발생하기 훨씬 어렵습니다.

---

## 안전장치 (모두 기본으로 켜짐)

이 동작은 되돌릴 수 없으므로, 모듈은 **잠긴** 상태로 배포되며 위험해지려면 의도적인 단계가 필요합니다:

| 안전장치 | 기본값 | 하는 일 |
|---|---|---|
| **무장 해제(Disarmed)** (`ARMED=0`) | 켜짐 | 조합을 눌러도 **아무 일도 일어나지 않습니다**. 의도적으로 무장해야 합니다. |
| **시뮬레이션(Simulation)** (`DRY_RUN=1`) | 켜짐 | 무장 상태라도 조합은 **진동하고 "WOULD WIPE NOW"를 로그에 기록**만 합니다. 삭제 없음. |
| **두 버튼 누름(Two-button hold)** (`HOLD_SECONDS=5`) | 켜짐 | **두** 볼륨 키를 전체 시간 동안 **함께** 눌러야 합니다. 하나라도 놓으면 취소됩니다. |

모듈이 실제로 삭제하게 하려면 **의도적으로**: 무장하고 **그리고** `DRY_RUN=0`으로 설정해야 합니다. 서로 다른 두 개의 스위치이므로, 어떤 단일 사고로도 충분하지 않습니다.

두 키가 모두 눌린 것을 감지하면 기기가 한 번 진동합니다(누름이 시작되었다는 신호). 전체 시간 동안 계속 누르고 있으면 다시 진동하고 작동합니다. 놓으면 취소됩니다.

---

## 설치

1. KernelSU, APatch 또는 Magisk를 통해 zip을 설치합니다(모듈 > 저장소에서 설치).
2. 재부팅합니다. 데몬은 부팅 시 스스로 시작됩니다(단 **무장 해제** 및 **시뮬레이션** 상태로).

설치 시 아무것도 묻지 않으며, 무장되기 전까지는 아무것도 건드리지 않습니다.

---

## 사용법 (순서대로, 어떤 단계도 건너뛰지 마십시오)

### 1. 시뮬레이션에서 테스트 (라이브 모드 전 필수)

1. 관리자(KernelSU/APatch/Magisk)의 모듈 화면에 있는 **Action** 버튼으로 무장합니다. `DRY_RUN=1`이므로 안전합니다.
2. 볼륨 다운 + 볼륨 업을 동시에 5초간 누릅니다.
3. 로그를 확인합니다:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   `WOULD WIPE NOW (no action taken)`가 보여야 합니다. 그것이 나타나면 **당신의** 기기에서 감지가 작동하는 것입니다. 나타나지 않으면 로그에서 "hold ... to trigger" 줄을 확인하고 `HOLD_SECONDS`를 조정한 뒤 다시 테스트하십시오. 시뮬레이션에서 로그에 트리거가 보이는 것을 확인하지 않고는 **절대** 라이브 모드로 전환하지 마십시오.

### 2. 라이브 모드로 전환 (위험함)

시뮬레이션에서 검증한 후에만:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

이 시점부터, 모듈이 **무장** 상태일 때 조합을 HOLD_SECONDS 동안 누르면 **기기가 삭제됩니다**.

### 3. 일상적인 무장 / 무장 해제

관리자(KernelSU/APatch/Magisk)의 모듈 화면에 있는 **Action** 버튼을 사용합니다. 무장/무장 해제를 전환하고 현재 상태 + 최근 로그 줄을 보여줍니다. 위험을 감수할 만한 상황이 아닐 때는 항상 **무장 해제** 상태로 유지하십시오.

---

## 구성(Configuration)

파일: `/data/adb/deadhand/config`

| 키 | 기본값 | 설명 |
|---|---|---|
| `ARMED` | `0` | `1`은 무장합니다. Action 버튼을 선호하십시오. |
| `DRY_RUN` | `1` | `1`은 시뮬레이션(로그만). `0` = **라이브 모드, 삭제함**. |
| `HOLD_SECONDS` | `5` (≥ 3) | 작동시키기 위해 두 볼륨 키를 함께 눌러야 하는 시간. |
| `WIPE_REASON` | `deadhand` | 복구 명령에 기록되는 라벨. |

`ARMED`와 `DRY_RUN`은 즉시 적용됩니다. `HOLD_SECONDS`를 변경했나요? 재부팅하십시오(데몬은 부팅 시 읽습니다).

---

## 취소하는 방법

HOLD_SECONDS가 다 되기 전에 볼륨 키 **둘 중 하나**를 놓으십시오. 삭제는 두 키가 전체 시간 동안 함께 눌린 뒤에야 시작되며, 그 지점 이후에는 **멈출 수 없습니다**.

---

## 제거(Uninstall)

관리자에서 모듈을 제거하고 재부팅합니다. 선택적으로 상태를 삭제합니다:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## 한계와 책임

- 키 감지는 `getevent`에 의존합니다, 라이브로 전환하기 전에 **반드시** 당신의 기기에서 시뮬레이션으로 테스트하십시오. 데몬은 모든 입력 노드를 읽으므로, 어느 노드가 볼륨 키를 담당하는지 추측에 의존하지 않습니다.
- 화면이 꺼진 딥 슬립은 사용자 공간 데몬을 지연시킬 수 있습니다, 당신의 기기에서 DRY_RUN으로 제스처를 검증하는 것(화면을 끈 상태 포함)이 그곳에서 제대로 동작하는지 확인하는 방법입니다.
- BCB 기록과 크립토-슈레드는 제조사/ROM에 따라 다릅니다. 복구 공장 초기화가 실패하더라도 크립토-슈레드는 이미 데이터를 복구 불가능하게 만듭니다.
- 어떤 종류의 보증도 없습니다(LICENSE 참조). 사용은 **당신의 책임**입니다. 저자는 데이터 손실, 오용, 또는 실수로 인한 작동에 대해 책임지지 않습니다.
- 당신 것이 아닌 기기에, 또는 타인의 명시적이고 충분히 알고 있는 동의 없이 타인의 기기에 이것을 설치하지 마십시오.

---

## 크레딧

[nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop)의 **abootloop**의 포크이며, MIT 라이선스 하에 있습니다. `getevent` 키 감지 골격은 거기서 왔습니다, 두 키 누름 트리거, 크립토-슈레드, 공장 초기화, 안전장치는 이 포크의 것입니다.

## 함께 보기

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: 전역 기기 지문 / Play Integrity 스푸핑, 앱별 범위와 WebUI를 갖춘 기기 전체.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: 전적으로 WebUI에서 구동되는, root로 하는 전체 앱 및 데이터 백업과 복원.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: 독립형 root SSH 데몬(Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: 매끄러운 root 사이드로드 APK 설치기(단일/일괄/분할), KernelSU/APatch/Magisk WebUI.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: 당신의 Google 서비스(RCS, Wallet, Play Integrity 증명)를 인터넷 없이 당신의 기기에서 읽습니다.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: 각 항목을 그것을 읽을 수 있는 모든 방법으로 읽어 나란히 비교하는 기기 방법 디버거.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: KernelSU/APatch/Magisk 모듈에 내장된, 플래시 없는 증분 자가 업데이트 엔진.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: VD171 안드로이드 생태계의 본거지이자 카탈로그.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: Pixel `build.prop` 지문 데이터셋(@T3SL4의 포크).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: 작은 Go CLI에서 Telegram을 객체 저장소로 사용합니다.

## 연락처

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## 라이선스

deadhand는 상위 abootloop에서 상속된 MIT 라이선스 하에 배포됩니다. [LICENSE](LICENSE)를 참조하십시오. 어떤 종류의 보증도 없이 제공됩니다, 사용은 전적으로 당신의 책임입니다.

## 상표

Android, KernelSU, APatch, Magisk는 각각의 소유자에게 속합니다. 이 프로젝트는 독립적이며 그들과 제휴하거나 그들의 보증을 받지 않았습니다.

## 태그

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **업데이트를 받으려면 채널에 참여하세요:** @Priv8_VD https://t.me/Priv8_VD
