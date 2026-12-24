#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""onefile.py -- Chipmunk and config.h as one text, for MAME's model of the card.

The files each have private names, such as preStep, that others have too; here they
get the file's name before them.  Its headers come where they are first asked for.
"""
import pathlib
import re
here = pathlib.Path(__file__).parent
files = sorted(here.glob("*.c"))
text = {f: f.read_text() for f in files}
NAME = re.compile(r"^static\b[^;{=(]*?\**\b(\w+)\s*(?:\(|=|;|\[)|^static[^\n(]*\n(\w+)\s*\(|^(\w+)\([^;]*?\)\s*\{|^typedef struct (\w+)", re.M)
own = {f: {n for m in NAME.findall(text[f]) for n in m if n} for f in files}
seen = set()


def headers(t):
    def one(m):
        f = here / "include" / m.group(1) if "/" in m.group(1) else here / "include/chipmunk" / m.group(1)
        if not f.exists():
            f = here / m.group(1)
        if not f.exists():
            return m.group(0)
        if f in seen:
            return ""
        seen.add(f)
        return headers(f.read_text())
    return re.sub(r'^[ \t]*#[ \t]*include "([^"]+)".*$', one, t, flags=re.M)


print((here / "config.h").read_text())
for f in files:
    t = text[f]
    for n in sorted(own[f]):
        if any(n in own[g] for g in files if g != f):
            t = re.sub(r"(?<![\w.])(?<!->)%s\b" % n, "%s_%s" % (f.stem, n), t)
    print("// ---- chipmunk/%s\n%s" % (f.name, headers(t)))
