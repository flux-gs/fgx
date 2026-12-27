/*
 * mp3.c -- MP3 made into samples: see mp3.h.  Decoding is minimp3's.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>
#define MINIMP3_IMPLEMENTATION
#define MINIMP3_NO_SIMD                 /* the same samples wherever it runs */
#define MINIMP3_ONLY_MP3
#include "minimp3.h"
#include "cardmcu.h"
#include "mp3.h"

#define MANY    4096                    /* enough to be sure of a frame's start */

static struct {
        mp3dec_t dec;
        uint8_t in[2 * MANY];           /* what is next, in one piece for the decoder: */
        size_t at, nin;                 /*   from at on there are nin of them */
        size_t from, held;              /* and in the store, a ring */
        uint8_t out[MP3_OUT];
        size_t nout;
        int16_t pcm[MINIMP3_MAX_SAMPLES_PER_FRAME];
        uint8_t kept[CARDMCU_MAXPAYLOAD];       /* the last answer */
        size_t nkept;
        int form, last, hold, hz, channels, begun;
        /* For HDMI, out is a ring: bytes in, and bytes out. */
        volatile uint32_t rin, rout;
        volatile int heard;
        int loud, was[2];
        uint32_t part;
} m;

#ifndef MP3_FAR
#define MP3_FAR(p)      (p)
#define MP3_FAR_SECTION
#endif
static uint8_t store_a[MP3_IN_A] MP3_FAR_SECTION, store_b[MP3_IN_B];

/* The store from byte i on, and in *n no more than there are in one piece. */
static uint8_t *
stored(size_t i, size_t *n)
{
        size_t most;
        uint8_t *p;

        i %= MP3_IN;
        most = i < MP3_IN_A ? MP3_IN_A - i : MP3_IN - i;
        p = i < MP3_IN_A ? MP3_FAR(store_a) + i : store_b + (i - MP3_IN_A);
        if (*n > most)
                *n = most;
        return p;
}

/* n more bytes, for which there is room. */
static void
keep(const uint8_t *p, size_t n)
{
        size_t k;
        uint8_t *to;

        for (; n > 0; n -= k, p += k, m.held += k) {
                k = n;
                to = stored(m.from + m.held, &k);
                memcpy(to, p, k);
        }
}

/* As many as there are to in, if it has too few to be sure of a frame. */
static void
fill(void)
{
        size_t k;
        const uint8_t *p;

        if (m.nin >= MANY || m.held == 0)
                return;
        memmove(m.in, m.in + m.at, m.nin);
        for (m.at = 0; m.held > 0 && m.nin < sizeof m.in; m.nin += k, m.held -= k) {
                k = sizeof m.in - m.nin;
                if (k > m.held)
                        k = m.held;
                p = stored(m.from, &k);
                memcpy(m.in + m.nin, p, k);
                m.from = (m.from + k) % MP3_IN;
        }
}

/* The k samples of each channel in pcm to the end of out, as form has them. */
static void
put(int k, int channels)
{
        int every = m.form & MPF_QUARTER ? 4 : m.form & MPF_HALF ? 2 : 1;
        int two = channels == 2 && m.form & MPF_STEREO;
        int i, j, c, v, of = every * (channels == 2 && !two ? 2 : 1);
        const int16_t *s = m.pcm;
        uint8_t *o = m.out + m.nout;

        for (i = 0; i + every <= k; i += every, s += every * channels)
                for (c = 0; c <= two; c++) {
                        /* A mean is all there is against what folds over. */
                        for (v = j = 0; j < of; j++)
                                v += two ? s[2 * j + c] : s[j];
                        v = (v + (of >> 1)) >> (of == 8 ? 3 : of == 4 ? 2 : of >> 1);
                        if (m.form & MPF_16) {
                                *o++ = (uint8_t)v;
                                *o++ = (uint8_t)(v >> 8);
                        } else {
                                v = ((v + 128) >> 8) + 128;
                                *o++ = (uint8_t)(v > 255 ? 255 : v);
                        }
                }
        m.nout = (size_t)(o - m.out);
        m.channels = two ? 2 : 1;
}

/* The same for HDMI: both channels, 16 bits, 44,100 a second whatever there is. */
static void
put44(int k, int channels, int hz)
{
        uint32_t step = (uint32_t)(((uint64_t)hz << 16) / 44100), at = m.rin;
        const int16_t *s = m.pcm;
        int c, now[2];
        int32_t v;

        for (; k > 0; k--, s += channels) {
                now[0] = s[0];
                now[1] = s[channels - 1];
                /* Between two samples, a straight line. */
                for (; m.part < 65536; m.part += step)
                        for (c = 0; c < 2; c++) {
                                v = m.was[c] + (int32_t)(((int64_t)(now[c] - m.was[c]) * m.part) >> 16);
                                v = (v * m.loud) >> 8;
                                m.out[at++ % MP3_OUT] = (uint8_t)v;
                                m.out[at++ % MP3_OUT] = (uint8_t)(v >> 8);
                        }
                m.part -= 65536;
                m.was[0] = now[0];
                m.was[1] = now[1];
        }
        m.rin = at;                     /* all of it is there now */
}

int
mp3_block(uint8_t *to)
{
        uint32_t there = m.rin - m.rout, k;

        if (!(m.form & MPF_HDMI) || there == 0 ||
            (there < MP3_BLOCK && !(m.last && m.nin + m.held == 0)))
                return 0;
        for (k = 0; k < MP3_BLOCK; k++)
                to[k] = k < there ? m.out[(m.rout + k) % MP3_OUT] : 0;
        m.rout += there < MP3_BLOCK ? there : MP3_BLOCK;
        return 1;
}

int
mp3_begins(void)
{
        if (m.hold && !m.last && MP3_IN - m.held >= MANY)
                return 0;
        return m.form & MPF_HDMI && m.heard != 2 && (m.rin - m.rout >= MP3_OUT / 2 ||
            (m.last && m.nin + m.held == 0 && m.rin != m.rout));
}

void
mp3_heard(int how)
{
        m.heard = how;
}

int
mp3_work(void)
{
        mp3dec_frame_info_t f;
        size_t gone;
        int k;

        if (!m.begun)
                return 0;
        fill();
        if (m.nin == 0 || (m.nin < MANY && !m.last))
                return 0;
        if (m.form & MPF_HDMI) {
                k = m.hz == 0 ? 0 : 4 * ((m.hz < 32000 ? 576 : 1152) * 44100 / m.hz + 2);
                if (m.rin - m.rout + k > MP3_OUT)
                        return 0;
        } else if (m.nout + sizeof m.pcm > sizeof m.out)
                return 0;
        k = mp3dec_decode_frame(&m.dec, m.in + m.at, (int)m.nin, m.pcm, &f);
        gone = (size_t)f.frame_bytes;
        if (gone == 0)                  /* no frame, and none to come in this */
                gone = m.last && m.held == 0 ? m.nin : 1;
        if (gone > m.nin)
                gone = m.nin;
        m.nin -= gone;
        m.at = m.nin > 0 ? m.at + gone : 0;
        if (k > 0 && m.form & MPF_HDMI) {
                m.hz = f.hz;
                put44(k, f.channels, f.hz);
        } else if (k > 0) {
                put(k, f.channels);
                m.hz = f.hz >> (m.form & MPF_QUARTER ? 2 : m.form & MPF_HALF ? 1 : 0);
        }
        return 1;
}

static void
two(uint8_t *p, size_t v)
{
        p[0] = (uint8_t)v;
        p[1] = (uint8_t)(v >> 8);
}

int
mp3_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len)
{
        size_t want;

        switch (op) {
        case CARDMCU_MPNEW:             /* form (1), with MPF_HDMI how loud (1) */
                if (!(n == 1 && p[0] < MPF_HDMI) && !(n == 2 && p[0] == MPF_HDMI))
                        return CARDMCU_EARGS;
                m.form = 0;             /* mp3_block() has nothing from here on */
                memset(&m, 0, sizeof m);
                m.loud = n == 2 ? p[1] + 1 : 0;
                mp3dec_init(&m.dec);
                m.form = p[0];
                m.begun = 1;
                if (m.form & MPF_HDMI && max >= 2) {
                        two(out, MP3_IN / 1024);
                        *len = 2;
                }
                return CARDMCU_OK;

        case CARDMCU_MPMORE:            /* number (1), MPM_* (1), want (2), MP3 */
                if (n < 4 || !m.begun)
                        return CARDMCU_EARGS;
                want = (size_t)(p[2] | p[3] << 8);
                if (p[1] > (MPM_LAST | MPM_HOLD) || want + 8 > max || max > sizeof m.kept ||
                    (want && m.form & MPF_HDMI))
                        return CARDMCU_EARGS;
                if (m.nkept == 0 || p[0] != m.kept[0]) {
                        if (n - 4 > MP3_IN - m.held)
                                return CARDMCU_EARGS;
                        keep(p + 4, n - 4);
                        m.last |= p[1] & MPM_LAST;
                        m.hold = p[1] & MPM_HOLD;
                        while (m.nout < want && mp3_work())
                                ;
                        if (want > m.nout)
                                want = m.nout;
                        m.kept[0] = p[0];
                        m.kept[1] = (uint8_t)(m.form & MPF_HDMI ? m.heard : m.channels);
                        two(m.kept + 2, (size_t)m.hz);
                        /* mp3play(1) has it in an int of 16 bits. */
                        two(m.kept + 4, MP3_IN - m.held > 32767 ? 32767 : MP3_IN - m.held);
                        memcpy(m.kept + 8, m.out, want);
                        m.nout -= want;
                        memmove(m.out, m.out + want, m.nout);
                        /* It is not over as long as there is some of the MP3. */
                        two(m.kept + 6, !(m.form & MPF_HDMI) ? m.nout :
                            m.rin != m.rout ? m.rin - m.rout : m.nin + m.held > 0);
                        m.nkept = want + 8;
                }
                if (m.nkept > max)
                        return CARDMCU_EFAIL;
                memcpy(out, m.kept, m.nkept);
                *len = m.nkept;
                return CARDMCU_OK;
        }
        return CARDMCU_EOP;
}
