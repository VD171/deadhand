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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · Nederlands · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork van [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> KernelSU / APatch / Magisk-module. Eén enkele functie: **het apparaat wissen** wanneer je
> **Volume-omlaag + Volume-omhoog samen 5 seconden ingedrukt houdt**.

---

## WAARSCHUWING / WARNING, LEES DIT VOOR AL HET ANDERE

**Deze module vernietigt ALLE gegevens op het apparaat. Het resultaat is CATASTROFAAL en ONOMKEERBAAR.**

- Er is geen "ongedaan maken".
- Er is geen gegevensherstel nadat het is afgegaan: de versleutelingssleutels worden vernietigd, zodat de inhoud wiskundige ruis wordt. Zelfs forensisch onderzoek krijgt het niet terug.
- Een onbedoelde activering kost precies wat een echte kost: **een gewist apparaat**.
- Behandel deze module met hetzelfde respect als een hulpmiddel dat schijven wist. Want dat is wat het is.

Als je er niet **absoluut zeker** van bent dat je dit wilt, **schakel het dan niet scherp en zet het niet in de live-modus.** Jij bent de enige verantwoordelijke voor wat er met je apparaat gebeurt.

**Maak een back-up van alles wat belangrijk is VOORDAT je het scherp schakelt.** Daarna kun je dat niet meer.

---

## Wat het doet

Wanneer het **scherp geschakeld (armed)** is en in de **live-modus**, en het detecteert dat **Volume-omlaag en Volume-omhoog HOLD_SECONDS lang samen ingedrukt worden gehouden** (standaard 5 s), dan doet deadhand:

1. **Crypto-shred**: overschrijft en verwijdert het sleutelmateriaal van de Android-versleuteling (FBE in `/data/misc/vold`, metadatasleutel in `/metadata`, keystore, gatekeeper). Dit maakt `userdata` **onmiddellijk** en onomkeerbaar onleesbaar.
2. **Fabrieksreset**: schrijft het commando `--wipe_data` in de BCB (bootloader control block, `misc`-partitie) en herstart naar recovery, die `userdata` formatteert.

Een van beide toetsen loslaten voordat de tijd om is **annuleert** het. Het ingedrukt houden zelf is het venster om je te bedenken.

### Waarom op deze manier, en niet "overschrijven met dd"

Op moderne opslag (eMMC/UFS met wear-leveling en overprovisioning) garandeert het overschrijven van de partitie **geen** wissing: fysieke kopieën blijven buiten het bereik van `dd`, het is traag en het verslijt de flash. Op Android 10+ (FBE / metadata-versleuteling) is de **kwaliteits**weg de **crypto-shred**: vernietig de AES-sleutels die door de TEE zijn ingepakt. Zonder sleutel is de cijfertekst op datzelfde moment onherstelbaar. De fabrieksreset komt erbij als een tweede mechanisme (wat het systeem "alles wissen" noemt). Dubbel beveiligd.

### Waarom een tweetoetsgreep, en niet Aan/uit

De trigger is met opzet een volumecombinatie. Op Android 12+ grijpt het OS **snelle drukken op Aan/uit** voor de functie **Noodhulp SOS**: meerdere keren snel op Aan/uit drukken opent de noodkiezer (en kan een noodoproep plaatsen). Het systeem concurreert dus om de drukken en Aan/uit is zowel onbetrouwbaar als gevaarlijk als wistrigger. De volumetoetsen worden niet onderschept, zetten het scherm niet uit en worden schoon uitgelezen. Een aanhoudende **tweeknopsgreep** is ook veel moeilijker per ongeluk te raken dan welk eentoetsgebaar dan ook.

---

## Veiligheidsvergrendelingen (allemaal standaard aan)

Omdat de actie onomkeerbaar is, wordt de module **vergrendeld** geleverd en zijn er bewuste stappen nodig om gevaarlijk te worden:

| Vergrendeling | Standaard | Wat het doet |
|---|---|---|
| **Niet scherp (Disarmed)** (`ARMED=0`) | aan | De combinatie ingedrukt houden doet **niets**. Je moet het bewust scherp schakelen. |
| **Simulatie (Simulation)** (`DRY_RUN=1`) | aan | Zelfs scherp geschakeld laat de combinatie alleen **trillen en logt** "WOULD WIPE NOW". Geen wissing. |
| **Tweeknopsgreep (Two-button hold)** (`HOLD_SECONDS=5`) | aan | Vereist **beide** volumetoetsen de volledige tijd **samen** ingedrukt. Laat er een los om te annuleren. |

Om de module echt te laten wissen moet je, **met opzet**: hem scherp schakelen **en** `DRY_RUN=0` instellen. Twee aparte schakelaars, zodat geen enkel ongeluk op zich genoeg is.

Het apparaat trilt één keer wanneer het beide toetsen omlaag ziet gaan (je signaal dat de greep is begonnen). Als je de volledige tijd ingedrukt blijft houden, trilt het opnieuw en gaat het af. Loslaten om te annuleren.

---

## Installatie

1. Installeer de zip via KernelSU, APatch of Magisk (Modules > Installeren vanaf opslag).
2. Herstart. De daemon start vanzelf bij het opstarten (maar **niet scherp** en in **simulatie**).

Het vraagt niets tijdens de installatie en raakt niets aan totdat het scherp is geschakeld.

---

## Gebruik (op volgorde, sla geen stap over)

### 1. Testen in simulatie (verplicht vóór de live-modus)

1. Schakel het scherp met de knop **Action** op het modulescherm in de manager (KernelSU/APatch/Magisk). Omdat `DRY_RUN=1`, is dit veilig.
2. Houd Volume-omlaag + Volume-omhoog 5 seconden samen ingedrukt.
3. Controleer het log:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Je zou `WOULD WIPE NOW (no action taken)` moeten zien. Als het verschijnt, werkt de detectie op **jouw** apparaat. Zo niet, controleer dan het log op de regel "hold ... to trigger" en pas `HOLD_SECONDS` aan, en test opnieuw. Schakel **nooit** over naar de live-modus zonder de trigger in het log in simulatie te hebben gezien.

### 2. Overschakelen naar de live-modus (gevaarlijk)

Pas nadat je het in simulatie hebt gevalideerd:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Vanaf nu, met de module **scherp geschakeld**, **wist** het de combinatie HOLD_SECONDS lang ingedrukt houden **het apparaat**.

### 3. Dagelijks scherp schakelen / uitschakelen

Gebruik de knop **Action** op het modulescherm (KernelSU/APatch/Magisk). Deze wisselt tussen scherp/niet scherp en toont de huidige staat + de laatste logregels. Houd het **niet scherp** wanneer je niet in een situatie zit die het risico rechtvaardigt.

---

## Configuratie

Bestand: `/data/adb/deadhand/config`

| Sleutel | Standaard | Beschrijving |
|---|---|---|
| `ARMED` | `0` | `1` schakelt scherp. Geef de voorkeur aan de Action-knop. |
| `DRY_RUN` | `1` | `1` simuleert (logt alleen). `0` = **live-modus, wist**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Hoe lang beide volumetoetsen samen ingedrukt moeten blijven om af te gaan. |
| `WIPE_REASON` | `deadhand` | Label dat in het recovery-commando wordt geschreven. |

`ARMED` en `DRY_RUN` worden direct van kracht. `HOLD_SECONDS` gewijzigd? herstart (de daemon leest het bij het opstarten).

---

## Hoe te annuleren

Laat **een van beide** volumetoetsen los voordat HOLD_SECONDS om is. De wissing begint pas zodra beide toetsen de volledige tijd samen ingedrukt zijn gehouden, na dat punt **kan het niet meer worden gestopt**.

---

## Verwijderen

Verwijder de module in de manager en herstart. Optioneel, wis de staat:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Beperkingen en verantwoordelijkheid

- Toetsdetectie steunt op `getevent`, test **altijd** in simulatie op je apparaat voordat je live gaat. De daemon leest alle invoernodes, dus hij hoeft niet te raden welke node de volumetoetsen draagt.
- Diepe slaap met het scherm uit kan een userspace-daemon vertragen, het gebaar in DRY_RUN op je eigen apparaat valideren (ook met het scherm uit) is de manier om te bevestigen dat het zich daar gedraagt.
- BCB-schrijven en crypto-shred verschillen per fabrikant/ROM. Crypto-shred maakt de gegevens al onherstelbaar, zelfs als de fabrieksreset van recovery mislukt.
- Er is geen enkele garantie (zie LICENSE). Gebruik is **op eigen risico**. De auteur is niet verantwoordelijk voor gegevensverlies, misbruik of onbedoelde activering.
- Installeer dit niet op een apparaat dat niet van jou is, noch op het apparaat van iemand anders zonder hun uitdrukkelijke, geïnformeerde toestemming.

---

## Credits

Fork van **abootloop** door [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop), onder de MIT-licentie. Het `getevent`-steiger voor toetsdetectie komt daarvandaan, de tweetoetsgreep-trigger, de crypto-shred, de fabrieksreset en de veiligheidsvergrendelingen horen bij deze fork.

## Zie ook

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: globale apparaatvingerafdruk / Play Integrity-spoofing, voor het hele apparaat met bereik per app en een WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: volledige back-up en herstel van apps en gegevens als root, volledig aangestuurd vanuit een WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: een standalone geroote SSH-daemon (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: een wrijvingsloze root-sideload-APK-installer (enkel/batch/split), KernelSU/APatch/Magisk WebUI.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: je Google-diensten (RCS, Wallet, Play Integrity-attestaties), op je apparaat gelezen zonder internet.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: een apparaatmethode-debugger die elk item leest via elke methode die het kan lezen en ze naast elkaar vergelijkt.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: een flashloze, incrementele zelfupdate-engine ingebed in KernelSU/APatch/Magisk-modules.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: de thuisbasis en catalogus van het Android-ecosysteem van VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: een dataset van Pixel `build.prop`-vingerafdrukken (fork van [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: gebruik Telegram als objectopslag vanuit een kleine Go-CLI.

## Contacten

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Licentie

deadhand is gelicentieerd onder de MIT-licentie, geërfd van upstream abootloop. Zie [LICENSE](LICENSE). Het wordt GELEVERD ZONDER ENIGE GARANTIE, gebruik is volledig op eigen risico.

## Handelsmerken

Android, KernelSU, APatch en Magisk behoren toe aan hun respectieve eigenaren. Dit project is onafhankelijk en niet verbonden met of goedgekeurd door hen.

## Labels

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Word lid van het kanaal voor updates:** @Priv8_VD https://t.me/Priv8_VD
