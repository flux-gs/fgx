# An NFS Version 3 Client over TCP -- Design

Status: proposed 2026-12-07, awaiting review.  Plan for the first two phases:
`2026-12-07-nfs-client-plan.md`.

## Intent

`mount -t nfs server:/export /mnt` on FGX, against a current Linux server, so
that files on another machine are files on the IIgs: edit on the big machine,
build and run on the small one, with no disk image carried between them.

FGX already serves NFS (`nfsd(8)`, version 3 over TCP).  This is the other
half, and the first FGX filesystem whose blocks are on a network.

## Goals

1. Mount a Linux kernel server's export read-only and use it with the ordinary
   tools: `ls`, `cat`, `cp` from it, `cd` and `pwd` in it, `df`.
2. Survive what a real server does: a dropped connection, a stale handle, a
   directory too big for one reply, an interrupt from the keyboard.
3. Then write: create, write, remove, rename, mkdir, rmdir, symlink, link,
   chmod, chown, truncate.
4. Cost nothing to a machine that never mounts one: no core-bank bytes beyond
   the bank table's, nothing loaded until `mount_nfs(8)` asks.

## Non-goals

- NFS version 2, and UDP.  Neither is offered by the server this was checked
  against (below), and version 2 is gone from current Linux.
- NFS version 4, Kerberos, the lock manager (NLM), the ACL side protocol.
- Root on NFS, swap on NFS, an automounter.
- Files past 2 GB: `off_t` is 32 bits here.
- Asynchronous I/O daemons (Reno's `biod`): the buffer cache's strategy
  contract here is synchronous.

## Anti-goals

- **Writing to a server by accident.**  A read-only mount must be unable to
  send a call that changes anything, and the test plan must be unable to point
  a writing client at a live server.  See "Safety".
- A second copy of the TCP/IP stack's internals in a filesystem module.
- Core-bank growth.  The core bank has 246 bytes free.

## What was checked before designing (2026-12-07)

### The server side: a Linux server on the development LAN

Probed read-only from the host with a small RPC script (MOUNT `MNT`/`UMNT`, and
NFS `NULL`, `GETATTR`, `ACCESS`, `FSINFO`, `PATHCONF`, `FSSTAT`, `READDIR`,
`READDIRPLUS`, `LOOKUP`, `READ`; nothing that changes a file).

| Question | Measured |
|---|---|
| Versions offered | NFS 3 and 4 on TCP; 3 also on UDP; **no version 2**.  mountd 1-3. |
| Reserved source port needed? | No: `MNT` and NFS calls were accepted from ports above 50000.  (Linux's default export wants one; this export does not.) |
| Authentication | `AUTH_SYS` only (flavor 1). |
| File handle size | 20 bytes for the export's root, 32 for everything under it.  The protocol allows 64. |
| Transfer sizes | `rtmax`, `rtpref`, `dtpref` all 1 MB; `rtmult` 4096.  `READ` with a count of 512, 1024, 2048, 4096 or 8192 returned exactly that much: a small client read size is honored. |
| Reply overhead | A `READ` reply is the data plus 128 bytes.  `READDIR` asked for 1024 bytes answered 14 entries in 592. |
| File numbers | Up to 22 bits in the directories looked at.  **XOR-folding the top directory's 14 file numbers to 16 bits gave 13 distinct values**: a collision in the first directory examined. |
| Directory cookies | Up to 29 bits; the cookie verifier was zero. |
| Names | `name_max` 255. |
| Who may write | `ACCESS` as uid 0 was granted modify, extend and delete; as uid 65534, read only.  **The export is writable and root is not squashed.** |

The last row sets the safety rule.  The first confirms the choice of version
and transport.

### The FGX side

| Assumption | Finding |
|---|---|
| Reno's client can be ported for this | Half true.  `examples/4.3BSD-Reno/nfs` is version 2 only (`nfsv2.h`: `NFS_VER2 2`, `NFS_FHSIZE 32`), and so is netbsd-0-9's.  It does speak TCP (`nfs_socket.c`: "for SOCK_STREAM we must deal with the Record Mark").  Its client half is about 5,000 lines.  The version 3 procedures are in 4.4BSD-Lite2's descendant of the same code, which is not on hand and must be fetched and vendored. |
| A filesystem is a loadable module | Yes: `isofs` is the template.  `mod_init` stamps its function-pointer cells, resolves `VT_VFSCORE`, and calls `vfs_setvfsops(MOUNT_ISOFS, &isofs_vfsops)`.  Type 2 is free and `INITMOUNTNAMES` already names it `"nfs"`. |
| A filesystem can span two modules | Yes: `prodos` and `prodosw`.  The read half exports a vector table (`VT_PDCORE`); the write half imports it and installs its write operations into a copy of the read half's `vnodeops` (`pd_setwriteops`). |
| A module can open a TCP connection | Yes, though nothing does today.  The stack's one entry, `bn_sysent`, takes a call block of far pointers: `BNOP_SOCKET` returns a socket with no descriptor, and `BNOP_CONNECT`, `BNOP_SEND` and `BNOP_RECV` take a buffer in any bank.  The caller must be in task context. |
| A vnode operation may sleep on the network | Yes.  `netintr` runs at the deferred-work drain (system-call exit, the idle loop), never inside kernel code, so a sleeper is woken by another task's exit or by idle.  The VFS already sleeps holding inode and buffer locks. |
| A sleep can time out | **No.**  There is no timed sleep; `sbwait` sleeps interruptibly and a signal gives `EINTR`. |
| Reply sizes fit the stack's buffers | A TCP socket buffers 4,096 bytes unread (8,192 at most), and there are 12 one-kilobyte clusters in the whole machine.  A reply must be drained as it arrives. |
| The buffer cache can hold file data | Yes: it is keyed by vnode and logical block, 1 KB a buffer, and does its I/O through `VOP_STRATEGY`, synchronously.  Reno's `nfs_bio.c` is the same shape. |
| Private data fits a vnode | **No.**  `v_data` is 104 bytes and a version 3 handle alone may be 64. |
| There is a bank for it | **No.**  `MOD_BANK_MAX` is 13 and ordinals 0-12 are taken. |
| `mount(2)` can carry NFS's arguments | **Not as a structure.**  `data` is staged in the core bank as a string of at most 128 bytes. |
| Kernel stack | 1,024 bytes a task (`kernel.kstk`).  A call from a vnode operation into the stack puts VFS frames, the client's and the socket layer's on it together.  **Not yet measured.** |
| Inode numbers | `ino_t` is 16 bits.  `getwd(3)` finds each path component by `d_ino == st_ino`.  isofs already folds its node numbers to 16 bits (`iso_ino16`). |
| Code size | fcc kernel-module C measures 15-21 bytes a non-comment line, plus about 4.5 KB of fixed overhead a module and 45-60 bytes an imported routine. |

## Approaches

**A. Its own module, flat buffers, the stack reached through its call
block.**  `nfs.mod` holds the client; it builds each request in a byte buffer
of its own and sends and receives through `bn_sysent` with far pointers.  A
second module, `nfsw.mod`, adds the writing operations later, as `prodosw`
does for `prodos`.

**B. Inside the network stack's banks.**  Add the client as a fifth and sixth
code bank over `bsdnetd`'s shared data, so Reno's mbuf macros (`nfsm_build`,
`nfsm_disect`, 138 uses in `nfs_vnops.c`) compile as written.

**C. No mount: a user program.**  An `nfsget`, like `ftp`.

**A is chosen.**  B's attraction is verbatim Reno code, and the code that
would be verbatim is the version 2 wire format, which is the part being
replaced.  B also has no room: `bsdnetd` has about 4.5 KB of data free, less
than the node table alone, and adding banks there moves `BN_SYS_OFF` and
`BN_TAP_OFF`, which `net.mod` and `bpf.mod` hard-code.  C does not meet the
intent.  A gets a write-proof read-only module for free, which the safety
rule wants.

## The design

### Shape

```
mount_nfs(8)  --mount(2), type 2, data = "[options ]a.b.c.d:/path"-->  VFS
                                                                        |
   nfs.mod   vfsops, vnode operations (read side), node table,          |
             RPC and XDR in a 1,280-byte buffer, MOUNT and portmap      |
       |  VT_NFSCORE                       |  bn_sysent call block
   nfsw.mod  the writing operations        v
   (phase 3)                         bsdnet: socreate, soconnect,
                                     sosend, soreceive, soclose
```

`nfs.mod` takes bank ordinal 13 and `nfsw.mod` 14: `MOD_BANK_MAX` goes to 15,
two bytes of kernel statics.  Nothing else enters the core bank.

### What follows BSD, and what does not

The vnode operations keep Reno's names, division and behavior: `nfs_lookup`,
`nfs_getattr` over an attribute cache that ages out after `NFS_ATTRTIMEO`
(5 s), `nfs_bioread` over the buffer cache with the data dropped when the
file's modify time moves, `nfs_nget` and a node hash keyed by file handle,
`nfs_readdirrpc`, the silly rename of an open file that is removed.  The
version 3 wire format is RFC 1813's, read with 4.4BSD-Lite2's client beside
it.  `docs/PROVENANCE.md` gets a row for each file.

Divergences, each for a reason that is the machine's and not a preference:

1. **XDR in a flat buffer, not in mbufs.**  The stack's mbufs live in
   `bsdnetd`'s data bank and a filesystem module's C cannot name them.  The
   call block carries far pointers, so the request is built in the module's
   own buffer and file data is received straight into the buffer cache's
   block.
2. **One call at a time on a mount.**  Reno queues requests and matches
   replies by transaction ID.  With one reply buffer a mount-wide lock is held
   across the call.  Two processes using one mount take turns.
3. **The kernel makes the MOUNT call.**  BSD's `mount_nfs` asks the server's
   mountd for the handle and passes a `struct nfs_args`.  Here `data` is a
   string of at most 128 bytes staged in the core bank, a handle alone may be
   64 bytes, and widening the staging costs core-bank bytes.  The module
   already has the RPC code, so it asks the port mapper and mountd itself, as
   Linux's kernel does.  `mount_nfs` resolves the name and passes
   `a.b.c.d:/path`.
4. **No timeouts in phase 1.**  A mount is `hard,intr`: a call waits until the
   server answers or a signal interrupts it.  The kernel has no timed sleep.
5. **No `biod`, no read-ahead in phase 1.**  `nfs_strategy` makes one `READ`
   for one 1 KB buffer and returns when it is done.
6. **Version 3 and TCP only.**

### Files

| File | Holds | After |
|---|---|---|
| `src/kernel/vfs/nfsproto.h` | RFC 1813's numbers and sizes | Lite2 `nfsproto.h` |
| `src/kernel/vfs/nfs.h` | `struct nfsmount`, `struct nfsnode`, limits | Reno `nfsmount.h`, `nfsnode.h`, `nfs.h` |
| `src/kernel/vfs/nfs_xdr.c` | put and get of words, 64-bit values, opaques, `fattr3` in a byte buffer | Reno `nfsm_subs.h`, `xdr_subs.h` |
| `src/kernel/vfs/nfs_rpc.c` | connect, reconnect, one call and its reply, `AUTH_SYS`, record marking | Reno `nfs_socket.c` |
| `src/kernel/vfs/nfs_mount.c` | port mapper `GETPORT`, mountd `MNT` and `UMNT` | Reno `mount_nfs.c` (userland there) |
| `src/kernel/vfs/nfs_vfsops.c` | mount, unmount, root, statfs, sync, init | Reno `nfs_vfsops.c` |
| `src/kernel/vfs/nfs_node.c` | node table, hash, lock, inactive, reclaim | Reno `nfs_node.c` |
| `src/kernel/vfs/nfs_vnops.c` | lookup, access, getattr, read, readdir, readlink | Reno `nfs_vnops.c` |
| `src/kernel/vfs/nfs_bio.c` | `nfs_bioread`, `nfs_strategy` | Reno `nfs_bio.c` |
| `src/modules/nfs/nfs.s`, `nfs_sock.s` | module header, the call into `bn_sysent` | `isofs.s`, `net_kso.s` |
| `src/userland/mount_nfs/mount_nfs.c` | resolve, build the string, load the module, `mount(2)` | `mount_isofs.c` |

### Nodes

A node's private data is 150 bytes and `v_data` holds 104, so the nodes are a
static table in the module, `NFS_NNODE` (64) of them, and `v_data` holds a
pointer.  A node carries the handle (64 bytes and a length), the server's
64-bit file number, the cached attributes and their time stamp, the modify
time the cached data belongs to, and for a directory the cookie and verifier
of the next block.  The table is found by a hash of the handle, as Reno's is.
A full table fails the lookup with `ENFILE` once `vflush` has nothing to give
back.

### Inode numbers

`stat` and `readdir` carry 16 bits; the server's are 64.  The node keeps the
whole number and identity is always the handle.  What programs see is a fold,
`nfs_ino16`, that mixes all 64 bits (a multiply-and-xor, not the XOR of
halves that collided on the first directory tried) and never returns 0.  It is
the same function for `st_ino` and `d_ino`, which is what `getwd` needs.

Two files can still share a number.  `getwd` names a directory wrongly when a
sibling shares its number: about n/65536 for a directory of n entries.  `cp`'s
same-file test is wrong for one pair in 65,536.  isofs has lived with the same
fold.  The cure is a 32-bit `ino_t`, which is the on-disk directory format's
and not this work's.

### A call

`nfs_call(nmp, prog, vers, proc)` with the arguments already in the buffer:

1. Take the mount's lock (interruptible).
2. Connect if there is no connection: socket, bind to a reserved port when the
   caller is root, connect.
3. Write the record mark and the RPC header, with `AUTH_SYS` credentials from
   `kc_curuid()` and `kc_curgid()`, in front of the arguments; one send.
4. Read the 4-byte record mark, then the reply as it is wanted: a small
   reader, `nfs_need(n)`, receives until n more bytes are in the buffer.  A
   `READ` reply's data is received directly at the buffer-cache block's far
   address.
5. A record longer than the caller can take, a transaction ID that is not the
   one sent, a refused call: the connection is closed and the call fails with
   `EIO`.  An error or a signal in the middle of a reply closes the connection
   too, because the stream is no longer at a record boundary.
6. A connection that has gone away (the server closes idle ones) is made again
   and the call sent again with the same transaction ID, once.

Read size is 1,024, the buffer cache's block.  `READDIR` asks for 1,024 bytes.

### Directories

`VOP_READDIR` here returns 512-byte blocks of 2.11BSD `struct direct`.  A
block is filled from `READDIR` replies; the node remembers the byte offset its
cookie belongs to.  A read at that offset continues; a read at 0 starts over;
a read anywhere else starts over and skips forward.  A name over `MAXNAMLEN`
(63) cannot be an entry here: it is left out of the listing and a lookup of it
is `ENAMETOOLONG`.  `NFS3ERR_BAD_COOKIE` starts the directory over.

### Mounting

`mount_nfs [-r] [-o options] host:/path dir` resolves the host, loads
`nfs.mod` when `mount(2)` says `ENODEV`, and passes
`[options ]a.b.c.d:/path`.  Options: `port=N` and `mountport=N` (no port
mapper is asked), `rw` in phase 3.  The module asks the port mapper for
mountd and nfs on TCP, calls `MNT`, takes the handle, calls `FSINFO` and
`GETATTR` on it, and the mount is made.  Unmount calls `UMNT` and closes the
connection.  **Phase 1 and 2 mounts are read-only whatever was asked**, and
`mount` shows them so.

### Safety: no write reaches a live server

1. `nfs.mod` contains no call that changes a file.  Every writing vnode
   operation in it returns `EROFS` without building a request, as isofs's do.
   A build check, `tools/check_nfs_readonly.py`, fails the build if a
   write-class procedure number appears in the read module's sources, and
   proves itself with a `--self-test`.
2. `nfs_call` refuses any procedure outside the read set on a read-only mount,
   before anything is sent: one choke point.
3. From phase 3 the writing calls are in `nfsw.mod` alone.  `mount_nfs` loads
   it only for `-o rw`.
4. Tests against a live server use an image without `nfsw.mod` and name the
   server in an untracked local file, never in the repository.  Write tests
   run only against an emulated FGX `nfsd` or the test server below.

Mounting does make the server note the client in its mount table, and reading
may move access times; both are the server's own bookkeeping.

### Testing

- **A test server on the host**, `tools/mame_test/nfs3fake.py`: MOUNT and NFS
  version 3 on one unprivileged TCP port, serving a generated tree.  It can be
  told to misbehave: 64-byte handles, file numbers and cookies above 32 bits,
  a dropped connection after N calls, a stalled reply, an oversized record, a
  stale handle, a changed file.  It logs every procedure it is asked for, so a
  wrapper can assert that no write-class call was ever made.  The guest
  reaches it at the emulator network's gateway address.
- **FGX's own `nfsd`** in a second emulated machine, for a real second
  implementation and, in phase 3, for writes.
- **A Linux server, read-only**, by hand and with Chris's go each time: the
  manifest skips unless `tools/mame_test/local/nfslive.host` exists.
- **Hardware** last: Chris's IIgs against the Linux server, read-only.

None of this is in the gate: it needs a network.

## Phases

| Phase | Delivers | Plan |
|---|---|---|
| 0 | Sources vendored; the test server; the go/no-go measurement of kernel stack depth through a call | `2026-12-07-nfs-client-plan.md` |
| 1 | A read-only mount: lookup, attributes, directories, symlinks, file data, `df`; the read-only guarantees | same |
| 2 | Hardening and speed: a name cache, read-ahead, call timeouts, reconnection under a non-root caller (a reserved port needs root in `in_pcbbind`), programs run from the mount (the shared-text table is keyed by device, inode and change time, and folded inodes can collide) | to be written after phase 1 |
| 3 | `nfsw.mod`: the writing operations, tested against FGX `nfsd` only | to be written |
| 4 | `UNSTABLE` writes with `COMMIT`, `READDIRPLUS`, larger transfers | to be written |

## Size

| Part | Non-comment C lines (estimate) | Bytes at 18 a line |
|---|---|---|
| RPC, XDR, MOUNT, port mapper | 650 | 11,700 |
| vfsops, nodes | 500 | 9,000 |
| Read-side vnode operations, bio | 850 | 15,300 |
| Module overhead and about 20 imports | | 5,600 |
| Data: 64 nodes, the call buffer, mounts | | 11,500 |
| **`nfs.mod`** | **2,000** | **about 53 KB of 64 KB** |
| `nfsw.mod` (phase 3) | 1,200 | about 27 KB |

These are estimates from other modules' ratios, not measurements.  If
`nfs.mod` overflows, MOUNT and the port mapper (used once a mount) move to
`nfsw.mod`'s bank or a third.

## Risks, most serious first

1. **Kernel stack depth.**  1,024 bytes must hold the system call, `namei`,
   the vnode operation, the call, `bn_sys`, `soreceive` and, when a receive
   opens the window, TCP output down to the driver.  Phase 0 measures it with
   the painted-stack tool before anything else is built on it.  If it does not
   fit there is no cheap fix: the seven slots already fill their 8 KB.
2. **Module size.**  An estimate; the first slices will show the real ratio.
3. **Folded inode numbers** (above), and a folded number shared by two
   programs in the shared-text table (phase 2).
4. **A hung server hangs the caller** until a signal, in phase 1.
5. **The Lite2 source** has to be found and vendored before the version 3
   procedures can be claimed as ported rather than written from the RFC.

## Decisions asked of Chris

1. The kernel makes the MOUNT call and `data` stays a string (divergence 3).
   The alternative is BSD's: a `struct nfs_args` from a `mount_nfs` that does
   the RPC itself, at a cost in core-bank bytes not yet measured.
2. Inode numbers are folded, as isofs's are, with the collision odds above.
3. Phase 1 is `hard,intr` with no timeout.
4. The safety rule as written: a module that cannot write is the only thing
   ever pointed at a live server, and never a writing one.
