#!/usr/bin/env python3
"""ctrlc_check -- an interrupted full-screen program gives the terminal back.

The test starts the program and interrupts it with SIGINT, what ^C sends;
the shell then runs `echo B''ACK'.  The terminal is back if the typed
line is echoed (its quotes are on the screen, which they would not be with
echo still off) and the console is out of the alternate screen
(CON_ALT_SAVE's first word, the saved stride, is zero).

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    if not mem.get("char", {}).get("hex") or not mem.get("alt", {}).get("hex"):
        print("ctrlc: INCONCLUSIVE: a memory region is missing")
        return 2
    cb = bytes.fromhex(mem["char"]["hex"])
    text = "".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " " for b in cb)
    alt = int.from_bytes(bytes.fromhex(mem["alt"]["hex"])[:2], "little")
    fails = []
    if "B''ACK" not in text:
        fails.append("the typed line was not echoed: echo is still off")
    if alt:
        fails.append(f"still in the alternate screen (saved stride {alt})")
    if fails:
        print("ctrlc: FAIL " + "; ".join(fails))
        return 1
    print("ctrlc: PASS (echo back on, out of the alternate screen)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
