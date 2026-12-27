// license:BSD-3-Clause
// copyright-holders:A2FPGA contributors
/*
 * The arithmetic of the card's living layer (hdl/video/living.sv) and of its
 * wires from the sound to the picture (hdl/video/sound_wires.sv), in C.
 * MAME's model of the card runs it, and living_tb.sv and sound_wires_tb.sv
 * hold the hardware to it, bit for bit.  docs/GS_EXTENSIONS.md says what it is
 * all for.
 */
#include <stdint.h>
#include <string.h>

#define LIVE_W	320
#define LIVE_H	180

struct living {
	uint8_t *cells;			/* LIVE_W by LIVE_H: hue is the material */
	uint8_t mat[128];		/* 8 bytes a material */
	uint8_t react[256];		/* [self][other]: what it becomes, how readily */
	uint8_t emit[128];		/* 8 bytes a source */
	int aim[16];			/* what the wires add to the sources' rates */
	uint8_t edge;			/* what is beyond the edges */
	uint64_t rnd;
};

static void
living_random(struct living *l)
{
	l->rnd ^= l->rnd << 13;
	l->rnd ^= l->rnd >> 7;
	l->rnd ^= l->rnd << 17;
}

/* A cell of material m, new: its shade is the least one and some of r. */
static uint8_t
living_born(const struct living *l, unsigned m, unsigned r)
{
	unsigned b = l->mat[m * 8 + 2], s = (b & 15) + (r & b >> 4);

	return m ? m << 4 | (s > 15 ? 15 : s) : 0;
}

/* One block, a b over c d.  in[]: 1 where the cell is on the grid. */
static void
living_block(const struct living *l, uint8_t v[4], const int in[4])
{
	const uint64_t r = l->rnd;
	int w[4], moves[4], slides[4], flows[4], go[4], none[4], k, p, q, solid;
	uint8_t t;

	for (k = 0; k < 4; k++) {
		const uint8_t *m = &l->mat[(v[k] >> 4) * 8];
		w[k] = m[0] & 15;
		moves[k] = m[0] >> 4 & 1;
		slides[k] = m[0] >> 5 & 1;
		flows[k] = m[0] >> 6 & 1;
		none[k] = v[k] >> 4 == 0;
		go[k] = (int)(r & 15) <= (m[1] & 15);
	}
	solid = l->mat[0] & 15;		/* what nothing weighs */
#define MOVER(x, f, g)	(none[x] ? f[g] : f[x])
#define SWAP(x, y)	(t = v[x], v[x] = v[y], v[y] = t)
	{
		int left = moves[0] && moves[2] && w[0] > w[2] && MOVER(0, go, 2);
		int right = moves[1] && moves[3] && w[1] > w[3] && MOVER(1, go, 3);
		int can_l = moves[0] && moves[2] && w[0] > w[2];
		int can_r = moves[1] && moves[3] && w[1] > w[3];
		int down = moves[0] && moves[3] && moves[1] && w[0] > w[3] &&
		    MOVER(0, slides, 3) && MOVER(0, go, 3);
		int up = moves[1] && moves[2] && moves[0] && w[1] > w[2] &&
		    MOVER(1, slides, 2) && MOVER(1, go, 2);
		int top = moves[0] && moves[1] && none[0] != none[1] &&
		    MOVER(0, flows, 1) && MOVER(0, go, 1) && MOVER(0, w, 1) > solid;
		int bottom = moves[2] && moves[3] && none[2] != none[3] &&
		    MOVER(2, flows, 3) && MOVER(2, go, 3) && MOVER(2, w, 3) < solid;

		if (can_l || can_r) {
			if (left)
				SWAP(0, 2);
			if (right)
				SWAP(1, 3);
		} else if (down)
			SWAP(0, 3);
		else if (up)
			SWAP(1, 2);
		else {
			if (top)
				SWAP(0, 1);
			if (bottom)
				SWAP(2, 3);
		}
	}
	/* two that touch */
	k = r >> 4 & 3;
	p = k == 1 ? 2 : k == 3 ? 1 : 0;
	q = k == 0 ? 1 : k == 2 ? 2 : 3;
	{
		uint8_t a = l->react[(v[p] >> 4) * 16 + (v[q] >> 4)];
		uint8_t b = l->react[(v[q] >> 4) * 16 + (v[p] >> 4)];
		unsigned ra = r >> 6 & 0x3FFF, rb = r >> 20 & 0x3FFF;

		if (in[p] && in[q]) {
			if ((a & 15) && !(ra & ((1 << (15 - (a & 15))) - 1)))
				v[p] = living_born(l, a >> 4, r >> 34 & 15);
			if ((b & 15) && !(rb & ((1 << (15 - (b & 15))) - 1)))
				v[q] = living_born(l, b >> 4, r >> 38 & 15);
		}
	}
	/* one grows older */
	k = r >> 42 & 3;
	{
		const uint8_t *m = &l->mat[(v[k] >> 4) * 8];

		if (in[k] && (r >> 44 & 255) < m[3])
			v[k] = v[k] & 15 ? v[k] - 1 : living_born(l, m[4] & 15, r >> 52 & 15);
	}
#undef MOVER
#undef SWAP
}

static void
living_sources(struct living *l, int y)
{
	int n, k, x;

	for (n = 0; n < 16; n++) {
		const uint8_t *e = &l->emit[n * 8];
		int left = e[0] | (e[1] & 1) << 8, right = left + e[3], rate = e[6] + l->aim[n];

		if (e[6] == 0 && l->aim[n] <= 0)
			continue;
		rate = rate < 0 ? 0 : rate > 255 ? 255 : rate;
		if (y < e[2] || y >= e[2] + e[4])
			continue;
		for (x = left & ~3; x < right && x < LIVE_W; x += 4) {
			for (k = 0; k < 4; k++) {
				uint8_t *c = &l->cells[y * LIVE_W + x + k];

				if (x + k >= left && x + k < right && (int)(l->rnd >> 8 * k & 255) < rate &&
				    ((e[7] & 1) || *c >> 4 == 0))
					*c = e[7] & 2 ? living_born(l, e[5] >> 4, l->rnd >> (32 + 4 * k) & 15) : e[5];
			}
			living_random(l);
		}
	}
}

/* A frame: four steps, each of blocks one off from the last one's, in the
 * order the hardware takes them: down the grid once, the steps in a row. */
static void
living_frame(struct living *l)
{
	int i, s, x, y, k;

	for (i = 0; i < LIVE_H / 2 + 2; i++) {
		if (i < LIVE_H / 2) {
			living_sources(l, 2 * i);
			living_sources(l, 2 * i + 1);
		}
		for (s = 0; s < 4; s++) {
			y = 2 * i - s;
			if (y < -1 || y >= LIVE_H)
				continue;
			for (x = -(s >> 1); x < LIVE_W; x += 2) {
				uint8_t v[4];
				uint8_t *at[4];
				int in[4];

				for (k = 0; k < 4; k++) {
					int cx = x + (k & 1), cy = y + (k >> 1);

					in[k] = cx >= 0 && cx < LIVE_W && cy >= 0 && cy < LIVE_H;
					at[k] = in[k] ? &l->cells[cy * LIVE_W + cx] : NULL;
					v[k] = in[k] ? *at[k] : l->edge;
				}
				living_block(l, v, in);
				for (k = 0; k < 4; k++)
					if (in[k])
						*at[k] = v[k];
				living_random(l);
			}
		}
	}
}

/* --- the wires ------------------------------------------------------------ */

struct wires {
	uint8_t table[256];		/* 8 bytes a wire */
	uint16_t level[32];		/* how loud each oscillator is, 1/256 */
	int held[32];			/* what each wire has, 1/16 */
	int aim[128];			/* what they come to, by what they move */
};

/* An oscillator has given out: 8 bits of sound times 8 of volume. */
static void
wires_sound(struct wires *w, int osc, int out)
{
	unsigned loud = (out < 0 ? -out : out) >> 7, l = w->level[osc];

	l -= l >> 10;
	if (l)
		l--;
	w->level[osc] = loud > 255 ? 0xFF00 : loud << 8 > l ? loud << 8 : l;
}

static void
wires_frame(struct wires *w, int on)
{
	int n, k;

	memset(w->aim, 0, sizeof w->aim);
	for (n = 0; n < 32; n++) {
		const uint8_t *e = &w->table[n * 8];
		const uint32_t mask = e[0] | e[1] << 8 | e[2] << 16 | (uint32_t)e[3] << 24;
		int peak = 0, v, h = w->held[n], fall = e[7] & 7, a = e[4] & 127;

		for (k = 0; k < 32; k++)
			if (mask >> k & 1 && w->level[k] >> 8 > peak)
				peak = w->level[k] >> 8;
		peak = peak > e[6] ? peak - e[6] : 0;
		v = (peak * (int8_t)e[5]) >> 6;
		if (!on)
			h = 0;
		else if (e[7] & 0x80)
			h = (int16_t)(h + v);
		else {
			h -= h >> fall;
			if (h > 0 && fall)
				h--;
			v *= 16;
			if (fall == 0 || (v >= 0 ? v >= h && h >= 0 : v <= h && h <= 0) || (v && (v > 0) != (h > 0)))
				h = v;
		}
		w->held[n] = h;
		w->aim[a] += h >> 4;
		w->aim[a] = w->aim[a] > 2047 ? 2047 : w->aim[a] < -2048 ? -2048 : w->aim[a];
	}
}
