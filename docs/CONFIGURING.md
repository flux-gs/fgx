# Configuring a machine

What a running FGX machine starts at boot, and how to change it.  Every change
here is made on the machine itself, as root, and takes effect at the next boot.

The image ships with what every machine needs turned on, and telnet logins.
Everything that depends on hardware a machine may not have is listed in
`/etc/rc.local` and commented out, and so is the network time daemon.
`/etc/rc` runs that file last, as 2.11BSD's `rc` does; remove the `#` from a
line to turn it on, or put one in front to turn it off.

Two lines there are on as shipped.  One is `/sbin/inetd`, under
[Network services](#network-services).  The other loads three programs into memory:

    /sbin/preload -v /bin/tcsh /bin/ls /bin/vi >/dev/console 2>&1

[`preload(8)`](../src/userland/man/pages/cat8/preload.0) loads each program as
exec would and stops before it runs; the kernel keeps a program's code in
memory after its last process has gone, so the first login and the first `ls`
and `vi` do not wait for the disk.  With `-v` it prints a line for each
program as it finishes, with the time it took on this machine.  The machine
does nothing else while a program loads, so the console prompt waits for the
three.  Edit the line to choose the programs, or put a `#` in front of it.

## Logins and passwords

The console (Option-1) is a root shell as soon as the machine has booted.  The
other consoles (Option-2 and Option-3) and telnet ask for a login.  Four
accounts can log in, and **every password is `fgx`**:

| Account | What it is |
|---|---|
| `root` | the super-user, with `sh` |
| `fgx` | an ordinary user, in group `wheel`, so it can `su` to root; its shell is `fsh(1)`, after zsh |
| `fgxt` | the same, with tcsh as its shell |
| `fgxz` | the same, with zsh as its shell |

The shell is the last field of a line in `/etc/passwd`, which root can edit; it
has to be one that `/etc/shells` names.

Change them with `passwd(1)` -- as root, `passwd root`, `passwd fgx`, `passwd
fgxt` and `passwd fgxz` -- before the machine is on a network you do not control, and before turning on telnet
logins (see [Network services](#network-services)).

## A login panel on the card

With an A2FPGA card the machine can come up at a panel that asks for a name and
a password, and give whoever logs in the desktop of `workspace(1)`.  Log Out
there brings the panel back.  This is
[`fdm(8)`](../src/userland/man/pages/cat8/fdm.0), the display manager, and
`init(8)` runs it on the console in the root shell's place.  In `/etc/ttys`,
change the command on the console's line from `/bin/sh`:

    console /usr/libexec/fdm   vt100   on secure

and tell init, or restart the machine:

    kill -HUP 1

The same two steps with `/bin/sh` give the console its root shell back, and end
the desktop of whoever is logged in there.  FGX's init is 2.11BSD's and has no
run levels: what a line runs is what `/etc/ttys` says, and a SIGHUP is how init
is told that the file has changed.

Root can log in at the panel while the line says `secure`; take the word away
and only the other accounts can.  The other consoles (Option-2 to Option-4)
still ask for a login in text, and are the way in when the desktop is not
wanted.  On a machine without the card, or while another program has its
screen, fdm is `getty(8)`: the console asks for a login in text.

Three words at the foot of the panel need no login. **Console Login** gives the
console a login in text, and the panel is back when whoever logged in there has
logged out. **Restart** and **Shut Down** restart and stop the machine, as
`reboot(8)` and `halt` do, once they have been clicked a second time. They are
for whoever sits at the machine, who has its power switch as well.

## Games, and other programs that want the whole screen

A game that draws on the A2FPGA card by itself does not run in a window of the
desktop: the window server has the card, and the desktop and its windows have
memory that a large game wants. Start it from a login on the console. With the
login panel that is **Console Login**, at the panel's foot, and the panel is
back when that login has ended. Without the panel it is the shell that
`workspace` was typed at, which Log Out gives back.

A program started in a window all the same ends at once, and a window says where
it is to be started: `needconsole(8)`. Programs that use FGX's card library do
that with no change; one that takes the screen by other means can run
`/usr/libexec/needconsole` itself.

## A picture while the machine starts

With an A2FPGA card, the lines that a starting system writes can stay under a
picture: FGX's mark, the version, and a row of dots that move while the machine
is alive.  `/etc/rc` shows it on a machine that has the file `/etc/bootscreen`,
from the check of the disk to its own end:

    touch /etc/bootscreen

Any key takes the picture away and shows the lines, which are written all the
same; `rm /etc/bootscreen` has them back for good.  With the login panel above
on the console, the panel is what the picture gives way to.  See
[`bootscreen(8)`](../src/userland/man/pages/cat8/bootscreen.0).

## The clock and the time zone

**The IIgs clock keeps local time, and FGX keeps UTC.**  At boot, `/etc/rc`
runs `adjkerntz -i`, which reads the zone from `/etc/localtime` and converts
the IIgs clock's local time to UTC for the kernel (`adjkerntz(8)`; the empty
file `/etc/wall_cmos_clock` is what says the clock keeps local time).

**The image does not know where the machine is, so it ships UTC.**  Until a
zone is chosen, the clock's local time is read as if it were UTC, and the boot
says so:

    time zone not set (UTC); the IIgs clock is read as UTC -- see /etc/rc.local

To choose a zone, copy its file over `/etc/localtime` and reboot:

    cp /usr/share/zoneinfo/America/Los_Angeles /etc/localtime
    reboot

The zones are under `/usr/share/zoneinfo`, named by region and city
(`Europe/London`, `Australia/Sydney`, ...).  `date` then prints local time with
the zone's abbreviation.

**FGX never writes the IIgs clock unless you ask it to.**  Setting the time with
`date(1)`, or keeping it with `ntpd`, changes FGX's clock only; the next boot
reads the IIgs clock again.  This is a deliberate difference from FreeBSD, whose
kernel writes the clock back: the IIgs clock belongs to the machine, and GS/OS
reads it too.  The kernel variable `machdep.disable_rtc_set` controls it -- 1,
the default, leaves the clock alone; 0 writes it back whenever the time is set
(`settimeofday(2)`).

**Daylight saving time.**  The IIgs has no notion of it.  When the clocks
change, `adjkerntz -a` (run from `/etc/crontab`) moves FGX's offset, so FGX's
time stays right while the machine is up -- but set the IIgs clock to the new
local time yourself, from the Control Panel, as GS/OS needs anyway, or FGX reads
it an hour out at the next boot.

### Network time

`ntpd(8)` keeps FGX's clock with the servers in `/etc/ntp.conf`.  It is off by
default.  To turn it on, remove the `#` from its line in `/etc/rc.local`:

    #/sbin/ntpd

It runs only when the network came up at boot.  Choose the time zone first:
with the wrong zone, FGX's clock starts hours out, and `ntpd` refuses an offset
that large (`Clock is too far off`) rather than step the clock by it.

`ntp -s` (`ntp(8)`) sets the clock once from a server, for a machine that does
not need `ntpd` running.

## The RAM disk

Set a RAM disk size in the Control Panel ("RAM disk", in battery RAM) and FGX
mounts it, writable, on `/ram5` at every boot -- `df` shows it as `/dev/ram0`.
It is a ProDOS volume, the same `/RAM5` GS/OS and ProDOS 8 see, and because
the ROM keeps it across a soft reboot, what you put on it is still there after
one.  With no size set there is no RAM disk, and FGX makes none.

On an 8 MB ROM 03 machine the ROM fails to create the RAM disk itself (GS/OS
works around the same bug at boot), so FGX has the ROM make it, sized from the
Control Panel setting.  The boot log says which happened:
`ramdisk: 512 blocks @ bank $38 (adopted)` for a disk the ROM had, `(made)` for
one FGX had the ROM make, `ramdisk: none` for no size set.

## Devices

These modules drive hardware a machine may not have, so `/etc/rc.local` loads
them only when they are turned on.  `/etc/rc` loads the rest -- `bsdnet` (the
network), `ramdisk` (the Control Panel's RAM disk, when there is one),
`pty`, `klog`, `mem` and `fpsim` -- on every machine.  None of them is needed
to reach a shell: a machine with no network card can take `bsdnet` off the
`modload` line in `/etc/rc` and runs without sockets.

| Device | Module | What it gives you |
|---|---|---|
| Serial ports | `serial` | the SCC's two ports as terminals: `/dev/tty00` (channel A, the printer port) and `/dev/tty01` (channel B, the modem port), for `tip(1)` and `cu(1)` |
| Packet capture | `bpf` | `/dev/bpf0`, raw Ethernet frames from the Uthernet II, for `netdump` |
| Second Sight card | `sscon` | a fourth console, `ttyv3` (Option-4), on the card's Host Text mode |
| Desk accessories | `cda` | the Ctrl-OA-Esc desk accessory menu with FGX's colours restored, and `/dev/cda` for `loadcda(8)` |

Each has its own line in `/etc/rc.local`; remove the `#` to load it (`cda`
ships turned on, for `fgxmon`):

    #/sbin/modload serial >/dev/console 2>&1

**Second Sight.**  The card has no slot signature, so `sscon` looks in the slot
the image was built for -- slot 3, set by `sscon.slot` in `cfg/system.cfg`.
Without a card it prints `sscon: no card in slot 3` and does nothing.

**A2FPGA card.**  With the card in any slot, and no other card in slot 3,
whose I/O addresses it uses, `/etc/rc` puts the consoles on its
HDMI output before the disk check (`a2fcon(4)`).  To keep them on the IIgs's
own screen, remove that `modload a2fcon` line.  The card then shows a copy of
the IIgs's screen.

**CD-ROMs.**  A CD-ROM drive on a SmartPort card -- an Apple SCSI CD-ROM on
the Apple II SCSI Card -- attaches as `/dev/cd0` with no module to load, and
the boot log names it and says whether a disc is in it (`cd0 at sp0 unit 2:
<SONYCD-ROMCDU-80> CD-ROM, empty`).  The
card presents a CD's ProDOS partition as a disk, so a ProDOS CD mounts with
`mount_prodos -o ro /dev/cd0 /mnt`, and a CD without one -- an ISO 9660
disc, Rock Ridge or not -- with `mount_isofs /dev/cd0 /mnt` (`mount_isofs(8)`).
The device is read-only.

**Desk accessories.**  `cda` only makes the menu work; `loadcda(8)` installs an
accessory, from `/usr/fgx/cda` or anywhere, and it stays in memory until the
machine restarts.  `/usr/fgx/cda/fgxmon.cda` is FGX's own, a read-only kernel
monitor (`fgxmon(8)`): tasks, wait channels and deferred work, the kernel log,
the consoles, banks, vectors and memory, readable when the machine is wedged.
A wedged machine cannot run `loadcda`, so `/etc/rc.local` loads `cda` and
installs `fgxmon` at boot; put a `#` before both lines to give back the memory
they hold.

## Network services

`inetd(8)` accepts telnet logins, as `/etc/inetd.conf` lists them.  It is on as
shipped, as 2.11BSD's `rc` starts it.  A telnet login is a password sent in the
clear, and the image's accounts ship with known passwords, so change them with
`passwd(1)` on a machine other people can reach, or turn the daemon off by
putting a `#` in front of its line in `/etc/rc.local`:

    /sbin/inetd

It accepts ssh logins too, which are encrypted, on a machine with an A2FPGA
card: `ssh fgx@address` from another machine, with a password or with a key in
`~/.ssh/authorized_keys` ([`sshd(8)`](../src/userland/man/pages/cat8/sshd.0)).
To take ssh and not telnet, put a `#` in front of `telnet` in
`/etc/inetd.conf`.

Like `ntpd`, it runs only when the network came up at boot.  The network itself
is always started (`/etc/netstart`, DHCP through `dhclient(8)`); see
[networking.md](networking.md).

`httpd(8)` serves the files under `/var/www` to a web browser, started by
`inetd` for each request.  It is off as shipped; take the `#` off its line in
`/etc/inetd.conf` and restart `inetd`:

    #http		stream	tcp	nowait	root	/sbin/httpd	httpd

`/var/www/index.html` is the page a bare address gets, and requests are logged
in `/usr/adm/httpd.log`.  A program under `/var/www/cgi-bin` runs as root.
`wget(1)` fetches a page: `wget -O - http://localhost/`.

### https

With an A2FPGA card whose microcontroller has program 0.27 or later (["Updating the A2FPGA
card"](#updating-the-a2fpga-card)), `wget` has https too:

    wget https://raw.githubusercontent.com/flux-gs/fgx/main/README.md
    wget -O page https://example.com/

The card does the encryption and checks the server's certificate.  A small page takes some
2 to 4 seconds, a large file about 10 KB a second.

- **The clock has to be right**, for certificates have dates: `date`, and `ntpd(8)`.
- Whom it believes is in `/etc/ssl/roots`, Mozilla's list.  On the machine that builds FGX,
  `tools/mkroots.py cacert.pem disk_src/etc/ssl/roots` makes a newer one of curl's
  (<https://curl.se/docs/caextract.html>).  `wget -k` takes any certificate.
- One https at a time, and none beside `tumble`, whose memory on the card it uses.  `wget`
  waits up to 12 seconds for either to be over.  Music goes on, and a download is slower
  meanwhile.
- The microcontroller's radio program, for `cardradio(1)`, has no https.

`nfsd(8)` lets other machines mount FGX's directories over NFS version 3.  It
is off as shipped.  List what to share in `/etc/exports`, one directory to a
line, read-only unless the line says otherwise.  The file ships with its two
examples commented out, and `nfsd` does not start until a line is on:

    /usr/man
    /home/fgx  -rw,mapall=fgx  192.168.1.0/24

and take the `#` off its line in `/etc/rc.local`:

    #/sbin/nfsd

A client mounts with version 3 over TCP and without locking:

    mount -t nfs -o vers=3,tcp,nolock fgx:/home/fgx /mnt

NFS believes the user number a client claims, so name the hosts, or share
read-only, on a network that is not yours.

## Building an image with a zone already set

When you build the image yourself, it can carry your zone from the start: put
the zone's name in `.fgx_tz` at the top of the source tree, or set `FGX_TZ`, and
rebuild.  See [BUILDING.md](BUILDING.md).

## The mouse's speed

`mousespeed 7` makes the pointer faster and `mousespeed 3` slower, at once and in
every program; 1 is the slowest, 9 the fastest, and the machine starts with 5. To
keep it, put this in `/etc/rc.local`:

    /usr/fgx/bin/mousespeed 7

1 and 2 have no acceleration. See `mousespeed(1)`.

A USB mouse on the A2FPGA card works beside the Apple mouse, and either copies and
pastes text on the console: drag with the left button, and press the middle or the
right one, or Option and the button, to paste. See `conmouse(4)`.

## Blanking the screen

The screen goes black when nobody has typed or moved the mouse for ten minutes,
on the console and on the desktop. Any key brings it back, and does nothing else;
so does the mouse. To change the time, in seconds, put this in `/etc/rc.local`:

    /usr/fgx/bin/screenblank -d 300

`-d 0` is never. See `screenblank(1)`.

## Updating the A2FPGA card

The card's two programs can be replaced from FGX, with the card in its slot, once
its microcontroller runs version 0.4 or later of its own. The first time takes another
computer and a USB cable: [`a2fpga/README.md`](../a2fpga/README.md) for the FPGA,
[`a2fpga/mcu/INSTALL.md`](../a2fpga/mcu/INSTALL.md) for the microcontroller. As root:

    /sbin/cardflash            # what the card runs, and how the last update went
    /sbin/cardflash file.bin   # send a program and install it

For the FPGA's program everything that is running stops, the card goes dark for a
minute or two, and the machine restarts. Leave the power on. If the new program
does not start, the card puts the old one back by itself, and `cardflash -b` does
so at any time. `cardflash -t` tries the whole way without writing anything to the
FPGA. See `cardflash(8)`.

The microcontroller's takes some seconds, and nothing restarts. **Versions from 0.27 on go in
only where 0.26 or later is already**, and with the `cardflash` of an FGX later than
2.5.0: update FGX, then `cardflash` 0.26, then the newest. 0.27 brought https, and 0.28
Xbox and other game controllers.
[`a2fpga/mcu/INSTALL.md`](../a2fpga/mcu/INSTALL.md#newer-programs) has the steps, and what
is said when one was left out.

## Game controllers

Game controllers work on the A2FPGA card's USB port, by a cable, straight or behind a hub.
Plug one in at any time; there is nothing to set up. A second one is the second player's.

| | |
|---|---|
| PlayStation 5: DualSense, DualSense Edge | everything: rumble, lights, triggers that resist |
| Xbox One, Xbox Series, and Xbox 360 with a wire | with rumble. The cable must be one that carries data; a wireless Xbox 360 controller's only charges it. One that shows no light, such as an Elite Series 2, is switched on by its Xbox button |
| PlayStation 4, 8BitDo and other USB gamepads | without rumble. FGX knows some 480 kinds |

`joytest` shows what a controller does, and `tumble` can be played with one. The card's
microcontroller must have version 0.28 of its program, which `cardflash` installs; with
0.23 to 0.27 only the PlayStation 5's work. See `joy(4)`, which also says how a program
uses one.

**If the buttons are in the wrong places**, as root:

    joytest -m

It asks for each button in turn and puts what it has learned into `/etc/joy.map`. A line
from [SDL's database](https://github.com/mdqinc/SDL_GameControllerDB) can be put there too,
if it ends in `platform:Linux`; then `cardusb -m` reads the file again. See `joy.map(5)`.

## The shows' disk

`cairn`, `cardshow`, `drywell`, `genesis`, `moonmere`, `pinwheel`, `starfall`,
`tinband` and `tumble` show what the A2FPGA card can do. Their pictures and music
are on a disk of their own, `fgx-shows-<version>.fs`, which is downloaded where
the system's is. A machine without the card has no use for it.

Attach it as the machine's second disk, or write it on another partition of the
card's SD card. FGX looks for it at every start and mounts it, read-only, on
`/usr/fgx/lib/shows`; the boot says on which disk it was. The shows start much
sooner from the SD card. See `shows(5)`, which also has the way to put the files
in a directory of your own.

## Updating a machine over the network

A machine on the network can take a newer image onto the disk it is running
from, so the card need not come out. Serve the image from the source tree on
another machine:

    tools/reimage.py disk/fgxroot.fs

and give one of the two commands it prints on FGX, as root:

    reimage -u 192.168.1.10 8000
    reimage 192.168.1.10 8000

The first replaces the files that changed, keeps the configuration files you
edited and the shows this machine has, and restarts the machine when the kernel, a
module or a library was among them. The second writes the whole disk, settings included, which takes
about a quarter of an hour. See `reimage(8)`.
