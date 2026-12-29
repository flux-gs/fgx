# What the card's far end is asked, and answers

Protocol 2.  Frames, events and the baud rate are in `core/cardlink.h`; this is
what a frame carries.  `core/cardmcu.c` and `core/seal.c` do it.

Every request has all it needs in it, keys included, and nothing is kept from one
to the next, but by the world of things, MP3, the radio and TLS, which say how theirs
can be sent again.  So a request whose answer was lost, cut or damaged can be sent again
as it was.  Work longer than one request is cut up, and each answer brings what the
next piece needs.

## Asking

- `seq` goes up by one, mod 256, for each new request, and stays as it is when a
  request is sent again.  A constant would leave the check alone to tell one
  request's answer from another's.
- A payload is at most 2,048 bytes, `seq`, `op` and check included.  An answer
  has at least 4: one of 2 is protocol 1's, from a far end that does not know the
  op.  Ask `$01` first.
- Wait 0.3 seconds for an answer, and 5 us for every byte on the wire both ways.
  No request should take a quarter of a second on the BL616.  (Counted, not yet
  timed there: 2,048 rounds of `STRETCH`, the longest, a tenth.)
- If none has come by then, or it is under 4 bytes, or its check or its `seq` is
  wrong: drop it, wait 0.4 seconds so that a late one comes to nothing, and send
  the same bytes again.
- An answer with a status that is not 0 is an answer.  The same request would get
  it again.

`cardmcud -l 4 -w 600` spoils one answer in four, to try that on; `Client.sure()`
in `test/test_host.py` is such a client.

## Requests and answers

Numbers are low byte first unless it says otherwise, and a field is one byte
unless it has a size, in bytes, in brackets.

    request: seq, op, arguments, check (2)
    answer:  seq, status, data, check (2)

**The check** is CRC-16 with polynomial `$8005`, reflected (`$A001`), over all of the
payload before it.  A request's starts at `$FFFF`; an answer's starts at the value
of its request's check.  Sent low byte first, so a good payload run through with
its check gives 0.  A request whose check is wrong gets no answer.

**Status:** 0 good, 1 unknown op, 2 bad arguments, 4 failed, 5 wrong MAC.  Only 0
has data.

| Op | Name | Arguments | Answer |
|---|---|---|---|
| `$80` | `ECHO` | any bytes | the same |
| `$81` | `ABOUT` | none | `2`, abilities (2), name |
| `$82` | `RAND` | count (2), 0-256 | that many |
| `$83` | `DIGEST` | alg, flags, [hash state], data | digest, or hash state |
| `$84` | `SEAL` | see below | |
| `$85` | `OPEN` | see below | |
| `$86` | `STRETCH` | alg (1, 2), flags, rounds (2), passlen, pass, then FIRST: index (4, high first), salt; else U, T | U, T |
| `$87` | `DH` | scalar (32), point (32) | 32 bytes; status 4 if all zero |
| `$88` | `EDPUB` | seed (32) | public key (32) |
| `$89` | `EDSIGN` | seed (32), message, 0-1948 bytes | signature (64) |
| `$8A` | `EDCHECK` | public key (32), signature (64), message, 0-1948 bytes | none; status 5 if it is wrong |
| `$90`-`$95` | | see "New programs for the card" | |

- alg: 1 SHA-1, 2 SHA-256, 3 SHA-512.  flags: 1 FIRST, 2 LAST; other bits are
  bad arguments.
- abilities: bit 0 `DH`, 1 `EDPUB`, 2 `EDSIGN`, 3 `EDCHECK`, 4 `STRETCH`: `$001F`; and 5,
  `$90` and on, which only the BL616 and MAME's model of it have; and 6, `$A0` and on,
  which the BL616 has from program 0.6 and MAME's model has too; and 7, `$B0` and on,
  from 0.8.  The second byte's bit 0: `$B8` and on, in the BL616's radio program; 1: `$BC`
  and on, from 0.16; 2: `$B4` to `$B7`, from 0.27.
- `$01`, the old `info`, is how a program finds out what it is talking to.  It is
  `seq, 1` and the answer `seq, 0, 2, name`, neither with a check; the 2 is the
  protocol.  The other ops under `$80` are protocol 1's, without checks, and will
  go.
- **Hash state:** the digest's words as a digest is written, each high byte first;
  then the count of bytes so far (8), low byte first.  28, 40 or 72 bytes.  The
  count, and the data of a piece that is not LAST, must be multiples of 128.
  1,920 bytes always fit.
- **`STRETCH`** is one block of PBKDF2 (RFC 8018's F): 1 to 2,048 rounds a request.
  FIRST makes U1 and counts it as a round; T so far is the block so far.  The
  caller cuts the last T to length and asks for the next index.  LAST is a bad
  argument here.  U and T are each as long as the digest.  A password of more than
  64 bytes can be hashed first with alg and the digest sent for it: HMAC, and so
  PBKDF2, does that itself.

**`SEAL` and `OPEN`**

    cipher mac flags taglen ckeylen mkeylen prelen
    iv (16), cipher key, MAC key, pre,
    [MAC state: mac and not FIRST], [tag: OPEN, mac and LAST], data

    answer: iv (16), [MAC state: mac and not LAST], [tag: SEAL, mac and LAST],
            data unless cipher is 0

| cipher | | Key | iv |
|---|---|---|---|
| 0 | none | 0 | comes back as it was |
| 1 | AES-CTR | 16, 24, 32 | the counter, high byte first |
| 2 | AES-CBC-CTS (RFC 3962) | 16, 24, 32 | in: the chaining block; out: the next one, and after LAST the RFC's "next IV" |
| 3 | `chacha20-poly1305@openssh.com` | 64: packet key, then length key | sequence number (8, high first), offset in the packet (8) |
| 4 | its length alone | 64, as 3 | as 3, offset 0 |
| 5 | every whole packet of 3's in the data | 64, as 3 | in: the first one's sequence number (8, high first), 0 (8); out: below |

- mac: 0 none, 1-3 HMAC with that alg, 4 Poly1305.  mac 4 and cipher 3 go together
  and with nothing else, with `mkeylen` 0, `prelen` 0 and `taglen` 16.  cipher 0
  needs a mac.
  `taglen` is 1 to the digest's size, and 0 without a mac.  `mkeylen` is at most
  128; a longer HMAC key is hashed first by whoever asks, as RFC 2104 has it.
  `prelen` is at most 20, and 0 unless FIRST and with a mac.
- HMAC is over `pre` and the plaintext.  Poly1305 is over the ciphertext, encrypted
  length included.  `OPEN` with a wrong tag: status 5 and no data.  Only the LAST
  piece can say so: what earlier ones gave back was not yet vouched for, and whoever
  asked must not let it be used.
- **MAC state:** HMAC: the inner hash's words, high byte first; its count (8), the
  key's block included; and the count-mod-block bytes not yet hashed.  Poly1305:
  its `h`, 20 bytes.  Either way it is what the last answer had between `iv` and
  the data, to be sent back as it came; its length is the answer's less the rest.
- Data of a piece that is not LAST is a multiple of 128.  1,664 bytes
  (`CARDMCU_PIECE`) always fit, whatever the keys.  A LAST piece of CTS that is not
  FIRST has at least 17 bytes, and may have 1,680; one that is both has at least
  16.
- cipher 3: a FIRST piece starts with the packet's 4-byte length, under the length
  key; the rest is the packet key's stream from block 1.  FIRST means offset 0,
  and the offset is a multiple of 128; the one in the answer's iv is the next
  piece's.  A piece that is not LAST has data in it.
- cipher 4: FIRST and LAST, no mac, 4 bytes.
- cipher 5: `OPEN` with FIRST and LAST, no mac, 4 to 1,920 bytes: what a connection
  had to give, beginning where a packet does.  As many whole packets as it begins
  with are checked and opened where they are, each still with its 4 bytes of length,
  now plain, before it and its 16 of tag behind.  The rest comes back as it was.  The
  answer's iv is the sequence number of the next packet (8, high first), the bytes
  opened (2), 0 (2), and the size of the packet behind them, length and tag included
  (4): 0 if its length is not all there or its tag is wrong.  A key change among the
  packets opened makes that size nonsense; ask again with the new key.  If the first
  packet's tag is wrong: status 5.  Version 0.3 of the BL616's program is the
  first to know it; to one before it, it is a bad argument.
- cipher 1: a LAST piece that ends inside a block uses the whole block up, so the iv
  that comes back is no use for going on from the middle of it.
- cipher 2: 16 bytes alone are plain CBC with the iv.  MIT's krb5 takes no iv and
  gives none back there: send 0.

## A world of things

Ability bit 6: boxes, balls and other solid shapes that fall, push, roll, hang
from each other and break apart, worked out by Chipmunk2D.  A dot is the unit of
length and a frame that of time; y goes down.  There is one world, for whoever asked
last.  Two-byte numbers are signed, low byte first.

| Op | Data | Answer |
|---|---|---|
| `$A0` a new world | gravity across (2) and down (2), 1/1024 dot a frame a frame; rounds of the solver; how much speed is kept in a frame, 1/65536 less one (2); frames at rest before a thing sleeps, 0 never | |
| `$A1` add to it | a number of its own, then things | how many bodies there are, and joints |
| `$A2` a step | a number of its own; bits 3:0 the parts a frame is worked out in, 1 to 8, 6:4 frames less one, 7 the answer first; commands of 6 bytes | below |

A request whose number is the one before's was done already: `$A1` adds nothing, and
`$A2` gives the same answer again.  So both can be sent again when an answer is
lost.  Status 3: there is no world.  Status 4: it is full (some 90 bodies), and gone.

**Things.**  Bodies are numbered from 0 as they come, and so are joints.

| Byte 0 | A body: then flags, group, mass (2, 1/16), bounce and friction (1/64), x and y (2 each, 1/16 dot), angle (256 to a turn), a zero, and |
|---|---|
| 1 a box | width and height (2 each, 1/16) |
| 2 a ball | radius (2, 1/16) |
| 3 a shape | in place of the zero, how many corners, 3 to 8; then x and y of each (1 and 1, dots), clockwise on the screen |

Flags: 1 it is told of in each answer, 2 only commands move it, 4 it does not turn.
Bodies of one group, but 0, go through each other.

`4`, a line of ground: group, bounce, friction, half its thickness, two ends (x and y,
2 each, dots).

A joint: its kind, two bodies (`$FF` the ground), what it bears (2, 1/16; 0
anything), a place on each (x and y, 2 each, dots from the body's middle, or for the
ground in the world), and two numbers (2 each):

| Kind | | Numbers |
|---|---|---|
| 16 | a pivot | |
| 17 | a rod | |
| 18 | a rope | its length, dots |
| 19 | a spring, as long as it is now | stiffness, damping, 1/256 |
| 20 | a groove down the first body, from its place | its length, dots |
| 21 | a motor | turns a frame, 1/65536; force |
| 22 | a limit to how far one turns from the other | least and most, 1/65536 turn |
| 23 | a spring that turns | stiffness, damping |

**Commands:** what, which, two numbers (2 each).  1 a body's speed (1/256 dot a
frame), 2 a push (1/16), 3 a motor's turns and force, 4 cut a joint, 5 put a body
somewhere (1/16 dot), 6 its spin (1/65536 turn a frame).

**The answer first.**  With bit 7 set the answer is how things were before the step,
and comes at once; the step is worked out while whoever asked shows that.

**A step's answer:** its number; how many bodies it tells of, and for each x and y (2
each, 1/16 dot) and the angle; how many blows, the six hardest at most, and for each
how hard (2, 1/16), x and y (2 each, dots) and the two bodies, from 1, 0 the ground;
how many joints broke, and which.

## TLS

The second ability byte's bit 2: the client's end of one TLS session, 1.2 or 1.3, by
Mbed TLS.  Whoever asks has the connection to the server, and carries bytes between it and
the card, which has the keys, the handshake and the certificates.

| Op | Data | Answer |
|---|---|---|
| `$B4` begin | id (4), the time (4, seconds since 1970), flags, the server's name | state |
| `$B5` a root | id (4), number, last, a certificate (DER) or nothing | number, state |
| `$B6` a turn | id (4), number, flags, how many bytes from the server (2), those, text for it | below |
| `$B7` end | id (4) | |

    a turn's answer: number, state, reason (2), what is wrong with the certificate (2),
        how many of the server's bytes were taken (2), and of the text's (2),
        how many bytes there are for the server (2), those, and then text from it

- The id is 4 random bytes of the asker's own.  `$B4` again with the same id says how that
  session is, and with another id that the card is busy.
- The number is another one for each new root or turn.  A request with the number of the one
  before it does nothing, and has the same answer.
- What was not taken is to be sent again, in the next turn.
- States: 0 it works, ask again; 1 it waits for the server; 2 it wants a root; 3 open, text
  goes both ways; 4 the server has ended it; 5 it failed; 6 busy; 7 there is no such session.
- **Text can come without anything from the server**: the card may hold more of it than
  went into an answer.  It is all there when a turn has none and the state is not 0.
- **A root:** in state 2 the text is the name, in DER, of who signed a certificate.  Every
  root with that subject goes in a `$B5` of its own, the last with last 1.  If there is none,
  one `$B5` with last 1 and no certificate.  It asks for the ones between too, which
  nobody has as roots.
- `$B4`'s flags: 1 any certificate will do.  A turn's: 1 the server has closed the
  connection.
- **State 4 is the only end that is one.**  A connection that breaks off is state 5 with
  reason `$7280`.  Some servers do that after all they had to say, so whoever knows
  its length need not wait for the end.
- The reason is Mbed TLS's error, positive; for `$2700` what is wrong has a bit each: 0 too
  old, 2 another name, 3 no root for it, 9 not valid yet, and Mbed TLS's others.
- Its memory is that of the world of things.  There can be no `$A0` until it has ended (status
  4), and `$B4` says busy until 10 s after the last request for a world, which is then gone.
- It ends by itself when nobody has asked for it for 30 s.

A handshake takes a second or so, a millisecond at a time, and other requests are answered
meanwhile.

## MP3

Ability bit 7: an MP3 goes in a piece at a time and comes out as samples, decoded by
minimp3.  There is one, for whoever asked last.

| Op | Data | Answer |
|---|---|---|
| `$B0` a new one | form: bit 0 both channels, or the mean of them; 1 16 bits, signed, low byte first, or 8, 128 for silence; 2 half the samples a second, 3 a quarter; or 16, for HDMI, and how loud, 0 to 255 | for HDMI, from 0.13: how many KB of MP3 it holds (2) |
| `$B1` more | a number of its own; bit 0 with the last piece, and bit 1 not to begin yet, for HDMI (from 0.13: when `$B0` has told a size); how many bytes of samples are wanted (2), 2,036 at most; a piece of the MP3 | the number; channels; samples a second (2); how many bytes of MP3 there is room for (2); how many of samples are left (2); samples |

Room is told up to 32,767 bytes, though there may be more.  A request with the number of the one before gets the same answer again.  A piece that
there is no room for is a bad argument, and nothing of it is taken.  Samples come once
4 KB of the MP3 are there, or its end.  After the last piece, an answer without samples
is the end.

A sound that is held back begins when the store is full, with the last piece, or with a
piece without the bit.

**For HDMI** (from 0.9) no samples come back, and none may be asked for: they go to the
card as below, both channels, 16 bits, 44,100 a second whatever the MP3 has.  The
answer has, in place of the channels, 0, 1 once the card has asked for sound, or 2 if
it was sent some and never asked, as one does whose FPGA has no `card_sound`; and how
many bytes of samples have not gone yet, at least 1 while there is some of the MP3.  It is over when the last piece has gone and
that is 0.

## The radio

The second ability byte's bit 0: the BL616's own radio listens to Bluetooth LE's
advertising.  Only the program from `make radio` in `bl616/` has it, and that has neither
MP3 nor the world of things.  The radio is off until it is asked for, and goes off when
`$B9` has not come for a minute.

| Op | Data | Answer |
|---|---|---|
| `$B8` `RADIO` | 0 off; 1 listen, and send nothing; 2 ask those who offer it for more, as their names | |
| `$B9` `HEARD` | which is the first wanted, from 0 | 16 bytes, and 36 for each, as many as fit |

`$B8` with 1 or 2 begins a new list and is answered before the radio is up: that shows in
`$B9`'s answer.  Status 4 if the radio could not be started before.

- **The 16 bytes:** 0 off, 1 being set up, 2 listening, 3 broken; how far the setting up
  came; what went wrong; how many are in the list, 48 at most; reports (4); those that
  came spoiled (4); how often the radio has
  interrupted, modulo 65,536 (2); how far the receiver's samples have spread since the last
  `$B9`, 20 to 30 for noise alone (2).
  Or first 4: the radio is off, and the last time it stopped the BL616's program, which
  looks after itself and has started again; then how far it had come, the exception or
  `$F0` for none, 0 in the list, and three addresses in the program that say where (12).
- **Each:** the address (6, low byte first); 0 if it is public, 1 if random; the last
  report's kind, as HCI has it; the best and the last strength, dBm, signed; how often
  (2); the maker's number, or `$FFFF` (2); tenths of a second since it was heard (2); the
  name, zeros after it (20).  The name is what the sender says, any bytes at all.

## The USB port

The second ability byte's bit 1: the BL616's USB port is a host for keyboards, mice and
game controllers, straight or behind a hub.  It is off until it is asked for, and from then on it is a
host until the card loses its power, or a new program for the card is begun.

| Op | Data | Answer |
|---|---|---|
| `$BA` `PADRAW` | which game controller, 0 or 1 | 38 bytes, below; status 4 if there is none |
| `$BB` `PADMAP` | a map, 31 bytes, or nothing: forget all of them | none; status 4 if there is no room |
| `$BC` `USB` | none | none; status 4 if it is a host no more |
| `$BD` `USBSAID` | from which byte (4) | where the next will be (4), text |
| `$BE` `USBREPORT` | which input, 0 to 7 | 12 bytes and its last report, 64 bytes at most |
| `$BF` `PADFEEL` | 18 bytes, what a game controller is to do | none; status 4 if there is none |

- **`USBSAID`:** what the port has to say of what is plugged in and of what goes wrong, in
  lines.  The last 2,048 bytes are kept; from an older place the answer begins with the
  oldest that is left.
  Of a disk, and of every card in a reader, it says how big it is and
  what its first block shows; from program 0.19.
  Nothing writes to one.
- **The 12 bytes:** 0 nothing there, 1 a keyboard, 2 a mouse, 3 another, 4 a game controller; 1 low speed, 2
  full, 3 high; who made it (2); what it is (2); the report's length; 0; how many have come
  (4).  The report is as the device sends it, by its own report descriptor.

- **Mice** speak up by themselves, from program 0.21: event type 2, no more than one in 15 ms,
  whenever something moves or a button changes, for all mice together.  Its bytes: what is
  held (4 left, 2 middle, 1 right); how far to the right and how far down, -63 to 63, in
  the counts of the IIgs's own mouse, four of the USB mouse's to one; four of 0.  After
  a change of the buttons it is said once more, 0.1 s later, for the card drops an event
  that it has no room for.

### Game controllers

The first two (`core/pad.h`): from program 0.23 a DualSense or a DualSense Edge; from 0.28 also
an Xbox 360's, One's or Series's, known by the class of its interface (`$FF`, `$5D`, 1 and
`$FF`, `$47`, `$D0`), and any HID device whose first application is a joystick or a gamepad.
What they do comes as events of two types, each with all there is to say of its kind: when
it changes, no more than one of a type in 15 ms for each; once more 0.1 s later; and once
a second while the controller is there.

| Byte | Type 3: buttons and sticks | Type 4: the rest |
|---|---|---|
| 1 | flags | flags |
| 2 | the first eight buttons | the trigger L2, 0 to 255 |
| 3 | the other eight | R2 |
| 4 | left stick, -127 to 127 to the right | touch: across, low 8 bits |
| 5 | and down | across, high 4; down, low 4 in the high half |
| 6 | right stick, to the right | down, high 8 bits |
| 7 | and down | battery 0 to 10; `$80` charging, `$40` full |

- **Flags:** bits 0 and 1 which controller, 0 or 1; `$80` it is there; and three buttons: 4
  PS, 8 the touch pad, `$10` mute.  `$20` says that it is an Xbox's, and `$40` that it is
  neither that nor Sony's.  The last that is heard of one has no `$80`.
- **Buttons**, from bit 0: up, down, left, right, cross, circle, square, triangle; L1, R1,
  L2, R2, create, options, and the two sticks.  One that went down and up between two
  events is in the next.
- **Touch:** three bytes of `$FF` with no finger there.

**`PADFEEL`:** 0 which controller; 1 what of the rest counts: 1 rumble, 2 the light bar, 4 the
player's lights, 8 the left trigger, `$10` the right one, `$20` the mute light, `$80` first
everything as at the start; 2 the heavy motor, 3 the light one, 4 for how many 60ths of a
second, 0 for 255; 5 to 7 red, green, blue; 8 the player's lights, five bits; 9 to 12 the
left trigger and 13 to 16 the right one; 17 the mute light, 0 off, 1 on, 2 breathing.  A
trigger is a kind and three numbers: 0 free; 1 resists from 0 to 9 on, 1 to 8 hard; 2
snaps, from 2 to 7, at 3 to 8, 1 to 8 hard; 3 buzzes, from 0 to 9 on, 1 to 8 strong, so
many times a second.  A rumble always ends by itself.

A pad that is not Sony's takes the rumble alone, and a HID one nothing; asking for more is no
error.

**Maps**, from 0.28. All go through one: the one that was sent for that maker and product, or
the program's own (`core/padmap.c`, from SDL's database), or a guess. **`PADMAP`:**
the maker (2) and the product (2), and a byte for each of up, down, left, right, cross, circle,
square, triangle, L1, R1, L2, R2, create, options, L3, R3, PS, the touch pad, mute, and two for
each of the left stick across and down and the right one across and down: what moves it to the
left or up, and what moves it back. The byte: 0 nothing; 1 to 60 a button, from 1; `$40` and 4
for each hat and 0 up, 1 right, 2 down, 3 left; `$50` and 4 for each axis and 0 all of it, 1 all
of it the other way about, 2 its upper half, 3 its lower one. There is room for eight; a second
one for a controller takes the first's place. It counts at once.

**`PADRAW`:** the maker (2), the product (2); 0 Sony's, 1 Xbox 360, 2 Xbox One, 3 HID; its map: 0 a
guess, 1 the program's own, 2 sent; how many buttons and how many axes it has; the buttons, a bit
each (8); two hats, 1 up 2 right 4 down 8 left; ten axes, -32768 to 32767 (20). Buttons and axes
have the numbers that Linux gives them.

## Sound on the wire

Between frames and events, `$C3` and 256 bytes: 64 samples, left then right, 16 bits
each, low byte first, with no check.  The card asks for each with the one byte `$C3`
between its own frames, as many ahead as it has room for of its 1,024 samples.  The
first is sent unasked.  This is 178 KB of the 200 a second that the wire carries.

## New programs for the card

From version 0.4 of the BL616's program.  `core/update.h` says how it is done and
where everything is in the flash.

| Op | Name | Arguments | Answer |
|---|---|---|---|
| `$90` | `UPINFO` | none | kind, state, reason, 1 if there is something in KEPT, size (4), SHA-256 (32) of the last order |
| `$91` | `UPLOOK` | none | the FPGA's number (4), 1 if it runs a program |
| `$92` | `UPPUT` | offset (4), 1 to 1,024 bytes | none |
| `$93` | `UPSUM` | area, flags, offset (4), count (4), [hash state] | hash state, or the SHA-256 |
| `$94` | `UPGO` | kind, size (4), SHA-256 (32) | none |
| `$95` | `UPGOOD` | the first 8 bytes of `UPINFO`'s answer | none |

- **`UPPUT`** puts a piece of a file into STAGE, 917,504 bytes of the BL616's flash.  The
  offset is a multiple of 1,024, and the pieces come in order.  A piece that begins
  4 KB takes some 50 ms, for that much has to be erased.
- **`UPSUM`** is `DIGEST` over what is in the flash: area 0 is STAGE, 1 is KEPT, 2 the
  BL616's own program (512 KB; 256 before 0.26).  At most 65,536 bytes at a time.
- **`UPGO`** answers and then begins.  Kind 0 is a rehearsal: the FPGA goes down, its
  program is read, into KEPT if there is nothing yet, and it comes up.  1 writes STAGE into the FPGA's flash, 2
  writes it over the BL616's own program, 3 writes KEPT back into the FPGA's flash.
  Size and SHA-256 are of the file in STAGE, and 0 for the other two kinds.
- While 0, 1 and 3 are done the FPGA is dead and the mailbox with it, for half a
  minute to two.  **No answer to `UPGO` does not mean that it has not begun.**  Ask
  `UPINFO` when the card is back.
- states: 0 none yet, 1 ordered, 2 being written, 3 on trial, 4 done, 5 failed with
  nothing changed, 6 going back, 7 gone back.
- reasons for 5 to 7: 0 it was asked for, 1 the file is not right, 2 the FPGA does not
  answer its JTAG pins or keeps its program, 3 its program could not be kept, 4 there
  is none to go back to, 5 it did not read back as written, 6 the FPGA did not load it,
  7 nobody said `UPGOOD` in 5 minutes, 8 the power went before it began, 9 the BL616's program
  is not where it should be.  4 can have 10: the power went while the FPGA was
  written, and yet it runs, so it has the old program or the new one.
- **`UPGOOD`** ends a trial, in which the FPGA runs a new program: what it sends
  back shows that the mailbox works both ways.  Whoever has ordered a kind 1 asks
  `UPINFO` when the card is back, and says it if the state is 3.  Without it the old
  program goes back after 5 minutes.
