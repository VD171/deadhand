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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · 日本語 · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop)（MIT）のフォーク。
> KernelSU / APatch / Magisk モジュール。唯一の機能: **音量ダウン + 音量アップを一緒に5秒間押し続ける**と
> **デバイスを消去する**。

---

## 警告, 何よりも先にこれを読むこと

**このモジュールはデバイス上のすべてのデータを破壊します。その結果は破滅的かつ不可逆です。**

- 「元に戻す」はありません。
- 発動後のデータ復旧はありません: 暗号化キーが破壊されるため、内容は数学的なノイズになります。
  フォレンジックでも取り戻せません。
- 誤った発動も本物の発動とまったく同じ代償を払います: **消去されたデバイス。**
- ディスクを消去するツールと同じ敬意をもってこのモジュールを扱ってください。それがまさにこれだから
  です。

**絶対に確信**がないのであれば、**アーム（有効化）せず、ライブモードに切り替えないでください。**
あなたのデバイスに起きることについて責任を負うのは、あなた一人だけです。

**アームする前に、大切なものはすべてバックアップしてください。** 後ではできません。

---

## 何をするか

**アーム済み**かつ**ライブモード**のとき、**音量ダウンと音量アップが HOLD_SECONDS（デフォルト5秒）
一緒に押し続けられた**ことを検出すると、deadhand は:

1. **Crypto-shred（暗号鍵の細断）**: Android の暗号化キー素材を上書きして削除します
   （`/data/misc/vold` の FBE、`/metadata` のメタデータキー、keystore、gatekeeper）。
   これにより `userdata` は**即座に**、不可逆に読み取り不能になります。
2. **工場出荷時リセット**: `--wipe_data` コマンドを BCB（bootloader control block、`misc` パーティ
   ション）に書き込み、recovery に再起動し、recovery が `userdata` をフォーマットします。

時間切れ前にどちらかのキーを離すと**キャンセル**されます。押し続けること自体が、考え直すための猶予
となります。

### なぜこの方法で、「dd で上書き」ではないのか

最新のストレージ（ウェアレベリングとオーバープロビジョニングを備えた eMMC/UFS）では、パーティショ
ンを上書きしても消去は**保証されません**: 物理的なコピーが `dd` の手の届かないところに残り、遅く、
フラッシュを摩耗させます。Android 10+（FBE / メタデータ暗号化）では、**質の高い**経路は
**crypto-shred** です: TEE によってラップされた AES キーを破壊します。キーがなければ、暗号文は同じ
瞬間に復元不能になります。工場出荷時リセットは第二の仕組みとして入ります（システムが「すべて消去」
と呼ぶもの）。二重の安全策です。

### なぜ2キーの長押しで、電源ボタンではないのか

トリガーが音量の組み合わせなのは意図的です。Android 12+ では、OS は**緊急 SOS** 機能のために**電源
ボタンの素早い連打**を奪います: 電源を素早く数回押すと緊急ダイヤラーが現れます（緊急通報を発信する
こともあります）。そのためシステムが押下を奪い合い、電源は消去トリガーとして信頼性が低く、かつ危険
です。音量キーは横取りされず、画面を消灯させず、きれいに読み取れます。持続的な**2ボタンの長押し**は、
どんな単一ボタンのジェスチャーよりも誤って行うのがはるかに困難でもあります。

---

## セーフガード（すべてデフォルトで有効）

この操作は不可逆であるため、モジュールは**ロックされた**状態で出荷され、危険になるには意図的な手順
を必要とします:

| セーフガード | デフォルト | 何をするか |
|---|---|---|
| **解除済み**（`ARMED=0`） | 有効 | 組み合わせを押し続けても**何も起きません**。意図的にアームする必要があります。 |
| **シミュレーション**（`DRY_RUN=1`） | 有効 | アーム済みでも、組み合わせは「WOULD WIPE NOW」を**振動させてログに記録する**だけ。消去はありません。 |
| **2ボタンの長押し**（`HOLD_SECONDS=5`） | 有効 | **両方**の音量キーを全時間**一緒に**押し続ける必要があります。どちらかを離すとキャンセル。 |

モジュールが実際に消去するには、**意図的に**: アームし、**かつ** `DRY_RUN=0` に設定する必要があり
ます。2つの別個のスイッチであり、単一の事故だけでは不十分です。

デバイスは両方のキーが押されたのを検知すると一度振動します（長押しが始まったという合図です）。全時
間押し続けると再び振動して発動します。キャンセルするには離してください。

---

## インストール

1. KernelSU、APatch または Magisk 経由で zip をインストールします（Modules > Install from storage）。
2. 再起動します。デーモンは起動時に自動で開始します（ただし**解除済み**かつ**シミュレーション**）。

インストール時には何も尋ねず、アームされるまで何にも手を付けません。

---

## 使い方（順番どおりに、手順を飛ばさないこと）

### 1. シミュレーションでのテスト（ライブモードの前に必須）

1. マネージャ（KernelSU/APatch/Magisk）のモジュール画面にある **Action** ボタンでアームします。
   `DRY_RUN=1` なので、これは安全です。
2. 音量ダウン + 音量アップを一緒に5秒間押し続けます。
3. ログを確認します:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   `WOULD WIPE NOW (no action taken)` が表示されるはずです。表示されれば、検出は**あなたの**デバ
   イスで機能しています。表示されない場合は、ログで「hold ... to trigger」の行を確認して
   `HOLD_SECONDS` を調整し、再度テストしてください。シミュレーションでログにトリガーを確認せずに、
   **決して**ライブモードへ切り替えないでください。

### 2. ライブモードへ切り替える（危険）

シミュレーションで検証した後にのみ:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

これ以降、モジュールが**アーム済み**の状態で組み合わせを HOLD_SECONDS 押し続けると**デバイスを消去
します**。

### 3. 日常でのアーム / 解除

モジュール画面（KernelSU/APatch/Magisk）の **Action** ボタンを使います。アーム済み/解除済みを切り替え、現在の
状態 + 直近のログ行を表示します。リスクを正当化する状況にないときは常に**解除済み**にしておいてく
ださい。

---

## 設定

ファイル: `/data/adb/deadhand/config`

| キー | デフォルト | 説明 |
|---|---|---|
| `ARMED` | `0` | `1` でアーム。Action ボタンを推奨します。 |
| `DRY_RUN` | `1` | `1` でシミュレート（ログのみ）。`0` = **ライブモード、消去する**。 |
| `HOLD_SECONDS` | `5` (≥ 3) | 発動のために両方の音量キーを一緒に押し続ける時間。 |
| `WIPE_REASON` | `deadhand` | recovery コマンドに書き込まれるラベル。 |

`ARMED` と `DRY_RUN` は即時に反映されます。`HOLD_SECONDS` を変更した? 再起動してください（デーモン
は起動時に読み込みます）。

---

## キャンセルの方法

HOLD_SECONDS が切れる前に**どちらか**の音量キーを離してください。消去は両方のキーが全時間一緒に押
し続けられて初めて始まります。その時点を過ぎると**止めることはできません**。

---

## アンインストール

マネージャからモジュールを削除して再起動します。必要に応じて、状態を消去します:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## 制限事項と責任

- キー検出は `getevent` に依存します。ライブにする前に、**必ず**自分のデバイスでシミュレーション
  でテストしてください。デーモンはすべての入力ノードを読むため、どのノードが音量キーを伝えるかを推
  測することに依存しません。
- 画面オフのディープスリープはユーザースペースのデーモンを遅延させることがあります。自分自身のデバ
  イスで（画面オフを含めて）DRY_RUN でジェスチャーを検証することが、そこで正しく動作することを確認
  する方法です。
- BCB の書き込みと crypto-shred は製造元/ROM によって異なります。recovery の工場出荷時リセットが失
  敗しても、crypto-shred はすでにデータを復元不能にします。
- いかなる種類の保証もありません（LICENSE を参照）。使用は**自己責任**です。作者はデータの損失、誤
  用、または偶発的な発動について責任を負いません。
- 自分のものではないデバイスや、明示的かつ説明を受けたうえでの同意なしに他人のデバイスへ、これをイ
  ンストールしないでください。

---

## クレジット

[nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop) による **abootloop** のフォー
クで、MIT ライセンスのもとにあります。`getevent` キー検出の土台はそこから来ています。2キー長押しト
リガー、crypto-shred、工場出荷時リセット、セーフガードはこのフォークに属します。

## 関連項目

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: グローバルなデバイスフィンガープリント / Play Integrity のなりすまし、アプリごとのスコープと WebUI を備えたデバイス全体向け。
- **[VDBackup](https://github.com/VD171/VD-Backup)**: root としてのアプリとデータの完全なバックアップと復元、すべて WebUI から操作。
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: 単体で動作する rooted SSH デーモン（Dropbear）。
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: 摩擦のない root sideload APK インストーラー（単体/バッチ/split）、KernelSU/APatch/Magisk WebUI。
- **[VDGoogle](https://github.com/VD171/VD-Google)**: あなたの Google サービス（RCS、Wallet、Play Integrity の証明）を、インターネットなしでデバイス上で読み取り。
- **[VDInfos](https://github.com/VD171/VD-Infos)**: 各項目をそれを読み取れるあらゆる方法で読み取り、並べて比較するデバイスメソッドデバッガー。
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: KernelSU/APatch/Magisk モジュールに組み込まれる、フラッシュ不要の増分自己更新エンジン。
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: VD171のAndroidエコシステムの拠点でありカタログ.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: Pixel の `build.prop` フィンガープリントのデータセット（[@T3SL4](https://github.com/0x11DFE) のフォーク）。
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: 小さな Go CLI から Telegram をオブジェクトストアとして使用。

## 連絡先

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## ライセンス

deadhand は、上流の abootloop から継承した MIT ライセンスのもとでライセンスされています。[LICENSE](LICENSE) を参照してください。
いかなる種類の保証もなく提供されます。使用は完全に自己責任です。

## 商標

Android、KernelSU、APatch、Magisk はそれぞれの所有者に帰属します。本プロジェクトは独立しており、
これらと提携しておらず、これらによる推奨も受けていません。

## タグ

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **更新はチャンネルに参加してください：** @Priv8_VD https://t.me/Priv8_VD
