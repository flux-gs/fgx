# vendor/ — third-party source, committed

Upstream source FGX ports from, tracked in-tree rather than fetched.

## Why this is committed

Some of it is a build input (below), so it has to be present in every clone,
`git worktree`, CI run and `tools/cleanroom.sh` build.  `examples/`, where the
full upstream distributions live, is gitignored and local-only, so source read
from there makes the build depend on one machine.  Redistribution of this
source is unproblematic (see the licence notes below), so it is simply shipped.

## What is here

    2.11BSD/usr/{bin,usr.bin,ucb,sbin,old}   the userland port SOURCE
    2.11BSD/usr/{usr.sbin,libexec,usr.lib,lib,include,etc}
                                              more port source, headers and
                                              stock /etc files
    2.11BSD/usr/sys/{h,sys}                   the KERNEL port source + headers
    2.11BSD/usr/man                           upstream man pages (sources and
                                              cat pages) for ported tools
    2.11BSD/patches                           individual 2.11BSD patches ported from
    2.11BSD/usr/local/less, local/man/cat1    less(1), version 61, built from here
                                              but for two files, and its page
    2.11BSD/README                            upstream's own README
    4.3BSD-Reno/{kern,sys,ufs}                the VFS port SOURCE
    4.3BSD-Reno/nfs                           the NFS client (version 2), whose
                                              vnode operations, node table and
                                              buffer-cache use src/kernel/vfs/nfs_*
                                              follows; the server is not here
    dropbear-2026.95                          ssh(1), sshd(8) and ssh-keygen(1)
    FreeBSD-2.2.8/{sbin/adjkerntz,sys}        adjkerntz(8) and the kernel time
                                              files it pairs with
    FreeBSD-2.2.8/usr.bin/ee                  ee(1), the easy editor, built
                                              from here unchanged (its doc/Artistic)
    FreeBSD-2.2.8/usr.bin/ncal,               ncal(1) and cal(1), and the calendar
      FreeBSD-2.2.8/lib/libcalendar           library they are built with
    netbsd-1-5/lib/libcurses                  keypad(3), ported into the 2.11BSD
                                              curses pile
    netbsd-4/sys/lib/libkern/arc4random.c     the generator behind /dev/random
    netbsd-4/sys/opencrypto/cryptodev.{c,h}   the interface of /dev/crypto
    netbsd-4/sys/{dev/ic/joy.c,sys/joystick.h}  that of /dev/joy0 and joy1
    netbsd-0-9/usr.bin/elvis                  elvis (vi)
    netbsd-0-9/lib/libc/locale, include/locale.h  setlocale(3) and its header
    netbsd-0-9/sys/isofs, sbin/mount_isofs    the ISO 9660 filesystem, ported to
                                              src/kernel/vfs/isofs_*
    4.4BSD-Lite2/sys/isofs/cd9660             cd9660, the same code grown: its
                                              node numbering, name handling and
                                              Rock Ridge support
    4.4BSD-Lite2/usr.bin/ftp                  ftp(1) 8.x, from the CSRG archive
                                              (sergev/4.4BSD-Lite2 on GitHub):
                                              its passive mode, carried into
                                              the 2.11BSD ftp in src/userland/ftp
    4.4BSD-Lite2/sys/nfs                      the same client grown to NFS
                                              version 3 (8.x, 1995), from the same
                                              archive: read beside RFC 1813 for
                                              the version 3 calls
    rfc/rfc1813.txt, rfc1831.txt, rfc1832.txt NFS version 3, RPC version 2 and
                                              XDR, from rfc-editor.org: the wire
                                              format src/kernel/vfs/nfs_* speaks
    SunOS-4.1.3/bin/ldd.c                     ldd(1), ported to src/userland/ldd
    SunOS-4.1.3/usr.bin/eject.c, man1/eject.1 eject(1), ported to src/userland/eject
    SunOS-4.1.3/usr.bin/sdiff.c, man/man1/sdiff.1v
                                              sdiff(1), System V's, ported to
                                              src/userland/sdiff
    frotz-2.44/                               Frotz, ported to src/userland/frotz
                                              (its README)
    pdpsrc/bsd/novi                           novi(1), Dave Plummer's editor at
                                              davepl/pdpsrc commit 381ac12,
                                              ported to src/userland/novi; its
                                              author states BSD-2-Clause
                                              (docs/PROVENANCE.md)
    zsh-2.3.1/                                zsh(1) 2.3.1, from
                                              www.zsh.org/pub/old; built from here
                                              but for table.c, with config.h and
                                              the header generator in
                                              src/userland/zsh.  Its notice allows
                                              copying and use where no profit is
                                              made from it and it is not sold
    pdpsrc/bsd/ksh                            ksh(1), pdksh 5.2.14 from NetBSD
                                              5.0.2 as John D. Bruner ported it to
                                              2.11BSD (jdbruner/ksh a7a376b), at
                                              davepl/pdpsrc commit e77a0bd; built
                                              from here, config.h and the header
                                              generator in src/userland/ksh; its
                                              LICENSE.txt
    pdpsrc/bsd/nfsd                           nfsd(8), his NFS version 3 server,
                                              at commit e77a0bd; built from here,
                                              the page in src/userland/man
    pdpsrc/bsd/httpd                          httpd(8), Aaron Jackson's
                                              2.11BSDhttpd (MIT, its header) as
                                              davepl/pdpsrc carries it at commit
                                              e77a0bd; built from here
    pdpsrc/bsd/wget                           wget(1), his HTTP fetch to standard
                                              output, at commit e77a0bd; built
                                              from here
    pdpsrc/bsd/pdpfetch                       pdpfetch, his system summary, at
                                              commit 7fc5a31, ported to
                                              src/userland/fgxfetch
    pdpsrc/bsd/top, pdpsrc/bsd/pdp11_unistd.h top(1), Dave Plummer's process
                                              monitor at davepl/pdpsrc commit
                                              f489ca9, ported to src/userland/top
                                              (BSD-2-Clause, docs/PROVENANCE.md)
    65816-llvm-mos/                           the soft double runtime behind
                                              toolchain/lib/libdouble (its README)
    tzcode-2026d/, tzdata-2026d/              host zic and the zone files
                                              (tools/ninja/tz.sh)
    docvu2/                                   DOCVu 2.0, a desk accessory BINARY
                                              staged to /usr/fgx/cda (its README)
    spleen/                                   Spleen 8x16 2.3.0, a BDF font, and
                                              its LICENSE (BSD-2-Clause), from
                                              fcambus/spleen commit 64aa9c9;
                                              tools/gen_fnt.py builds
                                              /lib/fonts/spleen.fnt from it
    terminus/                                 Terminus Font 4.49.1's ter-u16n.bdf
                                              and OFL.TXT (SIL Open Font License
                                              1.1): the line-drawing glyphs
                                              Spleen lacks

`2.11BSD/usr/bin/{sh,tcsh}` and `netbsd-0-9/usr.bin/elvis` are BUILD INPUTS —
`tools/sh-fgx2/`, `tools/tcsh-fgx2/` and `tools/elvis-fgx2/` compile them. The
rest is the port-source corpus the standing policy draws from: userland ports
take their source from the 2.11BSD tree, because it is a 16-bit-int PDP-11
codebase that matches fcc's `int == 16` exactly, and its K&R C is fcc's proven
path.

### Which vintage this is

The base `2.11BSD/` tree is a ~1999 snapshot, roughly patch level 429: its
base stamps end at `1999/11/26` (patch 429 is dated 1999-09-24, patch 430
1999-12-11).  Later material is added where a port needs it: individual
patches under `2.11BSD/patches/`, and `usr/usr.sbin/ntp`, whose `ntp.h`
carries a `2000/04/11` revision.

The live 2.11BSD machine used as the conformance oracle runs a NEWER system
(apple/fgx#277).  So the two answer different questions:

* `vendor/2.11BSD/` is the PORT SOURCE: what FGX's code derives from, what a
  `docs/PROVENANCE.md` row names, and what "read the counterpart in
  `vendor/`" means.
* The live machine is the CONFORMANCE ORACLE: what 2.11BSD *does*, and what
  judges FGX's on-disk bytes.  A claim of that kind should name the machine,
  not this tree.

Search the patch archive before concluding this tree is right:
`examples/2.11BSD-Patches/` (gitignored, local) holds 480 patches, newer than
this snapshot.

### Registering a port, and where the full distributions are

Every port gets a `docs/PROVENANCE.md` row naming its upstream file **in this
directory**; `tools/check_provenance.py` checks that each named `vendor/` path
resolves and scans `src/userland/` and `src/kernel/vfs/` for unregistered
ports.

The FULL upstream distributions, plus disk images and the llvm-mos oracle,
live under gitignored, local-only `examples/`.  What is vendored here is the
port-source subset.  If you need something from upstream that is not here,
take it from `examples/` **and add it here in the same commit**.

The history of this directory (when the kernel sources arrived, the cost of
porting without them, the oracle mount test) is in
`docs/history/audits/vendor-history.md`.

## Licence and attribution

2.11BSD and NetBSD-0.9 are BSD-licensed; the sources carry their original UCB
copyright and SCCS headers, which are preserved verbatim. Nothing here has been
relicensed.  The RFCs are as the RFC Editor publishes them: "Distribution of
this memo is unlimited."  Spleen is BSD-2-Clause and Terminus Font is under the
SIL Open Font License 1.1; the font built from both ships under the OFL with
both notices (`docs/PROVENANCE.md`, "Fonts").

FGX code *derived* from these sources carries an `FGX-Provenance:` header and a
row in `docs/PROVENANCE.md`; `tools/check_provenance.py` gates that on every
kernel build. This directory is the upstream side of that relationship — the
pristine originals, unmodified.

## Do not edit

Treat everything here as read-only upstream. FGX changes live in
`src/userland/<tool>/` or as an explicitly attributed derived file. Editing in
place would silently fork FGX from upstream with no record of the divergence.
