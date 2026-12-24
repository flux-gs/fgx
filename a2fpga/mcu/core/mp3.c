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
        uint8_t in[MP3_IN];
        size_t nin;
        uint8_t out[MP3_OUT];
        size_t nout;
        int16_t pcm[MINIMP3_MAX_SAMPLES_PER_FRAME];
        uint8_t kept[CARDMCU_MAXPAYLOAD];       /* the last answer */
        size_t nkept;
        int form, last, hz, channels, begun;
} m;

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

int
mp3_work(void)
{
        mp3dec_frame_info_t f;
        size_t gone;
        int k;

        if (!m.begun || m.nin == 0 || (m.nin < MANY && !m.last) ||
            m.nout + sizeof m.pcm > sizeof m.out)
                return 0;
        k = mp3dec_decode_frame(&m.dec, m.in, (int)m.nin, m.pcm, &f);
        gone = (size_t)f.frame_bytes;
        if (gone == 0)                  /* no frame, and none to come in this */
                gone = m.last ? m.nin : 1;
        if (gone > m.nin)
                gone = m.nin;
        m.nin -= gone;
        memmove(m.in, m.in + gone, m.nin);
        if (k > 0) {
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
        case CARDMCU_MPNEW:             /* form (1) */
                if (n != 1 || p[0] > 15)
                        return CARDMCU_EARGS;
                memset(&m, 0, sizeof m);
                mp3dec_init(&m.dec);
                m.form = p[0];
                m.begun = 1;
                return CARDMCU_OK;

        case CARDMCU_MPMORE:            /* number (1), last (1), want (2), MP3 */
                if (n < 4 || !m.begun)
                        return CARDMCU_EARGS;
                want = (size_t)(p[2] | p[3] << 8);
                if (p[1] > 1 || want + 8 > max || max > sizeof m.kept)
                        return CARDMCU_EARGS;
                if (m.nkept == 0 || p[0] != m.kept[0]) {
                        if (n - 4 > sizeof m.in - m.nin)
                                return CARDMCU_EARGS;
                        memcpy(m.in + m.nin, p + 4, n - 4);
                        m.nin += n - 4;
                        m.last |= p[1];
                        while (m.nout < want && mp3_work())
                                ;
                        if (want > m.nout)
                                want = m.nout;
                        m.kept[0] = p[0];
                        m.kept[1] = (uint8_t)m.channels;
                        two(m.kept + 2, (size_t)m.hz);
                        two(m.kept + 4, sizeof m.in - m.nin);
                        memcpy(m.kept + 8, m.out, want);
                        m.nout -= want;
                        memmove(m.out, m.out + want, m.nout);
                        two(m.kept + 6, m.nout);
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
