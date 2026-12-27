#!/usr/bin/env python3
"""fsh_test -- fsh(1) against the zsh it is patterned after, on this Mac.

Builds src/userland/fsh with the host's compiler, runs each line of fsh_lines.txt
through `zsh -f' with nonomatch set and through `fsh -c', in two equal directories,
and compares what they print, together with errors, and their status.  zsh's name in
an error is read as fsh's.

  fsh_test.py [-v] [text ...]    only the lines that contain one of the texts
  fsh_test.py --fgx [text ...]   fsh on FGX, in four MAMEs, in place of the host's
"""
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = pathlib.Path(os.environ.get("FSH_SRC", ROOT / "src/userland/fsh"))
OUT = ROOT / "build/host"


def build():
    OUT.mkdir(parents=True, exist_ok=True)
    exe = OUT / "fsh"
    subprocess.run(["cc", "-g", "-DHOST", "-fsanitize=address,undefined", "-fno-sanitize=alignment",
                    "-Wall", "-Wno-parentheses", "-Wno-deprecated-non-prototype", "-o", str(exe), *map(str, sorted(SRC.glob("*.c")))],
                   check=True)
    return str(exe)


def scene(d):
    d = pathlib.Path(d)
    for n in ("f1.txt", "f2.txt", "f3.txt", "other", ".hidden"):
        (d / n).write_text("")
    (d / "d").mkdir()
    (d / "d/g1").write_text("")
    (d / "d/g2").write_text("")
    (d / "lines").write_text("one\ntwo words\n")
    (d / "src.sh").write_text("sv=sourced\necho in\nfor i in 1 2\ndo\n  echo s$i\ndone\n")


def run(argv, line):
    with tempfile.TemporaryDirectory(prefix="fsht") as d:
        scene(d)
        env = {"PATH": "/bin:/usr/bin", "HOME": "/home/me", "ASAN_OPTIONS": "detect_leaks=0"}
        try:
            r = subprocess.run(argv + [line], cwd=d, env=env, stdin=subprocess.DEVNULL,
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=10)
        except subprocess.TimeoutExpired:
            return "TIMEOUT"
        return tidy(r.stdout.decode("latin1").replace(d, "DIR").replace("/private", "") +
                    f"[{r.returncode}]")


def tidy(t):
    """What the two shells may write differently: their name, and zsh's line numbers."""
    t = re.sub(r"\b(zsh|fsh):(\d+:)? ?", "sh: ", t)
    return re.sub(r"(^|\n)sh: (\w+|\[|\.):\d+: ", r"\1\2: ", t)


def on_fgx(cases):
    """The answers of FGX's own fsh: each machine runs a quarter of the lines from an
    sh script and leaves the answers in /root/out."""
    sys.path.insert(0, str(ROOT / "tools/mame_test"))
    tests = ROOT / "tools/mame_test/tests"
    parts, made = 4, []
    try:
        for k in range(parts):
            sh = ["mkdir /root/t; cd /root/t; mkdir d",
                  "for i in f1.txt f2.txt f3.txt other .hidden d/g1 d/g2; do cp /dev/null $i; done",
                  "echo 'one\ntwo words' > lines",
                  "cat > src.sh <<'X'\nsv=sourced\necho in\nfor i in 1 2\ndo\n  echo s$i\ndone\nX",
                  "PATH=/bin:/usr/bin:/testbin HOME=/home/me; export PATH HOME", "exec 2>&1"]
            for i in range(k, len(cases), parts):
                c = cases[i].replace("'", "'\\''")
                sh.append(f"echo '@@{i}' >> /root/out\n/bin/fsh -c '{c}' >> /root/out 2>&1 < /dev/null\n"
                          "echo \"[$?]\" >> /root/out; rm -f t1 t2")
            sh.append("echo FSH''DONE; sync")
            f = OUT / f"fsht{k}.sh"
            f.write_text("\n".join(sh).replace("echo 'one\\ntwo words'", "echo 'one\ntwo words'") + "\n")
            t = tests / f"zz_fsht{k}.json"
            made.append(t)
            t.write_text(json.dumps({
                "name": t.stem, "description": "fsh_test.py --fgx", "timeout_s": 400,
                "command": f"sh /etc/fsht{k}.sh", "exit_on_prompt": True,
                "stage_files": [{"host": str(f), "prodos_dir": "/FGX/etc", "name": f.name}],
                "expect": {"screen_contains": ["FSHDONE"], "screen_lacks": ["PANIC"]}}))
        env = dict(os.environ, SDL_VIDEODRIVER="dummy")
        ps = [subprocess.Popen([sys.executable, str(ROOT / "tools/mame_test/run.py"), t.stem], env=env,
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT) for t in made]
        logs = [p.communicate()[0].decode("latin1") for p in ps]
    finally:
        for t in made:
            t.unlink(missing_ok=True)
    got = ["NOT RUN"] * len(cases)
    for t, log in zip(made, logs):
        out = pathlib.Path(f"/tmp/fgx_test_{t.stem}/extracted/root/out")
        if not out.exists():
            print(log[-1500:])
            continue
        for m in re.finditer(r"@@(\d+)\n(.*?\[\d+\])\n(?=@@|\Z)", out.read_text("latin1"), re.S):
            got[int(m[1])] = tidy(m[2].replace("/root/t", "DIR"))
    return got


def recursion():
    """The functions of the FGX build that call themselves, directly or not.  There
    must be none: a stack is in bank 0, which all processes share."""
    asm = [ROOT / "tools/fsh-fgx2" / (l.split("/")[-1].strip()[:-2] + ".s")
           for l in ["fsh.c"] + (ROOT / "src/userland/fsh/tu.list").read_text().split("\n")
           if l.strip().endswith(".c") and l[0] != "#"]
    if not all(a.exists() for a in asm):
        return []
    r = subprocess.run([sys.executable, str(ROOT / "tools/stack_measure.py"), "--emit-scc",
                        *map(str, asm)], stdout=subprocess.PIPE, text=True, check=True)
    return [l for l in r.stdout.split("\n") if l and l[0] != "#"]


def main():
    args = sys.argv[1:]
    fgx = "--fgx" in args
    args = [a for a in args if a != "--fgx"]
    verbose = "-v" in args
    args = [a for a in args if a != "-v"]
    cases = [l.replace("\\n", "\n") if not re.search(r"printf|echo -[eE]|\\\\n", l) else l
             for l in (ROOT / "tools/fsh_lines.txt").read_text().split("\n")
             if l and not l.startswith("# ")]
    if args:
        cases = [c for c in cases if any(a in c for a in args)]
    exe = None if fgx else build()
    pre = ["zsh", "-f", "-o", "nonomatch", "-c"]
    with ThreadPoolExecutor(8) as ex:
        loose = [c[0] == "~" for c in cases]
        cases = [c.lstrip("~") if l else c for c, l in zip(cases, loose)]
        want = list(ex.map(lambda c: run(pre, c), cases))
        got = on_fgx(cases) if fgx else list(ex.map(lambda c: run([exe, "-c"], c), cases))
    bad = 0
    for c, w, g, l in zip(cases, want, got, loose):
        if w != g and not (l and g[-1:] == "]" and "Sanitizer" not in g and
                           (w[-3:] == "[0]") == (g[-3:] == "[0]")):
            bad += 1
            print(f"--- {c!r}\n zsh {w!r}\n fsh {g[:1500]!r}")
        elif verbose:
            print(f"ok  {c!r} {w!r}")
    print(f"{len(cases) - bad} of {len(cases)} alike")
    again = recursion()
    if again:
        print("these call themselves:", *again)
    return bad != 0 or again != []


if __name__ == "__main__":
    sys.exit(main())
