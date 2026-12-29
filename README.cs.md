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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · Čeština · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork projektu [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> Modul pro KernelSU / APatch / Magisk. Jediná funkce: **vymazat zařízení**, když
> **podržíte Ztlumit + Zesílit společně po dobu 5 sekund**.

---

## VAROVÁNÍ: PŘEČTĚTE SI TOTO DŘÍVE NEŽ COKOLI JINÉHO

**Tento modul zničí VŠECHNA data na zařízení. Výsledek je KATASTROFÁLNÍ a NEVRATNÝ.**

- Neexistuje žádné "zpět".
- Po spuštění není možná žádná obnova dat: šifrovací klíče jsou zničeny, takže se obsah
  stane matematickým šumem. Nezíská je zpět ani forenzní analýza.
- Náhodné spuštění stojí přesně totéž co to skutečné: **vymazané zařízení**.
- Zacházejte s tímto modulem se stejným respektem jako s nástrojem, který maže disky.
  Protože přesně tím je.

Pokud si nejste **naprosto jisti**, že to chcete, **nearmujte jej ani jej nepřepínejte do
ostrého režimu.** Jste jediná osoba odpovědná za to, co se s vaším zařízením stane.

**Zazálohujte vše důležité PŘED armováním.** Poté už to nepůjde.

---

## Co dělá

Když je **naarmováno** a v **ostrém režimu**, po detekci **současného podržení Ztlumit a
Zesílit po dobu HOLD_SECONDS** (výchozí 5 s) deadhand:

1. **Crypto-shred**: přepíše a smaže materiál šifrovacích klíčů Androidu
   (FBE v `/data/misc/vold`, klíč metadat v `/metadata`, keystore, gatekeeper).
   Tím se `userdata` stanou **okamžitě** a nevratně nečitelnými.
2. **Tovární nastavení**: zapíše příkaz `--wipe_data` do BCB (bootloader control block,
   oddíl `misc`) a restartuje do recovery, které naformátuje `userdata`.

Uvolnění kterékoli z kláves před vypršením času jej **zruší**. Samotné podržení je oknem,
kdy si to můžete rozmyslet.

### Proč takto a ne "přepsat pomocí dd"

Na moderních úložištích (eMMC/UFS s vyrovnáváním opotřebení a nadměrnou rezervou) přepsání
oddílu **nezaručuje** vymazání: fyzické kopie zůstávají mimo dosah `dd`, je to pomalé a
opotřebovává to flash. Na Androidu 10+ (FBE / šifrování metadat) je **kvalitní** cestou
**crypto-shred**: zničit klíče AES zabalené v TEE. Bez klíče je šifrovaný text ve stejném
okamžiku neobnovitelný. Tovární nastavení přichází jako druhý mechanismus (to, co systém
nazývá "vymazat vše"). Opasek i šle (dvojitá pojistka).

### Proč podržení dvou kláves a ne tlačítko napájení

Spouštěč je záměrně kombinace kláves hlasitosti. Na Androidu 12+ si OS přivlastňuje
**rychlé stisky tlačítka napájení** pro svou funkci **tísňové SOS**: několik rychlých stisků
napájení vyvolá tísňový vytáčeč (a může uskutečnit tísňové volání). Systém tedy o stisky
soupeří a tlačítko napájení je jako spouštěč mazání nespolehlivé i nebezpečné. Klávesy
hlasitosti nejsou zachytávány, nezhasínají obrazovku a čtou se čistě. Trvalé **podržení dvou
tlačítek** je také mnohem těžší spustit náhodou než jakékoli gesto jedním tlačítkem.

---

## Bezpečnostní pojistky (všechny ve výchozím stavu zapnuté)

Protože akce je nevratná, modul se dodává **zamčený** a k tomu, aby se stal nebezpečným,
vyžaduje záměrné kroky:

| Pojistka | Výchozí | Co dělá |
|---|---|---|
| **Odarmováno** (`ARMED=0`) | zapnuto | Podržení kombinace **nedělá nic**. Musíte jej naarmovat záměrně. |
| **Simulace** (`DRY_RUN=1`) | zapnuto | I když je naarmováno, kombinace jen **zavibruje a zaznamená** "WOULD WIPE NOW". Žádné mazání. |
| **Podržení dvou tlačítek** (`HOLD_SECONDS=5`) | zapnuto | Vyžaduje **obě** klávesy hlasitosti podržené **společně** po celou dobu. Uvolněním kterékoli zrušíte. |

Aby modul skutečně mazal, musíte **záměrně**: naarmovat jej **a** nastavit `DRY_RUN=0`.
Dva samostatné přepínače, aby nestačila jediná nehoda.

Zařízení jednou zavibruje, když zaznamená stisk obou kláves (vaše znamení, že podržení
začalo). Pokud držíte po celou dobu, zavibruje znovu a spustí se. Uvolněním zrušíte.

---

## Instalace

1. Nainstalujte zip přes KernelSU, APatch nebo Magisk (Moduly > Instalovat z úložiště).
2. Restartujte. Démon se při startu spustí sám (ale **odarmovaný** a v **simulaci**).

Při instalaci se na nic neptá a ničeho se nedotkne, dokud není naarmován.

---

## Použití (v pořadí, nevynechávejte žádný krok)

### 1. Test v simulaci (povinný před ostrým režimem)

1. Naarmujte jej tlačítkem **Action** na obrazovce modulu ve správci (KernelSU/APatch/Magisk).
   Protože `DRY_RUN=1`, je to bezpečné.
2. Podržte Ztlumit + Zesílit společně po dobu 5 sekund.
3. Zkontrolujte záznam:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Měli byste vidět `WOULD WIPE NOW (no action taken)`. Pokud se objeví, detekce na
   **vašem** zařízení funguje. Pokud ne, vyhledejte v záznamu řádek "hold ... to trigger",
   upravte `HOLD_SECONDS` a otestujte znovu. **Nikdy** nepřepínejte do ostrého režimu, aniž
   byste v simulaci viděli spouštěč v záznamu.

### 2. Přepnutí do ostrého režimu (nebezpečné)

Až po ověření v simulaci:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Od této chvíle s **naarmovaným** modulem podržení kombinace po dobu HOLD_SECONDS **vymaže
zařízení**.

### 3. Armování / odarmování v běžném provozu

Používejte tlačítko **Action** na obrazovce modulu (KernelSU/APatch/Magisk). Přepíná mezi
naarmováno/odarmováno a zobrazuje aktuální stav + poslední řádky záznamu. Udržujte jej
**odarmovaný**, kdykoli nejste v situaci, která ospravedlňuje riziko.

---

## Konfigurace

Soubor: `/data/adb/deadhand/config`

| Klíč | Výchozí | Popis |
|---|---|---|
| `ARMED` | `0` | `1` armuje. Dejte přednost tlačítku Action. |
| `DRY_RUN` | `1` | `1` simuluje (jen zaznamenává). `0` = **ostrý režim, maže**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Jak dlouho musí být obě klávesy hlasitosti podrženy společně, aby se spustil. |
| `WIPE_REASON` | `deadhand` | Štítek zapsaný do příkazu recovery. |

`ARMED` a `DRY_RUN` se projeví okamžitě. Změnili jste `HOLD_SECONDS`? restartujte (démon jej čte při startu).

---

## Jak zrušit

Uvolněte **kteroukoli** klávesu hlasitosti před vypršením HOLD_SECONDS. Mazání se spustí, až
když jsou obě klávesy podrženy společně po celou dobu, po tomto bodě jej **nelze zastavit**.

---

## Odinstalace

Odeberte modul ve správci a restartujte. Volitelně vymažte stav:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Omezení a odpovědnost

- Detekce kláves se spoléhá na `getevent`, **vždy** otestujte v simulaci na svém zařízení,
  než přejdete na ostro. Démon čte všechny vstupní uzly, takže nezávisí na hádání, který
  uzel nese klávesy hlasitosti.
- Hluboký spánek při zhasnuté obrazovce může zdržet démona v uživatelském prostoru, ověření
  gesta v DRY_RUN na vlastním zařízení (i se zhasnutou obrazovkou) je způsob, jak potvrdit,
  že se tam chová správně.
- Zápis do BCB a crypto-shred se liší podle výrobce/ROM. Crypto-shred učiní data
  neobnovitelnými už sám o sobě, i když tovární nastavení v recovery selže.
- Neexistuje žádná záruka jakéhokoli druhu (viz LICENSE). Použití je **na vlastní riziko**.
  Autor nenese odpovědnost za ztrátu dat, zneužití ani náhodné spuštění.
- Neinstalujte to na zařízení, které není vaše, ani na zařízení jiné osoby bez jejího
  výslovného a informovaného souhlasu.

---

## Poděkování

Fork projektu **abootloop** od [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop),
pod licencí MIT. Kostra detekce kláves pomocí `getevent` pochází odtud, spouštěč podržením
dvou kláves, crypto-shred, tovární nastavení a bezpečnostní pojistky patří tomuto forku.

## Viz také

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: podvržení globálního otisku zařízení / Play Integrity, pro celé zařízení s rozsahem per-aplikace a s WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: úplné zálohování a obnova aplikací a dat jako root, plně řízené z WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: samostatný SSH démon s rootem (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: bezproblémový root sideload instalátor APK (jednotlivě/dávkově/split), WebUI pro KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: vaše služby Google (RCS, Wallet, atestace Play Integrity), čtené na vašem zařízení bez internetu.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: ladicí nástroj metod zařízení, který čte každou položku každou metodou, jež ji umí přečíst, a porovnává je vedle sebe.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: bezflashový, inkrementální samoaktualizační engine vestavěný do modulů KernelSU/APatch/Magisk.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: domov a katalog ekosystému Androidu od VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: datová sada otisků `build.prop` zařízení Pixel (fork [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: používejte Telegram jako úložiště objektů z drobného Go CLI.

## Kontakty

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Licence

deadhand je licencován pod licencí MIT, zděděnou z upstreamového abootloop. Viz [LICENSE](LICENSE).
Je poskytován BEZ JAKÉKOLI ZÁRUKY, použití je zcela na vlastní riziko.

## Ochranné známky

Android, KernelSU, APatch a Magisk patří svým příslušným vlastníkům. Tento projekt je
nezávislý a není s nimi spojen ani jimi podporován.

## Štítky

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Připojte se ke kanálu pro aktualizace:** @Priv8_VD https://t.me/Priv8_VD
