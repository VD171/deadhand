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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · Türkçe · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT) çatallaması.
> KernelSU / APatch / Magisk modülü. Tek bir işlevi var: **Sesi Kıs + Sesi Aç tuşlarını 5 saniye
> boyunca birlikte basılı tuttuğunuzda** **cihazı temizlemek**.

---

## UYARI, HER ŞEYDEN ÖNCE BUNU OKUYUN

**Bu modül cihazdaki TÜM verileri yok eder. Sonuç FELAKETTİR ve GERİ ALINAMAZ.**

- "Geri al" yoktur.
- Çalıştıktan sonra veri kurtarma yoktur: şifreleme anahtarları yok edilir, böylece içerik
  matematiksel gürültüye dönüşür. Adli bilişim bile onu geri getiremez.
- Kazara bir tetikleme, gerçeğinin maliyetiyle tamamen aynıdır: **temizlenmiş bir cihaz**.
- Bu modüle, diskleri silen bir araca gösterilen saygının aynısını gösterin. Çünkü tam olarak
  budur.

Bunu istediğinizden **kesinlikle emin değilseniz**, **onu etkinleştirmeyin ve canlı moda
geçirmeyin.** Cihazınıza ne olacağından sorumlu tek kişi sizsiniz.

**Önem taşıyan her şeyi etkinleştirmeden ÖNCE yedekleyin.** Sonrasında yapamazsınız.

---

## Ne yapar

**Etkinleştirildiğinde** ve **canlı moddayken**, **Sesi Kıs ve Sesi Aç tuşlarının HOLD_SECONDS
boyunca birlikte basılı tutulduğunu** (varsayılan 5 sn) algıladığında, deadhand:

1. **Kripto parçalama (crypto-shred)**: Android şifreleme anahtar materyalini üzerine yazar ve
   siler (`/data/misc/vold` içindeki FBE, `/metadata` içindeki meta veri anahtarı, keystore,
   gatekeeper). Bu, `userdata` birimini **anında** ve geri alınamaz şekilde okunamaz hale
   getirir.
2. **Fabrika ayarlarına sıfırlama**: `--wipe_data` komutunu BCB'ye (bootloader control block,
   `misc` bölümü) yazar ve `userdata` birimini biçimlendiren kurtarma moduna (recovery) yeniden
   başlatır.

Süre dolmadan tuşlardan herhangi birini bırakmak onu **iptal eder**. Basılı tutmanın kendisi,
fikrinizi değiştirme pencerenizdir.

### Neden bu yöntem, neden "dd ile üzerine yazma" değil

Modern depolamada (aşınma dengeleme ve fazladan ayırma içeren eMMC/UFS) bölümün üzerine yazmak
silmeyi **garanti etmez**: fiziksel kopyalar `dd`'nin erişiminin dışında kalır, yavaştır ve
flash belleği yıpratır. Android 10+ üzerinde (FBE / meta veri şifreleme) **kaliteli** yol
**kripto parçalamadır**: TEE tarafından sarmalanmış AES anahtarlarını yok edin. Anahtar
olmadan, şifreli metin aynı anda kurtarılamaz hale gelir. Fabrika ayarlarına sıfırlama ikinci
bir mekanizma olarak devreye girer (sistemin "her şeyi sil" dediği şey). Çifte güvenlik önlemi.

### Neden iki tuşu basılı tutma, neden Power değil

Tetikleyici bilerek bir Ses tuşu kombinasyonudur. Android 12+ üzerinde işletim sistemi **hızlı
Power tuşu basışlarını** kendi **Acil Durum SOS** özelliği için yakalar: Power'a birkaç kez
hızlıca basmak acil durum çeviriciyi açar (ve acil durum araması yapabilir). Böylece sistem
basışlar için rekabete girer ve Power, temizleme tetikleyicisi olarak hem güvenilmez hem de
tehlikelidir. Ses tuşları ele geçirilmez, ekranı karartmaz ve temiz okunur. Sürekli bir
**iki düğmeyi basılı tutma**, tek düğmeli herhangi bir harekete göre kazara tetiklenmesi de çok
daha zordur.

---

## Güvenlik korkulukları (hepsi varsayılan olarak açık)

Eylem geri alınamaz olduğundan, modül **kilitli** olarak gelir ve tehlikeli hale gelmek için
bilinçli adımlar gerektirir:

| Korkuluk | Varsayılan | Ne yapar |
|---|---|---|
| **Devre dışı** (`ARMED=0`) | açık | Kombinasyonu basılı tutmak **hiçbir şey yapmaz**. Onu bilerek etkinleştirmelisiniz. |
| **Simülasyon** (`DRY_RUN=1`) | açık | Etkinleştirilmiş olsa bile kombinasyon yalnızca **titreşir ve günlüğe** "WOULD WIPE NOW" yazar. Temizleme yok. |
| **İki düğmeyi basılı tutma** (`HOLD_SECONDS=5`) | açık | **Her iki** Ses tuşunun da tüm süre boyunca **birlikte** basılı tutulmasını gerektirir. İptal için herhangi birini bırakın. |

Modülün gerçekten temizleme yapması için, **bilerek** şunları yapmalısınız: onu etkinleştirin
**ve** `DRY_RUN=0` olarak ayarlayın. İki ayrı anahtar, böylece tek bir kaza yeterli olmaz.

Cihaz, her iki tuşun da basıldığını gördüğünde bir kez titreşir (basılı tutmanın başladığına
dair işaretiniz). Tüm süre boyunca basılı tutmaya devam ederseniz tekrar titreşir ve çalışır.
İptal için bırakın.

---

## Kurulum

1. Zip'i KernelSU, APatch veya Magisk aracılığıyla kurun (Modüller > Depolamadan kur).
2. Yeniden başlatın. Arka plan hizmeti (daemon) açılışta kendiliğinden başlar (ancak **devre
   dışı** ve **simülasyonda**).

Kurulum sırasında hiçbir şey sormaz ve etkinleştirilene kadar hiçbir şeye dokunmaz.

---

## Kullanım (sırayla, bir adımı atlamayın)

### 1. Simülasyonda test edin (canlı moddan önce zorunlu)

1. Yöneticideki (KernelSU/APatch/Magisk) modül ekranındaki **Action** düğmesiyle etkinleştirin.
   `DRY_RUN=1` olduğundan bu güvenlidir.
2. Sesi Kıs + Sesi Aç tuşlarını 5 saniye boyunca birlikte basılı tutun.
3. Günlüğü kontrol edin:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   `WOULD WIPE NOW (no action taken)` görmelisiniz. Görünürse, algılama **sizin** cihazınızda
   çalışıyor demektir. Görünmezse, günlükte "hold ... to trigger" satırını kontrol edin ve
   `HOLD_SECONDS` değerini ayarlayın, ardından tekrar test edin. Simülasyonda günlükte
   tetikleyiciyi görmeden **asla** canlı moda geçmeyin.

### 2. Canlı moda geçin (tehlikeli)

Yalnızca simülasyonda doğruladıktan sonra:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Buradan itibaren, modül **etkinken**, kombinasyonu HOLD_SECONDS boyunca basılı tutmak **cihazı
temizler**.

### 3. Günlük kullanımda etkinleştirme / devre dışı bırakma

Modül ekranındaki (KernelSU/APatch/Magisk) **Action** düğmesini kullanın. Etkin/devre dışı arasında geçiş
yapar ve mevcut durumu + son günlük satırlarını gösterir. Riski haklı çıkaran bir durumda
olmadığınız her zaman onu **devre dışı** tutun.

---

## Yapılandırma

Dosya: `/data/adb/deadhand/config`

| Anahtar | Varsayılan | Açıklama |
|---|---|---|
| `ARMED` | `0` | `1` etkinleştirir. Action düğmesini tercih edin. |
| `DRY_RUN` | `1` | `1` simüle eder (yalnızca günlükler). `0` = **canlı mod, temizler**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Çalışması için her iki Ses tuşunun ne kadar süre birlikte basılı tutulması gerektiği. |
| `WIPE_REASON` | `deadhand` | Kurtarma komutuna yazılan etiket. |

`ARMED` ve `DRY_RUN` anında etkili olur. `HOLD_SECONDS` değerini mi değiştirdiniz? yeniden başlatın (daemon onu açılışta okur).

---

## Nasıl iptal edilir

HOLD_SECONDS dolmadan **herhangi bir** Ses tuşunu bırakın. Temizleme yalnızca her iki tuş da
tüm süre boyunca birlikte basılı tutulduğunda başlar, o noktadan sonra **durdurulamaz**.

---

## Kaldırma

Modülü yöneticiden kaldırın ve yeniden başlatın. İsteğe bağlı olarak durumu temizleyin:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Sınırlamalar ve sorumluluk

- Tuş algılama `getevent` üzerine dayanır, canlıya geçmeden önce **her zaman** cihazınızda
  simülasyonda test edin. Daemon tüm giriş düğümlerini okur, bu nedenle Ses tuşlarını hangi
  düğümün taşıdığını tahmin etmeye bağlı değildir.
- Ekran kapalıyken derin uyku, bir kullanıcı alanı daemon'unu geciktirebilir, hareketi kendi
  cihazınızda DRY_RUN modunda (ekran kapalıyken dahil) doğrulamak, orada davranışını teyit
  etmenin yoludur.
- BCB yazma ve kripto parçalama üreticiye/ROM'a göre değişir. Kurtarmadaki fabrika sıfırlaması
  başarısız olsa bile kripto parçalama verileri zaten kurtarılamaz hale getirir.
- Hiçbir türden garanti yoktur (bkz. LICENSE). Kullanım **kendi sorumluluğunuzdadır**. Yazar
  veri kaybından, kötüye kullanımdan veya kazara tetiklemeden sorumlu değildir.
- Bunu sizin olmayan bir cihaza veya başka birinin cihazına onların açık, bilgilendirilmiş
  rızası olmadan kurmayın.

---

## Katkılar

[nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop) tarafından geliştirilen
**abootloop**'un MIT lisansı altındaki çatallaması. `getevent` ile tuş algılama iskeleti
oradan gelir, iki tuşu basılı tutma tetikleyicisi, kripto parçalama, fabrika ayarlarına
sıfırlama ve güvenlik korkulukları bu çatallamaya aittir.

## Ayrıca bakınız

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: cihaz genelinde parmak izi / Play Integrity sahteciliği, uygulama başına kapsam ve bir WebUI ile tüm cihaz için.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: tamamen bir WebUI'den yönetilen, root olarak tam uygulama ve veri yedekleme ve geri yükleme.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: bağımsız, root'lu bir SSH hizmeti (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: sorunsuz bir root sideload APK yükleyicisi (tekli/toplu/split), KernelSU/APatch/Magisk WebUI.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: Google hizmetleriniz (RCS, Wallet, Play Integrity doğrulamaları), internet olmadan cihazınızda okunur.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: her bir öğeyi okuyabilen her yöntemle okuyan ve bunları yan yana karşılaştıran bir cihaz yöntemi hata ayıklayıcısı.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: KernelSU/APatch/Magisk modüllerine gömülü, flash'sız, artımlı bir kendi kendine güncelleme motoru.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: VD171'in Android ekosisteminin evi ve kataloğu.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: Pixel `build.prop` parmak izlerinden oluşan bir veri kümesi ([@T3SL4](https://github.com/0x11DFE)'nın çatallaması).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: Telegram'ı minik bir Go CLI'den nesne deposu olarak kullanın.

## İletişim

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Lisans

deadhand, üst akış abootloop'tan devralınan MIT lisansı altında lisanslanmıştır. Bkz. [LICENSE](LICENSE).
HİÇBİR TÜRDEN GARANTİ OLMAKSIZIN sağlanır, kullanım tamamen kendi sorumluluğunuzdadır.

## Ticari markalar

Android, KernelSU, APatch ve Magisk ilgili sahiplerine aittir. Bu proje bağımsızdır ve onlarla
bağlantılı veya onlar tarafından onaylanmış değildir.

## Etiketler

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Güncellemeler için kanala katılın:** @Priv8_VD https://t.me/Priv8_VD
