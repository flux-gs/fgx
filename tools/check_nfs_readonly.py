#!/usr/bin/env python3
"""check_nfs_readonly.py -- the NFS read module's sources name no call that
changes a file.

nfs.mod is the read-only client: every vnode operation that would change a
file is EROFS without a call, and nfs_call refuses the writing procedures at
run time (NFS_ROPROCS).  This holds the SOURCES to the same, so a writing call
added to the read module fails the build that would ship it, naming the file.

A writing procedure is SETATTR WRITE CREATE MKDIR SYMLINK MKNOD REMOVE RMDIR
RENAME LINK COMMIT (RFC 1813: 2, 7-15, 21).  The check fails on:
  - NFSPROC_<one of them> anywhere in the code, comments excepted;
  - nfs_call(NFS_P_NFS, <number>, ...) with one of their numbers.

  check_nfs_readonly.py FILE.c...     exit 1, naming each hit
  check_nfs_readonly.py --self-test   a dirty and a clean sample
"""
import re
import sys

WRITING = {"SETATTR": 2, "WRITE": 7, "CREATE": 8, "MKDIR": 9, "SYMLINK": 10,
           "MKNOD": 11, "REMOVE": 12, "RMDIR": 13, "RENAME": 14, "LINK": 15,
           "COMMIT": 21}
NAMED = re.compile(r"\bNFSPROC_(" + "|".join(WRITING) + r")\b")
NUMBERED = re.compile(r"\bnfs_call\s*\(\s*NFS_P_NFS\s*,\s*\(?\s*(?:int\s*\)\s*)?"
                      r"(\d+)L?\s*\)?\s*,")


def strip_comments(text):
    """The text with each comment blanked, its newlines kept for line numbers."""
    return re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)),
                  text, flags=re.S)


def hits(name, text):
    out = []
    code = strip_comments(text)
    for ln, line in enumerate(code.split("\n"), 1):
        for m in NAMED.finditer(line):
            out.append("%s:%d: NFSPROC_%s" % (name, ln, m.group(1)))
        for m in NUMBERED.finditer(line):
            if int(m.group(1)) in WRITING.values():
                out.append("%s:%d: nfs_call procedure %s" % (name, ln, m.group(1)))
    return out


def self_test():
    dirty = ("int f(nmp) { /* NFSPROC_REMOVE in a comment is fine */\n"
             "    return nfs_call(nmp, NFS_PROG, 3, NFSPROC_WRITE);\n}\n"
             "int g() { return nfs_call(NFS_P_NFS, (int)12L, 1); }\n")
    clean = ("int f() { /* not NFSPROC_WRITE */\n"
             "    return nfs_call(NFS_P_NFS, (int)NFSPROC_READ, 0);\n}\n"
             "int g() { return nfs_call(NFS_P_NFS, 6, 1); }\n")
    got = hits("dirty.c", dirty)
    assert got == ["dirty.c:2: NFSPROC_WRITE", "dirty.c:4: nfs_call procedure 12"], got
    assert hits("clean.c", clean) == [], hits("clean.c", clean)
    print("check_nfs_readonly: self-test: ok")


def main(argv):
    if argv[1:] == ["--self-test"]:
        self_test()
        return 0
    bad = []
    for f in argv[1:]:
        with open(f) as fh:
            bad += hits(f, fh.read())
    if bad:
        sys.stderr.write("check_nfs_readonly: the read module names a call "
                         "that changes a file:\n  " + "\n  ".join(bad) + "\n")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
