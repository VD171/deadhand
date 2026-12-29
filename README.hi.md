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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · हिन्दी · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT) का फोर्क।
> KernelSU / APatch / Magisk मॉड्यूल। एकमात्र कार्य: जब आप **Volume-Down + Volume-Up को एक साथ 5 सेकंड तक
> दबाए रखते हैं** तब **डिवाइस को मिटा देना**।

---

## चेतावनी, किसी भी अन्य चीज़ से पहले इसे पढ़ें

**यह मॉड्यूल डिवाइस के सारे डेटा को नष्ट कर देता है। परिणाम विनाशकारी और अपरिवर्तनीय है।**

- कोई "पूर्ववत करें" नहीं है।
- सक्रिय होने के बाद कोई डेटा पुनर्प्राप्ति नहीं है: एन्क्रिप्शन कुंजियाँ नष्ट हो जाती हैं, इसलिए
  सामग्री गणितीय शोर बन जाती है। फोरेंसिक भी इसे वापस नहीं ला सकता।
- एक आकस्मिक ट्रिगर की कीमत ठीक उतनी ही है जितनी एक वास्तविक की: **एक मिटा हुआ डिवाइस।**
- इस मॉड्यूल के साथ उसी सम्मान से पेश आएँ जैसा डिस्क मिटाने वाले किसी उपकरण के साथ करते हैं। क्योंकि
  यह वही है।

यदि आप **पूरी तरह निश्चित** नहीं हैं कि आप यह चाहते हैं, तो **इसे आर्म न करें और इसे लाइव मोड में न
बदलें।** आपके डिवाइस के साथ जो होता है उसके लिए एकमात्र ज़िम्मेदार व्यक्ति आप ही हैं।

**आर्म करने से पहले जो कुछ भी मायने रखता है उसका बैकअप लें।** बाद में आप नहीं ले सकते।

---

## यह क्या करता है

जब **आर्म्ड** हो और **लाइव मोड** में हो, तो **Volume-Down और Volume-Up को HOLD_SECONDS** (डिफ़ॉल्ट
5 से) तक **एक साथ दबाए रखने** का पता चलने पर, deadhand:

1. **Crypto-shred**: Android की एन्क्रिप्शन कुंजी सामग्री को अधिलेखित करके हटा देता है
   (`/data/misc/vold` में FBE, `/metadata` में मेटाडेटा कुंजी, keystore, gatekeeper)।
   यह `userdata` को **तत्काल**, अपरिवर्तनीय रूप से अपठनीय बना देता है।
2. **Factory reset**: BCB (bootloader control block, `misc` पार्टीशन) में `--wipe_data` कमांड लिखता
   है और recovery में रीबूट करता है, जो `userdata` को फ़ॉर्मेट करता है।

समय समाप्त होने से पहले किसी भी कुंजी को छोड़ देने से यह **रद्द** हो जाता है। दबाए रखना ही आपका मन
बदलने की खिड़की है।

### इस तरह क्यों, और "dd से अधिलेखित" क्यों नहीं

आधुनिक स्टोरेज (wear-leveling और overprovisioning वाले eMMC/UFS) पर पार्टीशन को अधिलेखित करना
मिटाने की **गारंटी नहीं** देता: भौतिक प्रतियाँ `dd` की पहुँच से बाहर रह जाती हैं, यह धीमा है, और यह
फ़्लैश को घिसता है। Android 10+ (FBE / मेटाडेटा एन्क्रिप्शन) पर **गुणवत्ता** वाला रास्ता
**crypto-shred** है: TEE द्वारा लपेटी गई AES कुंजियों को नष्ट करना। कुंजी के बिना, सिफरटेक्स्ट उसी
क्षण अपुनर्प्राप्य है। factory reset दूसरे तंत्र के रूप में आता है (जिसे सिस्टम "सब कुछ मिटाओ" कहता
है)। दोहरी सुरक्षा।

### दो-कुंजी दबाए रखना क्यों, और Power क्यों नहीं

ट्रिगर जानबूझकर एक Volume संयोजन है। Android 12+ पर OS अपनी **आपातकालीन SOS** सुविधा के लिए **तेज़
Power दबावों** को पकड़ लेता है: Power को कई बार तेज़ी से दबाने पर आपातकालीन डायलर खुल जाता है (और
आपातकालीन कॉल कर सकता है)। इसलिए सिस्टम दबावों के लिए प्रतिस्पर्धा करता है और Power एक वाइप ट्रिगर के
रूप में अविश्वसनीय और खतरनाक दोनों है। Volume कुंजियाँ इंटरसेप्ट नहीं होतीं, स्क्रीन को बंद नहीं
करतीं, और साफ़-साफ़ पढ़ी जाती हैं। एक निरंतर **दो-बटन दबाव** किसी भी एकल-बटन इशारे की तुलना में
गलती से होना भी कहीं अधिक कठिन है।

---

## सुरक्षा बाधाएँ (सभी डिफ़ॉल्ट रूप से चालू)

क्योंकि यह क्रिया अपरिवर्तनीय है, मॉड्यूल **लॉक्ड** अवस्था में भेजा जाता है और खतरनाक बनने के लिए
जानबूझकर उठाए गए कदमों की माँग करता है:

| बाधा | डिफ़ॉल्ट | यह क्या करती है |
|---|---|---|
| **निरस्त्र** (`ARMED=0`) | चालू | संयोजन को दबाए रखने से **कुछ नहीं** होता। आपको इसे जानबूझकर आर्म करना होगा। |
| **सिमुलेशन** (`DRY_RUN=1`) | चालू | आर्म होने पर भी, संयोजन केवल **कंपन करता है और लॉग करता है** "WOULD WIPE NOW"। कोई वाइप नहीं। |
| **दो-बटन दबाव** (`HOLD_SECONDS=5`) | चालू | **दोनों** Volume कुंजियों को पूरे समय तक **एक साथ** दबाए रखना आवश्यक है। रद्द करने के लिए किसी एक को छोड़ें। |

मॉड्यूल द्वारा वास्तव में वाइप करने के लिए आपको **जानबूझकर** यह करना होगा: इसे आर्म करें **और**
`DRY_RUN=0` सेट करें। दो अलग स्विच, ताकि कोई एक दुर्घटना पर्याप्त न हो।

जब डिवाइस दोनों कुंजियों को दबा हुआ देखता है तो यह एक बार कंपन करता है (यह आपका संकेत है कि दबाव शुरू
हो गया है)। यदि आप पूरे समय तक दबाए रखते हैं तो यह फिर से कंपन करता है और सक्रिय हो जाता है। रद्द करने
के लिए छोड़ दें।

---

## इंस्टॉलेशन

1. KernelSU, APatch या Magisk के ज़रिए zip इंस्टॉल करें (Modules > Install from storage)।
2. रीबूट करें। डेमन बूट पर अपने आप शुरू हो जाता है (लेकिन **निरस्त्र** और **सिमुलेशन** में)।

यह इंस्टॉल के समय कुछ नहीं पूछता और जब तक आर्म न किया जाए तब तक किसी चीज़ को नहीं छूता।

---

## उपयोग (क्रम में, कोई चरण न छोड़ें)

### 1. सिमुलेशन में परीक्षण (लाइव मोड से पहले अनिवार्य)

1. मैनेजर (KernelSU/APatch/Magisk) में मॉड्यूल स्क्रीन पर **Action** बटन से इसे आर्म करें।
   चूँकि `DRY_RUN=1` है, यह सुरक्षित है।
2. Volume-Down + Volume-Up को एक साथ 5 सेकंड तक दबाए रखें।
3. लॉग जाँचें:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   आपको `WOULD WIPE NOW (no action taken)` दिखना चाहिए। यदि यह दिखता है, तो पहचान **आपके** डिवाइस पर
   काम करती है। यदि नहीं, तो लॉग में "hold ... to trigger" पंक्ति देखें और `HOLD_SECONDS` समायोजित
   करें, फिर दोबारा परीक्षण करें। सिमुलेशन में लॉग में ट्रिगर देखे बिना **कभी भी** लाइव मोड में न
   बदलें।

### 2. लाइव मोड में बदलें (खतरनाक)

केवल सिमुलेशन में सत्यापित करने के बाद:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

यहाँ से आगे, मॉड्यूल के **आर्म्ड** होने पर, संयोजन को HOLD_SECONDS तक दबाए रखने से **डिवाइस मिट जाता
है**।

### 3. रोज़मर्रा में आर्म / निरस्त्र करना

मॉड्यूल स्क्रीन (KernelSU/APatch/Magisk) पर **Action** बटन का उपयोग करें। यह आर्म्ड/निरस्त्र को टॉगल करता है और
वर्तमान स्थिति + अंतिम लॉग पंक्तियाँ दिखाता है। जब भी आप किसी ऐसी स्थिति में न हों जो जोखिम को उचित
ठहराती हो, इसे **निरस्त्र** रखें।

---

## कॉन्फ़िगरेशन

फ़ाइल: `/data/adb/deadhand/config`

| कुंजी | डिफ़ॉल्ट | विवरण |
|---|---|---|
| `ARMED` | `0` | `1` आर्म करता है। Action बटन को प्राथमिकता दें। |
| `DRY_RUN` | `1` | `1` सिमुलेट करता है (केवल लॉग करता है)। `0` = **लाइव मोड, मिटाता है**। |
| `HOLD_SECONDS` | `5` (≥ 3) | सक्रिय होने के लिए दोनों Volume कुंजियों को एक साथ कितनी देर दबाए रखना है। |
| `WIPE_REASON` | `deadhand` | recovery कमांड में लिखा गया लेबल। |

`ARMED` और `DRY_RUN` तुरंत प्रभावी होते हैं। `HOLD_SECONDS` बदला? रीबूट करें (डेमन इसे बूट पर पढ़ता
है)।

---

## रद्द कैसे करें

HOLD_SECONDS समाप्त होने से पहले **किसी भी** Volume कुंजी को छोड़ दें। वाइप तभी शुरू होता है जब दोनों
कुंजियाँ पूरे समय तक एक साथ दबाई गई हों, उस बिंदु के बाद इसे **रोका नहीं जा सकता**।

---

## अनइंस्टॉल

मैनेजर से मॉड्यूल हटाएँ और रीबूट करें। वैकल्पिक रूप से, स्थिति मिटाएँ:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## सीमाएँ और ज़िम्मेदारी

- कुंजी पहचान `getevent` पर निर्भर करती है, लाइव होने से पहले अपने डिवाइस पर **हमेशा** सिमुलेशन में
  परीक्षण करें। डेमन सभी इनपुट नोड पढ़ता है, इसलिए यह इस अनुमान पर निर्भर नहीं करता कि कौन-सा नोड
  Volume कुंजियाँ ले जाता है।
- स्क्रीन-ऑफ़ डीप स्लीप एक यूज़रस्पेस डेमन में देरी कर सकती है, अपने ही डिवाइस पर (स्क्रीन बंद होने
  सहित) DRY_RUN में इशारे को सत्यापित करना ही यह पुष्टि करने का तरीका है कि यह वहाँ सही व्यवहार करता
  है।
- BCB लेखन और crypto-shred निर्माता/ROM के अनुसार भिन्न होते हैं। यदि recovery factory reset विफल भी
  हो जाए, तब भी crypto-shred डेटा को पहले ही अपुनर्प्राप्य बना देता है।
- किसी भी प्रकार की कोई वारंटी नहीं है (LICENSE देखें)। उपयोग **आपके अपने जोखिम पर** है। लेखक डेटा
  हानि, दुरुपयोग, या आकस्मिक ट्रिगरिंग के लिए ज़िम्मेदार नहीं है।
- इसे ऐसे डिवाइस पर इंस्टॉल न करें जो आपका नहीं है, और न ही किसी और के डिवाइस पर उनकी स्पष्ट, सूचित
  सहमति के बिना।

---

## श्रेय

[nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop) द्वारा **abootloop** का फोर्क,
MIT लाइसेंस के तहत। `getevent` कुंजी-पहचान ढाँचा वहीं से आता है, दो-कुंजी दबाव ट्रिगर, crypto-shred,
factory reset और सुरक्षा बाधाएँ इस फोर्क की हैं।

## यह भी देखें

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: वैश्विक डिवाइस फिंगरप्रिंट / Play Integrity स्पूफिंग, पूरे-डिवाइस के लिए प्रति-ऐप स्कोप और एक WebUI के साथ।
- **[VDBackup](https://github.com/VD171/VD-Backup)**: root के रूप में पूर्ण ऐप और डेटा बैकअप तथा पुनर्स्थापन, पूरी तरह एक WebUI से संचालित।
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: एक स्वतंत्र rooted SSH डेमन (Dropbear)।
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: एक घर्षणरहित root sideload APK इंस्टॉलर (single/batch/split), KernelSU/APatch/Magisk WebUI।
- **[VDGoogle](https://github.com/VD171/VD-Google)**: आपकी Google सेवाएँ (RCS, Wallet, Play Integrity प्रमाणन), आपके डिवाइस पर बिना इंटरनेट के पढ़ी गईं।
- **[VDInfos](https://github.com/VD171/VD-Infos)**: एक डिवाइस मेथड डिबगर जो प्रत्येक आइटम को उसे पढ़ सकने वाली हर विधि से पढ़ता है और उन्हें साथ-साथ तुलना करता है।
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: एक फ़्लैशलेस, इन्क्रीमेंटल सेल्फ-अपडेट इंजन जो KernelSU/APatch/Magisk मॉड्यूल में एम्बेडेड है।
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: VD171 के Android पारिस्थितिकी तंत्र का घर और कैटलॉग.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: Pixel `build.prop` फिंगरप्रिंट का एक डेटासेट ([@T3SL4](https://github.com/0x11DFE) का फोर्क)।
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: एक छोटे Go CLI से Telegram को एक ऑब्जेक्ट स्टोर के रूप में उपयोग करें।

## संपर्क

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## लाइसेंस

deadhand MIT लाइसेंस के तहत लाइसेंस प्राप्त है, जो अपस्ट्रीम abootloop से विरासत में मिला है। [LICENSE](LICENSE) देखें।
यह बिना किसी प्रकार की वारंटी के प्रदान किया गया है, उपयोग पूरी तरह आपके अपने जोखिम पर है।

## ट्रेडमार्क

Android, KernelSU, APatch और Magisk अपने-अपने स्वामियों के हैं। यह परियोजना स्वतंत्र है और उनसे
संबद्ध या उनके द्वारा समर्थित नहीं है।

## टैग

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **अपडेट के लिए चैनल से जुड़ें:** @Priv8_VD https://t.me/Priv8_VD
