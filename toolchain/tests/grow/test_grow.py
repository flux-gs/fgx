#!/usr/bin/env python3
"""
test_grow.py -- fcc's growable tables may move, whatever is being compiled.

FCC_GROW (src/cc/fcc.h) reallocs a table when it is full, so a pointer held
into one is wrong from then on.  Whether that shows depends on how many names a
file has and on the host's allocator.

So `make test-grow' builds fcc with FCC_GROW_MOVES, where every append moves the
table and overwrites where it was, and this compiles every fixture with it.  The
code is the goldens', or something held on to a pointer.

usage: test_grow.py FCC
"""
import glob
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

TESTS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def compile_one(fcc, src, tmp):
    """What is wrong with one fixture's code, or None."""
    d, name = os.path.split(src)
    stem = os.path.splitext(name)[0]
    gold = [os.path.join(d, stem + e)
            for e in (".expected.s", ".expected.data.s")]
    if not all(os.path.exists(g) for g in gold):
        return None                             # run.sh skips it too
    # the sidecars of tests/run.sh
    args, env = [], dict(os.environ, FCC_SOFT_SCC="")
    if os.path.exists(os.path.join(d, stem + ".softscc")):
        env["FCC_SOFT_SCC"] = stem + ".softscc"
    if os.path.exists(os.path.join(d, stem + ".sigs")):
        args += ["--sigs", stem + ".sigs"]
    flags = os.path.join(d, "_fcc.flags")
    if os.path.exists(flags):
        args += open(flags).read().split()
    base = os.path.join(tmp, "%s_%s" % (os.path.basename(d), stem))
    out = [base + ".s", base + ".data.s"]
    p = subprocess.run([fcc, "--data-segment", out[1]] + args
                       + [name, "-o", out[0]],
                       cwd=d, env=env, capture_output=True, text=True)
    if p.returncode != 0:
        return "fcc exited %d %s" % (p.returncode, p.stderr.strip()[-200:])
    for o, g in zip(out, gold):
        if open(o, "rb").read() != open(g, "rb").read():
            return "not its golden's code: " + os.path.basename(g)
    return None


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__.strip().splitlines()[-1])
    fcc = os.path.abspath(sys.argv[1])
    srcs = sorted(glob.glob(os.path.join(TESTS, "M*", "*.c")))
    with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(8) as ex:
        bad = [(s, r) for s, r in
               zip(srcs, ex.map(lambda s: compile_one(fcc, s, tmp), srcs)) if r]
    for s, why in bad:
        print("  FAIL %s: %s" % (os.path.relpath(s, TESTS), why))
    if bad or not srcs:
        print("test_grow: %d of %d fixtures failed" % (len(bad), len(srcs)))
        return 1
    print("test_grow: %d fixtures, the same code with every table moving"
          % len(srcs))
    return 0


if __name__ == "__main__":
    sys.exit(main())
