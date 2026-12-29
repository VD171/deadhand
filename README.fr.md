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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · Français · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork de [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> Module KernelSU / APatch / Magisk. Une seule fonction : **effacer l'appareil** quand vous
> **maintenez Volume-Bas + Volume-Haut ensemble pendant 5 secondes**.

---

## AVERTISSEMENT, À LIRE AVANT TOUTE AUTRE CHOSE

**Ce module détruit TOUTES les données de l'appareil. Le résultat est CATASTROPHIQUE et IRRÉVERSIBLE.**

- Il n'y a pas de « annuler ».
- Aucune récupération de données n'est possible après le déclenchement : les clés de chiffrement
  sont détruites, le contenu devient donc du bruit mathématique. Même l'analyse forensique ne le
  récupère pas.
- Un déclenchement accidentel coûte exactement la même chose qu'un vrai : **un appareil effacé.**
- Traitez ce module avec le même respect qu'un outil qui efface des disques. Parce que c'est
  exactement ce qu'il est.

Si vous n'êtes pas **absolument certain** de vouloir cela, **ne l'armez pas et ne le passez pas en
mode réel.** Vous êtes la seule personne responsable de ce qui arrive à votre appareil.

**Sauvegardez tout ce qui compte AVANT de l'armer.** Ensuite, vous ne pourrez plus.

---

## Ce qu'il fait

Lorsqu'il est **armé** et en **mode réel**, dès qu'il détecte **Volume-Bas et Volume-Haut maintenus
ensemble pendant HOLD_SECONDS** (5 s par défaut), deadhand :

1. **Crypto-effacement** : écrase et supprime le matériel de clés de chiffrement d'Android
   (FBE dans `/data/misc/vold`, clé de métadonnées dans `/metadata`, keystore, gatekeeper).
   Cela rend `userdata` illisible **instantanément**, de manière irréversible.
2. **Réinitialisation d'usine** : écrit la commande `--wipe_data` dans le BCB (bootloader control
   block, partition `misc`) et redémarre en recovery, qui formate `userdata`.

Relâcher l'une des deux touches avant la fin du temps l'**annule**. Le maintien lui-même est la
fenêtre pour changer d'avis.

### Pourquoi ainsi, et pas « écraser avec dd »

Sur le stockage moderne (eMMC/UFS avec répartition d'usure et surprovisionnement), écraser la
partition ne **garantit pas** l'effacement : des copies physiques restent hors de portée de `dd`,
c'est lent, et cela use la flash. Sur Android 10+ (chiffrement FBE / métadonnées), la voie de
**qualité** est le **crypto-effacement** : détruire les clés AES enveloppées par le TEE. Sans clé,
le texte chiffré est irrécupérable au même instant. La réinitialisation d'usine intervient comme
second mécanisme (ce que le système appelle « tout effacer »). Ceinture et bretelles.

### Pourquoi un maintien à deux touches, et pas Power

Le déclencheur est une combinaison Volume à dessein. Sur Android 12+, l'OS capte les **appuis
rapides sur Power** pour sa fonction **SOS d'urgence** : appuyer plusieurs fois rapidement sur Power
ouvre le composeur d'urgence (et peut passer un appel d'urgence). Le système entre donc en
concurrence pour les appuis, et Power est à la fois peu fiable et dangereux comme déclencheur
d'effacement. Les touches Volume ne sont pas interceptées, n'éteignent pas l'écran et se lisent
proprement. Un **maintien à deux boutons** soutenu est aussi bien plus difficile à déclencher par
accident que n'importe quel geste à un seul bouton.

---

## Garde-fous (tous actifs par défaut)

Parce que l'action est irréversible, le module est livré **verrouillé** et exige des étapes
délibérées pour devenir dangereux :

| Garde-fou | Par défaut | Ce qu'il fait |
|---|---|---|
| **Désarmé** (`ARMED=0`) | actif | Maintenir la combinaison ne fait **rien**. Vous devez l'armer volontairement. |
| **Simulation** (`DRY_RUN=1`) | actif | Même armé, la combinaison ne fait que **vibrer et journaliser** « WOULD WIPE NOW ». Aucun effacement. |
| **Maintien à deux boutons** (`HOLD_SECONDS=5`) | actif | Exige que les **deux** touches Volume soient maintenues **ensemble** pendant toute la durée. Relâchez l'une pour annuler. |

Pour que le module efface réellement, vous devez, **volontairement** : l'armer **et** régler
`DRY_RUN=0`. Deux interrupteurs distincts, pour qu'aucun accident isolé ne suffise.

L'appareil vibre une fois lorsqu'il détecte l'appui des deux touches (votre signal que le maintien a
commencé). Si vous continuez à maintenir pendant toute la durée, il vibre à nouveau et se déclenche.
Relâchez pour annuler.

---

## Installation

1. Installez le zip via KernelSU, APatch ou Magisk (Modules > Installer depuis le stockage).
2. Redémarrez. Le démon démarre tout seul au boot (mais **désarmé** et en **simulation**).

Il ne demande rien à l'installation et ne touche à rien tant qu'il n'est pas armé.

---

## Utilisation (dans l'ordre, ne sautez aucune étape)

### 1. Tester en simulation (obligatoire avant le mode réel)

1. Armez-le avec le bouton **Action** sur l'écran du module dans le gestionnaire (KernelSU/APatch/Magisk).
   Comme `DRY_RUN=1`, c'est sans danger.
2. Maintenez Volume-Bas + Volume-Haut ensemble pendant 5 secondes.
3. Vérifiez le journal :

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Vous devriez voir `WOULD WIPE NOW (no action taken)`. S'il apparaît, la détection fonctionne sur
   **votre** appareil. Sinon, cherchez dans le journal la ligne « hold ... to trigger » et ajustez
   `HOLD_SECONDS`, puis testez à nouveau. **Ne** passez **jamais** en mode réel sans avoir vu le
   déclenchement dans le journal en simulation.

### 2. Passer en mode réel (dangereux)

Uniquement après validation en simulation :

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

À partir d'ici, le module **armé**, maintenir la combinaison pendant HOLD_SECONDS **efface
l'appareil**.

### 3. Armer / désarmer au quotidien

Utilisez le bouton **Action** sur l'écran du module (KernelSU/APatch/Magisk). Il bascule armé/désarmé et affiche
l'état actuel + les dernières lignes du journal. Gardez-le **désarmé** chaque fois que vous n'êtes
pas dans une situation qui justifie le risque.

---

## Configuration

Fichier : `/data/adb/deadhand/config`

| Clé | Par défaut | Description |
|---|---|---|
| `ARMED` | `0` | `1` arme. Préférez le bouton Action. |
| `DRY_RUN` | `1` | `1` simule (journalise seulement). `0` = **mode réel, efface**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Durée pendant laquelle les deux touches Volume doivent être maintenues ensemble pour déclencher. |
| `WIPE_REASON` | `deadhand` | Étiquette écrite dans la commande du recovery. |

`ARMED` et `DRY_RUN` prennent effet immédiatement. `HOLD_SECONDS` modifié ? redémarrez (le démon le
lit au boot).

---

## Comment annuler

Relâchez **l'une ou l'autre** touche Volume avant la fin de HOLD_SECONDS. L'effacement ne démarre
qu'une fois les deux touches maintenues ensemble pendant toute la durée , passé ce point, il **ne
peut plus être arrêté**.

---

## Désinstallation

Supprimez le module depuis le gestionnaire et redémarrez. Facultativement, effacez l'état :

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Limites et responsabilité

- La détection des touches repose sur `getevent` , testez **toujours** en simulation sur votre
  appareil avant de passer en réel. Le démon lit tous les nœuds d'entrée, il ne dépend donc pas de
  deviner quel nœud porte les touches Volume.
- Le sommeil profond écran éteint peut retarder un démon en espace utilisateur , valider le geste en
  DRY_RUN sur votre propre appareil (y compris écran éteint) est la façon de confirmer qu'il se
  comporte correctement là.
- L'écriture du BCB et le crypto-effacement varient selon le fabricant/ROM. Le crypto-effacement
  rend déjà les données irrécupérables même si la réinitialisation d'usine du recovery échoue.
- Il n'y a aucune garantie d'aucune sorte (voir LICENSE). L'utilisation est **à vos propres
  risques**. L'auteur n'est pas responsable de la perte de données, d'un mauvais usage ou d'un
  déclenchement accidentel.
- N'installez pas ceci sur un appareil qui n'est pas le vôtre, ni sur l'appareil de quelqu'un
  d'autre sans son consentement explicite et éclairé.

---

## Crédits

Fork d'**abootloop** par [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop),
sous la licence MIT. L'échafaudage de détection des touches `getevent` en provient , le déclencheur
à maintien de deux touches, le crypto-effacement, la réinitialisation d'usine et les garde-fous
appartiennent à ce fork.

## Voir aussi

- **[COPG-VD](https://github.com/VD171/COPG-VD)** : usurpation d'empreinte d'appareil globale / Play Integrity, pour tout l'appareil avec une portée par application et une WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)** : sauvegarde et restauration complètes des applications et des données en root, pilotées entièrement depuis une WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)** : un démon SSH root autonome (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)** : un installateur d'APK en sideload root sans friction (simple/par lot/split), WebUI KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)** : vos services Google (RCS, Wallet, attestations Play Integrity), lus sur votre appareil sans internet.
- **[VDInfos](https://github.com/VD171/VD-Infos)** : un débogueur de méthodes d'appareil qui lit chaque élément via chaque méthode capable de le lire et les compare côte à côte.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)** : un moteur de mise à jour automatique incrémentale sans flash, intégré aux modules KernelSU/APatch/Magisk.
- **[VD-Modules](https://github.com/VD171/VD-Modules)** : le foyer et le catalogue de l'écosystème Android de VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)** : un jeu de données d'empreintes `build.prop` Pixel (fork de [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)** : utilisez Telegram comme stockage d'objets depuis une petite CLI Go.

## Contacts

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

deadhand est sous licence MIT, héritée d'abootloop en amont. Voir [LICENSE](LICENSE).
Il est fourni SANS GARANTIE D'AUCUNE SORTE , l'utilisation est entièrement à vos propres risques.

## Marques

Android, KernelSU, APatch et Magisk appartiennent à leurs propriétaires respectifs. Ce projet est
indépendant et n'est ni affilié ni approuvé par eux.

## Étiquettes

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Rejoignez le canal pour les mises à jour :** @Priv8_VD https://t.me/Priv8_VD
