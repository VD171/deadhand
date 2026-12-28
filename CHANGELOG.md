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

## v0.3.3

- fix(trigger): a completed hold was always read as cancelled when the module
  ran under the BusyBox shell of the root manager, so the wipe never fired. The
  gate now accepts the BusyBox exit code too, and only when the clock confirms
  that the whole window went by.
- fix(wipe fallback): the recovery command is written whole on Android 11.
- The config, log and state files are no longer writable by other users.
- The temporary file of the hold check lives in the module's own state folder.
- Polished translations and native section headings in the READMEs.

## v0.3.2

- fix(trigger): the hold-window gate now fires only on positive proof of a
  full, uninterrupted hold, failing safe on any ambiguity.
- Adds a catalog icon and the VD-Modules catalog to the contact chain, and
  lands the See-also, banner and separator polish of the standardization pass.
- No change to the crypto-shred or factory-reset logic.

## v0.3.1

- Fleet standardization pass: 21-language READMEs with a language switcher, a
  full top banner and a See-also section, the canonical contact banner, and the
  full contact-chain banner on every source file.
- Release asset renamed to `deadhand-<version>.zip`.
- No change to the wipe logic.

## v0.3.0

- **Trigger changed to a hold-combo: HOLD Volume-Down + Volume-Up together for
  HOLD_SECONDS (default 5s).** Release either key before the time is up to
  cancel. A sustained two-button hold is far harder to hit by accident than a
  tap count, and the hold itself is the change-your-mind window.
- Detection now tracks the pressed state of both keys and measures the hold with
  a `timeout getevent` clock (no events flow during a static hold, so a plain
  event loop cannot time it). A release event within the window cancels.
- Config: `WINDOW_MS`/`DEBOUNCE_MS`/`ABORT_SECONDS` replaced by `HOLD_SECONDS`.
  Existing installs keep their config. `HOLD_SECONDS` defaults to 5 if absent.

## v0.2.0

- Trigger changed from Power to Volume-Down (VOL-) 4x. On Android 12+ rapid
  Power presses are grabbed by the OS Emergency SOS feature, so Power is
  unreliable and unsafe as a trigger. Detection reads all input nodes instead of
  guessing one.

## v0.1.0

- First release of deadhand (fork of nedorazrab0/abootloop).
- Trigger: 4x Power presses (rapid) within a configurable window.
- Action: crypto-shred of the FBE/metadata/keystore keys + factory reset via BCB (recovery).
- Safety rails: ships DISARMED (ARMED=0) and in SIMULATION (DRY_RUN=1);
  abort window, debounce, single-instance daemon.
- Action button arms/disarms and shows state + log.
