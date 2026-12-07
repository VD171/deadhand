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

# Contributing to deadhand

Thanks for helping improve deadhand. Humans and AI/agent contributors are equally welcome and held to
the same review bar.

deadhand wipes the device. Treat every change to the trigger, the crypto-shred or the factory-reset path
as safety-critical, and never weaken a safety rail (disarmed-by-default, dry-run-by-default, the full hold)
without a deliberate, documented reason.

## Ground rules

- Open an issue (or reach a contact below) before a large change, so the direction is agreed first.
- Keep the scope narrow: one fix or feature per pull request.
- Match the house conventions: POSIX `sh` on-device, and the complete contact-chain banner on every
  source file.
- Translations must preserve diacritics (no ASCII folding), and `CHANGELOG.md` stays English-only.

## Submitting a change

1. Fork and branch from the default branch.
2. Make the change, then validate it in `DRY_RUN` on a real device before anything else.
3. Describe what and why in the pull request. Keep commit messages in English.

## Reporting a problem

- Bugs: open an issue with device, root manager, module version and steps to reproduce.
- Security issues: do NOT open a public issue, see [SECURITY.md](SECURITY.md).

## Contacts

- Site           : https://vd171.ru
- Site           : https://vd.priv8.ru
- Site           : https://vd171.github.io/VD-Modules/
- Source         : https://github.com/VD171/deadhand
- GitHub         : [@VD171](https://github.com/VD171)
- XDA-Developers : [@VD171](https://xdaforums.com/m/vd171.4699873/)
- Telegram       : [@VD_Priv8](https://t.me/VD_Priv8)
- Channel        : [@Priv8_VD](https://t.me/Priv8_VD)
- Discord        : [@VD.Priv8](https://discord.com/users/1296831918989639721)
- E-mail         : vd.priv8@pm.me
