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
# deadhand - function library (POSIX sh / busybox).
#
# ##########################################################################
# #  WARNING: this module WIPES THE DEVICE. The functions below destroy    #
# #  data IRREVERSIBLY. Do not call do_wipe/crypto_shred by hand unless     #
# #  you understand exactly what they do.                                   #
# ##########################################################################
#
# Trigger: HOLD Volume-Down + Volume-Up together for HOLD_SECONDS (default 5s).
#          Release either key before the time is up to CANCEL.
# (Volume is used instead of Power because on Android 12+ rapid Power presses
#  are grabbed by the OS Emergency SOS feature; see the README.)

umask 022    # root managers run module scripts with umask 0: the log and state files would be world-writable

STATE=/data/adb/deadhand
CONFIG="${STATE}/config"
LOG="${STATE}/deadhand.log"
PIDFILE="${STATE}/daemon.pid"

# ---------------------------------------------------------------------------
# State and configuration
# ---------------------------------------------------------------------------

log() {
  # Timestamped log. Keeps at most ~500 lines so it does not grow forever.
  echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "${LOG}" 2>/dev/null
  if [ -f "${LOG}" ]; then
    lines=$(wc -l < "${LOG}" 2>/dev/null || echo 0)
    if [ "${lines}" -gt 600 ] 2>/dev/null; then
      tail -n 400 "${LOG}" > "${LOG}.tmp" 2>/dev/null && mv "${LOG}.tmp" "${LOG}" 2>/dev/null
    fi
  fi
}

ensure_state() {
  mkdir -p "${STATE}" 2>/dev/null
  chmod 700 "${STATE}" 2>/dev/null
  chmod go-w "${STATE}"/* 2>/dev/null    # files created before the umask was set
  if [ ! -f "${CONFIG}" ]; then
    cat > "${CONFIG}" <<'EOF'
# deadhand - runtime configuration.
# ##########################################################################
# #  CATASTROPHIC WIPE MODULE. Read the README before touching this.       #
# ##########################################################################
#
# Trigger: HOLD Volume-Down + Volume-Up together for HOLD_SECONDS.
#          Release either key before the time is up to cancel.
#
# ARMED : 0 = disarmed (holding the combo does NOTHING). 1 = armed.
#         Prefer arming/disarming from the manager Action button (KernelSU/APatch/Magisk).
# DRY_RUN : anything but 0 = simulate (only vibrates and logs "WOULD WIPE NOW"; no wipe).
#           0 = LIVE MODE. Holding the combo for HOLD_SECONDS WIPES the device.
# HOLD_SECONDS : how long both keys must be held together to fire (3 or more).
# WIPE_REASON : label written into the recovery command (trace in the wipe log).
#
# Changed HOLD_SECONDS? reboot (the daemon reads it at start). ARMED and DRY_RUN
# are read on every trigger (they take effect live).

ARMED=0
DRY_RUN=1
HOLD_SECONDS=5
WIPE_REASON=deadhand
EOF
    chmod 600 "${CONFIG}" 2>/dev/null
  fi
}

# set_cfg KEY VALUE  -> write/update the key in the config file
set_cfg() {
  k="$1"; v="$2"
  ensure_state
  if grep -q "^${k}=" "${CONFIG}" 2>/dev/null; then
    sed -i "s/^${k}=.*/${k}=${v}/" "${CONFIG}"
  else
    echo "${k}=${v}" >> "${CONFIG}"
  fi
}

# Load the config on top of the safe defaults. Only an exact ARMED=1 arms and only an exact DRY_RUN=0 goes live:
# a missing file, a missing line, a typo or a stray CR all resolve to the safe side.
load_cfg() {
  ARMED=0; DRY_RUN=1; HOLD_SECONDS=5; WIPE_REASON=deadhand; CONFIG_OK=1
  # A syntax error ends some shells and is skipped by others: check the syntax, then try the file in a subshell.
  case "$( sh -n "${CONFIG}" 2>/dev/null && ( . "${CONFIG}"; echo "loaded" ) 2>/dev/null )" in
    *loaded) . "${CONFIG}" 2>/dev/null ;;
    *) CONFIG_OK=0; log "config unreadable -> disarmed, simulation" ;;
  esac
  [ "${ARMED}" = "1" ] || ARMED=0
  [ "${DRY_RUN}" = "0" ] || DRY_RUN=1
  while : ; do case "${HOLD_SECONDS}" in 0?*) HOLD_SECONDS="${HOLD_SECONDS#0}" ;; *) break ;; esac; done
  case "${HOLD_SECONDS}" in
    ""|*[!0-9]*|????*) log "HOLD_SECONDS is not a valid number -> 5"; HOLD_SECONDS=5 ;;
    0|1|2)             log "HOLD_SECONDS=${HOLD_SECONDS} is too short -> 3"; HOLD_SECONDS=3 ;;
  esac
}

# ---------------------------------------------------------------------------
# Key detection
# ---------------------------------------------------------------------------

# List the /dev/input/eventN nodes that advertise the volume keys (diagnostic;
# the daemon reads ALL nodes, this is only logged at startup).
list_volume_nodes() {
  getevent -lp 2>/dev/null | awk '
    /add device [0-9]+:/                 { path=$4 }
    /KEY_VOLUMEUP|KEY_VOLUMEDOWN/ && path { print path; path="" }
  ' | sort -u
}

# Haptic feedback, best effort (varies by device).
vibrate() {
  ms="${1:-200}"
  echo "${ms}" > /sys/class/timed_output/vibrator/enable 2>/dev/null && return 0
  echo "${ms}" > /sys/class/leds/vibrator/duration 2>/dev/null
  echo 1       > /sys/class/leds/vibrator/activate 2>/dev/null
}

# Hundredths of a second since boot; empty when it cannot be read.
uptime_cs() {
  read -r _up _ < /proc/uptime 2>/dev/null || return 0
  case "${_up}" in *[!0-9.]*|"") return 0 ;; *.??) echo "${_up%.*}${_up#*.}" ;; esac
}

# 0 = the kernel says BOTH volume keys are down right now. `getevent -lp` marks a pressed key with "*" (EVIOCGKEY).
# An event only says what happened, maybe seconds ago; the wipe depends on what is true now.
both_down() {
  _bd=$(timeout 3 getevent -lp 2>/dev/null)
  case "${_bd}" in *"KEY_VOLUMEUP*"*) : ;; *) return 1 ;; esac
  case "${_bd}" in *"KEY_VOLUMEDOWN*"*) return 0 ;; esac
  return 1
}

# Wait HOLD_SECONDS with both keys down.
# Returns 0 = held the full window (fire), 1 = anything else (cancel).
#
# FAIL-SAFE: this gates an IRREVERSIBLE wipe, so FIRE requires POSITIVE proof:
#   1. both keys are down when the window opens, every second and when it closes (kernel state; the getevent of
#      Android 9 buffers its output, so there the event stream alone would miss a release);
#   2. no volume key was pressed or released in between (event stream);
#   3. the clock confirms that the whole window went by.
# Any anomaly (tool missing, getevent exiting early, no permission) resolves to CANCEL.
hold_check() {
  command -v timeout  >/dev/null 2>&1 || { log "hold_check: timeout unavailable -> cancel"; return 1; }
  command -v getevent >/dev/null 2>&1 || { log "hold_check: getevent unavailable -> cancel"; return 1; }
  _hc_out="${STATE}/.hold.$$"
  _hc_t0=$(uptime_cs)
  both_down || return 1
  timeout "${HOLD_SECONDS}" getevent -lq >"$_hc_out" 2>/dev/null &
  _hc_w=$!; _hc_n=1; _hc_ok=1
  while [ "${_hc_n}" -lt "${HOLD_SECONDS}" ]; do
    sleep 1; both_down || { _hc_ok=0; break; }
    _hc_n=$((_hc_n + 1))
  done
  wait "${_hc_w}"; _hc_rc=$?
  _hc_t1=$(uptime_cs)
  # timeout ends the watch with rc 124 (toybox) or 143 (busybox, which the root managers put first). 143 alone
  # could also be a stray TERM, so the clock must agree that the full window went by. Anything else -> cancel.
  case "${_hc_rc}" in 124|143) : ;; *) _hc_t1="" ;; esac
  if [ -z "${_hc_t0}" ] || [ -z "${_hc_t1}" ] || [ $((_hc_t1 - _hc_t0)) -lt $((HOLD_SECONDS * 100)) ]; then
    rm -f "$_hc_out"; log "hold_check: watch ended early (rc=${_hc_rc}) -> cancel"; return 1
  fi
  [ "${_hc_ok}" = 1 ] || { rm -f "$_hc_out"; return 1; }
  # A key that stays down only repeats. DOWN counts too: it means the key had been released before.
  if [ ! -f "$_hc_out" ] || grep -qE 'KEY_VOLUME(UP|DOWN)[[:space:]]+(UP|DOWN)' "$_hc_out" 2>/dev/null; then
    rm -f "$_hc_out"; return 1
  fi
  rm -f "$_hc_out"
  both_down
}

# ---------------------------------------------------------------------------
# Data destruction (IRREVERSIBLE)
# ---------------------------------------------------------------------------

# Crypto-shred: destroys the encryption key material (FBE + metadata +
# gatekeeper/keystore). On encrypted devices this makes userdata unreadable
# instantly, without relying on overwriting the flash (which is incomplete due
# to wear-leveling). This is the "belt" that guarantees irreversibility even if
# the recovery wipe is interrupted.
crypto_shred() {
  log "crypto-shred: destroying FBE/metadata/keystore keys"
  targets="
    /data/misc/vold
    /data/vold
    /metadata/vold
    /data/misc/keystore
    /data/misc/keystore2
    /data/system_de
    /data/system/locksettings.db
    /data/system/locksettings.db-wal
    /data/system/locksettings.db-shm
    /data/system/gatekeeper.password.key
    /data/system/gatekeeper.pattern.key
  "
  for p in ${targets}; do
    [ -e "${p}" ] || continue
    find "${p}" -type f 2>/dev/null | while read -r f; do
      dd if=/dev/urandom of="${f}" bs=4096 count=1 conv=notrunc 2>/dev/null
    done
    rm -rf "${p}" 2>/dev/null
    log "  shredded: ${p}"
  done
  sync
}

# Locate the 'misc' partition (bootloader control block / BCB).
find_misc() {
  for p in \
    /dev/block/by-name/misc \
    /dev/block/bootdevice/by-name/misc \
    /dev/block/platform/*/by-name/misc \
    /dev/block/platform/*/*/by-name/misc ; do
    [ -e "${p}" ] && { echo "${p}"; return 0; }
  done
  return 1
}

# Write "boot-recovery" + "--wipe_data" into the BCB. On the next boot the
# recovery performs the factory reset (on FBE, that discards the class keys).
# bootloader_message layout: command[32], status[32], recovery[768...].
write_bcb() {
  misc=$(find_misc) || return 1
  tmp="${STATE}/bcb.img"
  {
    printf 'boot-recovery'                # 13 bytes
    dd if=/dev/zero bs=1 count=19 2>/dev/null   # pad command[32]
    dd if=/dev/zero bs=1 count=32 2>/dev/null   # status[32]
    printf 'recovery\n--wipe_data\n--reason=%s\n' "${WIPE_REASON:-deadhand}"
    dd if=/dev/zero bs=1 count=768 2>/dev/null  # clear what an older command left in recovery[768]
  } > "${tmp}" 2>/dev/null
  dd if="${tmp}" of="${misc}" bs=1 count=832 conv=notrunc 2>/dev/null || { rm -f "${tmp}"; return 1; }
  rm -f "${tmp}" 2>/dev/null
  log "BCB written to ${misc}"
  return 0
}

do_reboot_recovery() {
  sync
  reboot recovery 2>/dev/null \
    || svc power reboot recovery 2>/dev/null \
    || /system/bin/reboot recovery 2>/dev/null \
    || setprop sys.powerctl reboot,recovery 2>/dev/null
}

# Catastrophic sequence: kill the keys, arm the recovery, reboot.
do_wipe() {
  log "!!! EXECUTING WIPE !!!"
  crypto_shred
  if write_bcb; then
    log "rebooting into recovery (factory reset)"
    do_reboot_recovery
  else
    log "misc/BCB unavailable - falling back to /cache + framework"
    mkdir -p /cache/recovery 2>/dev/null
    # not `printf --`: the toybox of Android 11 prints the "--" and drops the rest
    printf '%s\n' '--wipe_data' "--reason=${WIPE_REASON:-deadhand}" \
      > /cache/recovery/command 2>/dev/null
    sync
    am broadcast -a android.intent.action.FACTORY_RESET \
      --receiver-permission android.permission.MASTER_CLEAR -p android 2>/dev/null
    do_reboot_recovery
  fi
}

# Called when the combo has been held for the full HOLD_SECONDS.
trigger_sequence() {
  # Read fresh ARMED/DRY_RUN from disk (they take effect live).
  load_cfg
  if [ "${ARMED}" != "1" ]; then
    log "combo held, but DISARMED - ignored"
    return 0
  fi
  log "TRIGGER: combo held (armed)"
  if [ "${DRY_RUN}" != "0" ]; then
    log "DRY_RUN -> WOULD WIPE NOW (no action taken)"
    vibrate 120; vibrate 120
    return 0
  fi
  vibrate 600
  do_wipe
}

# ---------------------------------------------------------------------------
# Persistent daemon
# ---------------------------------------------------------------------------

run_daemon() {
  ensure_state
  load_cfg

  # Single instance. The pid only counts within the boot that wrote it: after a reboot the number may belong to anything.
  _boot=""; read -r _boot < /proc/sys/kernel/random/boot_id 2>/dev/null
  _opid=""; _oboot=""; [ -f "${PIDFILE}" ] && read -r _opid _oboot < "${PIDFILE}" 2>/dev/null
  if [ -n "${_opid}" ] && [ -n "${_boot}" ] && [ "${_oboot}" = "${_boot}" ] && kill -0 "${_opid}" 2>/dev/null; then
    log "daemon already running (pid ${_opid}) - exiting"
    return 0
  fi
  _pid=$$; read -r _pid _ < /proc/self/stat 2>/dev/null    # $$ would be the script that started this subshell
  echo "${_pid} ${_boot}" > "${PIDFILE}"
  log "daemon started (pid ${_pid}); volume nodes: $(list_volume_nodes | tr '\n' ' ')"

  while : ; do
    # Read ALL input devices: KEY_VOLUME* is advertised by several nodes, so guessing one picks the wrong node.
    # An event is only the wake-up call. Whether the keys are down is asked to the kernel, because the events of
    # a cancelled window stay queued in this pipe and are read later, when they are no longer true.
    getevent -lq 2>/dev/null | while IFS= read -r line; do
      case "${line}" in
        *KEY_VOLUMEDOWN*DOWN*|*KEY_VOLUMEUP*DOWN*) : ;;
        *) continue ;;
      esac
      both_down || continue
      log "VOL- + VOL+ down; hold ${HOLD_SECONDS}s to trigger (release cancels)"
      vibrate 150
      if hold_check; then
        trigger_sequence
      else
        log "combo released early - cancelled"
      fi
    done
    # getevent died (hotplug/error): restart without a busy-loop.
    sleep 2
  done
}
