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
# deadhand - installation. Asks nothing; installs DISARMED and in DRY_RUN.
SKIPUNZIP=0

ui_print ""
ui_print "  ###############################################"
ui_print "  #                                             #"
ui_print "  #            d e a d h a n d                  #"
ui_print "  #        panic wipe / dead-man switch         #"
ui_print "  #                                             #"
ui_print "  ###############################################"
ui_print ""
ui_print "  [!] WARNING - READ CAREFULLY"
ui_print ""
ui_print "  This module WIPES THE DEVICE when you HOLD"
ui_print "  Volume-Down + Volume-Up together (5s by default)."
ui_print ""
ui_print "  The result is CATASTROPHIC and IRREVERSIBLE:"
ui_print "  crypto-shred of the keys + factory reset."
ui_print "  There is NO undo. There is NO recovery."
ui_print ""
ui_print "  For safety it ships:"
ui_print "    - DISARMED (ARMED=0): the combo does nothing"
ui_print "    - in SIMULATION (DRY_RUN=1): only logs"
ui_print ""
ui_print "  To use it for real you must, on purpose:"
ui_print "    1) Arm it (Action button in the manager)"
ui_print "    2) Test in DRY_RUN and check the log"
ui_print "    3) Only then set DRY_RUN=0 in the config"
ui_print ""
ui_print "  Config: /data/adb/deadhand/config"
ui_print "  Log:    /data/adb/deadhand/deadhand.log"
ui_print ""
ui_print "  BACK UP anything that matters BEFORE arming."
ui_print ""

# Create default state/config (disarmed + dry-run).
mkdir -p /data/adb/deadhand 2>/dev/null
chmod 700 /data/adb/deadhand 2>/dev/null
if [ ! -f /data/adb/deadhand/config ]; then
  cat > /data/adb/deadhand/config <<'EOF'
ARMED=0
DRY_RUN=1
HOLD_SECONDS=5
WIPE_REASON=deadhand
EOF
  chmod 600 /data/adb/deadhand/config 2>/dev/null
fi

set_perm_recursive "${MODPATH}" 0 0 0755 0644
set_perm "${MODPATH}/service.sh"      0 0 0755
set_perm "${MODPATH}/post-fs-data.sh" 0 0 0755
set_perm "${MODPATH}/action.sh"       0 0 0755
set_perm "${MODPATH}/common/functions.sh" 0 0 0755

# An update keeps the existing config, so report what it says.
state=$( STATE=/data/adb/deadhand; . "${MODPATH}/common/functions.sh"; load_cfg; echo "${ARMED}${DRY_RUN}" )
case "${state}" in
  10) ui_print "  [!] YOUR CONFIG WAS KEPT: ARMED and LIVE."
      ui_print "  [!] After the reboot, holding the keys WIPES THE DEVICE." ;;
  11) ui_print "  Your config was kept: ARMED, simulation only." ;;
  *)  ui_print "  Installed DISARMED." ;;
esac
ui_print "  Reboot to load the daemon."
ui_print ""
