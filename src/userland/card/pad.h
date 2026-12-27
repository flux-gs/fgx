/* pad.h -- pad.c's: a game controller for the card's shows and games. */
#include <sys/joystick.h>

extern struct joypad pad;

void	pad_open();
int	pad_look();
void	pad_rumble();
void	pad_light();
