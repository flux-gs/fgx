/* tune.h -- see tune.c. */
#define TUNE_AT	16			/* where the music begins in its bank */

extern unsigned long song;		/* its bank */
extern int snd_bank;			/* and that bank's number, or 0: no sound */
extern int tune_on;

void tune_halt();
void tune_ram(unsigned at, int n);	/* card_buf to the Ensoniq's memory */
void tune_play(int on, int nticks);
void tune_hit(int osc, int side, int page, int size, int freq, int vol);
