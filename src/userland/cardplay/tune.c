/* tune.c -- music for the IIgs's Ensoniq, worked out beforehand: for each 60 Hz
 * tick, what its registers are to be.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * The program puts the music in a bank of its own, from TUNE_AT on
 * (tools/cardplay.py's Doc makes it), sets song and snd_bank, and the kernel's
 * tick plays it.  The count at song is how far it is.
 */
#include <fgx.h>
#include "../card/card.h"
#include "tune.h"

#define SONG	TUNE_AT

extern int __asm_w0, __asm_w1;
extern long __syscall();
extern int __syscall_c();

unsigned long song;
int snd_bank, tune_on;
int t_n, t_o, d_ptr;			/* for the assembly */
int e_r[8], e_v[8];

/* The music's bank: the tick's count at 0, where it reads at 2, a counter at
 * 4, the volume at 5, and how many ticks there are at 6; from SONG, for each
 * tick, how many registers are set, and each one's number and value.  The
 * routine is called in the interrupt with any D and B, so it sets its own. */
static void
where()
{
	__asm("BRL @in",
	    "@tick", "PHB", "PHD", "SEP #$20", "MX %10",
	    "@bank", "LDA #0", "PHA", "PLB",
	    "REP #$20", "MX %00", "LDA #$C000", "TCD", "LDX |$0002",
	    "SEP #$20", "MX %10", "LDA |$0000,X", "INX", "STA |$0004", "CMP #0", "BEQ @none",
	    "LDAL $E100CA", "AND #$0F", "STA |$0005",
	    "@w1", "LDA $3C", "BMI @w1", "LDA |$0005", "STA $3C",
	    "@each", "LDA |$0000,X", "STA $3E", "LDA |$0001,X", "STA $3D",
	    "INX", "INX", "@w2", "LDA $3C", "BMI @w2", "DEC |$0004", "BNE @each",
	    "@none", "REP #$20", "MX %00", "STX |$0002",
	    "LDA |$0000", "INC", "CMP |$0006", "BCC @on",
	    "LDA #16", "STA |$0002", "LDA #0", "@on", "STA |$0000",
	    "PLD", "PLB", "RTL",
	    "@in", "PHB", "LDA snd_bank", "PHK", "PLB", "SEP #$20", "MX %10", "STA |@bank+1",
	    "REP #$20", "MX %00", "PLB", "LDA #@tick", "STA __asm_w0",
	    "SEP #$20", "MX %10", "PHK", "PLA", "STA __asm_w1", "STZ __asm_w1+1",
	    "REP #$20", "MX %00");
}

void
tune_halt()
{
	__asm("PHP", "SEI", "SEP #$20", "MX %10",
	    "LDAL $E100CA", "AND #$0F", "ORA #$20", "STAL $E0C03C",
	    "LDA #$A2", "STAL $E0C03E", "LDX #30", "LDA #1",
	    "@h1", "XBA", "@h2", "LDAL $E0C03C", "BMI @h2", "XBA", "STAL $E0C03D", "DEX", "BNE @h1",
	    "@h3", "LDAL $E0C03C", "BMI @h3",
	    "LDAL $E100CA", "AND #$0F", "STAL $E0C03C",
	    "LDA #$E1", "STAL $E0C03E", "LDA #$3E", "STAL $E0C03D",
	    "PLP", "MX %00");
}

/* card_buf's n bytes to the Ensoniq's memory, 64 with interrupts off. */
void
tune_ram(at, n)
unsigned at;
int n;
{
	t_o = 0;
	while (n > 0) {
		t_n = t_o + (n > 64 ? 64 : n);
		d_ptr = at;
		__asm("PHP", "SEI", "SEP #$20", "MX %10",
		    "LDAL $E100CA", "AND #$0F", "ORA #$60", "STAL $E0C03C",
		    "LDA d_ptr", "STAL $E0C03E", "LDA d_ptr+1", "STAL $E0C03F", "LDX t_o",
		    "@s1", "LDA card_buf,X", "STAL $E0C03D", "INX",
		    "@s2", "LDAL $E0C03C", "BMI @s2", "CPX t_n", "BCC @s1", "PLP", "MX %00");
		t_o = t_n;
		at += 64;
		n -= 64;
	}
}

/* The music, of so many ticks, from its beginning; or silence. */
void
tune_play(on, nticks)
int on, nticks;
{
	if (!snd_bank || tune_on == on)
		return;
	if (on) {
		*(unsigned *)song = 0;
		*(unsigned *)(song + 2) = SONG;
		*(unsigned *)(song + 6) = nticks;
		where();
		__syscall(137, __asm_w0, __asm_w1, 0);	/* SYS_SOUND_TICK */
		if (__syscall_c() == 0) {
			snd_bank = 0;
			return;
		}
	} else {
		__syscall(137, 0, 0, 0);
		tune_halt();
	}
	tune_on = on;
}

/* A wave played once by an oscillator that the music leaves alone. */
void
tune_hit(osc, side, page, size, freq, vol)
int osc, side, page, size, freq, vol;
{
	if (!tune_on)
		return;
	e_r[0] = e_r[6] = 0xA0 + osc;
	e_v[0] = 1;
	e_r[1] = osc;
	e_v[1] = freq & 0xFF;
	e_r[2] = 0x20 + osc;
	e_v[2] = freq >> 8;
	e_r[3] = 0x40 + osc;
	e_v[3] = vol;
	e_r[4] = 0x80 + osc;
	e_v[4] = page;
	e_r[5] = 0xC0 + osc;
	e_v[5] = size;
	e_v[6] = side << 4 | 2;
	__asm("PHP", "SEI", "SEP #$20", "MX %10",
	    "LDAL $E100CA", "AND #$0F", "STAL $E0C03C", "LDX #0",
	    "@e1", "LDAL $E0C03C", "BMI @e1", "LDA e_r,X", "STAL $E0C03E",
	    "LDA e_v,X", "STAL $E0C03D", "INX", "INX", "CPX #14", "BCC @e1",
	    "PLP", "MX %00");
}
