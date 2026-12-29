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

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · Português · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork de [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> Módulo KernelSU / APatch / Magisk. Uma única função: **apagar o dispositivo** quando você
> **segura Volume-Baixo + Volume-Cima juntos por 5 segundos**.

---

## AVISO / WARNING, LEIA ISTO ANTES DE QUALQUER COISA

**Este módulo destrói TODOS os dados do dispositivo. O resultado é CATASTRÓFICO e IRREVERSÍVEL.**

- Não há "desfazer".
- Não há recuperação de dados depois que ele dispara: as chaves de criptografia são destruídas, então o conteúdo vira ruído matemático. Nem a perícia forense recupera.
- Um disparo acidental custa exatamente o que um real custa: **um dispositivo apagado**.
- Trate este módulo com o mesmo respeito que uma ferramenta que apaga discos. Porque é o que ele é.

Se você não tem **absoluta certeza** de que quer isto, **não o arme e não o coloque em modo ativo (live).** Você é a única pessoa responsável pelo que acontecer com o seu dispositivo.

**Faça backup de tudo o que importa ANTES de armar.** Depois você não pode mais.

---

## O que ele faz

Quando **armado** e em **modo ativo (live)**, ao detectar **Volume-Baixo e Volume-Cima segurados juntos por HOLD_SECONDS** (padrão 5 s), o deadhand:

1. **Crypto-shred**: sobrescreve e apaga o material das chaves de criptografia do Android (FBE em `/data/misc/vold`, chave de metadados em `/metadata`, keystore, gatekeeper). Isso torna o `userdata` ilegível **instantaneamente**, de forma irreversível.
2. **Restauração de fábrica**: escreve o comando `--wipe_data` no BCB (bootloader control block, partição `misc`) e reinicia para o recovery, que formata o `userdata`.

Soltar qualquer uma das teclas antes de o tempo acabar **cancela**. O próprio segurar é a janela para mudar de ideia.

### Por que desta forma, e não "sobrescrever com dd"

Em armazenamento moderno (eMMC/UFS com wear-leveling e overprovisioning) sobrescrever a partição **não** garante o apagamento: cópias físicas permanecem fora do alcance do `dd`, é lento e desgasta a flash. No Android 10+ (FBE / criptografia de metadados) o caminho de **qualidade** é o **crypto-shred**: destruir as chaves AES embrulhadas pelo TEE. Sem a chave, o texto cifrado é irrecuperável no mesmo instante. A restauração de fábrica entra como um segundo mecanismo (o que o sistema chama de "apagar tudo"). Redundância de segurança.

### Por que segurar duas teclas, e não o Power

O gatilho é uma combinação de Volume de propósito. No Android 12+ o sistema operacional captura **pressões rápidas no Power** para o recurso **SOS de Emergência**: pressionar o Power várias vezes rápido abre o discador de emergência (e pode fazer uma chamada de emergência). Então o sistema disputa as pressões e o Power é tanto não confiável quanto perigoso como gatilho de apagamento. As teclas de Volume não são interceptadas, não apagam a tela e são lidas de forma limpa. Um **segurar de dois botões** sustentado também é muito mais difícil de acionar por acidente do que qualquer gesto de um botão só.

---

## Travas de segurança (todas ligadas por padrão)

Como a ação é irreversível, o módulo vem **travado** e exige passos deliberados para se tornar perigoso:

| Trava | Padrão | O que faz |
|---|---|---|
| **Desarmado (Disarmed)** (`ARMED=0`) | ligada | Segurar a combinação **não faz nada**. Você precisa armá-lo de propósito. |
| **Simulação (Simulation)** (`DRY_RUN=1`) | ligada | Mesmo armado, a combinação apenas **vibra e registra** "WOULD WIPE NOW". Sem apagamento. |
| **Segurar dois botões (Two-button hold)** (`HOLD_SECONDS=5`) | ligada | Exige **ambas** as teclas de Volume seguradas **juntas** pelo tempo todo. Solte qualquer uma para cancelar. |

Para o módulo realmente apagar você precisa, **de propósito**: armá-lo **e** definir `DRY_RUN=0`. Dois interruptores separados, para que nenhum acidente isolado seja suficiente.

O dispositivo vibra uma vez quando vê as duas teclas serem pressionadas (seu sinal de que o segurar começou). Se você continuar segurando pelo tempo todo, ele vibra de novo e dispara. Solte para cancelar.

---

## Instalação

1. Instale o zip pelo KernelSU, APatch ou Magisk (Módulos > Instalar do armazenamento).
2. Reinicie. O daemon inicia sozinho no boot (mas **desarmado** e em **simulação**).

Ele não pergunta nada na instalação e não toca em nada até ser armado.

---

## Uso (em ordem, não pule nenhum passo)

### 1. Teste em simulação (obrigatório antes do modo ativo)

1. Arme-o com o botão **Action** na tela do módulo no gerenciador (KernelSU/APatch/Magisk). Como `DRY_RUN=1`, isto é seguro.
2. Segure Volume-Baixo + Volume-Cima juntos por 5 segundos.
3. Confira o log:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Você deve ver `WOULD WIPE NOW (no action taken)`. Se aparecer, a detecção funciona no **seu** dispositivo. Se não, verifique no log a linha "hold ... to trigger" e ajuste o `HOLD_SECONDS`, depois teste de novo. **Nunca** mude para o modo ativo sem ver o gatilho no log em simulação.

### 2. Mudar para o modo ativo (perigoso)

Somente após validar em simulação:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Daqui em diante, com o módulo **armado**, segurar a combinação por HOLD_SECONDS **apaga o dispositivo**.

### 3. Armar / desarmar no dia a dia

Use o botão **Action** na tela do módulo (KernelSU/APatch/Magisk). Ele alterna armado/desarmado e mostra o estado atual + as últimas linhas do log. Mantenha-o **desarmado** sempre que você não estiver numa situação que justifique o risco.

---

## Configuração

Arquivo: `/data/adb/deadhand/config`

| Chave | Padrão | Descrição |
|---|---|---|
| `ARMED` | `0` | `1` arma. Prefira o botão Action. |
| `DRY_RUN` | `1` | `1` simula (só registra). `0` = **modo ativo, apaga**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Por quanto tempo ambas as teclas de Volume devem ser seguradas juntas para disparar. |
| `WIPE_REASON` | `deadhand` | Rótulo escrito no comando do recovery. |

`ARMED` e `DRY_RUN` têm efeito ao vivo. Mudou o `HOLD_SECONDS`? reinicie (o daemon o lê no boot).

---

## Como cancelar

Solte **qualquer uma** das teclas de Volume antes de o HOLD_SECONDS acabar. O apagamento só começa depois que ambas as teclas foram seguradas juntas pelo tempo todo, após esse ponto ele **não pode ser interrompido**.

---

## Desinstalação

Remova o módulo pelo gerenciador e reinicie. Opcionalmente, apague o estado:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Limitações e responsabilidade

- A detecção de teclas depende do `getevent`, **sempre** teste em simulação no seu dispositivo antes de ir para o modo ativo. O daemon lê todos os nós de entrada, então não depende de adivinhar qual nó carrega as teclas de Volume.
- O deep sleep com a tela desligada pode atrasar um daemon em espaço de usuário, validar o gesto em DRY_RUN no seu próprio dispositivo (inclusive com a tela desligada) é a maneira de confirmar que ele se comporta ali.
- A escrita no BCB e o crypto-shred variam por fabricante/ROM. O crypto-shred já torna os dados irrecuperáveis mesmo que a restauração de fábrica do recovery falhe.
- Não há garantia de nenhum tipo (veja LICENSE). O uso é **por sua conta e risco**. O autor não se responsabiliza por perda de dados, uso indevido ou disparo acidental.
- Não instale isto em um dispositivo que não seja seu, nem no dispositivo de outra pessoa sem o consentimento explícito e informado dela.

---

## Créditos

Fork do **abootloop** por [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop), sob a licença MIT. O arcabouço de detecção de teclas `getevent` vem de lá, o gatilho de segurar duas teclas, o crypto-shred, a restauração de fábrica e as travas de segurança pertencem a este fork.

## Veja também

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: spoofing global de impressão digital do dispositivo / Play Integrity, para todo o dispositivo com escopo por app e uma WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: backup e restauração completos de apps e dados como root, inteiramente conduzidos por uma WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: um daemon SSH root autônomo (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: um instalador de APK sideload root sem atrito (único/em lote/split), WebUI KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: seus serviços Google (RCS, Wallet, atestações do Play Integrity), lidos no seu dispositivo sem internet.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: um depurador de métodos do dispositivo que lê cada item por todos os métodos capazes de lê-lo e os compara lado a lado.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: um motor de autoatualização incremental e sem flash embutido em módulos KernelSU/APatch/Magisk.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: o lar e catálogo do ecossistema Android do VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: um conjunto de dados de impressões digitais `build.prop` de Pixel (fork de [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: use o Telegram como um armazenamento de objetos a partir de uma pequena CLI em Go.

## Contatos

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Licença

deadhand é licenciado sob a licença MIT, herdada do abootloop upstream. Veja [LICENSE](LICENSE). É fornecido SEM GARANTIA DE QUALQUER TIPO, o uso é inteiramente por sua conta e risco.

## Marcas registradas

Android, KernelSU, APatch e Magisk pertencem aos seus respectivos donos. Este projeto é independente e não é afiliado a eles nem endossado por eles.

## Etiquetas

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Entre no canal para receber atualizações:** @Priv8_VD https://t.me/Priv8_VD
