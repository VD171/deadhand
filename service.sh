#!/system/bin/sh
# ======================================================================
#  DEADHAND  ::  panic wipe
#  Crypto-shred of the FBE keys + factory reset on a configurable key-hold gesture. Ships DISARMED and in DRY_RUN.
#
#  Copyright (C) 2026  VD171
#  SPDX-License-Identifier: MIT
#
#  Fork of nedorazrab0/abootloop (MIT). Free software under the MIT license;
#  see LICENSE. NO WARRANTY: use is entirely at your own risk.
#
#  Site           : https://vd171.ru
#  Site           : https://vd.priv8.ru
#  Site           : https://vd171.github.io/VD-Modules/
#  Source         : https://github.com/VD171/deadhand
#  GitHub         : @VD171 https://github.com/VD171
#  XDA-Developers : @VD171 https://xdaforums.com/m/vd171.4699873/
#  Telegram       : @VD_Priv8 https://t.me/VD_Priv8
#  Channel        : @Priv8_VD https://t.me/Priv8_VD
#  Discord        : @VD.Priv8 https://discord.com/users/1296831918989639721
#  E-mail         : vd.priv8@pm.me
# ======================================================================
# deadhand - starts the panic daemon at boot (late_start service).
MODDIR="${0%/*}"
. "${MODDIR}/common/functions.sh"

ensure_state

# Launch the daemon detached. It only TRIGGERS if ARMED=1 in the config;
# installed disarmed and in DRY_RUN, so starting it here is safe.
( run_daemon ) &
