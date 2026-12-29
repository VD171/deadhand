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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · Svenska · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork av [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> KernelSU-/APatch-/Magisk-modul. En enda funktion: **radera enheten** när du
> **håller Volym ned + Volym upp intryckta tillsammans i 5 sekunder**.

---

## VARNING, LÄS DETTA INNAN NÅGOT ANNAT

**Denna modul förstör ALL data på enheten. Resultatet är KATASTROFALT och OÅTERKALLELIGT.**

- Det finns ingen "ångra".
- Det går inte att återställa data efter att den utlösts: krypteringsnycklarna förstörs, så
  innehållet blir matematiskt brus. Inte ens forensik får tillbaka det.
- En oavsiktlig utlösning kostar exakt vad en riktig gör: **en raderad enhet**.
- Behandla denna modul med samma respekt som ett verktyg som raderar diskar. För det är vad
  det är.

Om du inte är **helt säker** på att du vill ha detta, **aktivera den inte och växla den inte
till skarpt läge.** Du är den enda som ansvarar för vad som händer med din enhet.

**Säkerhetskopiera allt som betyder något INNAN du aktiverar.** Efteråt går det inte.

---

## Vad den gör

När den är **aktiverad** och i **skarpt läge**, vid detektering av **Volym ned och Volym upp
intryckta tillsammans i HOLD_SECONDS** (standard 5 s), gör deadhand:

1. **Kryptoförstörelse**: skriver över och raderar Androids krypteringsnyckelmaterial
   (FBE i `/data/misc/vold`, metadatanyckel i `/metadata`, keystore, gatekeeper).
   Detta gör `userdata` oläsbart **omedelbart** och oåterkalleligt.
2. **Fabriksåterställning**: skriver kommandot `--wipe_data` till BCB (bootloader control
   block, partitionen `misc`) och startar om till recovery, som formaterar `userdata`.

Att släppa någon av tangenterna innan tiden är ute **avbryter** den. Själva nedhållningen är
fönstret för att ändra dig.

### Varför på detta sätt, och inte "skriva över med dd"

På modern lagring (eMMC/UFS med wear-leveling och överprovisionering) garanterar överskrivning
av partitionen **inte** radering: fysiska kopior förblir utom räckhåll för `dd`, det är
långsamt och sliter på flashminnet. På Android 10+ (FBE / metadatakryptering) är
**kvalitetsvägen** **kryptoförstörelse**: förstör AES-nycklarna som är inkapslade av TEE. Utan
nyckel är chiffertexten oåterställbar i samma ögonblick. Fabriksåterställningen kommer in som
en andra mekanism (det systemet kallar "radera allt"). Dubbel säkerhet.

### Varför en nedhållning med två tangenter, och inte Power

Utlösaren är en volymkombination med avsikt. På Android 12+ fångar operativsystemet **snabba
tryck på Power** för sin funktion **Nödlarm SOS**: att trycka på Power flera gånger snabbt
öppnar nödnummerslagaren (och kan ringa ett nödsamtal). Så systemet konkurrerar om trycken och
Power är både opålitlig och farlig som utlösare för radering. Volymtangenterna fångas inte upp,
släcker inte skärmen och läses rent. En ihållande **nedhållning med två knappar** är också
mycket svårare att råka utlösa än någon gest med en enda knapp.

---

## Säkerhetsspärrar (alla på som standard)

Eftersom åtgärden är oåterkallelig levereras modulen **låst** och kräver avsiktliga steg för
att bli farlig:

| Spärr | Standard | Vad den gör |
|---|---|---|
| **Avaktiverad** (`ARMED=0`) | på | Att hålla kombinationen gör **ingenting**. Du måste aktivera den med avsikt. |
| **Simulering** (`DRY_RUN=1`) | på | Även aktiverad får kombinationen enheten att bara **vibrera och logga** "WOULD WIPE NOW". Ingen radering. |
| **Nedhållning med två knappar** (`HOLD_SECONDS=5`) | på | Kräver att **båda** volymtangenterna hålls **tillsammans** hela tiden. Släpp någon av dem för att avbryta. |

För att modulen faktiskt ska radera måste du, **med avsikt**: aktivera den **och** sätta
`DRY_RUN=0`. Två separata brytare, så att ingen enskild olycka räcker.

Enheten vibrerar en gång när den ser båda tangenterna tryckas ned (din signal att nedhållningen
har börjat). Om du fortsätter hålla hela tiden vibrerar den igen och utlöses. Släpp för att
avbryta.

---

## Installation

1. Installera zip-filen via KernelSU, APatch eller Magisk (Moduler > Installera från lagring).
2. Starta om. Daemonen startar själv vid uppstart (men **avaktiverad** och i **simulering**).

Den frågar ingenting vid installationen och rör ingenting förrän den är aktiverad.

---

## Användning (i ordning, hoppa inte över ett steg)

### 1. Testa i simulering (obligatoriskt före skarpt läge)

1. Aktivera den med knappen **Action** på modulskärmen i hanteraren (KernelSU/APatch/Magisk).
   Eftersom `DRY_RUN=1` är detta säkert.
2. Håll Volym ned + Volym upp tillsammans i 5 sekunder.
3. Kontrollera loggen:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Du bör se `WOULD WIPE NOW (no action taken)`. Om den dyker upp fungerar detekteringen på
   **din** enhet. Om den inte gör det, leta i loggen efter raden "hold ... to trigger" och
   justera `HOLD_SECONDS`, testa sedan igen. **Växla aldrig** till skarpt läge utan att ha sett
   utlösaren i loggen i simulering.

### 2. Växla till skarpt läge (farligt)

Endast efter validering i simulering:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Från och med nu, med modulen **aktiverad**, raderar en nedhållning av kombinationen i
HOLD_SECONDS **enheten**.

### 3. Aktivera / avaktivera i vardagen

Använd knappen **Action** på modulskärmen (KernelSU/APatch/Magisk). Den växlar mellan aktiverad/avaktiverad
och visar aktuellt tillstånd + de senaste loggraderna. Håll den **avaktiverad** när du inte är
i en situation som motiverar risken.

---

## Konfiguration

Fil: `/data/adb/deadhand/config`

| Nyckel | Standard | Beskrivning |
|---|---|---|
| `ARMED` | `0` | `1` aktiverar. Föredra Action-knappen. |
| `DRY_RUN` | `1` | `1` simulerar (loggar bara). `0` = **skarpt läge, raderar**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Hur länge båda volymtangenterna måste hållas tillsammans för att utlösas. |
| `WIPE_REASON` | `deadhand` | Etikett som skrivs in i recovery-kommandot. |

`ARMED` och `DRY_RUN` träder i kraft direkt. Ändrat `HOLD_SECONDS`? starta om (daemonen läser det vid uppstart).

---

## Hur man avbryter

Släpp **endera** volymtangenten innan HOLD_SECONDS är ute. Raderingen börjar först när båda
tangenterna har hållits tillsammans hela tiden, efter den punkten **kan den inte stoppas**.

---

## Avinstallation

Ta bort modulen från hanteraren och starta om. Valfritt, radera tillståndet:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Begränsningar och ansvar

- Tangentdetektering förlitar sig på `getevent`, testa **alltid** i simulering på din enhet
  innan du går skarpt. Daemonen läser alla indatanoder, så den är inte beroende av att gissa
  vilken nod som bär volymtangenterna.
- Djup sömn med skärmen av kan fördröja en daemon i användarutrymmet, att validera gesten i
  DRY_RUN på din egen enhet (även med skärmen av) är sättet att bekräfta att den beter sig där.
- BCB-skrivning och kryptoförstörelse varierar mellan tillverkare/ROM. Kryptoförstörelse gör
  redan datan oåterställbar även om fabriksåterställningen i recovery misslyckas.
- Det finns ingen garanti av något slag (se LICENSE). Användning sker **på egen risk**.
  Författaren ansvarar inte för dataförlust, missbruk eller oavsiktlig utlösning.
- Installera inte detta på en enhet som inte är din, och inte heller på någon annans enhet utan
  deras uttryckliga, informerade samtycke.

---

## Tack till

Fork av **abootloop** av [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop),
under MIT-licensen. Ställningen för tangentdetektering med `getevent` kommer därifrån, utlösaren
med nedhållning av två tangenter, kryptoförstörelsen, fabriksåterställningen och
säkerhetsspärrarna tillhör denna fork.

## Se även

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: global enhetsfingeravtryck / Play Integrity-spoofing, för hela enheten med omfattning per app och ett WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: fullständig säkerhetskopiering och återställning av appar och data som root, helt styrd från ett WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: en fristående rootad SSH-daemon (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: en friktionsfri root-installerare för sidladdade APK:er (enkel/batch/split), KernelSU/APatch/Magisk WebUI.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: dina Google-tjänster (RCS, Wallet, Play Integrity-attesteringar), lästa på din enhet utan internet.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: en felsökare för enhetsmetoder som läser varje objekt genom varje metod som kan läsa det och jämför dem sida vid sida.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: en flashlös, inkrementell självuppdateringsmotor inbäddad i KernelSU/APatch/Magisk-moduler.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: hemmet och katalogen för VD171:s Android-ekosystem.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: en datamängd med Pixel-`build.prop`-fingeravtryck (fork av [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: använd Telegram som ett objektlager från ett litet Go-CLI.

## Kontakter

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Licens

deadhand är licensierad under MIT-licensen, ärvd från uppströms abootloop. Se [LICENSE](LICENSE).
Den tillhandahålls UTAN NÅGON SOM HELST GARANTI, användning sker helt på egen risk.

## Varumärken

Android, KernelSU, APatch och Magisk tillhör sina respektive ägare. Detta projekt är
oberoende och inte anslutet till eller stött av dem.

## Taggar

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Gå med i kanalen för uppdateringar:** @Priv8_VD https://t.me/Priv8_VD
