# FGX Networking

> Source of truth: `src/kernel/bsdnet/` (the network stack, 2.11BSD's, in the
> module `bsdnet`, whose images are `bsdnetd` and `bsdnet0`-`bsdnet3`), `src/modules/net/{net,net_kso}.s`
> (the socket calls' entry, in net.mod), `src/kernel/{net_dispatch,uthernet,
> socket}.s` (the kernel's dispatch seam, the W5100 probe and ISR, and the
> socket fd lookup), `src/modules/bpf/bpf.s`, `include/{socket,loader,errno}.s`,
> `toolchain/lib/libc_c/{socket,socket_srv,netdb}.c`, and the userland tools
> under `src/userland/`.  Where this doc and the code disagree, the code wins.
> The design and its history are in
> `docs/history/plans/2026-11-03-net-multiplex-design.md`.

FGX talks to the network through **Uthernet II** cards (each a WIZnet **W5100**
Ethernet controller): one, or several, each an interface of its own.  An
original **Uthernet** (a Cirrus Logic **CS8900A**) is an interface too, by a
driver that has run only under emulation; see *The Uthernet (CS8900A)*.  The
W5100 carries frames and nothing else: its socket 0
runs in **MACRAW** mode with all 8 KB of its buffer memory each way, and
**2.11BSD's TCP/IP runs in the kernel** above it -- ARP, IP, ICMP, UDP, TCP, raw
sockets, routing and AF_UNIX, in the module `bsdnet`, which `/etc/rc` loads at boot.  Sockets are Unix fds with
2.11BSD's semantics, and their number is limited by memory, not by the chip.
What's shipped:

- **TCP** client and server (`SOCK_STREAM`), on the wire and over `lo0`
- **UDP** (`SOCK_DGRAM`), including broadcast
- **raw IP** (`SOCK_RAW`), which `ping` uses
- **AF_UNIX** stream and datagram sockets, named in the file system, passing
  descriptors with `sendmsg(2)` and `recvmsg(2)`
- **interfaces and routes** configured by 2.11BSD's `ifconfig(8)` and `route(8)`,
  through socket ioctls
- **several cards**, `wz0`, `wz1`, ..., and an Uthernet's `cs0`, with IPv4
  forwarded between them (see *More than one card*)
- **DHCP** (userland `dhclient`)
- **raw frame capture** via `/dev/bpf0` -- used by `netdump`
- **name lookup** in libc: `gethostbyname` / `gethostbyaddr` read `/etc/hosts`,
  then ask the nameserver in `/etc/resolv.conf` over UDP, each try bounded by a
  1.5 s deadline (`toolchain/lib/libc_c/netdb.c`)

Without the network modules, `socket(AF_INET, ...)` answers `EPROTONOSUPPORT`, as
2.11BSD's `socreate` does when no protocol matches; so does a socket call made
while the modules are still loading.

## The hardware (W5100 over the indirect bus)

The boot card scan (`_ScanSlots`, `src/kernel/uthernet.s`) lists **every**
W5100 it finds in the kernel's card table, in slot order.  It tries each slot,
1 to 7, that does not hold a storage controller.  A
card's place in the table is its number, and the number is its interface's
unit: the card in the lowest slot is `wz0`, the next `wz1`.  The table holds
six.

A slot holds a W5100 if its mode register answers four things in order
(`_W5_IsCard`): a reset, `$80`, clears itself; `$01` reads back; `$03` reads
back; and `$03` is still there at a second look.  Four, because an empty slot
does not read as nothing: it reads as the floating bus, which on a IIgs is the
byte the video scanner is fetching, and `$00` followed by `$03` is something a
row of pixels says often enough to list a card that is not there -- which then
takes `wz0`, and the real card's unit with it.

FGX reaches a W5100 through its **indirect-bus** register window at
`$E0C084 + slot*16` in bank `$E0` (the FGX I/O rule: bank `$E0`, never `$00`).
The kernel and the stack's driver index the slot-0 addresses by `slot<<4`, so
one body of code serves a card in any slot and nothing is patched to one:

| Reg | Slot 0 | Slot 1 | Role |
|-----|--------|--------|------|
| `W5_MR0`  | `$E0C084` | `$E0C094` | Mode Register (`$03` = indirect + address auto-increment) |
| `W5_ARH0` | `$E0C085` | `$E0C095` | indirect address, high byte |
| `W5_ARL0` | `$E0C086` | `$E0C096` | indirect address, low byte |
| `W5_DAT0` | `$E0C087` | `$E0C097` | data port -- **auto-increments the address** after each access |
| `SLTROMSEL` | `$E0C02D` | | slot routing; bit *n* must be set to reach the card in slot *n* |

bpf.mod is the exception.  It captures on the first card only, and in
`mod_init` binds its own fixed-address sites to that card's slot (`_u2Slot`).

Every register or ring byte is a 3-write address-set plus a data cycle over a
~1 MHz cardbus -- there is no DMA, so the driver is written for small packets and
masks IRQs around each multi-step sequence (see *The bus lock* below).  Each
card's bring-up (`_W5_ProbeCard`) asks the scan's question again, which resets
the chip and leaves `MR=$03`, and logs `uthernet2: W5100 @ slot N MR=$03` and
the address it gives the chip, `net: slot N mac=...`.  A slot with no card
says nothing.

The W5100 has four hardware sockets; MACRAW exists only on socket 0, and the
stack's driver (`src/kernel/bsdnet/net/if_w5.c`, after 2.11BSD's `if_de.c`)
takes each card's, with the chip's whole receive and transmit buffer.  Sockets
1-3 are unused.

## Sockets are fds

A socket is a 2.11BSD `struct socket` in the stack's data bank.  `socket()`
allocates an FCB tagged `FCB_FL_SOCKET`, and the FCB names its socket
(`FCB_SockSo`, the socket's offset in that bank).  Because a socket is an FCB,
`read`/`write`, `close`, `select`, `dup` and fd inheritance all work on it.  The
system file table holds `NFILE` = 128 entries, so a socket-heavy load meets the
mbuf pool before it: `socreate` then waits for a free mbuf, as 2.11BSD's does.

Every socket call goes the same way: the kernel's syscall thunk
(`net_dispatch.s`) reaches net.mod, which resolves the fd and hands the call to
the stack (`net_kso.s`); the stack's `bn_sys.c` fetches the arguments and runs
2.11BSD's `uipc_syscalls.c` body -- `bind`, `connect`, `sendto` and the rest turning
into `sobind`, `soconnect`, `sosend`.  The call runs on the calling process's
kernel stack slot and may sleep there.  The FGX-written part is the argument
fetch.

## The stack

The stack is 2.11BSD's `sys/uipc_*.c`, `net/` and `netinet/`, built with fcc
into five banks of module code over one data bank, with a machine seam written
for FGX in `src/kernel/bsdnet/machine/`: mbufs, `spl`, the callout list, the
kernel `printf` (2.11BSD's `prf`), `bcopy` in assembly, and the drain.
`docs/PROVENANCE.md` names the upstream file of each, and every divergence.

Received frames are drained by `netintr`, which runs at the kernel's
deferred-work point, never from an interrupt, on a 1024-byte stack of its own.
The heartbeat marks the drain every 8th tick, so a lost interrupt costs at most
133 ms.  The interfaces are `wz0`, `wz1`, ..., one for each card, and `lo0`.

## Syscalls and wire formats

| # | Syscall | Notes |
|---|---------|-------|
| 71 | `SYS_SOCKET` | `A=domain X=type Y=proto -> fd` |
| 72 | `SYS_BIND` | `bind(fd, name, len)` |
| 73 | `SYS_SENDTO` | `sendto(fd, argblk*)` |
| 74 | `SYS_RECVFROM` | `recvfrom(fd, argblk*)` |
| 75 | `SYS_SETSOCKOPT` | 2.11BSD's `sosetopt` |
| 76 | `SYS_CONNECT` | `connect(fd, name, len)` |
| 77 | `SYS_SEND` | `send(fd, argblk*)` |
| 78 | `SYS_RECV` | `recv(fd, argblk*)` |
| 84 | `SYS_LISTEN` | `listen(fd, backlog)` |
| 85 | `SYS_ACCEPT` | `accept(fd)`; libc names the peer through `getpeername` |
| 99 | `SYS_SELECT` | works on socket fds |
| 100 | `SYS_SHUTDOWN` | `shutdown(fd, how)`, 2.11BSD's `soshutdown` |
| 108 | `SYS_GETPEERNAME` | copies `min(len, the name's length)` bytes |
| 109 | `SYS_GETSOCKNAME` | likewise; an unbound socket is not an error |
| 131 | `SYS_SENDMSG` | `sendmsg(fd, msg, flags)`; `msg_accrights` passes descriptors over AF_UNIX |
| 132 | `SYS_RECVMSG` | `recvmsg(fd, msg, flags)` |

Interface and route changes are `ioctl(2)`s on a socket, as in 2.11BSD.

The libc wrappers pack send, recv, sendto and recvfrom into an **argblk**
(`_sock_argblk`) in the program's data bank (offsets in bytes).  All four share
the first four words; the buffer's bank rides in the block, so the buffer may be
in any bank:

```
all four : +0 buf offset  +2 len  +4 MSG_* flags  +6 buf bank
sendto   : +8 dstIP(4)  +12 dstPort(2), then the name: +14 offset  +16 bank  +18 length
recvfrom : +8 the source name's offset  +10 bank  +12 length, written back
```

`tools/check_sock_argblk.py` holds this layout against `bn_sys.c`'s reads.

`sockaddr_in` is the 16-byte 2.11BSD layout: `SIN_FAMILY` at +0 (a 2-byte short), `SIN_PORT` at +2
(2 bytes, **big-endian / network order**), `SIN_ADDR` at +4 (4 bytes, network
order).  An AF_UNIX name is as long as its path.  The flags are 2.11BSD's
`MSG_OOB` and `MSG_PEEK`, and FGX's `MSG_DONTWAIT` = `$80`.  Errnos use 4.3BSD
values (`include/errno.s`).

The full generated syscall catalog is in
[userland-abi.md](userland-abi.md); the libc wrappers (`socket`, `connect`,
`sendto`, ...) are in `toolchain/lib/libc_c/socket.c` and `socket_srv.c`.

## Blocking and concurrency

BSD semantics: `connect`, `accept`, `recv` and a `send` into a full buffer block,
and a signal interrupts them with `EINTR`.  Non-blocking I/O is per descriptor
(`ioctl(FIONBIO)`, or `fcntl(F_SETFL)`, which issues `FIONBIO` as 4.3BSD-Reno's
does) or per call (`MSG_DONTWAIT`, which affects only that call); either answers
`EWOULDBLOCK`.  `read`/`write` on a socket fd are `recv`/`send`.

A blocked call sleeps in the stack (`sbwait`) on its own kernel stack slot.  The
stack saves a process's `u` across the sleep, so any number of processes can
block in socket calls at once.

### SO_DIRECT

A datagram's way through the stack is a dozen functions in five banks, and on a
machine with an accelerator most of its price is that code's cache misses, and
then the program's own.  A program that trades small datagrams many times a
second can have **one connected UDP socket** of the machine's go past it:

```
int on = 1;
setsockopt(s, SOL_SOCKET, SO_DIRECT, (char *)&on, sizeof on);
```

From then on `send(2)` and `recv(2)` on it are one short routine beside the
driver (`net/if_w5d.c`, `machine/w5_asm.s` `w5_dio`): 0.3 ms to send 28 bytes
where the stack takes 2.2, on a 16 MHz ZipGS under MAME.  They keep their
meaning.  What is out of the ordinary goes the stack's way by itself, and so does
every other call, `select(2)` included.  A non-blocking `recv(2)` is what it is
for: one that waits does so in the stack, up to a quarter of a second longer.

`setsockopt` answers `ENOTCONN` for a socket not connected, `EOPNOTSUPP` if the
route is not by an Uthernet II, `EBUSY` if another socket has it, and `EAGAIN`
until the peer's (or the router's) Ethernet address is known: send something and
ask again.  The option ends with the socket's name, its connection or itself, and
with a new address on the interface.  The peer's Ethernet address is not asked for
again meanwhile.

### The bus lock

Every foreground indirect-bus sequence is bracketed by a lock **on that card**:
`w5_lock` / `w5_unlock` in the stack's driver (`machine/w5_asm.s`), and
`U2_LOCK` / `U2_UNLOCK` in bpf.mod (`include/macros.s`), which are card 0's.
The lock `SEI`s, sets the card's `_u2Locked`, and **masks that W5100's IRQ
(chip IMR <- 0)**; the unlock restores the chip's IMR from the card's shadow,
`_u2Imr`.  This is mandatory: a chip's indirect **address register is a single
shared resource**, so an ISR firing mid-sequence would move the AR and corrupt
the in-flight transfer.  The ISR passes over a card whose `_u2Locked` is set.

The lock is per card because the bus is.  Each chip has its own address
register, so the ISR can service one card while foreground is mid-sequence on
another -- and it has to: a locked card's IMR is masked, so it is not holding
the interrupt line, but nothing has masked the others.  One lock for all of
them would have the ISR decline an interrupt that another card was still
asserting, and the machine would re-enter it without end.

## The W5100 interrupt handler

`_ProbeUthernet2` registers `_Uthernet2_ISR` once at boot as a SIM generic
(non-SCC) IRQ source, and each card's bring-up arms its chip's IMR.  One
handler serves every card: it walks the card table, reads each unlocked card's
interrupt register, and claims the interrupt if any card had raised one.  It
does no heavy work in interrupt context: it records the event, write-1-clears
the W5100's interrupt bits, and returns; the drain does the rest, for every
card (`w5rint`).

A card is locked from the moment the scan lists it until its bring-up is done,
so the handler -- which runs on every non-SCC interrupt in the machine -- never
touches a chip that is being set up.

Two IIgs-specific hazards shaped the ISR:

- **SLTROMSEL reset on IRQ entry.** IIgs IRQ entry can flip a slot back to the
  internal port, so the ISR's `$E0C0nx` reads would hit internal ROM (garbage)
  and falsely claim *every* interrupt -> a storm. The ISR **saves SLTROMSEL,
  routes every card's slot to its card for its reads, and restores it at every
  exit** before chaining the firmware.
- **Lazy ISR.** On a RECV the handler marks the drain and **disarms that card's
  IMR** so the level-triggered RECV can't re-fire before foreground drains the
  ring (the capture "firehose" guard).

## The Uthernet (CS8900A)

The original Uthernet carries a Cirrus Logic CS8900A: an Ethernet MAC and
10BASE-T transceiver with 4 KB of memory for the frames it holds, and no
protocol engine, which the stack does not miss.  Its driver is the network
modules' own (`src/kernel/bsdnet/net/if_cs.c`, `machine/cs_asm.s`), and nothing
of it is in the kernel.  Each card is an interface, **`cs0`** the one in the
lowest slot, and the driver logs `cs0: attached, <address>, slot N`.

**It has not been run on hardware.**  What follows is what the data sheet says
and what MAME's model of the chip does.

**Finding it.**  The kernel's scan knows the W5100 and not this chip, so
`csattach` asks the slots itself when the modules load: every slot, 1 to 7,
but one the scan found a W5100 or a storage controller in.  The chip's sixteen
I/O ports are the slot's `$C0n0`-`$C0nF`.  The driver writes 0 to the
PacketPage pointer, at `$C0nA` and `$C0nB`, and takes the slot for a CS8900A
if the pointer reads back with its two wired bits set and a low byte of 0, the
register it then points at is Cirrus's EISA number (`$0E`, `$63`), and the
next is the CS8900A's product code -- six answers, which the floating bus of
an empty slot does not give by chance.  **Those two writes go to whatever card
is in the slot.**  A slot that fails is routed as it was before.

**No interrupt.**  The chip raises none on an 8-bit bus, so it is asked:
`csrint`, from `netintr`, reads `RxEvent`.  The clock asks for the drain that
enters `netintr` every 133 ms, which is too seldom for a chip that holds two
or three full frames and a conversation that waits on each.  So for two
seconds after a frame has come for a `cs` card or gone out by one, `csrint`
asks for the drain again each time it is entered, and the drain then runs at
every system call's return and every time the idle loop wakes, which the clock
sees to 60 times a second.  So:

- while frames are coming and going, one waits up to 17 ms on an idle machine
  before it is read.  Under MAME an echo through a router with one card of
  each kind, from a host with an Uthernet, comes back in 68 ms;
- the first frame after two seconds of silence waits for the clock, up to
  133 ms;
- for those two seconds `netintr` runs at every system call's return, and
  every process on the machine pays for it: a program that does little but
  small reads and writes ran half again as long (4.3 s against 6.3) with the
  drain asked for every time.  A broadcast does not start the two seconds, so
  a card nothing is talking through costs what the clock's eight entries a
  second cost;
- a machine with no Uthernet, or with one that has no address yet, pays
  nothing.

**Receiving.**  A read of `RxEvent`'s high byte says whether a good frame is
held, and lets go of the frame before if that was not read to its end.  The
frame's status and length are then read from the data port, high byte first,
and its bytes low byte first.  The chip is read a whole word at a time, so an
odd frame costs a byte more.  A frame of an Ethernet type the stack has no
use for is let go after its header (`RxCFG`'s `Skip_1`).  The chip is told to
take good frames to its own address and to broadcast (`RxCTL` `$0D05`), so it
passes no multicast.

**Sending.**  A frame is bid for -- `TxCMD` `$00C9`, which is to start when
the whole frame is in the chip, and then its length -- and written when
`BusST` says there is room, low byte first, padded to 60 bytes and to a whole
word.  It stays on the interface's queue until then.  The chip has no room
while the frame before is on the wire, and that is waited out, for at most
some 3 ms.  It has none either while its memory is full of what it received,
or while a frame cannot leave for want of a link, and those are not waited
for: the frame is tried again at the next entry, within a tick.  Nothing
resets a chip that stays that way; the queue fills and `sendto(2)` answers
`ENOBUFS`.

**Its address** is the slot's, `00:08:DC:F6:00:<slot>`, as a W5100's is by
default.  `/etc/hwaddr.conf` does not reach it: the kernel applies that file
to the cards it lists, and it does not list this one.

`/dev/bpf0` does not show its frames: capture is `wz0`'s wire.

## Interface configuration

A card is an interface, **`wz0`** for the first: 2.11BSD's `struct ifnet`,
attached by the W5100 driver (`src/kernel/bsdnet/net/if_w5.c`), which logs
`wz0: attached, <address>, rx 8192`.  Its link-level address comes from the
chip's SHAR, which the kernel writes at the card's probe
(`src/kernel/hwaddr.s`): `00:08:DC:F6:00:<slot>` by default, overridable per
slot via `/etc/hwaddr.conf`.  An Uthernet's interface is **`cs0`**, and it is
configured the same way.  The loopback interface is `lo0`.

`dhclient` with no interface named takes the first Ethernet interface, and
the W5100s come first: `wz0` if there is one, `cs0` in a machine that has only
an Uthernet.

Interfaces and routes are configured as in 2.11BSD, through socket ioctls:
`SIOCGIFCONF` lists the interfaces (each with an `AF_LINK` entry carrying the
Ethernet address), `SIOCSIFADDR`/`SIOCSIFNETMASK`/`SIOCSIFBRDADDR`/`SIOCSIFFLAGS`
set them (`ifioctl`), and `SIOCADDRT`/`SIOCDELRT` edit the routing table
(`rtioctl`). `ifconfig(8)` and `route(8)` are 2.11BSD's. `/etc/netstart`,
sourced by `/etc/rc` -- which `init` runs to completion **before** the login
shell appears -- runs `dhclient` and sets `INET` for the network daemons; a
static-address template (`ifconfig wz0 inet ...`, `route add default ... 1`) is
commented out there, and one for a second card.

## More than one card

Every Uthernet II in the machine is an interface.  Units follow slot order --
cards in slots 2 and 4 are `wz0` and `wz1`, wherever else a card might have
gone -- and the boot log says which is which: the kernel's `net: slot N mac=`
line and the driver's `wzN: attached, <address>` line carry the same address.
Every Uthernet is one too, `cs0`, `cs1`, ... in slot order among themselves:
the two kinds are numbered apart, so a W5100 in slot 2 and a CS8900A in slot 1
are `wz0` and `cs0`.  What is said here of two cards is so whatever their
chips.
Two FGX machines derive the same address for the same slot, so cards that
share a wire need `/etc/hwaddr.conf` on one of them.

Give each card an address on a network that is no other card's:

    ifconfig wz0 inet 192.168.2.50 netmask 255.255.255.0
    ifconfig wz1 inet 192.168.9.1 netmask 255.255.255.0

**IPv4 is forwarded between them** with nothing more done.  `ipforwarding` is
1, as 2.11BSD's `in_proto.c` leaves it, so a packet that arrives on one card
for a host on another's network goes out by that card, its TTL one less; hosts
on each network name this machine's address there as their route to the other.
Routes are static (`route(8)`); there is no routing daemon.

What there is not:

- **A switch for forwarding.**  The stack's `net` sysctl subtree is not wired
  up, so `ipforwarding` cannot be turned off, nor `ipsendredirects`.
- **DHCP on more than one card.**  `dhclient wz1` works, but there is one
  `/etc/dhcp.lease`, one `/etc/resolv.conf` and one default route, so one
  interface holds a lease and the others take static addresses.
- **Capture on any card but the first.**  `/dev/bpf0` is `wz0`'s wire.
- **A filter.**  What is forwarded is whatever has a route; the next section's
  translation is the one thing done to it.

`255.255.255.255` leaves by one card: the driver gives each card a host route
for it through the card's own address, and the newest route is found first, so
it is the card that was given an address last.  Two cards with one address --
`0.0.0.0`, before either has a lease -- have one route between them, and it is
the last one's.  `dhclient` gives its interface the address it already has
before it sends, for that reason.

Every card shares the one mbuf pool and the one drain, and the interrupt
handler reads each card's interrupt register on every non-SCC interrupt, so
cards cost a little each even when idle.

## Address translation

Forwarding needs the network on each side to know the way back.  When the
outside one will not learn it -- a router that hands out one address and takes
no routes -- `nat` on the outside interface hides the inside network behind
that address:

    dhclient                                    # wz0, the outside
    ifconfig wz0 nat
    ifconfig wz1 inet 192.168.9.1 netmask 255.255.255.0

Hosts on `wz1`'s network name 192.168.9.1 as their default route, as they
would for plain forwarding.  What they send beyond it leaves by `wz0` as from
`wz0`'s own address, and the answers are given back to them.  Where the outside
router can be given a route to the inside network instead, give it one:
forwarding alone costs less and hides nothing.

`nat` is an interface flag, `IFF_NAT`, which `ifconfig wz0` shows and `-nat`
clears; it survives a lease renewal.  The translator is
`src/kernel/bsdnet/netinet/ip_nat.c`, written for FGX, and it is called from
two places in `ip_input.c`:

- **Going out.**  `ip_forward`, about to send a datagram by an interface with
  the flag set that it did not come in by, has its source address made the
  interface's and its source port one of the translator's, 49152 and up.  Each
  flow -- one inside address and port talking to one far address and port --
  has an entry in a table of 32 and a port of its own.
- **Coming back.**  The answer is addressed to this machine, so `ipintr` takes
  it as its own and, if it was in pieces, puts it together.  Before the
  protocol sees it, a datagram that arrived by an interface with the flag set
  and matches a table entry -- protocol, port, far address and far port -- is
  given the inside host's address and port and handed to `ip_forward`.
  Anything else is this machine's own traffic, untouched.

TCP, UDP and ICMP echo are translated; an echo's identifier stands in for the
port.  The transport checksum is adjusted for the words that changed (RFC
1624), not summed again, and `ip_output` makes the header's as it does for
everything it sends.  The entry's place in the table is in the low bits of its
port, so an answer finds its flow without a search; a datagram going out
searches the table.

A flow is kept for a time after its last datagram: ten seconds for echoes, a
minute for UDP, and for TCP a minute until the first answer and after a FIN or
RST, two hours and four minutes between.  When all 32 entries are in use a new
flow takes the one with the least time left.

What it does not do:

- **Let the outside in.**  A datagram for this machine that matches no entry
  is this machine's.  There is no port forwarding.  And a host beyond the
  outside interface that does have a route to the inside network can no longer
  use it: the answers would be translated too.
- **Pass on ICMP errors.**  An error about a translated datagram reaches this
  machine and no further, so `traceroute` from inside shows nothing past it,
  and a host inside is not told when its datagrams need fragmenting.  An error
  this machine raises itself, about an answer it could not deliver inside,
  quotes the datagram as translated, inside address and all.
- **Translate what it cannot see into.**  A fragment going out is dropped, as
  is any protocol but the three, and any ICMP message but an echo request.  An
  address a protocol carries in its data stays as it was: `ftp` works in
  passive mode only.
- **Show its table.**  Nothing lists the flows.

## DHCP (userland)

DHCP is a **userland** program (`src/userland/dhclient`), not kernel code. It finds the Ethernet interface and its
MAC through `SIOCGIFCONF`, runs the lease protocol over a UDP socket (broadcast to
`255.255.255.255:67` from `:68`), and installs the result with the same ioctls
`ifconfig` and `route` use (`SIOCSIFADDR`, `SIOCSIFNETMASK`, `SIOCADDRT` for the
default route):

- **INIT-REBOOT** -- if `/etc/dhcp.lease` exists, re-REQUEST that exact IP; on ACK,
  reuse it.
- **DISCOVER** -- otherwise DISCOVER -> OFFER -> REQUEST -> ACK with 2/4/8/16 s
  backoff.

On bind it writes `/etc/dhcp.lease` and `/etc/resolv.conf` (from the DHCP DNS
option). There is **no background renew daemon**; to renew, run `dhclient` again.

## Packet capture -- `/dev/bpf0`

`/dev/bpf0` is a character device backed by the loadable **`bpf.mod`** module.
While the stack holds socket 0, bpf is a tap on the interface, as in 2.11BSD:
the driver copies each frame into a ring in the network modules' data, and bpf
reads it from there.  Without the network modules, bpf puts socket 0 into MACRAW
itself.  It is **single-opener** (a second `open` returns `EBUSY`), and a capture
that holds socket 0 before the modules load makes the driver log `wz0: socket 0
busy` and leave the stack without that card.  Capture is on the first card:
bpf.mod is bound to it, and the driver's ring holds `wz0`'s frames alone.

Each `read()` returns **one record** --
`[caplen.w LE][datalen.w LE][frame bytes...]` -- snaplen 60 (Ethernet + IP + L4
headers). A saturation sentinel (`caplen = 0`) is surfaced in-band when the ring
nears full, so a dropped-packet burst is visible rather than silent.
`netdump` is the consumer: it reads records, dissects Ethernet -> ARP / IPv4 ->
ICMP/UDP/TCP, and prints a tcpdump-style line per frame.

## Userland tools

| Tool | What it does | Exercises |
|------|--------------|-----------|
| `nc` | minimal netcat TCP client (`-g` sends `GET / HTTP/1.0`); a host name is resolved through `gethostbyname` | socket/connect/send/recv, read/write |
| `ping` | ICMP echo; software-checksums, verifies id/seq + payload; min/avg/max | socket(RAW)/sendto/recvfrom |
| `dhclient` | DHCP client (above) | socket/bind/sendto/recvfrom + SIOC ioctls |
| `ifconfig` | 2.11BSD ifconfig(8) | SIOCGIFCONF, SIOCSIF* |
| `netdump` | tcpdump-like observer over `/dev/bpf0` | open/read on the bpf chardev |
| `echod` | TCP **echo server** (re-listens per connection) | socket/bind/listen/accept |
| `telnet` | 2.11BSD telnet(1) client | connect, select |
| `telnetd` | 2.11BSD telnetd(8): relays a TCP connection to a login on a pty, of which there are four, so four sessions at once; started by `inetd` (`/etc/inetd.conf`) | accept via inetd, pty |
| `wget` | wget(1), http, and https by the A2FPGA card's TLS | connect, select, `/dev/crypto` |
| `ssh`, `ssh-keygen` | ssh(1) and its keys, by Dropbear and the A2FPGA card's crypto(4) | connect, select, `/dev/crypto` |
| `sshd` | sshd(8), the same; started by `inetd` | accept via inetd, pty, pipes |
| `inetd` | 2.11BSD inetd(8); honours `stream tcp nowait` lines | listen/accept |
| `ntpd`, `ntpdc`, `ntp` | 2.11BSD's UMD NTP 3.4 daemon, its query tool, and the one-shot client | UDP port 123 |
| `host` | look up names and addresses through the libc resolver | gethostbyname/gethostbyaddr |
| `route` | 2.11BSD route(8); `-f` reads the table through `/dev/kmem` | SIOCADDRT/SIOCDELRT, nlist |
| `syslogd`, `logger` | system log daemon (`-u` for UDP) and its client | AF_UNIX `/dev/log`, UDP |

## The NFS client

`mount -t nfs host:/path dir` mounts an NFS version 3 export over TCP,
read-only (`mount_nfs(8)`; *The NFS type* in [filesystem.md](filesystem.md)).
The kernel calls the stack the way `read(2)` and `write(2)` on a socket do,
from `nfs.mod`, one call at a time.  A connection the server closes is made
again; the mount is hard and interruptible.

## Limits and caveats

- **Memory, not the chip, bounds the sockets.**  The mbuf pool (`NMBUFS` 280 and
  12 clusters) holds about ninety TCP sockets that are not connected, or some
  thirty connections (an idle one holds eight mbufs, four at each end); past that
  `socket(2)` waits for a free mbuf.  Data waiting in sockets takes more: a full
  4 KB buffer is 37 mbufs, so seven or eight connections whose readers do not
  read use up the pool.  Every sender then waits in `m_more` for an mbuf, which
  no signal ends, 2.11BSD's `sleep(&mfree, PZERO - 1)`; if those that would
  free one are waiting too, the network stops for good.  Six TCP clients
  sending to one slow server over lo0 do it.
- **The Uthernet is polled**, and while frames pass through one the machine
  runs `netintr` at every system call's return (*The Uthernet (CS8900A)*).
- **~1 MHz indirect cardbus, no DMA.**  Every frame byte crosses the card's
  register window.  The stack itself moves 1 MB over `lo0` in about 28 s under
  MAME, about 37 KB/s.
- **BSD subset.**  There is no `getsockopt(2)`, no `socketpair(2)` and no
  `poll(2)`.  A datagram sender's AF_UNIX name is cut to 16 bytes, as 2.11BSD's
  `sbappendaddr` cuts it (unix(4) BUGS).  `ifconfig wz0 down` does not stop
  output, as 2.11BSD's `ip_output` does not test `IFF_UP` (ifconfig(8) BUGS).

## Source map

| Area | File |
|------|------|
| The socket calls' entry | `src/modules/net/net.s`, `src/modules/net/net_kso.s` (kernel thunks: `src/kernel/net_dispatch.s`; fd lookup: `src/kernel/socket.s`) |
| The network stack | `src/kernel/bsdnet/{sys,net,netinet}/`; the machine seam `src/kernel/bsdnet/machine/` (`bn_sys.c` takes the calls) |
| W5100 driver (`wz0`, `wz1`, ...) | `src/kernel/bsdnet/net/if_w5.c`, `src/kernel/bsdnet/machine/w5_asm.s` |
| CS8900A driver (`cs0`, ...) | `src/kernel/bsdnet/net/if_cs.c`, `src/kernel/bsdnet/machine/cs_asm.s`; the table of cards the two drivers share is `net/if_w5.h` |
| Address translation (`ifconfig nat`) | `src/kernel/bsdnet/netinet/ip_nat.c`; its two calls are in `netinet/ip_input.c` |
| W5100 card scan, bring-up, ISR | `src/kernel/uthernet.s` |
| `/dev/mem`, `/dev/kmem` (for `route -f`) | `mem.mod`; the stack's name list `/netnix` |
| `/dev/bpf0` capture module | `src/modules/bpf/bpf.s` (block alloc: `src/kernel/bpf.s`) |
| Resolver | `toolchain/lib/libc_c/netdb.c` |
| The NFS client | `src/kernel/vfs/nfs_*.c` in `nfs.mod`; its socket calls go through `bn_sysent` (`src/modules/nfs/nfs_sock.s`) |
| Structs / constants | `include/socket.s`, `include/errno.s` |
| Syscall numbers | `include/loader.s` |
| Userland | `src/userland/{nc,ping,dhclient,ifconfig,netdump,echod,telnet,telnetd,inetd,ntpd,ntpdc,ntp,host,route,syslogd,logger}/` |
