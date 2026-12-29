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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · Italiano · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork di [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> Modulo KernelSU / APatch / Magisk. Un'unica funzione: **cancellare il dispositivo** quando
> **tieni premuti Volume-Giù + Volume-Su insieme per 5 secondi**.

---

## AVVERTENZA, LEGGI QUESTO PRIMA DI QUALSIASI ALTRA COSA

**Questo modulo distrugge TUTTI i dati sul dispositivo. Il risultato è CATASTROFICO e IRREVERSIBILE.**

- Non esiste alcun "annulla".
- Non c'è alcun recupero dei dati dopo che è scattato: le chiavi di cifratura vengono distrutte,
  quindi il contenuto diventa rumore matematico. Nemmeno l'analisi forense lo recupera.
- Un'attivazione accidentale costa esattamente quanto una reale: **un dispositivo cancellato.**
- Tratta questo modulo con lo stesso rispetto di uno strumento che cancella i dischi. Perché è
  esattamente ciò che è.

Se non sei **assolutamente certo** di volerlo, **non armarlo e non passarlo alla modalità reale.**
Sei l'unica persona responsabile di ciò che accade al tuo dispositivo.

**Fai il backup di tutto ciò che conta PRIMA di armarlo.** Dopo non potrai più.

---

## Cosa fa

Quando è **armato** e in **modalità reale**, al rilevamento di **Volume-Giù e Volume-Su tenuti
premuti insieme per HOLD_SECONDS** (5 s di default), deadhand:

1. **Crypto-shred**: sovrascrive ed elimina il materiale delle chiavi di cifratura di Android
   (FBE in `/data/misc/vold`, chiave dei metadati in `/metadata`, keystore, gatekeeper).
   Questo rende `userdata` illeggibile **istantaneamente**, in modo irreversibile.
2. **Ripristino di fabbrica**: scrive il comando `--wipe_data` nel BCB (bootloader control block,
   partizione `misc`) e riavvia in recovery, che formatta `userdata`.

Rilasciare uno dei due tasti prima che il tempo sia scaduto lo **annulla**. La pressione prolungata
stessa è la finestra per cambiare idea.

### Perché così, e non "sovrascrivere con dd"

Sullo storage moderno (eMMC/UFS con wear-leveling e overprovisioning) sovrascrivere la partizione
**non** garantisce la cancellazione: copie fisiche restano fuori dalla portata di `dd`, è lento e
usura la flash. Su Android 10+ (cifratura FBE / metadati) la via di **qualità** è il
**crypto-shred**: distruggere le chiavi AES avvolte dal TEE. Senza chiave, il testo cifrato è
irrecuperabile nello stesso istante. Il ripristino di fabbrica interviene come secondo meccanismo
(ciò che il sistema chiama "cancella tutto"). Doppia sicurezza.

### Perché una pressione a due tasti, e non Power

Il trigger è una combinazione di Volume di proposito. Su Android 12+ il sistema operativo cattura le
**pressioni rapide di Power** per la sua funzione **SOS di emergenza**: premere Power più volte
rapidamente apre il compositore di emergenza (e può effettuare una chiamata di emergenza). Quindi il
sistema compete per le pressioni e Power è sia inaffidabile sia pericoloso come trigger di
cancellazione. I tasti Volume non vengono intercettati, non spengono lo schermo e si leggono in modo
pulito. Una **pressione prolungata a due tasti** è anche molto più difficile da attivare per caso di
qualsiasi gesto a un solo tasto.

---

## Protezioni (tutte attive di default)

Poiché l'azione è irreversibile, il modulo viene distribuito **bloccato** e richiede passaggi
deliberati per diventare pericoloso:

| Protezione | Default | Cosa fa |
|---|---|---|
| **Disarmato** (`ARMED=0`) | attivo | Tenere premuta la combinazione non fa **nulla**. Devi armarlo di proposito. |
| **Simulazione** (`DRY_RUN=1`) | attivo | Anche armato, la combinazione fa solo **vibrare e registrare nel log** "WOULD WIPE NOW". Nessuna cancellazione. |
| **Pressione a due tasti** (`HOLD_SECONDS=5`) | attivo | Richiede che **entrambi** i tasti Volume siano tenuti premuti **insieme** per l'intero tempo. Rilasciane uno per annullare. |

Perché il modulo cancelli davvero devi, **di proposito**: armarlo **e** impostare `DRY_RUN=0`. Due
interruttori separati, così che nessun singolo incidente sia sufficiente.

Il dispositivo vibra una volta quando rileva la pressione di entrambi i tasti (il tuo segnale che la
pressione è iniziata). Se continui a tenere premuto per l'intero tempo, vibra di nuovo e scatta.
Rilascia per annullare.

---

## Installazione

1. Installa lo zip tramite KernelSU, APatch o Magisk (Modules > Install from storage).
2. Riavvia. Il daemon si avvia da solo all'avvio (ma **disarmato** e in **simulazione**).

Non chiede nulla al momento dell'installazione e non tocca nulla finché non viene armato.

---

## Utilizzo (in ordine, non saltare un passaggio)

### 1. Prova in simulazione (obbligatoria prima della modalità reale)

1. Armalo con il pulsante **Action** nella schermata del modulo nel gestore (KernelSU/APatch/Magisk).
   Poiché `DRY_RUN=1`, è sicuro.
2. Tieni premuti Volume-Giù + Volume-Su insieme per 5 secondi.
3. Controlla il log:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Dovresti vedere `WOULD WIPE NOW (no action taken)`. Se compare, il rilevamento funziona sul
   **tuo** dispositivo. In caso contrario, controlla nel log la riga "hold ... to trigger" e regola
   `HOLD_SECONDS`, poi riprova. **Non** passare **mai** alla modalità reale senza aver visto il
   trigger nel log in simulazione.

### 2. Passa alla modalità reale (pericoloso)

Solo dopo aver convalidato in simulazione:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Da qui in poi, con il modulo **armato**, tenere premuta la combinazione per HOLD_SECONDS **cancella
il dispositivo**.

### 3. Armare / disarmare nel quotidiano

Usa il pulsante **Action** nella schermata del modulo (KernelSU/APatch/Magisk). Commuta tra armato/disarmato e
mostra lo stato attuale + le ultime righe del log. Tienilo **disarmato** ogni volta che non ti trovi
in una situazione che giustifichi il rischio.

---

## Configurazione

File: `/data/adb/deadhand/config`

| Chiave | Default | Descrizione |
|---|---|---|
| `ARMED` | `0` | `1` arma. Preferisci il pulsante Action. |
| `DRY_RUN` | `1` | `1` simula (registra solo nel log). `0` = **modalità reale, cancella**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Per quanto tempo entrambi i tasti Volume devono essere tenuti premuti insieme per scattare. |
| `WIPE_REASON` | `deadhand` | Etichetta scritta nel comando del recovery. |

`ARMED` e `DRY_RUN` hanno effetto immediato. Modificato `HOLD_SECONDS`? riavvia (il daemon lo legge
all'avvio).

---

## Come annullare

Rilascia **uno qualsiasi** dei tasti Volume prima che HOLD_SECONDS sia scaduto. La cancellazione
parte solo una volta che entrambi i tasti sono stati tenuti premuti insieme per l'intero tempo, dopo
quel punto **non può più essere fermata**.

---

## Disinstallazione

Rimuovi il modulo dal gestore e riavvia. Facoltativamente, cancella lo stato:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Limitazioni e responsabilità

- Il rilevamento dei tasti si basa su `getevent`, prova **sempre** in simulazione sul tuo
  dispositivo prima di passare al reale. Il daemon legge tutti i nodi di input, quindi non dipende
  dall'indovinare quale nodo porta i tasti Volume.
- Il deep sleep a schermo spento può ritardare un daemon in spazio utente, convalidare il gesto in
  DRY_RUN sul tuo stesso dispositivo (anche a schermo spento) è il modo per confermare che lì si
  comporti correttamente.
- La scrittura del BCB e il crypto-shred variano per produttore/ROM. Il crypto-shred rende già i
  dati irrecuperabili anche se il ripristino di fabbrica del recovery fallisce.
- Non c'è alcuna garanzia di alcun tipo (vedi LICENSE). L'uso è **a tuo rischio**. L'autore non è
  responsabile di perdita di dati, uso improprio o attivazione accidentale.
- Non installare questo su un dispositivo che non è tuo, né sul dispositivo di qualcun altro senza il
  suo consenso esplicito e informato.

---

## Riconoscimenti

Fork di **abootloop** di [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop),
sotto la licenza MIT. L'impalcatura di rilevamento dei tasti `getevent` proviene da lì, il trigger a
pressione di due tasti, il crypto-shred, il ripristino di fabbrica e le protezioni appartengono a
questo fork.

## Vedi anche

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: spoofing globale del fingerprint del dispositivo / Play Integrity, sull'intero dispositivo con ambito per-app e una WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: backup e ripristino completi di app e dati come root, guidati interamente da una WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: un daemon SSH root autonomo (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: un installatore di APK in sideload root senza attriti (singolo/batch/split), WebUI KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: i tuoi servizi Google (RCS, Wallet, attestazioni Play Integrity), letti sul tuo dispositivo senza internet.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: un debugger dei metodi del dispositivo che legge ogni elemento tramite ogni metodo in grado di leggerlo e li confronta affiancati.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: un motore di auto-aggiornamento incrementale senza flash, integrato nei moduli KernelSU/APatch/Magisk.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: la casa e il catalogo dell'ecosistema Android di VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: un dataset di fingerprint `build.prop` Pixel (fork di [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: usa Telegram come object store da una piccola CLI Go.

## Contatti

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Licenza

deadhand è concesso in licenza con la licenza MIT, ereditata da abootloop a monte. Vedi [LICENSE](LICENSE).
È fornito SENZA GARANZIA DI ALCUN TIPO, l'uso è interamente a tuo rischio.

## Marchi

Android, KernelSU, APatch e Magisk appartengono ai rispettivi proprietari. Questo progetto è
indipendente e non è affiliato né approvato da loro.

## Tag

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Unisciti al canale per gli aggiornamenti:** @Priv8_VD https://t.me/Priv8_VD
