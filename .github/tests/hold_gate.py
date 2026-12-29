#!/usr/bin/env python3
"""Runs the trigger logic on a PC against a fake getevent.

The destruction block is cut out of the library before it is loaded: do_wipe only writes a line to the log.
Usage: python3 .github/tests/hold_gate.py [path/to/functions.sh]
BUSYBOX=/path/to/busybox runs every case in its ash, standalone, the way root managers run module scripts.
"""
import os, re, signal, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
LIB = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "../../common/functions.sh")
src = open(LIB, encoding="utf-8").read()
safe, n = re.subn(r"(?s)# Data destruction \(IRREVERSIBLE\).*?(?=# Called when the combo)", "\n", src)
assert n == 1 and not re.search(r"crypto_shred\(\)|write_bcb\(\)|do_wipe\(\)|dd if=|rm -rf|reboot recovery", safe), "destruction block not removed"

FAKE = """#!/bin/bash
case "$1" in
  -lp) echo "add device 1: /dev/input/event2"; echo "    KEY (0001): KEY_VOLUMEDOWN$(cat "$T/dn")  KEY_VOLUMEUP$(cat "$T/up")  KEY_POWER " ;;
  *) # Android 9 buffers: what the watch would print is lost when timeout kills it
     [ -n "$MUTE" ] && [ -f /dev/stdout ] && exec sleep 1000; exec tail -n 0 -f "$T/ev" ;;
esac
"""
PRE = """umask 077; STATE=$T/st; CONFIG=$STATE/config; LOG=$STATE/log; PIDFILE=$STATE/pid
vibrate() { :; }
do_wipe() { log WIPE; }
"""
DN, UP = ("dn", "DOWN"), ("up", "UP")


def run(name, shell, cfg, steps, want, mute="", pid=None):
    t = tempfile.mkdtemp(prefix="hold_")
    os.mkdir(t + "/st"); os.mkdir(t + "/bin")
    for k in ("dn", "up"): open(f"{t}/{k}", "w").write(" ")
    open(t + "/ev", "w").close()
    if cfg is not None: open(t + "/st/config", "w", newline="").write(cfg)
    if pid: open(t + "/st/pid", "w").write(pid)
    open(t + "/bin/getevent", "w").write(FAKE); os.chmod(t + "/bin/getevent", 0o755)
    open(t + "/run.sh", "w").write(safe + PRE + "run_daemon\n")
    env = {**os.environ, "T": t, "MUTE": mute, "PATH": t + "/bin:" + os.environ["PATH"]}
    p = subprocess.Popen([*shell, t + "/run.sh"], env=env, start_new_session=True, stderr=subprocess.DEVNULL)
    log = lambda: open(t + "/st/log").read() if os.path.exists(t + "/st/log") else ""
    for _ in range(100):
        if "daemon started" in log() or p.poll() is not None: break
        time.sleep(.1)
    time.sleep(1)
    for s in steps:
        if isinstance(s, (int, float)): time.sleep(s); continue
        for key, act in s:
            open(f"{t}/{key}", "w").write("*" if act == "DOWN" else " ")
            with open(t + "/ev", "a") as f:
                f.write(f"/dev/input/event2: EV_KEY       KEY_VOLUME{'DOWN' if key == 'dn' else 'UP'}       {act}\n")
    try: os.killpg(p.pid, signal.SIGTERM)
    except ProcessLookupError: pass
    p.wait()
    got = "wipe" if "WIPE\n" in log().replace("WOULD WIPE NOW", "") else "sim" if "WOULD WIPE NOW" in log() else "no"
    ok = got == want
    print(f"{'ok  ' if ok else 'FAIL'} {name} [{os.path.basename(shell[0])}] want={want} got={got}", flush=True)
    if not ok: print(log())
    return ok


P = [("dn", "DOWN"), ("up", "DOWN")]; R = [("dn", "UP"), ("up", "UP")]
c = lambda armed="ARMED=1", dry="DRY_RUN=0", hold="HOLD_SECONDS=3": "\n".join((armed, dry, hold)) + "\n"
CASES = [
    ("held the whole window", c(), [P, 6], "wipe"),
    ("two short taps", c(), [P, .4, R, .3, P, .4, R, 9], "no"),
    ("instant tap", c(), [P + R, 6], "no"),
    ("half-second tap", c(), [P, .5, R, 6], "no"),
    ("released at the last second", c(), [P, 2.6, R, 5], "no"),
    ("one key let go and pressed again inside the window", c(), [P, 1.2, [("up", "UP")], .1, [("up", "DOWN")], 1.4, R, 5], "no"),
    ("one key let go, pressed again and held", c(), [P, .5, [("up", "UP")], .3, [("up", "DOWN")], 10], "wipe"),
    ("buffered getevent, one key let go for a second", c(), [P, 1.4, [("up", "UP")], 1.0, [("up", "DOWN")], 1.0, R, 5], "no", "1"),
    ("buffered getevent, held", c(), [P, 6], "wipe", "1"),
    ("only one key", c(), [[("dn", "DOWN")], 6], "no"),
    ("disarmed", c("ARMED=0"), [P, 6], "no"),
    ("simulation", c(dry="DRY_RUN=1"), [P, 6], "sim"),
    ("DRY_RUN with CR", c(dry="DRY_RUN=1\r"), [P, 6], "sim"),
    ("DRY_RUN empty", c(dry="DRY_RUN="), [P, 6], "sim"),
    ("DRY_RUN=true", c(dry="DRY_RUN=true"), [P, 6], "sim"),
    ("DRY_RUN with spaces", c(dry="DRY_RUN = 1"), [P, 6], "sim"),
    ("DRY_RUN missing", c(dry=""), [P, 6], "sim"),
    ("ARMED with CR", c("ARMED=1\r"), [P, 6], "no"),
    ("config with a syntax error", c() + "if (\n", [P, 6], "no"),
    ("no config", None, [P, 8], "no"),
    ("HOLD_SECONDS=08", c(hold="HOLD_SECONDS=08"), [P, 11], "wipe"),
    ("HOLD_SECONDS=08 released at 6 s", c(hold="HOLD_SECONDS=08"), [P, 6, R, 5], "no"),
    ("HOLD_SECONDS=0 released at 1.5 s", c(hold="HOLD_SECONDS=0"), [P, 1.5, R, 4], "no"),
    ("HOLD_SECONDS=0 becomes 3", c(hold="HOLD_SECONDS=0"), [P, 6], "wipe"),
    ("pid file of another boot, number alive", c(), [P, 6], "wipe", "", f"{os.getpid()}\n"),
]
SHELLS = [["bash", "--posix"], ["ksh"]]
if os.environ.get("BUSYBOX"):
    os.environ["ASH_STANDALONE"] = "1"
    SHELLS = [[os.environ["BUSYBOX"], "ash"]]
jobs = [(sh, k) for sh in SHELLS for k in CASES]
with ThreadPoolExecutor(8) as ex:
    res = list(ex.map(lambda j: run(j[1][0], j[0], *j[1][1:]), jobs))
print(f"{sum(res)}/{len(res)} passed")
sys.exit(0 if all(res) else 1)
