/*
 * test_mp3.c -- MP3 in pieces is the MP3 whole, a request can be sent again, and
 * nothing that is sent does harm.  With a file: its samples, 16 bits, on the output.
 * SPDX-License-Identifier: MIT
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "minimp3.h"
#include "cardmcu.h"
#include "mp3.h"

static uint8_t file[600000], q[2048], o[2048], keep[2048];
static int16_t whole[2700000];
static size_t size, l;
static int bad, hz;

static void
is(int right, const char *what)
{
        printf("%s %s\n", right ? "ok  " : "BAD ", what);
        bad += !right;
}

static int
fresh(int form)
{
        q[0] = (uint8_t)form;
        return mp3_request(CARDMCU_MPNEW, q, 1, o, 2044, &l);
}

/* All of the file through requests, as form has it; how many bytes came. */
static size_t
through(int form, uint8_t *to, int again)
{
        size_t at = 0, got = 0, room = MP3_IN, n, want;
        int num = 0, end = 0;

        if (fresh(form))
                return 0;
        do {
                n = 100 + rand() % 1400;
                n = n > room ? room : n;
                n = n > size - at ? size - at : n;
                want = rand() % 2037;
                q[0] = (uint8_t)num++;
                q[1] = at + n == size;
                q[2] = (uint8_t)want, q[3] = (uint8_t)(want >> 8);
                memcpy(q + 4, file + at, n);
                if (mp3_request(CARDMCU_MPMORE, q, n + 4, o, 2044, &l))
                        return 0;
                if (again) {
                        size_t was = l;

                        memcpy(keep, o, l);
                        if (rand() & 1)
                                mp3_work();
                        if (mp3_request(CARDMCU_MPMORE, q, n + 4, o, 2044, &l) ||
                            l != was || memcmp(o, keep, l))
                                return 0;
                }
                at += n;
                hz = o[2] | o[3] << 8;
                room = o[4] | o[5] << 8;
                memcpy(to + got, o + 8, l - 8);
                got += l - 8;
                end = at == size && l == 8 && want && !(o[6] | o[7]) ? end + 1 : 0;
                if (rand() & 1)
                        mp3_work();
        } while (end < 3);
        return got;
}

/* All of the file for HDMI, blocks being taken whenever there are some. */
static size_t
hdmi(int loud, uint8_t *to, int slow)
{
        size_t at = 0, got = 0, room = MP3_IN, n;
        int num = 0, k, idle = 0;

        q[0] = MPF_HDMI, q[1] = (uint8_t)loud;
        if (mp3_request(CARDMCU_MPNEW, q, 2, o, 2044, &l))
                return 0;
        while (idle < 50) {
                n = room < 1800 ? room : 1800;
                n = n > size - at ? size - at : n;
                q[0] = (uint8_t)num++, q[1] = at + n == size, q[2] = q[3] = 0;
                memcpy(q + 4, file + at, n);
                if (mp3_request(CARDMCU_MPMORE, q, n + 4, o, 2044, &l) || l != 8)
                        return 0;
                at += n;
                room = o[4] | o[5] << 8;
                for (k = rand() % 4; k--;)
                        mp3_work();
                for (k = rand() % slow, idle++; k-- && mp3_block(to + got); idle = 0)
                        got += MP3_BLOCK;
        }
        return at == size ? got : 0;
}

/* Held back, it begins with the store full and not before; and when it is told to. */
static int
held(int until)
{
        size_t room = MP3_IN, at = 0;
        int num = 0, k, early = 0;

        q[0] = MPF_HDMI, q[1] = 255;
        if (mp3_request(CARDMCU_MPNEW, q, 2, o, 2044, &l) || l != 2 ||
            (o[0] | o[1] << 8) != MP3_IN / 1024)
                return 0;
        do {
                early += room >= 4096 && mp3_begins();
                q[0] = (uint8_t)num++, q[1] = MPM_HOLD, q[2] = q[3] = 0;
                if (until && num == until)
                        q[1] = 0;
                memcpy(q + 4, file + at, 1800);
                if (mp3_request(CARDMCU_MPMORE, q, 1804, o, 2044, &l))
                        return 0;
                at += 1800;
                room = o[4] | o[5] << 8;
                for (k = 0; k < 9; k++)
                        mp3_work();
        } while (room >= 1800 && num != until);
        return !early && mp3_begins() && (until || at > MP3_IN - 4096);
}

int
main(int argc, char **argv)
{
        static uint8_t got[5400000], one[5400000];
        static mp3dec_t d;
        mp3dec_frame_info_t f;
        size_t at, n = 0, k, g;
        long i;
        int s, far;
        FILE *fp = fopen("../../src/userland/mp3play/moonmere.mp3", "rb");

        if (fp == NULL || (size = fread(file, 1, sizeof file, fp)) == 0)
                return 1;
        mp3dec_init(&d);
        for (at = 0; at < size; at += f.frame_bytes) {
                s = mp3dec_decode_frame(&d, file + at, (int)(size - at), whole + n, &f);
                if (f.frame_bytes == 0)
                        break;
                n += s * f.channels;
        }
        is(n > 2 * 44100 * 29 && f.hz == 44100, "the file is what it is thought to be");
        g = through(MPF_STEREO | MPF_16, got, 0);
        is(g == 2 * n && !memcmp(got, whole, g) && hz == 44100, "in pieces it is what it is whole");
        k = through(MPF_STEREO | MPF_16, one, 1);
        is(k == g && !memcmp(got, one, g), "each request twice");
        g = through(MPF_HALF, got, 0);
        for (far = 0, k = 0; k < g; k++) {
                s = (whole[4 * k] + whole[4 * k + 1] + whole[4 * k + 2] + whole[4 * k + 3]) / 4;
                s = s / 256 + 128 - got[k];
                far += s < -1 || s > 1;
        }
        is(g == n / 4 && far == 0 && hz == 22050, "both channels in one, 8 bits, half as many");
        g = hdmi(255, got, 30);
        for (k = 0; k < 2 * n && got[k] == ((uint8_t *)whole)[k]; k++)
                ;
        /* The first sample is a line from nothing: one is before it. */
        for (far = 0, k = 2; k < n; k++)
                far += abs((int16_t)(got[2 * k] | got[2 * k + 1] << 8) - whole[k - 2]) > 0;
        is(g >= 2 * n && g < 2 * n + 2 * MP3_BLOCK && far == 0, "for HDMI it is the same, a sample later");
        g = hdmi(127, got, 3);
        for (far = 0, k = 2; k < n; k++)
                far += abs((int16_t)(got[2 * k] | got[2 * k + 1] << 8) - whole[k - 2] / 2) > 1;
        is(g >= 2 * n && far == 0, "half as loud, and in a hurry");
        is(fresh(17) == CARDMCU_EARGS && fresh(0) == 0, "a form there is not");
        q[0] = 1, q[1] = 0, q[2] = 0xff, q[3] = 0xff;
        is(mp3_request(CARDMCU_MPMORE, q, 4, o, 2044, &l) == CARDMCU_EARGS, "more than an answer holds");
        for (s = 0, i = 0; i < 60000; i++) {
                k = rand() % 2040;
                if (rand() & 3)
                        memcpy(q, file + rand() % (size - 2048), 2048);
                for (at = rand() % 40; at--;)
                        q[rand() % 2048] = (uint8_t)rand();
                q[0] = (uint8_t)i, q[1] &= 1, q[3] &= 7;
                if (rand() % 500 == 0) {
                        o[0] = q[0], o[1] = q[1];
                        q[0] = rand() & 1 ? rand() & 15 : MPF_HDMI, q[1] = (uint8_t)rand();
                        mp3_request(CARDMCU_MPNEW, q, 1 + (q[0] == MPF_HDMI), keep, 2044, &l);
                        q[0] = o[0], q[1] = o[1];
                }
                s += mp3_request(CARDMCU_MPMORE, q, k, o, 2044, &l) == 0;
                mp3_work();
                mp3_block(keep);
        }
        is(held(0), "held back until it is full");
        is(held(20), "or until it is told");
        is(s > 1000, "60,000 pieces of anything");
        return bad != 0;
}
