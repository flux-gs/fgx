/*
 * phys.c -- the card's world of solid things.  See phys.h.
 * SPDX-License-Identifier: MIT
 */
#include <setjmp.h>
#include <string.h>

#include "../chipmunk/config.h"
#include "chipmunk/chipmunk.h"
#include "chipmunk/chipmunk_unsafe.h"
#include "cardmcu.h"
#include "phys.h"

/* ---- the store ---- */

/*
 * Pieces of 16 bytes and up: to 512 every 16, and then each a power of 2 or half as
 * much again.  A piece that is let go is for the next of its size.  A new world
 * empties it all.
 */
#define FINE    32                      /* sizes to 512 */
#define PIECES  (FINE + 24)
#define HEAD    8                       /* before a piece, which size it is */

static union {
        uint8_t b[PHYS_STORE];
        uint64_t align;
} store;
static size_t store_n, store_most;
static void *spare[PIECES];
static jmp_buf out_of_it;
static int lent;                         /* the store is somebody else's: phys_lend() */
static unsigned uses;

static size_t
piece_size(int k)
{
        return k < FINE ? (size_t)(k + 1) * 16 : ((size_t)(k % 2 == 0 ? 768 : 1024) << (k - FINE) / 2);
}

static int
piece(size_t n)
{
        int k;

        if (n <= FINE * 16)
                return n == 0 ? 0 : (int)((n - 1) / 16);
        for (k = FINE; k < PIECES && piece_size(k) < n; k++)
                ;
        return k;
}

void
phys_die(void)
{
        longjmp(out_of_it, 1);
}

void *
phys_calloc(size_t n, size_t each)
{
        size_t size;
        uint8_t *p;
        int k = piece(n * each);

        if (k >= PIECES)
                phys_die();
        size = piece_size(k);
        if (spare[k] != NULL) {
                p = (uint8_t *)spare[k];
                memcpy(&spare[k], p, sizeof spare[k]);
        } else {
                if (sizeof store.b - store_n < size + HEAD)
                        phys_die();
                p = store.b + store_n + HEAD;
                store_n += size + HEAD;
                if (store_n > store_most)
                        store_most = store_n;
                p[-HEAD] = (uint8_t)k;
        }
        memset(p, 0, size);
        return p;
}

void
phys_free(void *p)
{
        if (p == NULL)
                return;
        memcpy(p, &spare[((uint8_t *)p)[-HEAD]], sizeof spare[0]);
        spare[((uint8_t *)p)[-HEAD]] = p;
}

void *
phys_realloc(void *p, size_t n)
{
        size_t was;
        void *q;

        if (p == NULL)
                return phys_calloc(1, n);
        if (piece(n) == ((uint8_t *)p)[-HEAD])
                return p;
        was = piece_size(((uint8_t *)p)[-HEAD]);
        q = phys_calloc(1, n);
        memcpy(q, p, was < n ? was : n);
        phys_free(p);
        return q;
}

size_t
phys_used(void)
{
        return store_most;
}

/* ---- the world ---- */

static cpSpace *space;                  /* NULL: none, or it broke */
static cpBody *body[PHYS_BODIES];
static uint8_t told[PHYS_BODIES];
static cpConstraint *joint[PHYS_JOINTS];
static uint16_t breaks[PHYS_JOINTS];    /* 1/16 of what it bears, or 0 */
static int bodies, joints, tolds;
static int last;                        /* the step that was done last, or -1 */
static int added;                       /* and the PHADD */
static uint8_t said[CARDMCU_MAXPAYLOAD];
static size_t said_n;                   /* 0: nothing has been told yet */
static uint8_t given[CARDMCU_MAXPAYLOAD];       /* the last answer */
static size_t given_n;
static uint8_t later[1024];             /* a step to be worked out */
static size_t later_n;

static struct hit {
        float how;
        cpVect at;
        uint8_t a, b;
} hit[PHYS_HITS];

static int
s16(const uint8_t *p)
{
        return (int16_t)(p[0] | p[1] << 8);
}

static void
put16(uint8_t *p, float v)
{
        long n = lroundf(v);

        n = n > 32767 ? 32767 : n < -32768 ? -32768 : n;
        p[0] = (uint8_t)n;
        p[1] = (uint8_t)(n >> 8);
}

#define TURN    (2 * CP_PI / 256)
#define DOT(p)  (s16(p) / (cpFloat)16)

/* What of this frame's blows was the hardest, a few. */
static void
struck(cpArbiter *arb, cpSpace *s, cpDataPointer data)
{
        cpFloat how;
        int k, n;

        (void)s;
        (void)data;
        if (!cpArbiterIsFirstContact(arb))
                return;
        how = cpvlength(cpArbiterTotalImpulse(arb));
        for (k = PHYS_HITS; k > 0 && hit[k - 1].how < how; k--)
                ;
        if (k == PHYS_HITS)
                return;
        for (n = PHYS_HITS - 1; n > k; n--)
                hit[n] = hit[n - 1];
        hit[k].how = how;
        hit[k].at = cpArbiterGetPointA(arb, 0);
        CP_ARBITER_GET_BODIES(arb, a, b);
        hit[k].a = (uint8_t)(uintptr_t)cpBodyGetUserData(a);
        hit[k].b = (uint8_t)(uintptr_t)cpBodyGetUserData(b);
}

/* gravity across and down (2 each, 1/1024 dot a frame a frame), rounds of the
 * solver, how much of its speed a thing keeps in a frame (1/65536 less one, 2),
 * after how many frames at rest it sleeps, or 0 */
static int
fresh(const uint8_t *p, size_t n)
{
        cpCollisionHandler *h;

        if (n != 8 || p[4] == 0)
                return CARDMCU_EARGS;
        if (lent)
                return CARDMCU_EFAIL;
        space = NULL;
        store_n = 0;
        memset(spare, 0, sizeof spare);
        bodies = joints = tolds = 0;
        last = added = -1;
        said_n = later_n = 0;
        memset(hit, 0, sizeof hit);
        space = cpSpaceNew();
        cpSpaceSetGravity(space, cpv(s16(p) / 1024.0f, s16(p + 2) / 1024.0f));
        cpSpaceSetIterations(space, p[4]);
        cpSpaceSetDamping(space, ((p[5] | p[6] << 8) + 1) / 65536.0f);
        cpSpaceSetSleepTimeThreshold(space, p[7] ? p[7] : INFINITY);
        cpSpaceSetIdleSpeedThreshold(space, 0.06f);
        cpSpaceSetCollisionSlop(space, 0.2f);
        cpSpaceSetCollisionBias(space, 0.85f);  /* of an overlap, in a frame */
        cpSpaceSetCollisionPersistence(space, 3);
        h = cpSpaceAddDefaultCollisionHandler(space);
        h->postSolveFunc = struck;
        return CARDMCU_OK;
}

/*
 * A body: flags, group, mass (2, 1/16), bounce and friction (1/64), x and y (2
 * each, 1/16 dot), angle (1/256 turn), how many corners, and its shape.  Returns the bytes that it
 * took, or 0.
 */
static size_t
solid(const uint8_t *p, size_t n)
{
        cpVect v[8];
        cpFloat mass, moment;
        cpShape *s;
        cpBody *b;
        size_t len;
        int k, kind = p[0], count = 0;

        if (n < 13 || bodies == PHYS_BODIES)
                return 0;
        len = kind == PH_BOX ? 17 : kind == PH_BALL ? 15 : 13 + 2 * (size_t)p[12];
        mass = (p[3] | p[4] << 8) / 16.0f;
        if (n < len || mass <= 0)
                return 0;
        if (kind == PH_POLY) {
                count = p[12];
                if (count < 3 || count > 8)
                        return 0;
                for (k = 0; k < count; k++)
                        v[k] = cpv((int8_t)p[13 + 2 * k], (int8_t)p[14 + 2 * k]);
                moment = cpMomentForPoly(mass, count, v, cpvzero, 0);
        } else if (DOT(p + 13) <= 0 || (kind == PH_BOX && DOT(p + 15) <= 0))
                return 0;
        else
                moment = kind == PH_BOX ? cpMomentForBox(mass, DOT(p + 13), DOT(p + 15)) :
                    cpMomentForCircle(mass, 0, DOT(p + 13), cpvzero);
        if (!(moment > 0) || p[1] & PHF_UPRIGHT)
                moment = INFINITY;
        b = p[1] & PHF_MOVED ? cpBodyNewKinematic() : cpBodyNew(mass, moment);
        cpBodySetPosition(b, cpv(DOT(p + 7), DOT(p + 9)));
        cpBodySetAngle(b, (int8_t)p[11] * TURN);
        cpBodySetUserData(b, (cpDataPointer)(uintptr_t)(bodies + 1));
        cpSpaceAddBody(space, b);
        s = kind == PH_BOX ? cpBoxShapeNew(b, DOT(p + 13), DOT(p + 15), 0) :
            kind == PH_BALL ? cpCircleShapeNew(b, DOT(p + 13), cpvzero) :
            cpPolyShapeNewRaw(b, count, v, 0);
        cpShapeSetElasticity(s, p[5] / 64.0f);
        cpShapeSetFriction(s, p[6] / 64.0f);
        cpShapeSetFilter(s, cpShapeFilterNew(p[2], CP_ALL_CATEGORIES, CP_ALL_CATEGORIES));
        cpSpaceAddShape(space, s);
        told[bodies] = p[1] & PHF_TOLD;
        tolds += told[bodies];
        body[bodies++] = b;
        return len;
}

/* The ground: group, bounce, friction, half its width, and its two ends (2 each,
 * dots). */
static size_t
line(const uint8_t *p, size_t n)
{
        cpShape *s;

        if (n < 13)
                return 0;
        s = cpSegmentShapeNew(cpSpaceGetStaticBody(space), cpv(s16(p + 5), s16(p + 7)),
            cpv(s16(p + 9), s16(p + 11)), p[4]);
        cpShapeSetElasticity(s, p[2] / 64.0f);
        cpShapeSetFriction(s, p[3] / 64.0f);
        cpShapeSetFilter(s, cpShapeFilterNew(p[1], CP_ALL_CATEGORIES, CP_ALL_CATEGORIES));
        cpSpaceAddShape(space, s);
        return 13;
}

/* A joint: its two bodies ($FF the ground), what it bears (2, 1/16, 0 anything), a
 * place on each (1 and 1, dots from its middle; of the ground 2 and 2, a place in
 * the world, so all of them are 2), and two numbers (2 each, 1/256). */
static size_t
tie(const uint8_t *p, size_t n)
{
        cpConstraint *c;
        cpBody *a, *b;
        cpVect at, bt;
        cpFloat x, y;

        if (n < 17 || joints == PHYS_JOINTS || (p[1] != 0xff && p[1] >= bodies) ||
            (p[2] != 0xff && p[2] >= bodies) || p[1] == p[2])
                return 0;
        a = p[1] == 0xff ? cpSpaceGetStaticBody(space) : body[p[1]];
        b = p[2] == 0xff ? cpSpaceGetStaticBody(space) : body[p[2]];
        at = cpv(s16(p + 5), s16(p + 7));
        bt = cpv(s16(p + 9), s16(p + 11));
        x = s16(p + 13) / 256.0f;
        y = s16(p + 15) / 256.0f;
        switch (p[0]) {
        case PH_PIVOT: c = cpPivotJointNew2(a, b, at, bt); break;
        case PH_PIN: c = cpPinJointNew(a, b, at, bt); break;
        case PH_ROPE:                   /* at most so long, dots */
                c = cpSlideJointNew(a, b, at, bt, 0, s16(p + 13));
                break;
        case PH_SPRING:                 /* its length is how far they are now */
                c = cpDampedSpringNew(a, b, at, bt, cpvdist(cpBodyLocalToWorld(a, at),
                    cpBodyLocalToWorld(b, bt)), x, y);
                break;
        case PH_GROOVE:                 /* bt in a groove of a, from at down x */
                c = cpGrooveJointNew(a, b, at, cpvadd(at, cpv(0, s16(p + 13))), bt);
                break;
        case PH_MOTOR:                  /* turns a frame, and its force */
                c = cpSimpleMotorNew(a, b, x * TURN);
                cpConstraintSetMaxForce(c, y * 256);
                break;
        case PH_LIMIT: c = cpRotaryLimitJointNew(a, b, x * TURN, y * TURN); break;
        case PH_STIFF:
                c = cpDampedRotarySpringNew(a, b, cpBodyGetAngle(a) - cpBodyGetAngle(b),
                    x * 256, y * 256);
                break;
        default:
                return 0;
        }
        cpConstraintSetCollideBodies(c, cpFalse);
        cpConstraintSetErrorBias(c, 0.85f);
        cpSpaceAddConstraint(space, c);
        breaks[joints] = (uint16_t)(p[3] | p[4] << 8);
        joint[joints++] = c;
        return 17;
}

/* This request's number, and then things.  One whose number is the last one's has
 * been done. */
static int
add(const uint8_t *p, size_t n, uint8_t *out, size_t *len)
{
        size_t k;

        if (n < 1)
                return CARDMCU_EARGS;
        if (p[0] == added)
                n = 1;
        added = *p++;
        n--;
        while (n > 0) {
                k = p[0] >= PH_PIVOT ? tie(p, n) : p[0] == PH_LINE ? line(p, n) :
                    p[0] >= PH_BOX && p[0] <= PH_POLY ? solid(p, n) : 0;
                if (k == 0)
                        return CARDMCU_EARGS;
                p += k;
                n -= k;
        }
        out[0] = (uint8_t)bodies;
        out[1] = (uint8_t)joints;
        *len = 2;
        return CARDMCU_OK;
}

static void
cut(int n)
{
        if (joint[n] == NULL)
                return;
        cpBodyActivate(cpConstraintGetBodyA(joint[n]));
        cpBodyActivate(cpConstraintGetBodyB(joint[n]));
        cpSpaceRemoveConstraint(space, joint[n]);
        cpConstraintFree(joint[n]);
        joint[n] = NULL;
}

/* A command: what, which body or joint, and two numbers (2 each).  Is it one? */
static int
sound(const uint8_t *p)
{
        if (p[0] == PHC_CUT)
                return p[1] < joints;
        if (p[0] == PHC_MOTOR)
                return p[1] < joints && (joint[p[1]] == NULL || cpConstraintIsSimpleMotor(joint[p[1]]));
        return (p[0] == PHC_SPEED || p[0] == PHC_PUSH || p[0] == PHC_PLACE || p[0] == PHC_SPIN) && p[1] < bodies;
}

static void
command(const uint8_t *p)
{
        cpVect v = cpv(s16(p + 2), s16(p + 4));
        cpConstraint *c;

        switch (p[0]) {
        case PHC_CUT: cut(p[1]); break;
        case PHC_MOTOR:
                if ((c = joint[p[1]]) == NULL)
                        break;
                cpBodyActivate(cpConstraintGetBodyA(c));
                cpBodyActivate(cpConstraintGetBodyB(c));
                cpSimpleMotorSetRate(c, v.x / 256 * TURN);
                cpConstraintSetMaxForce(c, v.y);
                break;
        case PHC_SPEED: cpBodySetVelocity(body[p[1]], cpvmult(v, 1 / 256.0f)); break;
        case PHC_PUSH: cpBodyApplyImpulseAtLocalPoint(body[p[1]], cpvmult(v, 1 / 16.0f), cpvzero); break;
        case PHC_PLACE:
                cpBodySetPosition(body[p[1]], cpvmult(v, 1 / 16.0f));
                cpSpaceReindexShapesForBody(space, body[p[1]]);
                break;
        case PHC_SPIN: cpBodySetAngularVelocity(body[p[1]], v.x / 256 * TURN); break;
        }
}

/* Commands are done, and then so many frames in so many parts each. */
static void
move(const uint8_t *p, size_t n, int parts, int frames)
{
        int i, j;

        for (; n >= 6; p += 6, n -= 6)
                command(p);
        for (i = 0; i < PHYS_HITS; i++)
                hit[i].how = 0;
        for (i = 0; i < parts * frames; i++) {
                cpSpaceStep(space, 1.0f / parts);
                for (j = 0; j < joints; j++)
                        if (breaks[j] && joint[j] != NULL &&
                            cpConstraintGetImpulse(joint[j]) * parts * 16 > breaks[j]) {
                                cut(j);
                                breaks[j] = 0xffff;     /* to be told */
                        }
        }
}

/* How things are now, as an answer but for its number. */
static void
tell(void)
{
        cpVect v;
        uint8_t *q = said + 1, *count;
        int i, j;

        *q++ = (uint8_t)tolds;
        count = q + 5 * tolds;
        for (i = 0; i < bodies; i++) {
                if (!told[i])
                        continue;
                v = cpBodyGetPosition(body[i]);
                put16(q, v.x * 16);
                put16(q + 2, v.y * 16);
                q[4] = (uint8_t)(int)lroundf(fmodf(cpBodyGetAngle(body[i]), 2 * CP_PI) / TURN);
                q += 5;
        }
        *q++ = 0;
        for (i = 0; i < PHYS_HITS && hit[i].how > 0; i++, (*count)++) {
                put16(q, hit[i].how * 16);
                put16(q + 2, hit[i].at.x);
                put16(q + 4, hit[i].at.y);
                q[6] = hit[i].a;
                q[7] = hit[i].b;
                q += 8;
        }
        count = q;
        *q++ = 0;
        for (j = 0; j < joints; j++)
                if (joint[j] == NULL && breaks[j] == 0xffff) {
                        breaks[j] = 0;
                        *q++ = (uint8_t)j;
                        (*count)++;
                }
        said_n = (size_t)(q - said);
}

void
phys_work(void)
{
        size_t n = later_n;

        later_n = 0;
        if (n == 0 || space == NULL)
                return;
        if (setjmp(out_of_it) != 0) {
                space = NULL;
                return;
        }
        move(later + 2, n - 2, later[1] & 15, (later[1] >> 4 & 7) + 1);
        tell();
}

/*
 * The step's number; in how many parts a frame is worked out, how many frames less
 * one (bits 6:4), and whether the answer is wanted first (7); and commands of 6
 * bytes.  The answer: the number, how many bodies are told of, for each x and y (2
 * each, 1/16 dot) and its angle; how many blows, for each how hard (2, 1/16), where
 * (2 and 2, dots) and the two bodies (from 1; 0 the ground); how many joints broke,
 * and which.  With bit 7 it is how things were before this step, which is then
 * worked out while whoever asked is busy with that: phys_work().  A step whose number
 * is the last one's has been done: its answer is given again.
 */
static int
step(const uint8_t *p, size_t n, uint8_t *out, size_t max, size_t *len)
{
        size_t k;
        int parts, frames;

        if (n < 2 || (n - 2) % 6 != 0 || n > sizeof later)
                return CARDMCU_EARGS;
        parts = p[1] & 15;
        frames = (p[1] >> 4 & 7) + 1;
        if (parts == 0 || parts > 8)
                return CARDMCU_EARGS;
        if (p[0] != last) {
                for (k = 2; k < n; k += 6)
                        if (!sound(p + k))
                                return CARDMCU_EARGS;
                if (p[1] & 0x80) {
                        if (said_n == 0)
                                tell();
                        memcpy(later, p, n);
                        later_n = n;
                } else {
                        move(p + 2, n - 2, parts, frames);
                        tell();
                }
                said[0] = p[0];
                memcpy(given, said, said_n);
                given_n = said_n;
                last = p[0];
        }
        if (given_n > max)
                return CARDMCU_EFAIL;
        memcpy(out, given, given_n);
        *len = given_n;
        return CARDMCU_OK;
}

int
phys_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len)
{
        uses++;
        phys_work();                            /* if there is any still */
        if (setjmp(out_of_it) != 0) {           /* no room, or it is not a world */
                space = NULL;
                return CARDMCU_EFAIL;
        }
        if (op == CARDMCU_PHNEW)
                return fresh(p, n);
        if (space == NULL)
                return CARDMCU_ESLOT;
        if (op == CARDMCU_PHADD)
                return max < 2 ? CARDMCU_EFAIL : add(p, n, out, len);
        if (op == CARDMCU_PHSTEP)
                return step(p, n, out, max, len);
        return CARDMCU_EOP;
}

uint8_t *
phys_lend(size_t *n, int anyway)
{
        if (lent || (space != NULL && !anyway))
                return NULL;
        space = NULL;
        lent = 1;
        *n = sizeof store.b;
        return store.b;
}

void
phys_back(void)
{
        lent = 0;
}

unsigned
phys_uses(void)
{
        return uses;
}
