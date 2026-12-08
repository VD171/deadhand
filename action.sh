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
# deadhand - manager Action button (Magisk/KSU): arm/disarm and show state.
MODDIR="${0%/*}"
. "${MODDIR}/common/functions.sh"

ensure_state
. "${CONFIG}" 2>/dev/null

echo "==================================================="
echo "  deadhand - CATASTROPHIC, IRREVERSIBLE WIPE"
echo "  Trigger: HOLD VOL- + VOL+ together for ${HOLD_SECONDS:-5}s"
echo "==================================================="

if [ "${ARMED}" = "1" ]; then
  set_cfg ARMED 0
  log "DISARMED via Action"
  echo "  Previous state: ARMED"
  echo "  >> Now: DISARMED. Holding the combo does nothing."
else
  set_cfg ARMED 1
  log "ARMED via Action (DRY_RUN=${DRY_RUN})"
  echo "  Previous state: disarmed"
  echo "  >> Now: ARMED."
  if [ "${DRY_RUN}" = "1" ]; then
    echo "  SIMULATION MODE (DRY_RUN=1): the combo only writes to the log,"
    echo "  it does NOT wipe. Edit ${CONFIG} and set DRY_RUN=0 for live mode."
  else
    echo "  [!] LIVE MODE (DRY_RUN=0): holding VOL- + VOL+ for ${HOLD_SECONDS:-5}s"
    echo "  [!] WILL WIPE the device. Release either key to cancel."
  fi
fi

echo "---------------------------------------------------"
echo "  Config: HOLD_SECONDS=${HOLD_SECONDS}  DRY_RUN=${DRY_RUN}"
echo "  File: ${CONFIG}"
echo "---------------------------------------------------"
echo "  Last log lines (${LOG}):"
tail -n 8 "${LOG}" 2>/dev/null | sed 's/^/    /'
echo "==================================================="
