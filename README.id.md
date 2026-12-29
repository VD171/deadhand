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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · Bahasa Indonesia · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork dari [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> Modul KernelSU / APatch / Magisk. Satu-satunya fungsi: **menghapus perangkat** ketika Anda
> **menahan Volume-Bawah + Volume-Atas bersamaan selama 5 detik**.

---

## PERINGATAN, BACA INI SEBELUM HAL LAIN APA PUN

**Modul ini menghancurkan SEMUA data pada perangkat. Hasilnya KATASTROFIK dan TIDAK DAPAT DIPULIHKAN.**

- Tidak ada "urungkan".
- Tidak ada pemulihan data setelah ia dipicu: kunci enkripsi dihancurkan, sehingga kontennya menjadi
  derau matematis. Bahkan forensik pun tidak bisa mengembalikannya.
- Pemicuan yang tidak disengaja menimbulkan kerugian yang persis sama dengan pemicuan sungguhan:
  **perangkat yang terhapus.**
- Perlakukan modul ini dengan rasa hormat yang sama seperti alat yang menghapus disk. Karena memang
  itulah dia.

Jika Anda tidak **benar-benar yakin** menginginkan ini, **jangan mengaktifkannya dan jangan
mengalihkannya ke mode langsung.** Anda adalah satu-satunya orang yang bertanggung jawab atas apa
yang terjadi pada perangkat Anda.

**Cadangkan apa pun yang penting SEBELUM mengaktifkan.** Setelahnya Anda tidak bisa lagi.

---

## Apa yang dilakukannya

Ketika **diaktifkan** dan dalam **mode langsung**, saat mendeteksi **Volume-Bawah dan Volume-Atas
ditahan bersamaan selama HOLD_SECONDS** (default 5 d), deadhand:

1. **Crypto-shred**: menimpa dan menghapus materi kunci enkripsi Android
   (FBE di `/data/misc/vold`, kunci metadata di `/metadata`, keystore, gatekeeper).
   Ini membuat `userdata` tidak terbaca **seketika**, tidak dapat dipulihkan.
2. **Factory reset**: menulis perintah `--wipe_data` ke dalam BCB (bootloader control block,
   partisi `misc`) dan reboot ke recovery, yang memformat `userdata`.

Melepas salah satu tombol sebelum waktunya habis akan **membatalkannya**. Penahanan itu sendiri
adalah jendela untuk berubah pikiran.

### Mengapa dengan cara ini, dan bukan "menimpa dengan dd"

Pada penyimpanan modern (eMMC/UFS dengan wear-leveling dan overprovisioning), menimpa partisi
**tidak** menjamin penghapusan: salinan fisik tetap berada di luar jangkauan `dd`, lambat, dan
mengauskan flash. Pada Android 10+ (enkripsi FBE / metadata), jalur **berkualitas** adalah
**crypto-shred**: menghancurkan kunci AES yang dibungkus oleh TEE. Tanpa kunci, ciphertext tidak
dapat dipulihkan pada saat yang sama. Factory reset hadir sebagai mekanisme kedua (yang disebut
sistem "hapus semuanya"). Pengaman ganda.

### Mengapa penahanan dua tombol, dan bukan Power

Pemicunya adalah kombinasi Volume secara sengaja. Pada Android 12+ OS merebut **tekanan Power yang
cepat** untuk fitur **SOS Darurat**-nya: menekan Power beberapa kali dengan cepat memunculkan
pemanggil darurat (dan dapat melakukan panggilan darurat). Jadi sistem bersaing memperebutkan
tekanan tersebut dan Power tidak andal sekaligus berbahaya sebagai pemicu penghapusan. Tombol Volume
tidak dicegat, tidak mematikan layar, dan terbaca bersih. Sebuah **penahanan dua tombol** yang
berkelanjutan juga jauh lebih sulit terpicu secara tidak sengaja dibandingkan gerakan satu tombol
mana pun.

---

## Pengaman (semua aktif secara default)

Karena tindakannya tidak dapat dipulihkan, modul ini dikirim dalam keadaan **terkunci** dan
memerlukan langkah-langkah yang disengaja agar menjadi berbahaya:

| Pengaman | Default | Fungsinya |
|---|---|---|
| **Tidak aktif** (`ARMED=0`) | aktif | Menahan kombinasi **tidak melakukan apa-apa**. Anda harus mengaktifkannya dengan sengaja. |
| **Simulasi** (`DRY_RUN=1`) | aktif | Bahkan saat aktif, kombinasi hanya **bergetar dan mencatat log** "WOULD WIPE NOW". Tidak ada penghapusan. |
| **Penahanan dua tombol** (`HOLD_SECONDS=5`) | aktif | Memerlukan **kedua** tombol Volume ditahan **bersamaan** selama durasi penuh. Lepas salah satu untuk membatalkan. |

Agar modul benar-benar menghapus, Anda harus, **dengan sengaja**: mengaktifkannya **dan** menyetel
`DRY_RUN=0`. Dua sakelar terpisah, sehingga tidak ada satu kecelakaan pun yang cukup.

Perangkat bergetar sekali ketika mendeteksi kedua tombol ditekan (isyarat bagi Anda bahwa penahanan
telah dimulai). Jika Anda terus menahan selama durasi penuh, ia bergetar lagi dan terpicu. Lepaskan
untuk membatalkan.

---

## Pemasangan

1. Pasang zip melalui KernelSU, APatch atau Magisk (Modules > Install from storage).
2. Reboot. Daemon mulai dengan sendirinya saat boot (tetapi **tidak aktif** dan dalam **simulasi**).

Ia tidak meminta apa pun saat pemasangan dan tidak menyentuh apa pun sampai ia diaktifkan.

---

## Penggunaan (secara berurutan, jangan melewati langkah)

### 1. Uji dalam simulasi (wajib sebelum mode langsung)

1. Aktifkan dengan tombol **Action** pada layar modul di pengelola (KernelSU/APatch/Magisk).
   Karena `DRY_RUN=1`, ini aman.
2. Tahan Volume-Bawah + Volume-Atas bersamaan selama 5 detik.
3. Periksa log:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Anda seharusnya melihat `WOULD WIPE NOW (no action taken)`. Jika muncul, deteksi berfungsi pada
   perangkat **Anda**. Jika tidak, periksa log untuk baris "hold ... to trigger" dan sesuaikan
   `HOLD_SECONDS`, lalu uji lagi. **Jangan pernah** beralih ke mode langsung tanpa melihat pemicu di
   log dalam simulasi.

### 2. Beralih ke mode langsung (berbahaya)

Hanya setelah memvalidasi dalam simulasi:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Mulai dari sini, dengan modul **aktif**, menahan kombinasi selama HOLD_SECONDS **menghapus
perangkat**.

### 3. Mengaktifkan / menonaktifkan sehari-hari

Gunakan tombol **Action** pada layar modul (KernelSU/APatch/Magisk). Ia mengalihkan aktif/tidak aktif dan
menampilkan keadaan saat ini + baris log terakhir. Biarkan ia **tidak aktif** kapan pun Anda tidak
berada dalam situasi yang membenarkan risikonya.

---

## Konfigurasi

Berkas: `/data/adb/deadhand/config`

| Kunci | Default | Deskripsi |
|---|---|---|
| `ARMED` | `0` | `1` mengaktifkan. Lebih baik gunakan tombol Action. |
| `DRY_RUN` | `1` | `1` menyimulasikan (hanya mencatat log). `0` = **mode langsung, menghapus**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Berapa lama kedua tombol Volume harus ditahan bersamaan agar terpicu. |
| `WIPE_REASON` | `deadhand` | Label yang ditulis ke dalam perintah recovery. |

`ARMED` dan `DRY_RUN` berlaku secara langsung. Mengubah `HOLD_SECONDS`? reboot (daemon membacanya
saat boot).

---

## Cara membatalkan

Lepaskan **salah satu** tombol Volume sebelum HOLD_SECONDS habis. Penghapusan baru dimulai setelah
kedua tombol ditahan bersamaan selama durasi penuh, setelah titik itu ia **tidak dapat dihentikan**.

---

## Pencopotan

Hapus modul dari pengelola dan reboot. Secara opsional, hapus keadaannya:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Keterbatasan dan tanggung jawab

- Deteksi tombol mengandalkan `getevent`, **selalu** uji dalam simulasi pada perangkat Anda sebelum
  beralih ke langsung. Daemon membaca semua node input, sehingga ia tidak bergantung pada menebak
  node mana yang membawa tombol Volume.
- Deep sleep saat layar mati dapat menunda daemon ruang pengguna, memvalidasi gerakan dalam DRY_RUN
  pada perangkat Anda sendiri (termasuk dengan layar mati) adalah cara untuk memastikan ia
  berperilaku semestinya di sana.
- Penulisan BCB dan crypto-shred bervariasi menurut produsen/ROM. Crypto-shred sudah membuat data
  tidak dapat dipulihkan bahkan jika factory reset recovery gagal.
- Tidak ada jaminan apa pun (lihat LICENSE). Penggunaan adalah **risiko Anda sendiri**. Penulis
  tidak bertanggung jawab atas kehilangan data, penyalahgunaan, atau pemicuan yang tidak disengaja.
- Jangan pasang ini pada perangkat yang bukan milik Anda, atau pada perangkat orang lain tanpa
  persetujuan mereka yang eksplisit dan terinformasi.

---

## Kredit

Fork dari **abootloop** oleh [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop),
di bawah lisensi MIT. Kerangka deteksi tombol `getevent` berasal dari sana, pemicu penahanan dua
tombol, crypto-shred, factory reset, dan pengaman adalah milik fork ini.

## Lihat juga

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: pemalsuan fingerprint perangkat global / Play Integrity, seluruh perangkat dengan cakupan per-aplikasi dan WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: pencadangan dan pemulihan penuh aplikasi dan data sebagai root, dikendalikan sepenuhnya dari WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: daemon SSH root mandiri (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: pemasang APK sideload root tanpa hambatan (tunggal/batch/split), WebUI KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: layanan Google Anda (RCS, Wallet, atestasi Play Integrity), dibaca di perangkat Anda tanpa internet.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: debugger metode perangkat yang membaca setiap item melalui setiap metode yang dapat membacanya dan membandingkannya berdampingan.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: mesin pembaruan-mandiri inkremental tanpa flash yang disematkan ke dalam modul KernelSU/APatch/Magisk.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: rumah dan katalog ekosistem Android VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: dataset fingerprint `build.prop` Pixel (fork dari [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: gunakan Telegram sebagai object store dari CLI Go kecil.

## Kontak

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Lisensi

deadhand dilisensikan di bawah lisensi MIT, diwarisi dari abootloop di hulu. Lihat [LICENSE](LICENSE).
Ia disediakan TANPA JAMINAN APA PUN, penggunaan sepenuhnya merupakan risiko Anda sendiri.

## Merek dagang

Android, KernelSU, APatch dan Magisk adalah milik pemilik masing-masing. Proyek ini independen dan
tidak berafiliasi dengan atau didukung oleh mereka.

## Tag

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Gabung ke channel untuk pembaruan:** @Priv8_VD https://t.me/Priv8_VD
