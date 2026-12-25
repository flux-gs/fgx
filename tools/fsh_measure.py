#!/usr/bin/env python3
"""fsh_measure -- fsh(1) beside tcsh, zsh and sh on FGX in MAME: how long each takes to
start, what it takes of memory, how many fit, and how fast it works.

Each shell has a machine of its own, freshly started, so that its first start reads
it from the disk.  Times are the machine's own, at 7 MHz.

  fsh_measure.py [shell ...]
"""
import json
import os
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
TESTS = ROOT / "tools/mame_test/tests"
OUT = ROOT / "build/host"
SHELLS = ["fsh", "tcsh", "zsh", "sh"]

# What each does: a name, and the command in a shell of its own.  @ is the shell.
WORK = [
    ("first start", "@ -c exit"),
    ("start again", "@ -c exit"),
    ("20 x /bin/true", {"tcsh": "@ -fc 'foreach i (1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0)\n/bin/true\nend'",
                        "": "@ -c 'for i in 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0; do /bin/true; done'"}),
    ("a pipe of three, 5 times", {"tcsh": "@ -fc 'foreach i (1 2 3 4 5)\ncat /etc/passwd | cat | cat > /dev/null\nend'",
                                  "": "@ -c 'for i in 1 2 3 4 5; do cat /etc/passwd | cat | cat > /dev/null; done'"}),
    ("100 turns of a loop", {"tcsh": "@ -fc '@ i = 0\nwhile ($i < 100)\n@ i++\nend'",
                             "fsh": "@ -c 'i=0; while ((i<100)); do ((i++)); done'",
                             "zsh": "@ -c 'i=0; while ((i<100)); do ((i++)); done'",
                             "sh": ""}),
    ("$(echo x) 10 times", {"tcsh": "@ -fc 'foreach i (1 2 3 4 5 6 7 8 9 0)\nset x = `echo x`\nend'",
                            "": "@ -c 'for i in 1 2 3 4 5 6 7 8 9 0; do x=`echo x`; done'"}),
    ("echo /bin/* /usr/bin/*", {"": "@ -c 'echo /bin/* /usr/bin/* > /dev/null'",
                                "tcsh": "@ -fc 'echo /bin/* /usr/bin/* > /dev/null'"}),
]


def script(sh):
    s = ["HOME=/tmp; export HOME", "exec 2>&1"]
    for name, cmd in WORK:
        if isinstance(cmd, dict):
            cmd = cmd.get(sh, cmd.get("", ""))
        if not cmd:
            continue
        if sh == "tcsh" and "'" in cmd:         # tcsh has loops in files only
            s.append("cat > /tmp/x <<'X'\n" + cmd.split("'", 1)[1].rsplit("'", 1)[0] + "\nX")
            cmd = "@ -f /tmp/x"
        s.append(f"echo '== {name}' >> /root/out")
        s.append(f"time {cmd.replace('@ -', '/bin/' + sh + ' -', 1)} >> /root/out 2>&1")
    s += ["echo FSH''DONE; sync"]
    return "\n".join(s) + "\n"


def main():
    shells = sys.argv[1:] or SHELLS
    made, ps, res = [], [], {}
    OUT.mkdir(parents=True, exist_ok=True)
    try:
        for sh in shells:
            f = OUT / f"meas_{sh}.sh"
            f.write_text(script(sh))
            t = TESTS / f"zz_meas_{sh}.json"
            t.write_text(json.dumps({
                "name": t.stem, "description": "fsh_measure.py", "timeout_s": 200,
                "command": f"sh /etc/{f.name}", "exit_on_prompt": True,
                "stage_files": [{"host": str(f), "prodos_dir": "/FGX/etc", "name": f.name}],
                "expect": {"screen_contains": ["FSHDONE"], "screen_lacks": ["PANIC"]}}))
            made.append(t)
            # and how many fit, one in the other
            t = TESTS / f"zz_nest_{sh}.json"
            t.write_text(json.dumps({
                "name": t.stem, "description": "fsh_measure.py", "timeout_s": 150, "command": sh,
                "post_commands": [sh] * 21 + ["ps axv > /root/out", "sync"], "post_gap_frames": 150 if sh != "tcsh" else 240,
                "exit_on_prompt": False, "expect": {"screen_lacks": ["PANIC"]}}))
            made.append(t)
        env = dict(os.environ, SDL_VIDEODRIVER="dummy")
        for t in made:
            ps.append(subprocess.Popen([sys.executable, str(ROOT / "tools/mame_test/run.py"), t.stem],
                                       env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT))
        for p in ps:
            p.communicate()
    finally:
        for t in made:
            t.unlink(missing_ok=True)
    for sh in shells:
        r = res[sh] = {}
        out = pathlib.Path(f"/tmp/fgx_test_zz_meas_{sh}/extracted/root/out")
        for m in re.finditer(r"== (.*)\n(?:.*\n)*?\s*([\d.]+) real\s+([\d.]+) user\s+([\d.]+) sys",
                             out.read_text("latin1") if out.exists() else ""):
            r[m[1]] = m[2] + " s"
        out = pathlib.Path(f"/tmp/fgx_test_zz_nest_{sh}/extracted/root/out")
        rows = [l.split() for l in (out.read_text("latin1") if out.exists() else "").split("\n")]
        rows = [x for x in rows if len(x) == 7 and x[6].lstrip("-") == sh and x[3] != "-"]
        if rows:
            r["stack pages reserved"] = rows[-1][3]
            r["deepest use, bytes"] = max(int(x[4]) for x in rows if x[4] != "-")
            r["data, static and heap"] = 0xFFF8 - min(int(x[5]) for x in rows if x[5] != "-")
            r["one in the other"] = len(rows)
        b = ROOT / f"disk_src/bin/{sh}"
        r["file"] = b.stat().st_size
    names = [n for n, _ in WORK] + ["stack pages reserved", "deepest use, bytes", "data, static and heap",
                                    "one in the other", "file"]
    print(f"{'':28}" + "".join(f"{sh:>10}" for sh in shells))
    for n in names:
        print(f"{n:28}" + "".join(f"{str(res[sh].get(n, '-')):>10}" for sh in shells))


if __name__ == "__main__":
    main()
