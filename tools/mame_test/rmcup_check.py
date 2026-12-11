#!/usr/bin/env python3
"""rmcup_check -- leaving an alternate screen that was never entered.

The test prints KEEP1 and KEEP2, then CSI ?1049l on a console that never
sent ?1049h, then AFTERRMCUP.  Nothing is restored, so the earlier lines are
still in the console's ring, and AFTERRMCUP is drawn in the console's colors,
not in a foreground and background both zero from an empty save.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

COLS = 80


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    arr = {k: bytes.fromhex(mem[k]["hex"]) for k in ("char", "fg", "bg")
           if mem.get(k, {}).get("hex")}
    if len(arr) != 3:
        print("rmcup: INCONCLUSIVE: a memory region is missing")
        return 2
    rows = ["".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in arr["char"][r * COLS:(r + 1) * COLS])
            for r in range(len(arr["char"]) // COLS)]
    fails = []
    for keep in ("KEEP1", "KEEP2"):
        if not any(r.startswith(keep) for r in rows):
            fails.append(f"{keep} is gone from the ring")
    r = next((i for i, s in enumerate(rows) if s.startswith("AFTERRMCUP")), None)
    if r is None:
        fails.append("AFTERRMCUP not found")
    elif arr["fg"][r * COLS] == arr["bg"][r * COLS]:
        fails.append(f"AFTERRMCUP is drawn {arr['fg'][r * COLS]} on "
                     f"{arr['bg'][r * COLS]}: invisible")
    if fails:
        print("rmcup: FAIL " + "; ".join(fails))
        return 1
    print("rmcup: PASS (?1049l outside the alternate screen leaves the ring "
          "and the colors alone)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
