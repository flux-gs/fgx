/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: FGX-original
 *   ntpplay - NinjaTracker+ (.ntp) MOD player.  C framework (this file) +
 *   companion asm engine (ntpplay_stubs.s).  The tracker engine runs at
 *   sound-IRQ time and stays asm; the load path + control flow live here in C.
 *   See docs/history/plans/2026-07-12-fgx-ntpplay-c-framework.md.  H3 final
 *   rung - retires the last hand-asm userland tool.
 *
 *   ABI: every variable the engine touches is a non-static C global (seg1);
 *   the engine reads/writes them by bare name, DBR-relative, via seg1_layout.s
 *   (DBR = data bank when C calls a companion entry, and the IRQ handler sets
 *   DBR = data bank from the seg0 saved-bank cell).  The DOC / Memory-Manager
 *   bit-banging is a handful of exported asm helpers (companion .s for
 *   the engine, not inline __asm) that pass values through these same globals.
 *
 * Format (all multi-byte fields little-endian; re/shellplay/PHASE_A_NOTES sec.1):
 *   magic "nfc!" (4)  version (1)  counts tracks,instr,pat,order,namelen (5)
 *   name <namelen>    tracks 3B x<tracks> (b0=stereo chan, b2=base osc)
 *   instrs 15B prefix x<instr> + <prefix[14]> name bytes; order <order> bytes;
 *   patterns <tracks>*256 B each; then sample data.
 *
 * INCREMENT 2 (this file's current state): C load path proven end to end -
 *   parse -> resident MM pattern block -> stream pool -> DOC upload, via the
 *   asm helpers.  The play control loop + engine arrive in increment 3.
 */
#include <stdio.h>
#include <signal.h>
#include <string.h>
#include <sgtty.h>
#include <unistd.h>
#include <sys/ioctl.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/dir.h>
#include <stdlib.h>
#include <ctype.h>
#include "ntpplay_tables.h"

#define MAX_INS		64	/* ProTracker's 31, some split into head and loop */
#define MAX_TRACKS	16	/* two of the DOC's 32 oscillators a track */
#define INS_STREAM	8	/* in ins_type: streamed from memory */
#define NUM_OSC		32	/* DOC oscillator count */
#define UPBUF_SZ	4096	/* disk-read + DOC/pool drain block */
#define INSPECT_INS	3	/* -i: instrument# to audition solo (1-based) */
#define INSPECT_NOTE	37	/* -i: note index */

/* ---- file / parse scratch ---- */
long filepos;			/* 24-bit running file position (manual, mirrors addpos) */
long sampoff;			/* file offset of the sample-data tail */
int  patstep;			/* bytes per pattern = ntracks*256 */
int  patcount;			/* geometry loop counter */
unsigned char magicbuf[5];
unsigned char verbuf[2];
unsigned char cntbuf[6];
int  namelen;
unsigned char namebuf[257];
int  ntracks;
int  ninstr;
int  npat;
int  norder;
unsigned char trkbuf[4];
unsigned char insbuf[16];
int  skiplen;
unsigned char skipbuf[256];

/* ---- per-instrument arrays (indexed by instrument#, word stride) ---- */
int ins_type[MAX_INS];
int ins_len_lo[MAX_INS];
int ins_len_hi[MAX_INS];
int ins_vol[MAX_INS];
int ins_finetune[MAX_INS];
int ins_docptr[MAX_INS];
int ins_docsize[MAX_INS];
int ins_pooloff_lo[MAX_INS];	/* stream-pool byte offset (streamed instruments) */
int ins_pooloff_hi[MAX_INS];
int ins_rep_len_lo[MAX_INS];	/* loop length (bytes 7-9) */
int ins_rep_len_hi[MAX_INS];
int ins_rep_ptr_lo[MAX_INS];	/* loop start (bytes 4-6) */
int ins_rep_ptr_hi[MAX_INS];

/* ---- song structure ---- */
unsigned char orderbuf[256];
int  order0;
long patbase;			/* file offset of pattern region */
long patoff;			/* per-pattern file offset scratch */
long mm_handle;			/* resident-block MM handle (offset+bank) */
int  old_vec[2];		/* saved $E1002C vector (IRQ teardown) */
unsigned char osc_job_tbl[NUM_OSC];	/* per-osc IRQ job (JOB_*) */
int  irq_osc;			/* osc# of the IRQ being dispatched */
unsigned char in_tick;		/* do_one_tick is running, in the interrupt */
unsigned char tick_due;		/* ticks that came meanwhile */
unsigned char irq_first;	/* the interrupt value the ROM passed on */
unsigned char irq_second;	/* and one it may have taken with it */
int  irq_ticks;			/* engine ticks since the song started */

/* ---- per-streamed-voice state (word stride, indexed by track) ---- */
int strm_ptr_lo[MAX_TRACKS];
int strm_ptr_hi[MAX_TRACKS];
int strm_end_lo[MAX_TRACKS];
int strm_end_hi[MAX_TRACKS];
int strm_replen_lo[MAX_TRACKS];
int strm_replen_hi[MAX_TRACKS];
int strm_looped[MAX_TRACKS];
int strm_base_pg[MAX_TRACKS];
int strm_pg_off[MAX_TRACKS];
int strm_drain[MAX_TRACKS];	/* buffer halves left to play after the last refill */
unsigned char osc_strm_trk[NUM_OSC];	/* stream osc# -> owning track (for the IRQ) */
int strm_active;
int strm_dst_pg;
int strm_cnt;

/* ---- resident pattern block + stream pool (24-bit MM pointers) ---- */
long res_base;			/* resident block base */
long res_dst;			/* per-pattern copy dest */
int  res_ok;			/* 1 = patterns resident; 0 = disk */
int  ld_pat;			/* resident-load pattern counter */
long mm_size;			/* pattern-region size = npat*patstep */
long pool_handle;
long pool_base;
long pool_wr;			/* running pool write pointer */
long pool_size;
int  pool_ok;
int  ppidx;
unsigned char pattbuf[MAX_TRACKS * 256];	/* one pattern (ntracks*256) */
int track_osc[MAX_TRACKS];
int track_chan[MAX_TRACKS];

/* ---- current-note scratch (engine) ---- */
int cur_finetune, cur_ins, cur_type, cur_docptr, cur_docsize;
int cur_vol, cur_modvol, cur_osc, cur_chan, voc, wv_scaled;
int curfreq, nf_tmp;		/* note->freq scratch */
int row, patptr, rowstep, trkidx2, noteidx, insnum;
int last_ins[MAX_TRACKS];

/* ---- per-track effect / lifecycle state (engine) ---- */
int curr_vol[MAX_TRACKS];
int vol_delta[MAX_TRACKS];
int note_cut[MAX_TRACKS];
int note_delay[MAX_TRACKS];
int old_nosc;			/* trk_nosc of the note being replaced */
int trk_nosc[MAX_TRACKS];
int curr_eff[MAX_TRACKS];
int curr_val[MAX_TRACKS];
int curr_ptr[MAX_TRACKS];
int slide_delta[MAX_TRACKS];
int slide_target[MAX_TRACKS];
int arp_phase[MAX_TRACKS];
int arp_ptr1[MAX_TRACKS];
int arp_ptr2[MAX_TRACKS];
int arp_ptr3[MAX_TRACKS];
int vibrato_voff[MAX_TRACKS];
int vibrato_rate[MAX_TRACKS];
int vibrato_pos[MAX_TRACKS];

/* ---- upload / playback control ---- */
int vis_note[MAX_TRACKS];	/* the engine -> the screen: a note started */
int vis_ins[MAX_TRACKS];	/*   and its instrument */
int trigcnt;
int upidx;
int up_dotcnt;
int up_write;			/* upload: nonzero doc_ptr = write to DOC RAM */
int songpos;
int cur_pat;
int master_vol = -1;		/* 0-15; -1: not read yet */
long rem24;			/* upload bytes-remaining (24-bit) */
int chunk;
int fillcnt;
unsigned char upbuf[UPBUF_SZ];
long tbuf;
int tstart;

/* ---- flags + diag counters (the engine writes; C prints) ---- */
int g_check, g_trace, g_done, g_abort, g_inspect, g_autoquit;
int g_esc_state;	/* vt100 arrow CSI decode: 0 idle, 1 saw ESC, 2 saw ESC[ */
int d_cut, d_setv, d_vz, d_vsl, d_ndl;
int speed = 6;			/* ticks per row (dynamic from $0F) */
int ttick, effval_tmp, se_sub, se_n;
int pend_jump, pend_jump_param, start_row, sb_tmp;
int d_spd, d_pj, d_br;
int nf_ptr, wf_freq;
int d_su, d_sd, d_porta, d_arp, d_vib, d_c5, d_c6;

/* ---- companion-asm entry points (ntpplay_stubs.s) ---- */
/* load helpers: pass inputs/outputs through the globals above */
void eng_doc_bringup(void);	/* halt oscs, zero vols, drain, enable 31 */
int  eng_res_alloc(void);	/* mm_size -> res_base/mm_handle; 1 ok / 0 fail */
void eng_res_free(void);	/* SYS_MM_FREE(mm_handle) */
void eng_pat_to_res(void);	/* pattbuf[patstep] -> [res_dst] (cross-bank) */
int  eng_pool_alloc(void);	/* pool_size -> pool_base/pool_handle; 1 ok / 0 fail */
void eng_doc_addr(void);	/* select DOC RAM autoinc at page = up_write */
void eng_doc_write_chunk(void);	/* upbuf[0..chunk-1] -> DOC RAM (autoinc) */
void eng_pool_write_chunk(void);/* upbuf[0..chunk-1] -> [pool_wr]; pool_wr += chunk */
void eng_pool_free(void);	/* SYS_MM_FREE(pool_handle) */
void eng_doc_halt(void);	/* halt all oscs + zero vols (foreground teardown) */

/* engine entries (ntpplay_stubs.s): the tracker engine, DBR = data bank */
int  eng_load_pattern(void);	/* load pattern at songpos; 1 ok / 0 song-end */
void eng_do_one_tick(void);	/* advance the engine one tick (foreground path) */
void eng_irq_install(void);	/* arm osc-31 timer + $E1002C handler (engine-in-IRQ) */
void eng_irq_uninstall(void);	/* halt oscs + restore the vector */
int  pk_key;			/* the key eng_poll_keyboard acts on; -1 = none */
void eng_poll_keyboard(void);	/* q/ESC -> g_abort; arrows -> master_vol */
void eng_wait_tick(void);	/* foreground pacing (no-op under -c) */
int  eng_wait_irq(void);	/* WAI + yield; returns the engine tick count */
void eng_inspect_run(void);	/* -i audition mode (currently a no-op) */

static FILE *fp;
static int g_quit;		/* no more songs */

#define MAX_SONGS	400
static char *songs[MAX_SONGS];
static int nsongs;
static int ui_use;		/* the screen is wanted */

/* read n bytes into b; advance the manual filepos; 1 = full read, 0 = short. */
static int rd(unsigned char *b, int n)
{
	if (fread(b, 1, n, fp) != n)
		return 0;
	filepos = filepos + n;
	return 1;
}

/* 24-bit sample length of instrument k (hi<<16 | lo), as a long.  Built byte by
 * byte: `int & 0xFFFF` OR'd into a long sign-extends for lengths >= 0x8000 (a
 * >32 KB sample), so mask each byte and shift a non-negative long instead. */
static long ins_len(int k)
{
	long v;
	v = ins_len_hi[k] & 0xFF;			/* byte 2 (bits 16-23) */
	v = (v << 8) | ((ins_len_lo[k] >> 8) & 0xFF);	/* byte 1 */
	v = (v << 8) | (ins_len_lo[k] & 0xFF);		/* byte 0 */
	return v;
}

/*
 * ins_pad - bytes from the end of instrument k's sample to the next 256.  A
 * refill always copies 256, so the pool holds silence there, and a one-shot
 * does not run on into the next instrument.
 */
static int ins_pad(int k)
{
	return (0 - ins_len_lo[k]) & 0xFF;
}

/* print the effect-dispatch diagnostics (the -c oracle output). */
static void print_diag(void)
{
	printf("ntpplay: diag cut=%04X setv=%04X vz=%04X vsl=%04X ndl=%04X\n",
	       d_cut, d_setv, d_vz, d_vsl, d_ndl);
	printf(" spd=%04X pj=%04X br=%04X\n", d_spd, d_pj, d_br);
	printf(" su=%04X sd=%04X po=%04X arp=%04X vib=%04X c5=%04X c6=%04X\n",
	       d_su, d_sd, d_porta, d_arp, d_vib, d_c5, d_c6);
}

/* SIGINT, SIGHUP and SIGTERM end the song through the usual teardown, as q does:
 * the kernel does not free the Memory Manager blocks when their owner dies. */
static void onquit(int sig)
{
	g_abort = g_quit = 1;
}

#include "ntpplay_ui.h"

/*
 * The keys come from the standard input, a character at a time and without
 * echo, so they work on any terminal.  Only while the player is its terminal's
 * foreground job: a job put in the background leaves the keys and the modes to
 * the shell, and takes them up again when it comes back.
 */
static struct sgttyb tty_was;	/* the modes to put back */
static int tty_ours;		/* they are set */
static int g_stop;		/* ^Z */
static int g_skip;		/* the next (1) or the last (-1) song */
static int g_pause;

int getpgrp();

static int foreground(void)
{
	int pgrp;

	return ioctl(0, TIOCGPGRP, &pgrp) == 0 && pgrp == getpgrp(0);
}

static void tty_take(void)
{
	struct sgttyb tb;

	if (tty_ours || gtty(0, &tty_was) < 0)
		return;
	tb = tty_was;
	tb.sg_flags |= CBREAK;
	tb.sg_flags &= ~ECHO;
	stty(0, &tb);
	tty_ours = 1;
}

static void tty_give(void)
{
	if (tty_ours && foreground())
		stty(0, &tty_was);
	tty_ours = 0;
}

static int getkey(void)
{
	char c;
	long n;

	if (!foreground()) {
		tty_ours = 0;
		return -1;
	}
	tty_take();
	n = 0;
	if (ioctl(0, FIONREAD, &n) == 0 && n > 0 && read(0, &c, 1) == 1)
		return c & 0x7F;
	return -1;
}

/* n and p end the song, for another; q and Esc the program.  1: it was one. */
static int skip_key(int k)
{
	if (k == 'n' || k == 'N')
		g_skip = 1;
	else if (k == 'p' || k == 'P')
		g_skip = -1;
	else
		return 0;
	g_abort = 1;
	return 1;
}

static void poll_keys(void)
{
	pk_key = getkey();
	if (g_esc_state == 0) {
		if (pk_key == ' ') {
			g_pause = !g_pause;
			pk_key = -1;
		} else if (skip_key(pk_key))
			return;
	}
	eng_poll_keyboard();
}

/*
 * The time played, and where in the song that is: place in the order list and
 * row.  From the engine's own ticks, 50 a second: oscillator 31 at 894886 Hz /
 * 34 (32 oscillators and the DOC's two idle slots) * 249 / 131072.
 */
static void show_time(void)
{
	static int last = -1;
	int sec;

	sec = (int)((irq_ticks & 0xFFFFL) / 50L);
	if (ui_on || sec == last || songpos >= norder || !tty_ours || !isatty(1))
		return;
	last = sec;
	printf("\r%d:%02d  position %d/%d row %d  ", sec / 60, sec % 60,
	    songpos + 1, norder, row);
	fflush(stdout);
}

/* ^Z: the song stops with the player, and goes on with it. */
static void onstop(int sig)
{
	g_stop = 1;
}

static void suspend(void)
{
	int shown;

	g_stop = 0;
	shown = ui_on;
	ui_close();
	tty_give();
	signal(SIGTSTP, SIG_DFL);
	kill(getpid(), SIGTSTP);
	signal(SIGTSTP, onstop);	/* here again: continued */
	if (shown && foreground())
		ui_open();
}

static void stop_song(void)
{
	eng_irq_uninstall();
	suspend();
	if (ui_on)
		ui_draw();
	eng_irq_install();
}

/* Space: silence, until space again or the end. */
static void pause_song(void)
{
	eng_irq_uninstall();
	if (ui_on) {
		ui_header("PAUSED");
		ui_flush();
	}
	while (g_pause && !g_abort) {
		poll_keys();
		if (g_stop) {
			stop_song();
			eng_irq_uninstall();
			if (ui_on)
				ui_header("PAUSED");
		}
		if (ui_on) {
			ui_status();
			ui_flush();
		}
		eng_wait_irq();
	}
	g_pause = 0;
	if (ui_on)
		ui_header("playing");
	eng_irq_install();
}

/* The last song's state: every one starts as the first did. */
static void reset_song(void)
{
	int t;

	for (t = 0; t < MAX_TRACKS; t++) {
		last_ins[t] = curr_vol[t] = vol_delta[t] = note_cut[t] = 0;
		note_delay[t] = trk_nosc[t] = curr_eff[t] = curr_val[t] = 0;
		curr_ptr[t] = slide_delta[t] = slide_target[t] = 0;
		arp_phase[t] = arp_ptr1[t] = arp_ptr2[t] = arp_ptr3[t] = 0;
		vibrato_voff[t] = vibrato_rate[t] = vibrato_pos[t] = 0;
		vis_note[t] = 0;
	}
	g_abort = g_done = g_pause = g_skip = g_esc_state = 0;
	irq_ticks = ttick = songpos = trigcnt = 0;
	pend_jump = pend_jump_param = start_row = 0;
	speed = 6;
	res_ok = pool_ok = 0;
}

static char *why;		/* a song could not be played */
static int bad;

static void say(char *m)
{
	if (!ui_on)
		printf("%s", m);
}

static int fail(char *path, char *m)
{
	int i;

	why = m;
	if (ui_on) {
		ui_header(m);
		ui_flush();
		if (nsongs > 1)			/* time to read it */
			for (i = 0; i < 90 && !g_quit; i++)
				eng_wait_irq();
	} else if (nsongs > 1)
		printf("ntpplay: %s: %s\n", path, m);
	return 1;
}

/* The keys that do something while a song loads. */
static void load_key(void)
{
	int k;

	k = getkey();
	if (!skip_key(k) && (k == 'q' || k == 'Q'))
		g_abort = 1;
}

static int play(char *path)
{
	int i, k, t, streamed;
	long pool_off, inslen;

	reset_song();
	ui_file = path;
	if (ui_on)
		ui_loading();
	fp = fopen(path, "r");
	if (fp == NULL) {
		return fail(path, "cannot open it");
	}
	filepos = 0;

	/* ---- header ---- */
	if (!rd(magicbuf, 4))
		goto shorterr;
	if (magicbuf[0] != 'n' || magicbuf[1] != 'f' ||
	    magicbuf[2] != 'c' || magicbuf[3] != '!') {
		fclose(fp);
		return fail(path, "not an NTP song");
	}
	if (!rd(verbuf, 1) || !rd(cntbuf, 5))
		goto shorterr;
	ntracks = cntbuf[0];
	ninstr  = cntbuf[1];
	npat    = cntbuf[2];
	norder  = cntbuf[3];
	namelen = cntbuf[4];
	/* Versions 0 and 1 of the format have shorter records.  A song that does
	 * not fit the tables is refused; an instrument past them is silent. */
	if (verbuf[0] != 2 || ntracks < 1 || ntracks > MAX_TRACKS || norder < 1) {
		fclose(fp);
		return fail(path, verbuf[0] != 2 ? "an old version of the format" :
		    "too many tracks");
	}
	if (!rd(namebuf, namelen))
		goto shorterr;
	namebuf[namelen] = 0;
	ui_size = ui_strm = 0;

	/* ---- track table: ntracks * 3 bytes ---- */
	for (t = 0; t < ntracks; t++) {
		if (!rd(trkbuf, 3))
			goto shorterr;
		if (t < MAX_TRACKS) {
			track_osc[t]  = trkbuf[2] & 0x1F;		/* base oscillator */
			strm_base_pg[t] = trkbuf[1];			/* its stream buffer, 2 pages */
			track_chan[t] = (trkbuf[0] & 0x07) << 4;	/* channel -> ctl bits 4-6 */
		}
	}

	/* ---- instrument records: ninstr * (15 + name) ---- */
	for (k = 0; k < ninstr; k++) {
		if (!rd(insbuf, 15))
			goto shorterr;
		if (k < MAX_INS) {
			ins_type[k]       = insbuf[0];
			ins_len_lo[k]     = insbuf[1] | (insbuf[2] << 8);
			ins_len_hi[k]     = insbuf[3];
			ins_rep_ptr_lo[k] = insbuf[4] | (insbuf[5] << 8);
			ins_rep_ptr_hi[k] = insbuf[6];
			ins_rep_len_lo[k] = insbuf[7] | (insbuf[8] << 8);
			ins_rep_len_hi[k] = insbuf[9];
			ins_vol[k]        = insbuf[10];
			ins_finetune[k]   = insbuf[11];
			ins_docptr[k]     = insbuf[12];
			ins_docsize[k]    = insbuf[13];
		}
		skiplen = insbuf[14];
		if (skiplen && !rd(skipbuf, skiplen))
			goto shorterr;
		if (k < MAX_INS) {
			memset(ui_names + k * 23, 0, 23);
			memcpy(ui_names + k * 23, skipbuf, skiplen < 22 ? skiplen : 22);
			if (skiplen == 0)
				sprintf(ui_names + k * 23, "sound %d", k + 1);
			ui_size += ins_len(k);
			if (ins_type[k] & INS_STREAM)
				ui_strm += ins_len(k);
		}
	}

	/* ---- order table ---- */
	if (!rd(orderbuf, norder))
		goto shorterr;
	order0 = orderbuf[0];

	/* ---- geometry ---- */
	patstep = ntracks * 256;
	patbase = filepos;				/* pattern region begins here */
	mm_size = (long)npat * patstep;
	sampoff = patbase + mm_size;			/* sample data follows all patterns */
	say("ntpplay: parsed\n");

	/* ==== resident pattern block: load every pattern into MM RAM so the IRQ
	 * engine reads patterns with no disk.  On any failure res_ok stays 0. ==== */
	res_ok = 0;
	if (npat > 0 && eng_res_alloc()) {
		res_ok = 1;
		for (ld_pat = 0; ld_pat < npat; ld_pat++) {
			patoff = patbase + (long)ld_pat * patstep;
			if (fseek(fp, patoff, SEEK_SET) != 0 ||
			    fread(pattbuf, 1, patstep, fp) != patstep) {
				eng_res_free();
				res_ok = 0;
				break;
			}
			res_dst = res_base + (long)ld_pat * patstep;
			eng_pat_to_res();
		}
		if (res_ok)
			say("ntpplay: resident\n");
	} else if (npat > 0) {
		say("ntpplay: mm ALLOC fail\n");
	}
	fseek(fp, sampoff, SEEK_SET);			/* rewind to the sample tail */

	if (g_check)
		goto loaded;				/* -c: no audio (skip DOC + upload) */

	/* ==== DOC bring-up ==== */
	eng_doc_bringup();

	/* ==== stream pool: make doc_ptr==0 instruments resident so the IRQ can
	 * refill the DOC from RAM.  size = sum of ins_len for streamed instrs. ==== */
	pool_ok = 0;
	pool_size = 0;
	for (k = 0; k < ninstr && k < MAX_INS; k++) {
		if (!(ins_type[k] & INS_STREAM))
			continue;			/* placed in DOC RAM */
		ins_pooloff_lo[k] = (int)(pool_size & 0xFFFF);
		ins_pooloff_hi[k] = (int)((pool_size >> 16) & 0xFF);
		pool_size = pool_size + ins_len(k) + ins_pad(k);
	}
	if (pool_size > 0 && eng_pool_alloc()) {
		pool_ok = 1;
		say("ntpplay: pool\n");
	} else if (pool_size > 0) {
		say("ntpplay: pool ALLOC fail\n");
	}

	/* ==== upload every instrument to its doc_ptr page (or the pool) ====
	 * pool_off is a running long byte-offset into the pool (streamed
	 * instruments, in file order — same order the sizing pass assigned).
	 * Computing pool_wr from a long accumulator avoids reconstructing it from
	 * the 16-bit ins_pooloff_lo, which sign-extends for offsets >= 0x8000
	 * (a multi-instrument pool >32 KB) and would produce a wild cross-bank
	 * write that corrupts the resident patterns. */
	pool_off = 0;
	for (upidx = 0; upidx < ninstr && upidx < MAX_INS; upidx++) {
		inslen = ins_len(upidx);
		rem24 = inslen;
		up_write = ins_docptr[upidx] & 0xFF;
		streamed = ins_type[upidx] & INS_STREAM;
		if (streamed) {
			if (pool_ok)
				pool_wr = pool_base + pool_off;
			pool_off = pool_off + inslen + ins_pad(upidx);
		} else {
			eng_doc_addr();			/* select DOC RAM autoinc at up_write */
		}
		while (rem24 > 0 && !g_abort) {
			load_key();
			chunk = (rem24 > UPBUF_SZ) ? UPBUF_SZ : (int)rem24;
			chunk = fread(upbuf, 1, chunk, fp);
			if (chunk == 0)
				break;			/* EOF/short -> stop this instrument */
			if (!streamed)
				eng_doc_write_chunk();
			else if (pool_ok)
				eng_pool_write_chunk();
			rem24 = rem24 - chunk;
		}
		if (streamed && pool_ok && rem24 == 0) {
			chunk = ins_pad(upidx);
			memset(upbuf, 0x80, chunk);
			if (chunk)
				eng_pool_write_chunk();
		}
	}
	say("uploaded\n");

loaded:
	say("ntpplay: play\n");
	if (ui_on && !g_abort)
		ui_draw();

	/* ---- song init ---- */
	rowstep = ntracks * 4;			/* bytes per row across all tracks */
	trigcnt = 0;
	pend_jump = 0;
	start_row = 0;
	for (t = 0; t < MAX_TRACKS; t++)
		last_ins[t] = 0;		/* persisted instrument (whole song) */
	for (t = 0; t < MAX_TRACKS; t++) {
		strm_pg_off[t] = 0;
	}
	for (i = 0; i < NUM_OSC; i++)
		osc_strm_trk[i] = 0;		/* stream osc -> track map */

	if (g_inspect) {
		eng_inspect_run();		/* -i audition (no-op for now) */
		goto songend;
	}

	songpos = 0;
	if (!eng_load_pattern())		/* initial pattern */
		goto songend;
	ttick = 0;
	g_done = 0;

	if (!g_check && res_ok) {
		/* engine-in-IRQ: the osc-31 timer handler drives do_one_tick ~50 Hz;
		 * the foreground just polls keys and sleeps between ticks. */
		eng_irq_install();
		while (!g_abort && !g_done) {
			poll_keys();
			if (ui_use && !ui_on && foreground()) {
				ui_open();	/* back from the background */
				ui_draw();
			}
			if (ui_on)
				ui_frame();
			else
				show_time();
			if (g_stop)
				stop_song();
			if (g_pause && !g_abort)
				pause_song();
			if (g_autoquit) {
				if (eng_wait_irq() >= 200)	/* -Q: self-abort ~4 s in */
					g_abort = 1;
			} else {
				eng_wait_irq();
			}
		}
		eng_irq_uninstall();		/* halts oscs + restores the vector */
	} else {
		/* foreground tick loop (-c headless / non-resident): do_one_tick here. */
		while (!g_abort) {
			if (g_check)
				pk_key = -1, eng_poll_keyboard();
			else
				poll_keys();
			if (g_abort)
				break;
			eng_do_one_tick();
			if (g_done)
				break;
			eng_wait_tick();	/* pace (no-op under -c) */
		}
		if (!g_check)
			eng_doc_halt();		/* teardown (no IRQ path did it) */
	}

songend:
	if (!ui_on) {
		if (tty_ours)
			printf("\n");
		print_diag();
		printf("ntpplay: trig %02X\n", trigcnt & 0xFF);
		printf("ntpplay: done\n");
	}
	fclose(fp);
	if (res_ok)
		eng_res_free();			/* MM blocks are userID-owned, not auto-freed */
	if (pool_ok)
		eng_pool_free();
	return 0;

shorterr:
	fclose(fp);
	return fail(path, "the file is cut short");
}

/* ---- the jukebox: what is on the command line, and what is in a folder ---- */

static int is_ntp(char *n)
{
	int l;

	l = strlen(n);
	return l > 4 && strcasecmp(n + l - 4, ".ntp") == 0;
}

static void add_song(char *dir, char *name)
{
	char *p;

	if (nsongs >= MAX_SONGS)
		return;
	p = malloc(strlen(dir) + strlen(name) + 2);
	if (p == NULL)
		return;
	strcpy(p, dir);
	if (*dir && dir[strlen(dir) - 1] != '/')
		strcat(p, "/");
	strcat(p, name);
	songs[nsongs++] = p;
}

/* A folder's songs, in order of name. */
static void add_folder(char *dir, DIR *d)
{
	struct direct *e;
	char *p;
	int first, i, j;

	first = nsongs;
	while ((e = readdir(d)) != NULL)
		if (is_ntp(e->d_name))
			add_song(dir, e->d_name);
	for (i = first + 1; i < nsongs; i++) {
		p = songs[i];
		for (j = i; j > first && strcmp(songs[j - 1], p) > 0; j--)
			songs[j] = songs[j - 1];
		songs[j] = p;
	}
}

/* Play the list from song i.  The last one that was played. */
static int jukebox(int i)
{
	static char path[256];
	int last;

	ui_songs = nsongs;
	last = i;
	while (i < nsongs && !g_quit) {
		last = i;
		ui_song = i + 1;
		if (strlen(song_dir ? song_dir : "") + strlen(songs[i]) > 250)
			break;
		path[0] = 0;
		if (song_dir) {
			strcpy(path, song_dir);
			strcat(path, "/");
		}
		strcat(path, songs[i]);
		if (play(path))
			bad = 1;
		else if (g_abort && g_skip == 0 && !g_autoquit)
			break;				/* q */
		if (g_skip < 0)
			i = i > 0 ? i - 1 : 0;
		else
			i++;
	}
	return last;
}

#include "ntpplay_sel.h"

int main(int argc, char **argv)
{
	struct winsize ws;
	struct stat sb;
	DIR *d;
	char *o;
	int i, plain, folders, files;

	signal(SIGINT, onquit);
	signal(SIGHUP, onquit);
	signal(SIGTERM, onquit);
	if (signal(SIGTSTP, SIG_IGN) != SIG_IGN)	/* a shell without job control */
		signal(SIGTSTP, onstop);		/*   has it ignored */

	plain = folders = files = 0;
	for (i = 1; i < argc; i++) {
		if (argv[i][0] == '-') {
			for (o = argv[i] + 1; *o; o++) {
				if (*o == 'c')
					g_check = 1;
				else if (*o == 't')
					g_trace = 1;
				else if (*o == 'i')
					g_inspect = 1;
				else if (*o == 'Q')
					g_autoquit = 1;
				else if (*o == 'p')
					plain = 1;
			}
		} else if (stat(argv[i], &sb) == 0 &&
		    (sb.st_mode & S_IFMT) == S_IFDIR) {
			folders++;
			strncpy(sel_dir, argv[i], sizeof(sel_dir) - 1);
			d = opendir(argv[i]);
			if (d != NULL) {
				add_folder(argv[i], d);
				closedir(d);
			}
		} else {
			files++;
			add_song("", argv[i]);
		}
	}
	ui_use = !g_check && !g_inspect && !plain && isatty(1) && foreground() &&
	    ioctl(1, TIOCGWINSZ, &ws) == 0 &&
	    (ws.ws_col == 0 || (ws.ws_col >= 80 && ws.ws_row >= 24));
	if (ui_use && folders == 1 && files == 0 && sel_read()) {
		ui_open();
		select_songs();		/* one folder, and nothing else */
	} else if (nsongs == 0) {
		printf("usage: ntpplay [-p] song.ntp ... | folder ...\n");
		return 1;
	} else {
		if (ui_use)
			ui_open();
		jukebox(0);
	}
	ui_close();
	tty_give();
	if (why && files == 1 && nsongs == 1)
		printf("ntpplay: %s: %s\n", songs[0], why);
	return bad;
}
