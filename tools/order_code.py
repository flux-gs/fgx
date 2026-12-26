#!/usr/bin/env python3
"""order_code.py -- one bank's kernel C as a single Merlin file, its functions
in the order that src/kernel/link/code_order.list names.

An accelerator's cache holds 32 KB in one-byte lines, the slot given by the
low 15 bits of the address, so two functions that lie at the same offset modulo
32 KB throw each other out, in whatever banks they are.  The list puts those
that work together at different offsets.  It comes from traces of the running
system, and nothing depends on it but speed: a function it does not name
follows the others in file order, and a name that no longer exists is passed
over.  `<bank>:' begins a bank's names, since two banks may have a function of
the same name.

fcc writes a function as a run of rows from its `<name> ENT' to its
`<name>_STKGUARD EQU', every label in it unique in the bank, so a function can
stand anywhere.  What stands between two functions belongs to the later one,
and a file's last row, the relocation count that the linkers of user programs
check, is left out.  fcc says only at the top of a file that the registers are
16 bits wide, so that is said again before each function: the first of a bank
would take its width from the code before it.

Usage:
  order_code.py <bank> <out.s> <fcc output>...
  order_code.py --self-test
"""
import os
import re
import sys

LIST = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                    "src/kernel/link/code_order.list")
ENT = re.compile(r"^([A-Za-z_]\w*)\s+ENT\s*$")
WIDE = "                MX      %00"
LOOSE = ("MX", "FGX2_EXPORT", "FGX2_MODE", "FGX2_RELOC_COUNT")


def functions(lines, path):
    """[(name, rows)] in file order."""
    out, rows, name = [], [], None
    for n, ln in enumerate(lines, 1):
        m = ENT.match(ln)
        if m:
            if name:
                sys.exit(f"order_code: {path}:{n}: {m[1]} begins inside {name}")
            name = m[1]
        elif not name and ln.strip() and ln.lstrip()[0] not in ";*" \
                and ln.split()[0] not in LOOSE:
            sys.exit(f"order_code: {path}:{n}: a row outside every function: {ln.strip()}")
        rows.append(ln)
        if name and ln.startswith(name + "_STKGUARD "):
            out.append((name, rows))
            rows, name = [], None
    if name:
        sys.exit(f"order_code: {path}: {name} has no end")
    return out


def ordered(paths, names):
    """The rows of every function of `paths', those of `names' first."""
    rank = {n: i for i, n in reversed(list(enumerate(names)))}
    fns = []
    for p in paths:
        with open(p) as f:
            fns += functions(f.read().split("\n"), p)
    fns.sort(key=lambda f: rank.get(f[0], len(rank) + 1))
    return [ln for _, rows in fns for ln in [WIDE] + rows]


def order_list(bank, path=LIST):
    out, cur = [], None
    with open(path) as f:
        for w in f.read().split("\n"):
            w = w.split("#")[0].strip()
            if w.endswith(":"):
                cur = w[:-1]
            elif w and cur == bank:
                out.append(w)
    return out


def write(bank, out, paths):
    text = "\n".join(ordered(paths, order_list(bank))) + "\n"
    with open(out, "w") as f:
        f.write(text)


def self_test():
    def fn(n):
        return ["                MX      %00", f"{n}   ENT", "                RTL",
                f"{n}_FRAMESIZE   EQU     2", f"{n}_STKGUARD   EQU     0"]
    import tempfile
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "a.s")
        with open(p, "w") as f:
            f.write("\n".join(["; a comment"] + fn("a") + fn("b") + fn("c")) + "\n")
        got = [m[1] for m in map(ENT.match, ordered([p], ["c", "gone", "a"])) if m]
        assert got == ["c", "a", "b"], got
        assert sorted(ordered([p], ["c"])) == sorted(ordered([p], []))
        assert ordered([p], ["b"])[0] == WIDE
        with open(p, "w") as f:
            f.write("# c\none:\na\nb  # d\ntwo:\na\n")
        assert (order_list("one", p), order_list("two", p)) == (["a", "b"], ["a"])
        for bad in (["                LDA     #1"] + fn("a"), fn("a")[:-1], fn("a")[:3] + fn("b")):
            try:
                functions(bad, "bad")
            except SystemExit:
                continue
            raise AssertionError(bad)
    print("order_code: self-test passed")


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        self_test()
    else:
        write(sys.argv[1], sys.argv[2], sys.argv[3:])
