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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · Polski · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> Moduł KernelSU / APatch / Magisk. Jedna jedyna funkcja: **wyczyszczenie urządzenia**, gdy
> **przytrzymasz jednocześnie Przyciszanie + Pogłaśnianie przez 5 sekund**.

---

## OSTRZEŻENIE / WARNING, PRZECZYTAJ TO PRZED WSZYSTKIM INNYM

**Ten moduł niszczy WSZYSTKIE dane na urządzeniu. Skutek jest KATASTROFALNY i NIEODWRACALNY.**

- Nie ma "cofnięcia".
- Po zadziałaniu nie ma odzyskania danych: klucze szyfrujące zostają zniszczone, więc zawartość staje się matematycznym szumem. Nawet informatyka śledcza tego nie odzyska.
- Przypadkowe uruchomienie kosztuje dokładnie tyle, co prawdziwe: **wyczyszczone urządzenie**.
- Traktuj ten moduł z takim samym szacunkiem jak narzędzie, które kasuje dyski. Bo tym właśnie jest.

Jeśli nie masz **absolutnej pewności**, że tego chcesz, **nie uzbrajaj go i nie przełączaj w tryb aktywny (live).** Jesteś jedyną osobą odpowiedzialną za to, co stanie się z Twoim urządzeniem.

**Wykonaj kopię zapasową wszystkiego, co ważne, PRZED uzbrojeniem.** Potem już nie możesz.

---

## Co robi

Gdy jest **uzbrojony (armed)** i w **trybie aktywnym (live)**, po wykryciu **jednoczesnego przytrzymania Przyciszania i Pogłaśniania przez HOLD_SECONDS** (domyślnie 5 s), deadhand:

1. **Crypto-shred (kryptograficzne zniszczenie)**: nadpisuje i usuwa materiał kluczy szyfrujących Androida (FBE w `/data/misc/vold`, klucz metadanych w `/metadata`, keystore, gatekeeper). To sprawia, że `userdata` staje się **natychmiast** i nieodwracalnie nieczytelne.
2. **Przywrócenie ustawień fabrycznych**: zapisuje polecenie `--wipe_data` do BCB (bootloader control block, partycja `misc`) i uruchamia ponownie do trybu recovery, który formatuje `userdata`.

Zwolnienie któregokolwiek przycisku przed upływem czasu **anuluje** operację. Samo przytrzymanie jest oknem na zmianę decyzji.

### Dlaczego w ten sposób, a nie "nadpisanie przez dd"

Na nowoczesnych nośnikach (eMMC/UFS z wear-levelingiem i overprovisioningiem) nadpisanie partycji **nie** gwarantuje wymazania: fizyczne kopie pozostają poza zasięgiem `dd`, jest to wolne i zużywa pamięć flash. Na Androidzie 10+ (FBE / szyfrowanie metadanych) ścieżką o **wysokiej jakości** jest **crypto-shred**: zniszczenie kluczy AES opakowanych przez TEE. Bez klucza szyfrogram jest nieodzyskiwalny w tej samej chwili. Przywrócenie ustawień fabrycznych wchodzi jako drugi mechanizm (to, co system nazywa "wymaż wszystko"). Podwójne zabezpieczenie.

### Dlaczego przytrzymanie dwóch przycisków, a nie przycisk zasilania

Wyzwalacz to celowo kombinacja przycisków głośności. Na Androidzie 12+ system przechwytuje **szybkie naciśnięcia przycisku zasilania** na potrzeby funkcji **Alarmowe SOS**: kilkukrotne szybkie naciśnięcie zasilania otwiera kreator połączeń alarmowych (i może wykonać połączenie alarmowe). System rywalizuje więc o naciśnięcia, a przycisk zasilania jest zarazem zawodny i niebezpieczny jako wyzwalacz czyszczenia. Przyciski głośności nie są przechwytywane, nie gaszą ekranu i są odczytywane czysto. Trwałe **przytrzymanie dwóch przycisków** jest też znacznie trudniejsze do przypadkowego uruchomienia niż jakikolwiek gest jednoprzyciskowy.

---

## Zabezpieczenia (wszystkie domyślnie włączone)

Ponieważ działanie jest nieodwracalne, moduł jest dostarczany **zablokowany** i wymaga świadomych kroków, aby stał się niebezpieczny:

| Zabezpieczenie | Domyślnie | Co robi |
|---|---|---|
| **Rozbrojony (Disarmed)** (`ARMED=0`) | wł. | Przytrzymanie kombinacji **nic nie robi**. Musisz go uzbroić celowo. |
| **Symulacja (Simulation)** (`DRY_RUN=1`) | wł. | Nawet uzbrojony, kombinacja tylko **wibruje i zapisuje w logu** "WOULD WIPE NOW". Brak czyszczenia. |
| **Przytrzymanie dwóch przycisków (Two-button hold)** (`HOLD_SECONDS=5`) | wł. | Wymaga **obu** przycisków głośności przytrzymanych **razem** przez pełny czas. Zwolnij którykolwiek, aby anulować. |

Aby moduł faktycznie wyczyścił, musisz **celowo**: uzbroić go **oraz** ustawić `DRY_RUN=0`. Dwa osobne przełączniki, tak aby żaden pojedynczy wypadek nie wystarczył.

Urządzenie wibruje raz, gdy wykryje wciśnięcie obu przycisków (sygnał, że przytrzymanie się rozpoczęło). Jeśli przytrzymasz przez pełny czas, zawibruje ponownie i zadziała. Puść, aby anulować.

---

## Instalacja

1. Zainstaluj zip przez KernelSU, APatch lub Magisk (Moduły > Zainstaluj z pamięci).
2. Uruchom ponownie. Demon startuje samodzielnie przy rozruchu (ale **rozbrojony** i w **symulacji**).

Podczas instalacji o nic nie pyta i niczego nie dotyka, dopóki nie zostanie uzbrojony.

---

## Użycie (po kolei, nie pomijaj żadnego kroku)

### 1. Test w symulacji (obowiązkowy przed trybem aktywnym)

1. Uzbrój go przyciskiem **Action** na ekranie modułu w menedżerze (KernelSU/APatch/Magisk). Ponieważ `DRY_RUN=1`, jest to bezpieczne.
2. Przytrzymaj jednocześnie Przyciszanie + Pogłaśnianie przez 5 sekund.
3. Sprawdź log:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Powinieneś zobaczyć `WOULD WIPE NOW (no action taken)`. Jeśli się pojawi, wykrywanie działa na **Twoim** urządzeniu. Jeśli nie, sprawdź w logu wiersz "hold ... to trigger" i dostosuj `HOLD_SECONDS`, a następnie przetestuj ponownie. **Nigdy** nie przełączaj w tryb aktywny bez zobaczenia wyzwalacza w logu w symulacji.

### 2. Przełączenie w tryb aktywny (niebezpieczne)

Dopiero po walidacji w symulacji:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Od tej chwili, przy module **uzbrojonym**, przytrzymanie kombinacji przez HOLD_SECONDS **czyści urządzenie**.

### 3. Codzienne uzbrajanie / rozbrajanie

Użyj przycisku **Action** na ekranie modułu (KernelSU/APatch/Magisk). Przełącza on uzbrojony/rozbrojony i pokazuje bieżący stan + ostatnie wiersze logu. Trzymaj go **rozbrojonym**, gdy nie jesteś w sytuacji uzasadniającej ryzyko.

---

## Konfiguracja

Plik: `/data/adb/deadhand/config`

| Klucz | Domyślnie | Opis |
|---|---|---|
| `ARMED` | `0` | `1` uzbraja. Preferuj przycisk Action. |
| `DRY_RUN` | `1` | `1` symuluje (tylko loguje). `0` = **tryb aktywny, czyści**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Jak długo oba przyciski głośności muszą być przytrzymane razem, aby zadziałać. |
| `WIPE_REASON` | `deadhand` | Etykieta zapisywana w poleceniu recovery. |

`ARMED` i `DRY_RUN` działają od razu. Zmieniłeś `HOLD_SECONDS`? uruchom ponownie (demon odczytuje to przy rozruchu).

---

## Jak anulować

Zwolnij **którykolwiek** przycisk głośności przed upływem HOLD_SECONDS. Czyszczenie zaczyna się dopiero, gdy oba przyciski były przytrzymane razem przez pełny czas, po tym punkcie **nie można go zatrzymać**.

---

## Odinstalowanie

Usuń moduł w menedżerze i uruchom ponownie. Opcjonalnie wyczyść stan:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Ograniczenia i odpowiedzialność

- Wykrywanie przycisków opiera się na `getevent`, **zawsze** testuj w symulacji na swoim urządzeniu, zanim przejdziesz na tryb aktywny. Demon odczytuje wszystkie węzły wejściowe, więc nie zależy od zgadywania, który węzeł obsługuje przyciski głośności.
- Głęboki sen przy wyłączonym ekranie może opóźnić demona w przestrzeni użytkownika, walidacja gestu w DRY_RUN na własnym urządzeniu (również przy wyłączonym ekranie) to sposób na potwierdzenie, że działa tam poprawnie.
- Zapis do BCB i crypto-shred różnią się w zależności od producenta/ROM-u. Crypto-shred i tak czyni dane nieodzyskiwalnymi, nawet jeśli przywrócenie ustawień fabrycznych przez recovery się nie powiedzie.
- Nie ma żadnej gwarancji (zobacz LICENSE). Używasz **na własne ryzyko**. Autor nie odpowiada za utratę danych, niewłaściwe użycie ani przypadkowe uruchomienie.
- Nie instaluj tego na urządzeniu, które nie należy do Ciebie, ani na cudzym urządzeniu bez wyraźnej, świadomej zgody właściciela.

---

## Podziękowania

Fork **abootloop** autorstwa [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop), na licencji MIT. Szkielet wykrywania przycisków `getevent` pochodzi stamtąd, wyzwalacz przytrzymania dwóch przycisków, crypto-shred, przywrócenie ustawień fabrycznych i zabezpieczenia należą do tego forka.

## Zobacz także

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: globalne podszywanie się pod odcisk urządzenia / Play Integrity, dla całego urządzenia z zakresem per aplikacja i WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: pełna kopia zapasowa i przywracanie aplikacji oraz danych jako root, sterowane w całości z WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: samodzielny demon SSH z uprawnieniami roota (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: bezproblemowy rootowy instalator APK typu sideload (pojedynczy/wsadowy/split), WebUI KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: Twoje usługi Google (RCS, Wallet, atestacje Play Integrity), odczytywane na Twoim urządzeniu bez internetu.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: debugger metod urządzenia, który odczytuje każdy element każdą metodą zdolną go odczytać i porównuje je obok siebie.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: bezflashowy, przyrostowy silnik samoaktualizacji wbudowany w moduły KernelSU/APatch/Magisk.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: dom i katalog ekosystemu Androida VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: zbiór odcisków `build.prop` urządzeń Pixel (fork [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: używaj Telegrama jako magazynu obiektów z małego CLI w Go.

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

## Licencja

deadhand jest licencjonowany na licencji MIT, odziedziczonej z nadrzędnego abootloop. Zobacz [LICENSE](LICENSE). Jest dostarczany BEZ JAKIEJKOLWIEK GWARANCJI, używasz całkowicie na własne ryzyko.

## Znaki towarowe

Android, KernelSU, APatch i Magisk należą do swoich właścicieli. Ten projekt jest niezależny i nie jest powiązany z nimi ani przez nich wspierany.

## Tagi

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Dołącz do kanału po aktualizacje:** @Priv8_VD https://t.me/Priv8_VD
