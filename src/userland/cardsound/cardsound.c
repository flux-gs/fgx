/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* cardsound [seconds | split | unified] -- how the A2FPGA card's copy of the Ensoniq is doing.
 *
 * The card counts the wave-data fetches its DOC makes from sound RAM, the
 * ones that came back too late for their slot and played $80 in its place,
 * the sound-RAM writes its GLU dropped, and the mix updates, with those
 * whose output reached its limit and was clipped.  They are read through the
 * register file at $00E0-$00EF, low byte first; the card holds them still
 * while the index is there, so one reading is one moment.  Two readings
 * the given seconds apart (default 10) give the rates.  Firmware without
 * the counters reads zeros.
 *
 * cardsound split|unified sets bit 0 of $00F0.  Unified, the copy follows
 * every write to the IIgs's GLU at $C03C-$C03F and plays the IIgs's sound
 * over HDMI; split, it ignores them and is a second DOC, reached only
 * through the card's window at $C0B8-$C0BB, while the IIgs's own DOC plays
 * through the motherboard's outputs alone.  Power-on is unified. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "../card/card.h"

static long fetches, late, clips, mixes;
static int drops;

static long
le32(i)
int i;
{
	return (long)card_get(i) | (long)card_get(i + 1) << 8 |
	    (long)card_get(i + 2) << 16 | (long)card_get(i + 3) << 24;
}

static void
snap()
{
	card_get(0);			/* leave $00E0-$00EF: a fresh copy */
	fetches = le32(0xE0);
	late = le32(0xE4);
	drops = card_get(0xE8);
	clips = le32(0xE9);
	mixes = (long)card_get(0xED) | (long)card_get(0xEE) << 8 |
	    (long)card_get(0xEF) << 16;
}

int
main(argc, argv)
int argc;
char **argv;
{
	long f0, l0, c0, m0, df, dl, dc, dm;
	int d0, secs;

	if (card_here() < 0) {
		fprintf(stderr, "cardsound: no A2FPGA card\n");
		return 1;
	}
	if (argc > 1 && strcmp(argv[1], "split") == 0)
		card_reg(0xF0, 1);
	else if (argc > 1 && strcmp(argv[1], "unified") == 0)
		card_reg(0xF0, 0);
	if (argc > 1 && (argv[1][0] < '0' || argv[1][0] > '9')) {
		printf("%s\n", card_get(0xF0) & 1 ? "split" : "unified");
		return 0;
	}
	secs = argc > 1 ? atoi(argv[1]) : 10;
	if (secs < 1)
		secs = 1;
	printf("%s\n", card_get(0xF0) & 1 ? "split" : "unified");
	snap();
	f0 = fetches; l0 = late; d0 = drops; c0 = clips; m0 = mixes;
	sleep(secs);
	snap();
	df = fetches - f0;
	dl = late - l0;
	printf("in %d s: %ld fetches, %ld late", secs, df, dl);
	if (df > 0)
		printf(" (%ld per 10,000)", dl * 10000L / df);
	printf(", %d sound-RAM writes dropped\n", (drops - d0) & 255);
	dc = clips - c0;
	dm = (mixes - m0) & 0xFFFFFFL;
	printf("in %d s: %ld mixes, %ld clipped", secs, dm, dc);
	if (dm > 0)
		printf(" (%ld per 10,000)", dc * 10000L / dm);
	printf("\n");
	printf("since the card started: %ld fetches, %ld late, %d dropped, %ld clipped\n",
	    fetches, late, drops, clips);
	return 0;
}
