# Game controllers on the A2FPGA card

FGX takes game controllers on the card's USB port: a PlayStation 5's, an Xbox's, and
nearly any other USB gamepad. This page is for the person with the controller in hand.
For the details see the manual pages `joytest(1)`, `cardusb(1)`, `joy(4)` and
`joy.map(5)`.

## What you need

- The A2FPGA card with FGX's firmware ([README.md](../README.md)) and **program 0.28 or
  later in its microcontroller**. `cardflash`, as root and with no argument, says which one
  it has. [mcu/INSTALL.md](../mcu/INSTALL.md#newer-programs) has the way to a newer one.
  With 0.23 to 0.27 only the PlayStation 5's work.
- A USB cable that carries data. Some that come with a charger do not.
- The card's port is the USB-C one of the Tang Nano 20K. A plug of the older kind needs an
  adapter from USB-C, or a USB-C hub. With a hub, two controllers and a mouse can be
  plugged in together.

There is no Bluetooth: a wireless controller works by its cable.

## Which controllers

| Controller | Rumble | Lights, triggers that resist | Tried with FGX |
|---|---|---|---|
| PlayStation 5: DualSense | yes | yes | yes |
| PlayStation 5: DualSense Edge | yes | yes | no |
| Xbox Elite, Series 1 and 2 | yes | no | yes |
| Xbox One, Xbox Series X and S | yes | no | no |
| Xbox 360, with a wire | yes | no | against a model of one |
| 8BitDo Lite 2 | no | no | against a model of one |
| PlayStation 4 and other USB gamepads | no | no | no |

FGX knows the buttons of some 480 kinds. One that it does not know works by a guess, and
[you can correct it](#when-the-buttons-are-wrong).

An Xbox 360 controller without a wire does not work: its cable only charges it.

## Plugging one in

Plug it in at any time, before FGX starts or while it runs. There is nothing to set up.
The first controller is player 1's and the second is player 2's; there are two at most.
When one is taken out, the next that is plugged in has its place.

**A controller with a battery may be off, even on its cable.** An Xbox Elite Series 2 is:
hold its Xbox button until it lights up.

## Trying it

    joytest

shows what the first controller does while you do it: sticks, triggers, and the buttons,
which light up while they are held. `joytest 2` shows the second. `q` ends it.

Some buttons try something out. A and B (cross and circle) are the two motors, at full
strength, or as hard as you pull the left trigger meanwhile. On a PlayStation 5 controller others change the lights
and what the triggers feel like; `joytest(1)` lists them.

Then play something:

    tumble

| | |
|---|---|
| D-pad or left stick | the arrow keys: the crane, the truck, the paddles, the drum |
| cross (A) | the up key |
| L1, R1 (LB, RB) | the scene before, the next one |
| triangle (Y) | the scene again from its start |
| options (menu) | quit |

Of the programs that come with FGX, `tumble` and `joytest` use a controller.

## When the buttons are wrong

FGX has a map for each kind it knows: which of a controller's numbers is which button. If
a button does another's work, or nothing, make a map of your own. As root:

    joytest -m

or `joytest -m 2` for the second controller.

1. Touch the controller, let go of everything, and press RETURN on the keyboard.
2. It asks for 21 things in turn. Do each and let go:

       the cross up                                h0.1
       the cross down                              h0.4
       the cross to the left

   - Press **RETURN** if the controller has no such thing.
   - Press **DELETE** to go back to the one before.
   - The last four want a stick, pushed all the way. A button does not count there.
3. At the end it lists all of them, and marks those that are the same as another. Type the
   number of one that is wrong to do that one again, or press RETURN if all are right.
4. It shows the map as one line. **The map counts at once**, until the machine starts
   again. As root you are asked if it is to be put into `/etc/joy.map`, where it counts at
   every start.

`q` or Control-C ends it. Until the list is done with, nothing is changed.

### Maps from elsewhere

`/etc/joy.map` has one map on each line, in the form that games with SDL use. The
[SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB) has a great
many; a line that ends in `platform:Linux` can be copied from there. After you change the file:

    cardusb -m

reads it again and says which lines are no good. It takes eight maps, and the last one for
a controller is the one that counts. `cardusb -m file` tries another file first.

To have FGX's own maps back, remove the line, or the file, and type `cardusb -m`.

## When something does not work

| What you see | What to do |
|---|---|
| `Controller 1 is not plugged in` | Switch the controller on by its middle button. Try another cable, and the controller without the hub |
| Still nothing | `cardusb` shows what the port says and what each device sends; Control-C ends it. A line `game controller 0` means the card has taken it |
| `/dev/joy0: Device busy` | Another program has the controller. End that one |
| `/dev/joy0: Invalid argument` | The microcontroller's program is older than 0.23 |
| `That controller is not plugged in, or the card's program is older than 0.28` | From `joytest -m`: see the first line, and `cardflash` for the program |
| It works in `joytest`, and not in a game | The game has to be written for it: see below |

If a controller still does not work, please
[open an issue](https://github.com/flux-gs/fgx/issues) with what `cardusb` shows.

## For programs

`/dev/joy0` and `/dev/joy1` are the two controllers, and every kind looks the same there:

```c
#include <fcntl.h>
#include <sys/ioctl.h>
#include <sys/joystick.h>

struct joypad p;
int fd;

fd = open("/dev/joy0", O_RDWR);
if (fd >= 0 && ioctl(fd, JOY_GETPAD, &p) == 0 && (p.jp_flags & JPF_THERE)) {
	if (p.jp_pressed & JP_A)
		jump();
	walk(p.jp_lx);			/* -127 to 127 */
}
```

Ask once for each picture: `jp_pressed` has the buttons that went down since the last
time, so a short tap is not missed. `JP_A` and `JP_CROSS` are one button, the lower of the
four. `JPF_XBOX` and `JPF_OTHER` say what kind it is, for a game that names buttons on the
screen. `JOY_FEEL` is for the motors, the lights and the triggers. `joy(4)` has all of it.
