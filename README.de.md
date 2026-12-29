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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · Deutsch · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork von [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> KernelSU-/APatch-/Magisk-Modul. Eine einzige Funktion: **das Gerät löschen**, wenn du
> **Leiser + Lauter zusammen 5 Sekunden lang gedrückt hältst**.

---

## WARNUNG: LIES DAS, BEVOR DU IRGENDETWAS ANDERES TUST

**Dieses Modul zerstört ALLE Daten auf dem Gerät. Das Ergebnis ist KATASTROPHAL und UNUMKEHRBAR.**

- Es gibt kein "Rückgängig".
- Nach dem Auslösen ist keine Datenwiederherstellung möglich: Die
  Verschlüsselungsschlüssel werden zerstört, sodass der Inhalt zu mathematischem
  Rauschen wird. Nicht einmal Forensik holt ihn zurück.
- Ein versehentliches Auslösen kostet genau dasselbe wie ein echtes: **ein gelöschtes Gerät**.
- Behandle dieses Modul mit demselben Respekt wie ein Werkzeug, das Datenträger
  löscht. Denn genau das ist es.

Wenn du dir nicht **absolut sicher** bist, dass du das willst, **schärfe es nicht und
schalte es nicht in den Live-Modus.** Du bist die einzige Person, die dafür
verantwortlich ist, was mit deinem Gerät geschieht.

**Sichere alles Wichtige, BEVOR du es schärfst.** Danach kannst du es nicht mehr.

---

## Was es tut

Wenn es **geschärft** ist und im **Live-Modus** läuft, führt deadhand beim Erkennen von
**gleichzeitig gedrückt gehaltenem Leiser und Lauter für HOLD_SECONDS** (Standard 5 s)
Folgendes aus:

1. **Crypto-Shred**: überschreibt und löscht das Android-Verschlüsselungsschlüsselmaterial
   (FBE in `/data/misc/vold`, Metadaten-Schlüssel in `/metadata`, Keystore, Gatekeeper).
   Das macht `userdata` **sofort** und unumkehrbar unlesbar.
2. **Werksreset**: schreibt den Befehl `--wipe_data` in den BCB (Bootloader Control
   Block, `misc`-Partition) und startet in die Recovery neu, die `userdata` formatiert.

Das Loslassen einer der beiden Tasten vor Ablauf der Zeit **bricht es ab**. Das Halten
selbst ist das Zeitfenster, um es sich anders zu überlegen.

### Warum so und nicht "mit dd überschreiben"

Auf modernen Speichern (eMMC/UFS mit Wear-Leveling und Overprovisioning) garantiert das
Überschreiben der Partition **keine** Löschung: Physische Kopien bleiben außerhalb der
Reichweite von `dd`, es ist langsam und nutzt den Flash-Speicher ab. Unter Android 10+
(FBE / Metadaten-Verschlüsselung) ist der **hochwertige** Weg der **Crypto-Shred**: die
vom TEE umschlossenen AES-Schlüssel zerstören. Ohne Schlüssel ist der Chiffretext im
selben Augenblick nicht wiederherstellbar. Der Werksreset kommt als zweiter Mechanismus
hinzu (was das System "alles löschen" nennt). Doppelt hält besser.

### Warum ein Halten mit zwei Tasten und nicht die Ein-/Aus-Taste

Der Auslöser ist bewusst eine Lautstärke-Kombination. Unter Android 12+ greift das OS
**schnelle Drücke der Ein-/Aus-Taste** für seine **Notruf-SOS**-Funktion ab: mehrmaliges
schnelles Drücken der Ein-/Aus-Taste öffnet den Notruf-Wähler (und kann einen Notruf
absetzen). Das System konkurriert also um die Tastendrücke, und die Ein-/Aus-Taste ist
als Lösch-Auslöser sowohl unzuverlässig als auch gefährlich. Die Lautstärketasten werden
nicht abgefangen, schalten den Bildschirm nicht ab und werden sauber gelesen. Ein
anhaltendes **Halten mit zwei Tasten** ist zudem weitaus schwerer versehentlich
auszulösen als jede Geste mit einer einzigen Taste.

---

## Sicherheitsvorkehrungen (standardmäßig alle aktiv)

Da die Aktion unumkehrbar ist, wird das Modul **gesperrt** ausgeliefert und erfordert
bewusste Schritte, um gefährlich zu werden:

| Vorkehrung | Standard | Was sie bewirkt |
|---|---|---|
| **Entschärft** (`ARMED=0`) | aktiv | Das Halten der Kombination tut **nichts**. Du musst es bewusst schärfen. |
| **Simulation** (`DRY_RUN=1`) | aktiv | Selbst geschärft **vibriert und protokolliert** die Kombination nur "WOULD WIPE NOW". Kein Löschen. |
| **Halten mit zwei Tasten** (`HOLD_SECONDS=5`) | aktiv | Erfordert, dass **beide** Lautstärketasten die volle Zeit **zusammen** gehalten werden. Lass eine los, um abzubrechen. |

Damit das Modul tatsächlich löscht, musst du **bewusst**: es schärfen **und** `DRY_RUN=0`
setzen. Zwei getrennte Schalter, damit kein einzelnes Versehen ausreicht.

Das Gerät vibriert einmal, wenn es beide Tasten als gedrückt erkennt (dein Hinweis, dass
das Halten begonnen hat). Wenn du die volle Zeit weiter hältst, vibriert es erneut und löst
aus. Lass los, um abzubrechen.

---

## Installation

1. Installiere die ZIP über KernelSU, APatch oder Magisk (Module > Aus Speicher installieren).
2. Starte neu. Der Daemon startet beim Booten von selbst (aber **entschärft** und in **Simulation**).

Es fragt bei der Installation nichts ab und rührt nichts an, bis es geschärft wird.

---

## Verwendung (der Reihe nach, keinen Schritt überspringen)

### 1. In der Simulation testen (vor dem Live-Modus zwingend)

1. Schärfe es mit der Schaltfläche **Action** auf dem Modulbildschirm im Manager (KernelSU/APatch/Magisk).
   Da `DRY_RUN=1`, ist das sicher.
2. Halte Leiser + Lauter zusammen 5 Sekunden lang gedrückt.
3. Prüfe das Protokoll:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Du solltest `WOULD WIPE NOW (no action taken)` sehen. Wenn es erscheint, funktioniert
   die Erkennung auf **deinem** Gerät. Falls nicht, suche im Protokoll nach der Zeile
   "hold ... to trigger" und passe `HOLD_SECONDS` an, dann teste erneut. Schalte
   **niemals** in den Live-Modus, ohne den Auslöser im Protokoll in der Simulation
   gesehen zu haben.

### 2. In den Live-Modus wechseln (gefährlich)

Nur nach erfolgreicher Validierung in der Simulation:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Ab jetzt löscht das Halten der Kombination für HOLD_SECONDS bei **geschärftem** Modul
**das Gerät**.

### 3. Täglich schärfen / entschärfen

Verwende die Schaltfläche **Action** auf dem Modulbildschirm (KernelSU/APatch/Magisk). Sie schaltet
zwischen geschärft/entschärft um und zeigt den aktuellen Zustand + die letzten
Protokollzeilen. Halte es **entschärft**, wann immer du dich nicht in einer Situation
befindest, die das Risiko rechtfertigt.

---

## Konfiguration

Datei: `/data/adb/deadhand/config`

| Schlüssel | Standard | Beschreibung |
|---|---|---|
| `ARMED` | `0` | `1` schärft. Bevorzuge die Schaltfläche Action. |
| `DRY_RUN` | `1` | `1` simuliert (protokolliert nur). `0` = **Live-Modus, löscht**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Wie lange beide Lautstärketasten zusammen gehalten werden müssen, um auszulösen. |
| `WIPE_REASON` | `deadhand` | In den Recovery-Befehl geschriebene Kennzeichnung. |

`ARMED` und `DRY_RUN` wirken sofort. `HOLD_SECONDS` geändert? neu starten (der Daemon liest es beim Booten).

---

## Wie man abbricht

Lass **eine** der Lautstärketasten los, bevor HOLD_SECONDS abgelaufen ist. Das Löschen
startet erst, sobald beide Tasten die volle Zeit zusammen gehalten wurden, ab diesem
Punkt **kann es nicht mehr gestoppt werden**.

---

## Deinstallation

Entferne das Modul im Manager und starte neu. Optional kannst du den Zustand löschen:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Einschränkungen und Verantwortung

- Die Tastenerkennung stützt sich auf `getevent`, teste **immer** in der Simulation auf
  deinem Gerät, bevor du live gehst. Der Daemon liest alle Eingabe-Nodes, sodass er nicht
  darauf angewiesen ist zu raten, welcher Node die Lautstärketasten führt.
- Tiefschlaf bei ausgeschaltetem Bildschirm kann einen Userspace-Daemon verzögern, die
  Geste in DRY_RUN auf deinem eigenen Gerät zu validieren (auch bei ausgeschaltetem
  Bildschirm) ist der Weg, um zu bestätigen, dass sie sich dort korrekt verhält.
- BCB-Schreiben und Crypto-Shred unterscheiden sich je nach Hersteller/ROM. Der
  Crypto-Shred macht die Daten bereits unwiederbringlich, selbst wenn der Werksreset in
  der Recovery fehlschlägt.
- Es gibt keinerlei Garantie (siehe LICENSE). Die Nutzung erfolgt **auf eigenes Risiko**.
  Der Autor ist nicht verantwortlich für Datenverlust, Missbrauch oder versehentliches
  Auslösen.
- Installiere dies nicht auf einem Gerät, das nicht dir gehört, und auch nicht auf dem
  Gerät einer anderen Person ohne deren ausdrückliche, informierte Zustimmung.

---

## Danksagungen

Fork von **abootloop** von [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop),
unter der MIT-Lizenz. Das Gerüst zur Tastenerkennung per `getevent` stammt von dort, der
Auslöser durch Halten mit zwei Tasten, der Crypto-Shred, der Werksreset und die
Sicherheitsvorkehrungen gehören zu diesem Fork.

## Siehe auch

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: Fälschung des globalen Geräte-Fingerabdrucks / Play Integrity, geräteweit mit Geltungsbereich pro App und einer WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: vollständige App- und Datensicherung und -wiederherstellung als Root, komplett über eine WebUI gesteuert.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: ein eigenständiger SSH-Daemon mit Root (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: ein reibungsloser Root-Sideload-APK-Installer (einzeln/Stapel/Split), WebUI für KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: deine Google-Dienste (RCS, Wallet, Play-Integrity-Attestierungen), ohne Internet auf deinem Gerät gelesen.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: ein Debugger für Gerätemethoden, der jedes Element über jede Methode liest, die es lesen kann, und sie nebeneinander vergleicht.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: eine flashlose, inkrementelle Selbstaktualisierungs-Engine, eingebettet in KernelSU/APatch/Magisk-Module.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: die Heimat und der Katalog des Android-Ökosystems von VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: ein Datensatz von Pixel-`build.prop`-Fingerabdrücken (Fork von [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: nutze Telegram als Objektspeicher über eine winzige Go-CLI.

## Kontakte

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Lizenz

deadhand steht unter der MIT-Lizenz, geerbt vom Upstream-abootloop. Siehe [LICENSE](LICENSE).
Es wird OHNE JEGLICHE GARANTIE bereitgestellt, die Nutzung erfolgt vollständig auf eigenes Risiko.

## Markenzeichen

Android, KernelSU, APatch und Magisk gehören ihren jeweiligen Eigentümern. Dieses Projekt
ist unabhängig und weder mit ihnen verbunden noch von ihnen unterstützt.

## Schlagwörter

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Tritt dem Kanal für Updates bei:** @Priv8_VD https://t.me/Priv8_VD
