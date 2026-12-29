#!/usr/bin/env python3
"""Runs the Action button on a PC, in a temporary folder and without the destruction block.

Checks that what it says matches what is in the config. Usage: python3 .github/tests/action_state.py [path/to/action.sh]
BUSYBOX=/path/to/busybox runs it in the BusyBox ash, standalone.
"""
import os, re, subprocess, sys, tempfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
action = open(sys.argv[1] if len(sys.argv) > 1 else ROOT + "/action.sh", encoding="utf-8").read()
safe, n = re.subn(r"(?s)# Data destruction \(IRREVERSIBLE\).*?(?=# Called when the combo)", "\n", open(ROOT + "/common/functions.sh", encoding="utf-8").read())
assert n == 1 and not re.search(r"crypto_shred\(\)|write_bcb\(\)|do_wipe\(\)|dd if=|rm -rf|reboot recovery", safe), "destruction block not removed"

BASE = "ARMED=%s\nDRY_RUN=%s\nHOLD_SECONDS=5\n"
CASES = [  # name, config, read-only, expected text, unexpected text, ARMED line afterwards
    ("arm, simulation", BASE % (0, 1), False, "SIMULATION MODE", "FAILED", "1"),
    ("arm, live", BASE % (0, 0), False, "LIVE MODE", "FAILED", "1"),
    ("disarm", BASE % (1, 0), False, "Now: DISARMED", "FAILED", "0"),
    ("no config", None, False, "SIMULATION MODE", "FAILED", "1"),
    ("config with an error, disarmed", BASE % (0, 0) + "if (\n", False, "Nothing was changed", "ARMS the module", "0"),
    ("config with an error, armed", BASE % (1, 0) + "if (\n", False, "ARMS the module", "FAILED", "1"),
    ("cannot arm", BASE % (0, 1), True, "FAILED TO ARM", "SIMULATION MODE", "0"),
    ("cannot disarm", BASE % (1, 0), True, "FAILED TO DISARM", "Now: DISARMED", "1"),
]
shells = [["bash", "--posix"], ["ksh"]]
if os.environ.get("BUSYBOX"):
    os.environ["ASH_STANDALONE"] = "1"
    shells = [[os.environ["BUSYBOX"], "ash"]]
bad = total = 0
for sh in shells:
    for name, cfg, ro, want, never, armed in CASES:
        t = tempfile.mkdtemp(prefix="action_"); os.mkdir(t + "/common"); os.mkdir(t + "/st")
        lib = safe + f"\nSTATE={t}/st; CONFIG=$STATE/config; LOG=$STATE/log\n"
        if ro: lib += "set_cfg() { return 1; }\n"
        open(t + "/common/functions.sh", "w").write(lib); open(t + "/action.sh", "w").write(action)
        if cfg is not None: open(t + "/st/config", "w").write(cfg)
        out = subprocess.run([*sh, t + "/action.sh"], capture_output=True, text=True, timeout=20).stdout
        got = re.search(r"(?m)^ARMED=(.*)$", open(t + "/st/config").read())[1]
        ok = want in out and never not in out and got == armed
        total += 1; bad += not ok
        print(f"{'ok  ' if ok else 'FAIL'} {name} [{os.path.basename(sh[0])}]")
        if not ok: print(out, "ARMED in the file:", got)
print(f"{total - bad}/{total} passed")
sys.exit(bool(bad))
