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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · Español · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork de [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> Módulo KernelSU / APatch / Magisk. Una sola función: **borrar el dispositivo** cuando
> **mantienes pulsados Bajar volumen + Subir volumen juntos durante 5 segundos**.

---

## ADVERTENCIA: LEE ESTO ANTES QUE NADA

**Este módulo destruye TODOS los datos del dispositivo. El resultado es CATASTRÓFICO e IRREVERSIBLE.**

- No hay "deshacer".
- No hay recuperación de datos después de que se dispara: las claves de cifrado quedan
  destruidas, así que el contenido se convierte en ruido matemático. Ni siquiera el
  análisis forense lo recupera.
- Un disparo accidental cuesta exactamente lo mismo que uno real: **un dispositivo borrado**.
- Trata este módulo con el mismo respeto que una herramienta que borra discos. Porque eso
  es lo que es.

Si no estás **absolutamente seguro** de que quieres esto, **no lo armes ni lo pases a modo
real.** Eres la única persona responsable de lo que le ocurra a tu dispositivo.

**Haz copia de seguridad de todo lo que importe ANTES de armarlo.** Después ya no podrás.

---

## Qué hace

Cuando está **armado** y en **modo real**, al detectar **Bajar volumen y Subir volumen
mantenidos juntos durante HOLD_SECONDS** (5 s por defecto), deadhand:

1. **Crypto-shred**: sobrescribe y elimina el material de claves de cifrado de Android
   (FBE en `/data/misc/vold`, clave de metadatos en `/metadata`, keystore, gatekeeper).
   Esto deja `userdata` ilegible **al instante**, de forma irreversible.
2. **Restablecimiento de fábrica**: escribe el comando `--wipe_data` en el BCB (bloque de
   control del bootloader, partición `misc`) y reinicia en recovery, que formatea `userdata`.

Soltar cualquiera de las dos teclas antes de que se cumpla el tiempo lo **cancela**. La
propia pulsación mantenida es la ventana para cambiar de opinión.

### Por qué así, y no "sobrescribir con dd"

En el almacenamiento moderno (eMMC/UFS con nivelación de desgaste y sobreaprovisionamiento)
sobrescribir la partición **no** garantiza el borrado: quedan copias físicas fuera del
alcance de `dd`, es lento y desgasta la memoria flash. En Android 10+ (FBE / cifrado de
metadatos) la vía de **calidad** es el **crypto-shred**: destruir las claves AES envueltas
por el TEE. Sin clave, el texto cifrado es irrecuperable en ese mismo instante. El
restablecimiento de fábrica entra como segundo mecanismo (lo que el sistema llama "borrar
todo"). Cinturón y tirantes (doble seguridad).

### Por qué una pulsación de dos teclas, y no el botón de encendido

El disparador es una combinación de volumen a propósito. En Android 12+ el sistema
operativo acapara las **pulsaciones rápidas del botón de encendido** para su función de
**SOS de emergencia**: pulsar encendido varias veces rápido abre el marcador de emergencia
(y puede realizar una llamada de emergencia). Así que el sistema compite por las pulsaciones
y el botón de encendido es poco fiable y peligroso como disparador de borrado. Las teclas de
volumen no se interceptan, no apagan la pantalla y se leen con claridad. Además, una
**pulsación mantenida de dos botones** es mucho más difícil de activar por accidente que
cualquier gesto de un solo botón.

---

## Mecanismos de seguridad (todos activos por defecto)

Como la acción es irreversible, el módulo se entrega **bloqueado** y requiere pasos
deliberados para volverse peligroso:

| Mecanismo | Por defecto | Qué hace |
|---|---|---|
| **Desarmado** (`ARMED=0`) | activo | Mantener la combinación **no hace nada**. Debes armarlo a propósito. |
| **Simulación** (`DRY_RUN=1`) | activo | Incluso armado, la combinación solo **vibra y registra** "WOULD WIPE NOW". No borra. |
| **Pulsación de dos botones** (`HOLD_SECONDS=5`) | activo | Necesita **ambas** teclas de volumen mantenidas **juntas** todo el tiempo. Suelta cualquiera para cancelar. |

Para que el módulo borre de verdad debes, **a propósito**: armarlo **y** poner `DRY_RUN=0`.
Dos interruptores separados, para que ningún accidente aislado baste.

El dispositivo vibra una vez cuando detecta que se pulsan ambas teclas (tu señal de que la
pulsación ha empezado). Si sigues manteniéndola todo el tiempo, vibra de nuevo y se dispara.
Suelta para cancelar.

---

## Instalación

1. Instala el zip con KernelSU, APatch o Magisk (Módulos > Instalar desde almacenamiento).
2. Reinicia. El daemon arranca por sí solo en el arranque (pero **desarmado** y en **simulación**).

No pregunta nada al instalar y no toca nada hasta que se arma.

---

## Uso (en orden, no te saltes ningún paso)

### 1. Probar en simulación (obligatorio antes del modo real)

1. Ármalo con el botón **Action** en la pantalla del módulo en el gestor (KernelSU/APatch/Magisk).
   Como `DRY_RUN=1`, esto es seguro.
2. Mantén pulsados Bajar volumen + Subir volumen juntos durante 5 segundos.
3. Revisa el registro:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Deberías ver `WOULD WIPE NOW (no action taken)`. Si aparece, la detección funciona en
   **tu** dispositivo. Si no, busca en el registro la línea "hold ... to trigger" y ajusta
   `HOLD_SECONDS`, luego prueba de nuevo. **Nunca** pases a modo real sin haber visto el
   disparador en el registro en simulación.

### 2. Pasar a modo real (peligroso)

Solo después de validar en simulación:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

A partir de aquí, con el módulo **armado**, mantener la combinación durante HOLD_SECONDS
**borra el dispositivo**.

### 3. Armar / desarmar en el día a día

Usa el botón **Action** en la pantalla del módulo (KernelSU/APatch/Magisk). Alterna entre
armado/desarmado y muestra el estado actual + las últimas líneas del registro. Mantenlo
**desarmado** siempre que no estés en una situación que justifique el riesgo.

---

## Configuración

Archivo: `/data/adb/deadhand/config`

| Clave | Por defecto | Descripción |
|---|---|---|
| `ARMED` | `0` | `1` arma. Prefiere el botón Action. |
| `DRY_RUN` | `1` | `1` simula (solo registra). `0` = **modo real, borra**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Cuánto tiempo deben mantenerse juntas ambas teclas de volumen para dispararse. |
| `WIPE_REASON` | `deadhand` | Etiqueta escrita en el comando de recovery. |

`ARMED` y `DRY_RUN` surten efecto al momento. ¿Cambiaste `HOLD_SECONDS`? reinicia (el daemon lo lee en el arranque).

---

## Cómo cancelar

Suelta **cualquiera** de las teclas de volumen antes de que se cumpla HOLD_SECONDS. El
borrado solo empieza una vez que ambas teclas se han mantenido juntas todo el tiempo, a
partir de ese punto **no se puede detener**.

---

## Desinstalación

Quita el módulo desde el gestor y reinicia. Opcionalmente, borra el estado:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Limitaciones y responsabilidad

- La detección de teclas depende de `getevent`, prueba **siempre** en simulación en tu
  dispositivo antes de pasar a modo real. El daemon lee todos los nodos de entrada, así que
  no depende de adivinar qué nodo lleva las teclas de volumen.
- El sueño profundo con la pantalla apagada puede retrasar un daemon de espacio de usuario;
  validar el gesto en DRY_RUN en tu propio dispositivo (incluso con la pantalla apagada) es
  la manera de confirmar que se comporta bien ahí.
- La escritura del BCB y el crypto-shred varían según el fabricante/ROM. El crypto-shred ya
  deja los datos irrecuperables aunque falle el restablecimiento de fábrica del recovery.
- No hay garantía de ningún tipo (consulta LICENSE). El uso es **bajo tu propio riesgo**. El
  autor no es responsable de la pérdida de datos, el mal uso ni el disparo accidental.
- No instales esto en un dispositivo que no sea tuyo, ni en el dispositivo de otra persona
  sin su consentimiento explícito e informado.

---

## Créditos

Fork de **abootloop** de [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop),
bajo la licencia MIT. El andamiaje de detección de teclas con `getevent` viene de ahí, el
disparador de pulsación de dos teclas, el crypto-shred, el restablecimiento de fábrica y los
mecanismos de seguridad pertenecen a este fork.

## Véase también

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: falsificación de la huella global del dispositivo / Play Integrity, en todo el dispositivo con alcance por app y una WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: copia de seguridad y restauración completas de apps y datos como root, gestionadas por completo desde una WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: un daemon SSH independiente con root (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: un instalador de APK por sideload con root sin fricción (individual/por lotes/split), WebUI para KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: tus servicios de Google (RCS, Wallet, certificaciones de Play Integrity), leídos en tu dispositivo sin internet.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: un depurador de métodos del dispositivo que lee cada elemento por cada método que puede leerlo y los compara lado a lado.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: un motor de autoactualización incremental sin flasheo, integrado en módulos KernelSU/APatch/Magisk.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: el hogar y catálogo del ecosistema Android de VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: un conjunto de datos de huellas `build.prop` de Pixel (fork de [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: usa Telegram como almacén de objetos desde una pequeña CLI en Go.

## Contactos

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Licencia

deadhand se distribuye bajo la licencia MIT, heredada del abootloop original. Consulta [LICENSE](LICENSE).
Se proporciona SIN GARANTÍA DE NINGÚN TIPO, el uso es enteramente bajo tu propio riesgo.

## Marcas comerciales

Android, KernelSU, APatch y Magisk pertenecen a sus respectivos propietarios. Este proyecto
es independiente y no está afiliado a ellos ni respaldado por ellos.

## Etiquetas

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Únete al canal para las actualizaciones:** @Priv8_VD https://t.me/Priv8_VD
