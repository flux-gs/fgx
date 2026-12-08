# NFS Version 3 Client, Phases 0 and 1 (Read-Only Mount) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans
> to implement this plan task-by-task. All 65816 assembly is written by the
> main agent, not a subagent. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `mount_nfs a.b.c.d:/export /mnt` gives a read-only mount of an NFS
version 3 TCP export that `ls`, `cat`, `cp`, `cd`, `pwd` and `df` work on, and
that cannot send a call that changes a file.

**Architecture:** A loadable filesystem module, `nfs.mod`, on isofs's pattern:
vfsops and read-side vnode operations after 4.3BSD-Reno's client, RPC and XDR
in a flat buffer of the module's own, and TCP through the network stack's
existing call block (`bn_sysent`) with far pointers. The kernel makes the
MOUNT call; `mount_nfs(8)` resolves the name and passes a string.

**Tech Stack:** K&R C compiled by `fcc --pile --module-bank`, 65816 assembly
(Merlin32), ninja via `tools/ninja/gen.py`, the MAME harness
`tools/mame_test/run.py`, Python 3 for the host-side test server.

**Spec:** `docs/history/plans/2026-12-07-nfs-client-design.md`. Read it first;
this plan argues from it. Phases 2-4 get their own plans.

## Amendment, from Task 1

There is no `tools/mame_test/nfs.sh`.  run.py already starts a program on the
host beside a test (`host_proc`) and checks its output
(`expect.host_proc_contains`, `host_proc_rc`), so each manifest starts the
test server itself, with the flags it wants:

    "host_proc": {"cmd": ["python3", "tools/mame_test/nfs3fake.py", "--port",
        "20490", "--idle-exit", "20", "--max-secs", "420"], "delay_s": 0,
        "timeout_s": 460}

The server prints each call and ends with `write-class calls: N`, leaving
with status 1 when N is not 0; every manifest expects `host_proc_rc` 0.
Where a step below says `tools/mame_test/nfs.sh T`, run
`python3 tools/mame_test/run.py --headless --no-state --fresh T`; where it
says the log holds a line, that is a `host_proc_contains` entry; `nfs: ok` is
`1 passed, 0 failed`.  No `FGX_NFS_RIG`: the tests need a network card and
are out of the gate for that.  The guest finds the host at its gateway,
the second line of `/etc/dhcp.lease`.  The server also takes
`--change-after N` (hello.txt changes at the Nth NFS call).

## Global Constraints

- **Never send a writing call to a live server.** `nfs.mod` contains no
  write-class procedure. Live-server tests are read-only, run only with
  Chris's go, and name the server only in the untracked
  `tools/mame_test/local/nfslive.host`.
- No host name or address of the development LAN in any tracked file.
- The core bank has 246 bytes free. No task may leave
  `python3 tools/check_kernel_ceiling.py` red; the only core change allowed
  is `MOD_BANK_MAX`.
- Headless MAME only: every run.py call carries `--headless`, and no raw
  `mame64` launch. A push carries `SDL_VIDEODRIVER=dummy`.
- The working tree may hold uncommitted changes that are not this work's
  (in `tools/ninja/manifest.json`, and `src/userland/busrate/`). Never stage
  them: add files by name.
- Before porting a routine, read its counterpart in `vendor/4.3BSD-Reno/nfs`
  or `vendor/4.4BSD-Lite2/sys/nfs` and the governing section of
  `vendor/rfc/rfc1813.txt`; name the file and function, and quote the RFC's
  deciding sentence, in the commit. State each divergence there.
- Every new C file carries SPDX, `FGX-Provenance:` and the Regents notice,
  and has a `docs/PROVENANCE.md` row; `tools/check_provenance.py` stays green.
- ASCII only, American spelling, comments describe the current state.
- Commit bodies are informational: what changed and why, no names, no
  process, no trailers.
- `int` is 16 bits. Every 32-bit and 64-bit wire quantity is handled as
  `long` or as bytes; no struct overlays a wire record (fcc lays structs out
  as the PDP-11 does).

## Review Focus

Each has a test in the task that owns the code.

1. A reply record longer than the buffer, or longer than its own contents
   claim: nothing is written past the buffer and the call fails `EIO`
   (Task 4).
2. Two processes reading through one mount at once: both get the right
   bytes (Task 7).
3. Unmounting with a file open or a shell's directory inside: `EBUSY`, and
   the mount still works (Task 5).
4. A file whose size does not fit 31 bits: `ls -l` shows it without a
   negative size, and a read fails cleanly (Task 5).
5. A name over 63 bytes, and a uid over 65535: the entry is left out, the
   owner shows as 65534, nothing is truncated into another file's name
   (Task 6).

---

### Task 0: Vendor the sources

**Files:**
- Create: `vendor/4.3BSD-Reno/nfs/` (from `examples/4.3BSD-Reno/nfs`: `nfs.h
  nfsv2.h rpcv2.h nfsm_subs.h xdr_subs.h nfsnode.h nfsmount.h nfs_vnops.c
  nfs_node.c nfs_bio.c nfs_vfsops.c nfs_socket.c nfs_subs.c`)
- Create: `vendor/4.4BSD-Lite2/sys/nfs/` (fetched: at least `nfsproto.h
  nfs.h nfsm_subs.h nfs_vnops.c nfs_subs.c nfs_socket.c nfs_bio.c`)
- Create: `vendor/rfc/rfc1813.txt`
- Modify: `vendor/README.md`

- [ ] **Step 1:** Copy the Reno files unchanged. `cmp` each against
  `examples/`.
- [ ] **Step 2:** Fetch 4.4BSD-Lite2's `sys/nfs` from a CSRG archive mirror
  and RFC 1813 from rfc-editor.org. Record each URL and `shasum -a 256` in
  `vendor/README.md`.
- [ ] **Step 3: Verify.** Run:
  `grep -c 'NFSPROC_FSINFO\|NFSX_V3FH\|NFSV3' vendor/4.4BSD-Lite2/sys/nfs/nfsproto.h`
  Expected: a count above 0. If Lite2 cannot be found, stop and say so: the
  version 3 code is then written from the RFC and its provenance says that.
- [ ] **Step 4:** `python3 tools/check_provenance.py` -- Expected: OK.
- [ ] **Step 5: Commit** `vendor: 4.3BSD-Reno and 4.4BSD-Lite2 nfs, RFC 1813`.

### Task 1: The test server and the probe

**Files:**
- Create: `tools/nfs3probe.py` (the read-only probe used for the design's
  measurements; host and export are arguments, nothing is built in)
- Create: `tools/mame_test/nfs3fake.py`
- Create: `tools/mame_test/nfs.sh`

**Interfaces:**
- Produces: `nfs3fake.py --port N [--fh64] [--big-ids] [--drop-after N]
  [--stall PROC] [--oversize PROC] [--stale NAME] [--log FILE]`. One TCP
  port answers port mapper `GETPORT` (returns N), MOUNT3 `MNT`/`UMNT` and
  NFS3 `NULL GETATTR LOOKUP ACCESS READLINK READ READDIR FSSTAT FSINFO
  PATHCONF`; every other NFS procedure answers `NFS3ERR_ROFS` and is logged
  as `WRITE-CLASS <name>`. `--log` gets one line a call, `<prog> <proc name>`.
- Produces the fixture tree, generated in a temporary directory:
  `hello.txt` = `It works.\n`; `big` = 70,000 bytes, byte i = `(i*7+3)&255`;
  `sub/deep/leaf` = `leaf\n`; `link` -> `hello.txt`; `many/` = 300 files
  `f000`..`f299`, each its own name and a newline; `huge` reported with size
  5,000,000,000 (reads past the real data return end of file);
  a 100-byte name in `longname/`; `owned` reported with uid 70000.
- Produces: `nfs.sh TEST...` starts the fake on port 20490 with a log, runs
  the named manifests with `FGX_NFS_RIG=1`, then fails if the log holds a
  `WRITE-CLASS` line. Prints `nfs: ok` or `nfs: FAILED`.

- [ ] **Step 1: Write the fake's self-test first.** `nfs3fake.py --self-test`
  starts the server on a free port in a thread and drives it with the probe's
  client class: asserts `MNT` status 0, `GETATTR` of the root is a directory,
  `READ` of `big` at offset 69,000 count 2,000 returns 1,000 bytes and eof,
  `READDIR` of `many` with count 1024 takes more than one call and yields 300
  names, `--fh64` gives 64-byte handles, `--big-ids` gives file numbers above
  2^32, and a `WRITE` call is logged `WRITE-CLASS WRITE`.
- [ ] **Step 2:** Run it. Expected: FAIL (no server yet).
- [ ] **Step 3:** Implement the server and the fixture.
- [ ] **Step 4:** `python3 tools/mame_test/nfs3fake.py --self-test` --
  Expected: `self-test: ok`.
- [ ] **Step 5: Reachability.** Start the fake on 20490; boot `smoke`'s image
  with an Uthernet II and run `wget <gateway> 20490 /` from the guest, where
  the gateway is what `route` shows after DHCP. Expected: the fake logs a
  connection (it will reject the request). Record the gateway address rule in
  `nfs.sh`'s header. If the guest cannot reach the host, stop: the rig then
  needs the fake on another machine, and the plan changes.
- [ ] **Step 6: Commit** `tools: an NFS version 3 test server and a read-only probe`.

### Task 2: A module that loads and registers

**Files:**
- Modify: `src/kernel/modload.s:119` (`MOD_BANK_MAX EQU 13` -> `15`), and
  the stale counts in `tools/mame_test/bootstk_chain.py:96` and
  `docs/modules.md`
- Modify: `src/kernel/vfs/vfsops.h` and `toolchain/include/sys/mount.h`
  (`#define MOUNT_NFS 2`)
- Create: `src/modules/nfs/nfs.s`, `src/modules/nfs/nfs.link.s`
- Create: `src/kernel/vfs/nfs.h`, `src/kernel/vfs/nfs_vfsops.c`
- Modify: `tools/ninja/gen.py` (`MODULES`, `MODULE_PUTS_KERNELC`, the fnptr
  list, the C list), `tools/gen_modplace.py` (`ORDER`, `OWN_BANK`: ordinal
  13), `tools/gen_mod_imports.py` (`TABLES`, `PAIRS`: `nfs_from_vfs` with
  `vfs_setvfsops`)
- Create: `src/userland/mount_nfs/mount_nfs.c`; Modify:
  `tools/ninja/manifest.json` (the `mount_nfs` entry only)
- Create: `tools/mame_test/tests/nfsload.json`

**Interfaces:**
- Produces: `int nfs_init()` registering `struct vfsops nfs_vfsops` under
  `MOUNT_NFS`; `nfs_mount(mp, path, data, ndp)` returning `EOPNOTSUPP` for
  now; `nfs_unmount`, `nfs_root`, `nfs_statfs`, `nfs_sync` as stubs.
- Produces: `mount_nfs [-r] [-o opts] host:/path dir`: `gethostbyname` or
  `inet_addr`, then `mount(MOUNT_NFS, dir, flags, "[opts ]a.b.c.d:/path")`;
  on `ENODEV` runs `modload nfs` and tries once more; on failure prints
  `mount_nfs: host:/path on dir: <strerror>` and exits 1.

- [ ] **Step 1: Write `nfsload.json`.** Command:
  `mount -t nfs 192.0.2.1:/x /mnt; echo RC=$?`.
  Expects `Operation not supported` and `RC=1`; lacks `No such device`
  (which is what an unregistered type answers), `PANIC`, `BRK`.
- [ ] **Step 2:** Run `python3 tools/mame_test/run.py --headless --no-state
  --fresh nfsload`. Expected: FAIL (`mount_nfs: not found`).
- [ ] **Step 3:** Raise `MOD_BANK_MAX`; add the module (asm after `isofs.s`:
  stamp the cells, resolve `VT_VFSCORE`, enter kernel C, `JMP nfs_init`), the
  stub vfsops and `mount_nfs`.
- [ ] **Step 4:** `ninja all && python3 tools/check_kernel_ceiling.py` --
  Expected: build OK, kernel free bytes 246 less the bank table's two.
- [ ] **Step 5:** Run `nfsload` and `smoke`, `isofs`, `ufsmount`. Expected:
  all pass.
- [ ] **Step 6: Commit** `nfs: a module that loads and registers as type 2`.

### Task 3: A call over TCP, and the stack measurement

**Files:**
- Create: `src/modules/nfs/nfs_sock.s`
- Create: `src/kernel/vfs/nfsproto.h`, `src/kernel/vfs/nfs_xdr.c`,
  `src/kernel/vfs/nfs_rpc.c`
- Modify: `src/kernel/vfs/nfs.h`, `nfs_vfsops.c`, `tools/ninja/gen.py`
- Create: `tools/mame_test/tests/nfsnull.json`

**Interfaces:**
- Produces (asm, after `_Kso_Call` in `src/modules/net/net_kso.s`):
  `int nfs_so(op, so, a, x, y)` builds the nine-word block
  `{op, so, a, x, y, bank, 0, 0, 0}` on the kernel stack with `bank` = the
  module's, finds `bn_sys` through `VT_BSDNET`, enters `bn_sysent` with DBR
  on the kernel bank, and returns the value or `-errno`. `ENXIO` when the
  network modules are not loaded.
- Produces: `char nfs_buf[NFS_BUFSZ]` (1,280), `int nfs_len`, `int nfs_pos`;
  `nfs_put32(long)`, `nfs_put64(hi, lo)`, `nfs_putopq(far p, n)`,
  `long nfs_get32()`, `nfs_get64(long *hi, long *lo)`,
  `int nfs_getopq(char *dst, int max)` (length, or -1 when it exceeds `max`
  or the reply), `nfs_skip(n)`.
- Produces: `int nfs_call(nmp, prog, vers, proc)`: arguments are in
  `nfs_buf` from `NFS_ARGOFF`; on return the results start at `nfs_pos`.
  `int nfs_need(n)`; `int nfs_recvfar(far dst, n)`; `nfs_disconnect(nmp)`.
  Errors: `EIO` for a malformed or refused reply, `EINTR`, the socket's own.
- Consumes: Task 1's fake.

- [ ] **Step 1: Write `nfsnull.json`** (requires `FGX_NFS_RIG`). Mount with
  `-o port=20490,mountport=20490 <gw>:/ /mnt`; `nfs_mount` for now connects,
  sends NFS `NULL`, and returns `EOPNOTSUPP` after it. Expects
  `Operation not supported`; the fake's log, checked by `nfs.sh`, holds
  `nfs NULL`.
- [ ] **Step 2:** `tools/mame_test/nfs.sh nfsnull` -- Expected: FAILED.
- [ ] **Step 3:** Read `nfs_socket.c` `nfs_connect`, `nfs_send`,
  `nfs_receive`, `nfs_reply` and RFC 1813 with RFC 1831's record marking
  (section 10 of RFC 1831, "RECORD MARKING STANDARD"). Implement the socket
  call, the XDR helpers and `nfs_call`.
- [ ] **Step 4:** `tools/mame_test/nfs.sh nfsnull` -- Expected: `nfs: ok`.
- [ ] **Step 5: THE GO/NO-GO MEASUREMENT.** Make the `NULL` call from the
  depth a real operation has: temporarily call it from `nfs_root` reached
  through `namei` (mount, then `ls /mnt`), run with the painted-stack check
  (`tools/mame_test/kstkhwm_check.py`; its header says how it is run), and
  record the deepest slot use. **Expected: at most 768 of 1,024 bytes.**
  Above that, stop and report: the design's risk 1 has come true and the
  call path needs rethinking before any more is built.
- [ ] **Step 6:** Remove the temporary call. Commit `nfs: RPC over TCP
  through the network stack's call block`, with the measured depth in the
  body.

### Task 4: Mounting

**Files:**
- Create: `src/kernel/vfs/nfs_mount.c`
- Modify: `src/kernel/vfs/nfs_vfsops.c`, `nfs.h`
- Create: `tools/mame_test/tests/nfsmount.json`, `nfsbadreply.json`

**Interfaces:**
- Produces: `int nfs_getport(nmp, prog, vers, long *port)`;
  `int nfs_mnt(nmp, path)` filling `nmp->nm_fh`, `nm_fhlen` (`EACCES` for
  status 13, `ENOENT` for 2, `EIO` for a handle over 64 bytes);
  `nfs_umnt(nmp, path)`.
- Produces: `struct nfsmount { long nm_addr; int nm_port, nm_mport, nm_so,
  nm_busy, nm_flag; char nm_fh[64]; int nm_fhlen; long nm_xid; char
  nm_path[96]; }`, a static pool of `VFS_NMOUNT`; `nfs_mount` parses
  `[opts ]a.b.c.d:/path`, sets `MNT_RDONLY` on the mount whatever was asked,
  calls `nfs_getport` unless the ports were given, `nfs_mnt`, `FSINFO`.
  `nfs_unmount`: `vflush`, `nfs_umnt`, disconnect. `nfs_statfs` from `FSSTAT`.

- [ ] **Step 1: Write the tests.** `nfsmount`: mount the fake, `mount`,
  `df /mnt`, `umount /mnt`, `mount`. Expects a `mount` line with `nfs,
  read-only`, a `df` line for `/mnt`, and no `/mnt` after the unmount; the
  log holds `mount MNT`, `nfs FSINFO`, `nfs FSSTAT`, `mount UMNT`.
  `nfsbadreply` (fake `--oversize FSINFO`): expects `Input/output error` and
  `fgx#`; lacks `PANIC`, `BRK`.
- [ ] **Step 2:** `tools/mame_test/nfs.sh nfsmount nfsbadreply` --
  Expected: FAILED.
- [ ] **Step 3:** Read RFC 1813 section 5.2 (MOUNT version 3: "MNT ...
  returns the file handle and the authentication flavors") and 3.3.19
  (FSINFO), and Reno `nfs_vfsops.c` `mountnfs`, `nfs_unmount`, `nfs_statfs`.
  Implement.
- [ ] **Step 4:** Run both. Expected: `nfs: ok`.
- [ ] **Step 5: Commit** `nfs: mount and unmount, the MOUNT call made by the
  kernel`, stating divergence 3 of the design.

### Task 5: Nodes, attributes, lookup

**Files:**
- Create: `src/kernel/vfs/nfs_node.c`, `src/kernel/vfs/nfs_vnops.c`
- Modify: `nfs.h`, `nfs_xdr.c`, `nfs_vfsops.c` (`nfs_root`),
  `tools/gen_mod_imports.py` (add `getnewvnode vget vref vrele vflush namei`)
- Create: `tools/mame_test/tests/nfsstat.json`, `nfsbusy.json`

**Interfaces:**
- Produces: `struct nfsnode` (handle and length, 64-bit file number as two
  longs, `struct vattr n_vattr`, `long n_attrstamp`, `long n_mtime`,
  directory cookie state, lock holder), `NFS_NNODE` 64;
  `int nfs_nget(mp, fh, fhlen, struct vnode **)`, `nfs_hash(fh, len)`;
  `nfs_lock`, `nfs_unlock`, `nfs_islocked`, `nfs_inactive`, `nfs_reclaim`.
- Produces: `unsigned nfs_ino16(long hi, long lo)`, never 0;
  `nfs_getfattr(struct vattr *)` decoding `fattr3` at `nfs_pos` (sizes over
  0x7FFFFFFF become 0x7FFFFFFF, uid and gid over 65535 become 65534);
  `nfs_loadattrcache`, `nfs_getattrcache` (5 s).
- Produces: `nfs_lookup` (`.` and `..` as Reno's; `LOOKUP`; a name over 63
  is `ENAMETOOLONG`; status 70 is `ESTALE`), `nfs_getattr`, `nfs_access`
  (`ACCESS`, with Reno's mode-bit check on the cached attributes when the
  server does not grant), the `vnodeops` vector with every writing operation
  `nfs_erofs` and `ioctl mmap bmap` `nfs_enotsup`.

- [ ] **Step 1: Write the tests.** `nfsstat`: `ls -ld /mnt /mnt/hello.txt
  /mnt/big /mnt/sub/deep/leaf /mnt/huge /mnt/owned /mnt/nosuch`. Expects
  `10 ` and `hello.txt`, `70000`, `leaf`, `2147483647`, ` 65534 `,
  `No such file or directory`. `nfsbusy`: `cd /mnt/sub; umount /mnt; echo
  RC=$?; ls /mnt/hello.txt`. Expects `Device busy`, `RC=1`, `hello.txt`.
- [ ] **Step 2:** Run. Expected: FAILED.
- [ ] **Step 3:** Read Reno `nfs_node.c` whole, `nfs_vnops.c` `nfs_lookup`,
  `nfs_getattr`, `nfs_access`, `nfs_subs.c` `nfs_loadattrcache`; Lite2
  `nfs_vnops.c`'s version 3 arms of the same; RFC 1813 2.5 (`fattr3`), 3.3.1,
  3.3.3, 3.3.4. Implement.
- [ ] **Step 4:** Run both and `nfsmount`. Expected: `nfs: ok`.
- [ ] **Step 5: Commit** `nfs: nodes, attributes and lookup`.

### Task 6: Directories and symbolic links

**Files:**
- Modify: `src/kernel/vfs/nfs_vnops.c`, `tools/gen_mod_imports.py`
  (`uiomove`)
- Create: `tools/mame_test/tests/nfsls.json`, `nfspwd.json`

**Interfaces:**
- Produces: `nfs_readdir(vp, uio, cred, eofflagp)` returning 512-byte blocks
  of `struct direct` with `d_ino = nfs_ino16(fileid)`; `nfs_readdirrpc`;
  `nfs_readlink` (`READLINK`; a target over `MAXPATHLEN` is `ENAMETOOLONG`).
- Consumes: Task 5's node (cookie, verifier, the offset they belong to).

- [ ] **Step 1: Write the tests.** `nfsls`: `ls /mnt/many | wc -l; ls -l
  /mnt/link; cat /mnt/link; ls /mnt/longname | wc -l`. Expects `300`,
  `link -> hello.txt`, `It works.`, and `0` for the long name's directory.
  `nfspwd` (fake `--big-ids --fh64`): `cd /mnt/sub/deep; pwd; cd ..; pwd`.
  Expects `/mnt/sub/deep` and `/mnt/sub`.
- [ ] **Step 2:** Run. Expected: FAILED.
- [ ] **Step 3:** Read Reno `nfs_readdir`, `nfs_readdirrpc`, `nfs_readlink`,
  `nfs_readlinkrpc`; `isofs_vnops.c` `iso_readdir` for the block format here;
  RFC 1813 3.3.16 ("the cookieverf ... must be passed back") and 3.3.5.
  Implement.
- [ ] **Step 4:** Run both. Expected: `nfs: ok`.
- [ ] **Step 5: Commit** `nfs: directories and symbolic links`.

### Task 7: File data

**Files:**
- Create: `src/kernel/vfs/nfs_bio.c`
- Modify: `nfs_vnops.c` (the vector's `read` and `strategy`),
  `tools/gen_mod_imports.py` (`bread brelse` and the vnode buffer
  invalidation the VFS core has; if it has none, add `vinvalbuf` to
  `VT_VFSCORE` in this task: an `EQU`, `VFSCORE_COUNT`, a `DA` in `vfs.s`)
- Create: `tools/mame_test/tests/nfsread.json`, `nfschange.json`,
  `nfstwo.json`

**Interfaces:**
- Produces: `nfs_read(vp, uio, ioflag, cred)` -> `nfs_bioread`: for each
  1 KB block `bread(vp, lbn, &bp)`, `uiomove`, stopping at the cached size;
  before the loop, attributes older than 5 s are fetched and the vnode's
  buffers dropped when the modify time has moved.
  `nfs_strategy(bp)`: one `READ` of 1,024 at `lbn * 1024`, the data received
  at `bp->b_addr` by `nfs_recvfar`, a short read zero-filled, `biodone`
  before returning.

- [ ] **Step 1: Write the tests.** `nfsread`: `sum /mnt/big /mnt/hello.txt;
  cp /mnt/big /tmp/b; sum /tmp/b; dd if=/mnt/huge of=/dev/null bs=1k
  skip=3000000 count=1`. Expects the two checksums of the fixture (2.11BSD `sum`'s
  algorithm; compute them when writing the manifest and check one by running
  `sum` on a local copy in the guest), the same for the
  copy, and `File too large` or a zero-record `dd` for `huge`.
  `nfschange` (the fake rewrites `hello.txt` to `Changed.\n` on its 40th
  call): `cat /mnt/hello.txt; ls /mnt/many >/dev/null; sleep 6; cat
  /mnt/hello.txt`. Expects `It works.` then `Changed.`.
  `nfstwo`: `sum /mnt/big & sum /mnt/big; wait`. Expects the checksum
  twice.
- [ ] **Step 2:** Run. Expected: FAILED.
- [ ] **Step 3:** Read Reno `nfs_bio.c` `nfs_bioread`, `nfs_vnops.c`
  `nfs_readrpc`, `nfs_strategy`, `nfs_doio`; `src/kernel/vfs/vfs_bio.c`'s
  strategy contract; RFC 1813 3.3.6 ("count ... the number of bytes of data
  returned ... may be less than the number requested"). Implement.
- [ ] **Step 4:** Run all three. Expected: `nfs: ok`.
- [ ] **Step 5: Commit** `nfs: file data through the buffer cache`.

### Task 8: Read-only, proved

**Files:**
- Create: `tools/check_nfs_readonly.py`; Modify: `tools/ninja/gen.py` (an
  edge whose stamp the module image depends on)
- Modify: `src/kernel/vfs/nfs_rpc.c`
- Create: `tools/mame_test/tests/nfsro.json`

**Interfaces:**
- Produces: `check_nfs_readonly.py`: fails when any of `SETATTR WRITE CREATE
  MKDIR SYMLINK MKNOD REMOVE RMDIR RENAME LINK COMMIT` (as `NFSPROC_x`
  names or their numbers 2, 7-15, 21 in a call to `nfs_call`) appears in the
  read module's sources. `--self-test` feeds it a file that calls
  `nfs_call(nmp, NFS_PROG, 3, NFSPROC_WRITE)` and a clean one.
- Produces: in `nfs_call`, `EROFS` before any send when the program is NFS
  and the procedure is not one of `NULL GETATTR LOOKUP ACCESS READLINK READ
  READDIR READDIRPLUS FSSTAT FSINFO PATHCONF`.

- [ ] **Step 1: Write the checker's self-test and `nfsro.json`.** Command:
  `touch /mnt/x; rm /mnt/hello.txt; mkdir /mnt/d; mv /mnt/big /mnt/b; ln -s a
  /mnt/s; chmod 600 /mnt/big; echo hi > /mnt/hello.txt; cat /mnt/hello.txt`.
  Expects `Read-only file system` and `It works.`; `nfs.sh` fails on any
  `WRITE-CLASS` line in the log.
- [ ] **Step 2:** `python3 tools/check_nfs_readonly.py --self-test` and the
  test. Expected: FAIL (no checker).
- [ ] **Step 3:** Implement the checker, its build edge, and the choke point.
- [ ] **Step 4:** Both again. Expected: `self-test: ok`, `nfs: ok`. Then
  prove the check bites: add a `NFSPROC_WRITE` call to `nfs_vnops.c`, run
  `ninja all`, expect the build to fail naming the file; remove it.
- [ ] **Step 5: Commit** `nfs: the read module cannot send a writing call`.

### Task 9: What a real server does

**Files:**
- Modify: `src/kernel/vfs/nfs_rpc.c`, `nfs_vnops.c`
- Modify: `toolchain/include/errno.h`, `toolchain/lib/libc_c/syserrlst.c`
  (`ESTALE` 70, "Stale NFS file handle", as
  `vendor/2.11BSD/usr/sys/h/errno.h:101` has it; slot 70 is empty today)
- Create: `tools/mame_test/tests/nfsdrop.json`, `nfsintr.json`,
  `nfsstale.json`

**Interfaces:**
- Produces: in `nfs_call`, one reconnect and resend with the same
  transaction ID when the send or the first receive finds the connection
  gone; `EINTR` from a signal, with the connection closed.
- Produces: `NFS3ERR_STALE` -> `ESTALE` with the node's attribute cache
  dropped; `NFS3ERR_BAD_COOKIE` restarts the directory; `NFS3ERR_JUKEBOX`
  retries after a second (`kc_sleep` on a tick count).

- [ ] **Step 1: Write the tests.** `nfsdrop` (`--drop-after 25`): `sum
  /mnt/big; ls /mnt/many | wc -l`. Expects the checksum and `300`.
  `nfsintr` (`--stall READ`): `cat /mnt/big >/dev/null & sleep 3; kill -INT
  $!; wait; echo RC=$?; ls /mnt/hello.txt`. Expects a nonzero `RC=` and
  `hello.txt`. `nfsstale` (`--stale hello.txt`): `cat /mnt/hello.txt; ls
  /mnt/big`. Expects `Stale NFS file handle` and `big`.
- [ ] **Step 2:** Run. Expected: FAILED.
- [ ] **Step 3:** Read Reno `nfs_socket.c` `nfs_reconnect`, `nfs_sigintr`;
  RFC 1813 2.6 (the `nfsstat3` values). Implement.
- [ ] **Step 4:** Run all three, then every earlier `nfs*` test. Expected:
  `nfs: ok`.
- [ ] **Step 5: Commit** `nfs: reconnection, interruption and stale handles`.

### Task 10: Documents

**Files:**
- Create: `src/userland/man/pages/cat8/mount_nfs.0`
- Modify: `docs/filesystem.md`, `docs/networking.md`, `docs/modules.md`,
  `docs/testing.md`, `docs/ROADMAP.md`, `docs/PROVENANCE.md`

- [ ] **Step 1:** Write the manual page: synopsis, the options, that the
  mount is read-only, and BUGS: no timeout, one call at a time, folded inode
  numbers and what they can confuse, names over 63 bytes not listed, no
  locking, files to 2 GB.
- [ ] **Step 2:** The documents: the module and its bank, the divergences
  from Reno, the rig, the phases still open.
- [ ] **Step 3:** `python3 tools/check_provenance.py` -- Expected: OK.
- [ ] **Step 4: Commit** `docs: the NFS client`.

### Task 11: Other servers

No new code unless something fails. Each run needs Chris's go.

- [ ] **Step 1: FGX's own `nfsd`.** Two emulated machines, as
  `tools/mame_test/forward.sh` boots three: one runs `nfsd` exporting
  `/usr/man`, the other mounts it and runs `ls`, `sum` of one page against
  the local copy, `cd` and `pwd`. Expected: the sums agree.
- [ ] **Step 2: A Linux server, read-only.** With
  `tools/mame_test/local/nfslive.host` holding `host:/export`: `nfslive`
  mounts it, runs `mount`, `df /mnt`, `ls /mnt | wc -l`, reads the first
  64 KB of the first regular file `find /mnt -type f` prints, unmounts.
  Expects a nonzero count, no error text, `fgx#`. The image has no
  `nfsw.mod`; there is none yet.
- [ ] **Step 3:** Run the gate (`tools/gate.sh`). Expected: green.
- [ ] **Step 4: Hardware**, by Chris: the same commands on the IIgs.
- [ ] **Step 5:** Record what was measured (time to mount, read rate in
  KB/s under MAME and on hardware, deepest kernel stack) in the design's
  status line and the ROADMAP.
