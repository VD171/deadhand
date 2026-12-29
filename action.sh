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
# deadhand - manager Action button (KernelSU/APatch/Magisk): arm/disarm and show state.
MODDIR="${0%/*}"
. "${MODDIR}/common/functions.sh"

ensure_state
load_cfg

echo "==================================================="
echo "  deadhand - CATASTROPHIC, IRREVERSIBLE WIPE"
echo "  Trigger: HOLD VOL- + VOL+ together for ${HOLD_SECONDS}s"
echo "==================================================="

if [ "${CONFIG_OK}" != "1" ]; then
  # Leave the file alone: an ARMED=1 written now would take effect unnoticed once the user fixes the error.
  log "Action changed nothing: the config has an error"
  echo "  [!] THE CONFIG HAS AN ERROR AND CANNOT BE LOADED."
  echo "  >> Now: DISARMED while the error is there. Nothing was changed."
  if grep -q '^ARMED=1' "${CONFIG}" 2>/dev/null; then
    echo "  [!] The file says ARMED=1: fixing the error ARMS the module."
  fi
  echo "  Fix the file, or delete it to get the default one back."
elif [ "${ARMED}" = "1" ]; then
  set_cfg ARMED 0
  load_cfg    # show what the file says, not what was asked
  echo "  Previous state: ARMED"
  if [ "${ARMED}" = "0" ]; then
    log "DISARMED via Action"
    echo "  >> Now: DISARMED. Holding the combo does nothing."
  else
    log "Action could not disarm: ${CONFIG} was not written"
    echo "  [!] FAILED TO DISARM: ${CONFIG} could not be written."
    echo "  [!] STILL ARMED. Disable the module and reboot."
  fi
else
  set_cfg ARMED 1
  load_cfg
  echo "  Previous state: disarmed"
  if [ "${ARMED}" = "0" ]; then
    log "Action could not arm: ${CONFIG} was not written"
    echo "  [!] FAILED TO ARM: ${CONFIG} could not be written."
  elif [ "${DRY_RUN}" = "1" ]; then
    log "ARMED via Action (DRY_RUN=1)"
    echo "  >> Now: ARMED."
    echo "  SIMULATION MODE (DRY_RUN=1): the combo only writes to the log,"
    echo "  it does NOT wipe. Edit ${CONFIG} and set DRY_RUN=0 for live mode."
  else
    log "ARMED via Action (DRY_RUN=0)"
    echo "  >> Now: ARMED."
    echo "  [!] LIVE MODE (DRY_RUN=0): holding VOL- + VOL+ for ${HOLD_SECONDS}s"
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
