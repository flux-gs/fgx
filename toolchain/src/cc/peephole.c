#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include "peephole.h"

#define PH_TOK 64

typedef struct {
    char *raw;              /* exact original line text (no newline) */
    char  label[PH_TOK];    /* leading label (col 0), verbatim, or "" */
    char  mnem[PH_TOK];     /* mnemonic, UPPERCASED for table lookup, or "" */
    char  operand[PH_TOK];  /* operand, verbatim, up to a ';' comment, or "" */
    int   dead;             /* 1 = drop this line from output */
} Line;

static char *
dup_range(const char *s, size_t n)
{
    char *p = malloc(n + 1);
    if (!p) return NULL;
    memcpy(p, s, n);
    p[n] = '\0';
    return p;
}

static void
copy_tok(char *dst, const char *s, size_t n, int upper)
{
    size_t i;
    if (n >= PH_TOK) n = PH_TOK - 1;
    for (i = 0; i < n; i++)
        dst[i] = upper ? (char)toupper((unsigned char)s[i]) : s[i];
    dst[i] = '\0';
}

static void
parse_fields(Line *L)
{
    const char *s = L->raw;
    const char *p;
    const char *q = s;

    L->label[0] = L->mnem[0] = L->operand[0] = '\0';

    /* blank, comment (';'), or Merlin star-comment ('*') line: no fields */
    while (*q == ' ' || *q == '\t') q++;
    if (*q == '\0' || *q == ';' || *q == '*') return;

    p = s;
    /* label present iff column 0 is not whitespace */
    if (*p != ' ' && *p != '\t') {
        const char *e = p;
        while (*e && *e != ' ' && *e != '\t') e++;
        copy_tok(L->label, p, (size_t)(e - p), 0);
        p = e;
    }
    while (*p == ' ' || *p == '\t') p++;
    if (*p == '\0' || *p == ';') return;

    {   /* mnemonic */
        const char *e = p;
        while (*e && *e != ' ' && *e != '\t') e++;
        copy_tok(L->mnem, p, (size_t)(e - p), 1);
        p = e;
    }
    while (*p == ' ' || *p == '\t') p++;
    if (*p == '\0' || *p == ';') return;

    {   /* operand: up to a comment or end-of-line, trailing ws trimmed */
        const char *e = p;
        while (*e && *e != ';') e++;
        while (e > p && (e[-1] == ' ' || e[-1] == '\t')) e--;
        copy_tok(L->operand, p, (size_t)(e - p), 0);
    }
}

static Line *
split_lines(const char *txt, size_t *out_n)
{
    size_t cap = 16, n = 0;
    Line  *lines = malloc(cap * sizeof *lines);
    const char *p = txt;

    if (!lines) { *out_n = 0; return NULL; }
    for (;;) {
        const char *nl = strchr(p, '\n');
        size_t len = nl ? (size_t)(nl - p) : strlen(p);
        Line *L;
        if (n == cap) {
            Line *tmp = realloc(lines, cap * 2 * sizeof *lines);
            if (!tmp) {
                size_t k;
                for (k = 0; k < n; k++) free(lines[k].raw);
                free(lines);
                *out_n = 0;
                return NULL;
            }
            cap *= 2;
            lines = tmp;
        }
        L = &lines[n++];
        L->raw  = dup_range(p, len);
        L->dead = 0;
        parse_fields(L);
        if (!nl) break;          /* last segment (after final '\n' or no '\n') */
        p = nl + 1;
        if (*p == '\0') break;    /* trailing '\n' -> no empty final line */
    }
    *out_n = n;
    return lines;
}

/* Join surviving (non-dead) lines' raw text with '\n'.  Preserves the
 * input's trailing-newline shape: a trailing '\n' in the source produced
 * no empty final Line, so we re-add one iff the source ended in '\n'. */
static char *
render(Line *lines, size_t n, int had_trailing_nl)
{
    size_t total = 1, i;
    char *out, *w;
    for (i = 0; i < n; i++)
        if (!lines[i].dead) total += strlen(lines[i].raw) + 1;
    out = malloc(total);
    if (!out) return NULL;
    w = out;
    for (i = 0; i < n; i++) {
        size_t len;
        if (lines[i].dead) continue;
        len = strlen(lines[i].raw);
        memcpy(w, lines[i].raw, len);
        w += len;
        *w++ = '\n';
    }
    if (w > out && !had_trailing_nl) w--;   /* drop the synthetic final '\n' */
    *w = '\0';
    return out;
}

static void
free_lines(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) free(lines[i].raw);
    free(lines);
}

/* Does this mnemonic write the N and Z flags as a result of its data value?
 * (loads, pulls, transfers, inc/dec, logic/arith, compares, BIT.) Stores,
 * pushes, and branches do NOT. */
static int
sets_nz(const char *m)
{
    static const char *t[] = {
        "LDA","LDX","LDY","PLA","PLX","PLY",
        "TAX","TAY","TXA","TYA","TSX","TXY","TYX",
        "INC","DEC","INX","INY","DEX","DEY","INA","DEA",
        "AND","ORA","EOR","ADC","SBC","ASL","LSR","ROL","ROR",
        "CMP","CPX","CPY","BIT",
        NULL
    };
    int i;
    for (i = 0; t[i]; i++) if (strcmp(m, t[i]) == 0) return 1;
    return 0;
}

/* A conditional branch that READS N or Z. */
static int
reads_nz(const char *m)
{
    return strcmp(m,"BEQ")==0 || strcmp(m,"BNE")==0 ||
           strcmp(m,"BMI")==0 || strcmp(m,"BPL")==0;
}

/* Any control transfer (branch/jump/call/return) - a conservative barrier
 * for the local liveness scan. */
static int
is_control(const char *m)
{
    return m[0] == 'B' /* all Bxx branches incl. BRA/BRL */
        || strcmp(m,"JMP")==0 || strcmp(m,"JML")==0
        || strcmp(m,"JSR")==0 || strcmp(m,"JSL")==0
        || strcmp(m,"RTS")==0 || strcmp(m,"RTL")==0 || strcmp(m,"RTI")==0;
}

/* A function/subroutine return - flags are dead afterward. */
static int
is_return(const char *m)
{
    return strcmp(m,"RTS")==0 || strcmp(m,"RTL")==0 || strcmp(m,"RTI")==0;
}

/* True if the N/Z flags set by line `idx` are provably dead: on the
 * fall-through path, some instruction overwrites N/Z (sets_nz) or we reach a
 * return, before any NZ-reading branch.  Conservative: a label, a control
 * transfer that is not a return, or end-of-buffer -> assume LIVE (0). */
static int
nz_dead_after(Line *lines, size_t n, size_t idx)
{
    size_t i;
    for (i = idx + 1; i < n; i++) {
        Line *L = &lines[i];
        if (L->raw[0] == '\0') continue;               /* blank */
        if (L->mnem[0] == '\0') {
            if (L->label[0] != '\0') return 0;          /* label = barrier */
            continue;                                   /* comment-only */
        }
        if (reads_nz(L->mnem))   return 0;              /* branch consumes NZ */
        if (is_return(L->mnem))  return 1;              /* flags dead at return */
        if (is_control(L->mnem)) return 0;              /* other transfer: barrier */
        if (sets_nz(L->mnem))    return 1;              /* NZ overwritten */
        /* flag-neutral instruction (STA/PHA/...) -> keep scanning */
    }
    return 0;                                            /* fell off end: live */
}

/* Index of the next line that carries a label, skipping blank/comment lines.
 * Returns -1 if the next non-blank line has no label. */
static long
next_labeled_line(Line *lines, size_t from, size_t n)
{
    size_t i;
    for (i = from; i < n; i++) {
        if (lines[i].raw[0] == '\0') continue;            /* blank */
        if (lines[i].mnem[0] == '\0' && lines[i].label[0] == '\0')
            continue;                                     /* comment-only */
        return (lines[i].label[0] != '\0') ? (long)i : -1;
    }
    return -1;
}

/* Index of the next non-dead line that is a real instruction (has a mnemonic
 * and no label that would make it a branch target), or -1.  A label on the
 * candidate line means it is reachable by a branch and must not be folded. */
static long
next_insn_no_label(Line *lines, size_t n, size_t from)
{
    size_t i;
    for (i = from; i < n; i++) {
        if (lines[i].dead) continue;
        if (lines[i].raw[0] == '\0') continue;           /* blank */
        if (lines[i].mnem[0] == '\0') {
            if (lines[i].label[0] != '\0') return -1;     /* label barrier */
            continue;                                     /* comment-only */
        }
        if (lines[i].label[0] != '\0') return -1;         /* labeled insn: barrier */
        return (long)i;
    }
    return -1;
}

/* --- Task 1.2: carry liveness for CLC;ADC #k / SEC;SBC #k folding --- */

/* Reads the carry as an INPUT (carry-only; V assumed dead — fcc emits no
 * BVC/BVS).  PHP snapshots P (incl. C); XCE swaps C<->E. */
static int
reads_carry(const char *m)
{
    return strcmp(m,"ADC")==0 || strcmp(m,"SBC")==0 ||
           strcmp(m,"ROL")==0 || strcmp(m,"ROR")==0 ||
           strcmp(m,"BCC")==0 || strcmp(m,"BCS")==0 ||
           strcmp(m,"PHP")==0 || strcmp(m,"XCE")==0;
}

/* Normalizes the carry (a stale carry is dead afterwards).  NOTE: REP/SEP are
 * deliberately NOT here — fcc only toggles M/X width (#$20/#$10/#$30), which
 * leaves carry untouched; treating them as carry-writers would wrongly fold a
 * CLC;ADC whose carry is read across a width toggle.  They fall through as
 * carry-neutral so the scan continues past them. */
static int
writes_carry(const char *m)
{
    return strcmp(m,"CLC")==0 || strcmp(m,"SEC")==0 ||
           strcmp(m,"CMP")==0 || strcmp(m,"CPX")==0 || strcmp(m,"CPY")==0 ||
           strcmp(m,"PLP")==0;
}

/* True if the carry set by line `idx` is provably dead on the fall-through path:
 * some op overwrites it (writes_carry) or we reach a return before any carry
 * read.  Conservative: a label, a non-return control transfer, or end-of-buffer
 * -> assume LIVE (0).  Skips lines an earlier pass marked dead, plus blanks and
 * comments.
 *
 * CARRY ONLY.  The CLC;ADC -> INC fold also drops the overflow flag V (ADC sets
 * V; INC does not), and this routine can return "dead" at a carry-writer that
 * leaves V untouched (CLC/SEC/CMP/CPX/CPY).  v_dead_after is the fold's second
 * gate: fcc's signed compares read V with BVC after an SBC. */
static int
carry_dead_after(Line *lines, size_t n, size_t idx)
{
    size_t i;
    for (i = idx + 1; i < n; i++) {
        Line *L = &lines[i];
        if (L->dead) continue;                          /* removed by a prior pass */
        if (L->raw[0] == '\0') continue;                /* blank */
        if (L->mnem[0] == '\0') {
            if (L->label[0] != '\0') return 0;          /* label = barrier */
            continue;                                   /* comment-only */
        }
        if (reads_carry(L->mnem))  return 0;            /* carry consumed: LIVE */
        if (is_return(L->mnem))    return 1;            /* carry dead at return */
        if (writes_carry(L->mnem)) return 1;            /* carry overwritten */
        if (is_control(L->mnem))   return 0;            /* other transfer: barrier */
        /* carry-neutral op (LDA/STA/REP/SEP/...) -> keep scanning */
    }
    return 0;                                            /* fell off end: live */
}

/* True if the overflow flag set by line `idx` is dead.  fcc reads V only with
 * BVC/BVS, and every one of those -- 4,238 in 424 files, measured 2026-10-23 --
 * takes V from an ADC, SBC or BIT earlier in its own block, so V is dead at a
 * block's end and a call; inside the block a V-writer kills it and a BVC/BVS
 * or a PHP keeps it. */
static int
v_dead_after(Line *lines, size_t n, size_t idx)
{
    size_t i;
    for (i = idx + 1; i < n; i++) {
        Line *L = &lines[i];
        const char *m = L->mnem;
        if (L->dead || L->raw[0] == '\0') continue;
        if (L->label[0] != '\0') return 1;
        if (m[0] == '\0') continue;
        if (strcmp(m,"BVC")==0 || strcmp(m,"BVS")==0 || strcmp(m,"PHP")==0) return 0;
        if (strcmp(m,"ADC")==0 || strcmp(m,"SBC")==0 || strcmp(m,"BIT")==0 ||
            strcmp(m,"CLV")==0 || strcmp(m,"PLP")==0) return 1;
        if (is_control(m)) return 1;
    }
    return 1;
}

/* Pattern: STA m ; LDA m (adjacent, same operand, LDA not a branch target)
 * -> the LDA reloads what A already holds; drop it when its NZ is dead. */
static void
pat_staload_forward(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j;
        if (lines[i].dead) continue;
        if (strcmp(lines[i].mnem, "STA") != 0) continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j < 0) continue;
        if (strcmp(lines[(size_t)j].mnem, "LDA") != 0) continue;
        if (strcmp(lines[(size_t)j].operand, lines[i].operand) != 0) continue;
        if (nz_dead_after(lines, n, (size_t)j))
            lines[(size_t)j].dead = 1;
    }
}

/* Pattern: `BRA/BRL target` where the immediately-following labeled line is
 * exactly `target` -> the branch is a no-op fall-through; delete it. */
static void
pat_bra_to_next(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j;
        if (lines[i].dead) continue;
        if (strcmp(lines[i].mnem, "BRA") != 0 &&
            strcmp(lines[i].mnem, "BRL") != 0) continue;
        j = next_labeled_line(lines, i + 1, n);
        if (j >= 0 && strcmp(lines[(size_t)j].label, lines[i].operand) == 0) {
            long k;
            lines[i].dead = 1;
            /* A far conditional (`B?? *+5' / `BRL L') skips this BRL by its
             * size: with the BRL gone, the skip would land 3 bytes past the
             * target, mid-instruction.  Both ways now reach L: drop it too. */
            for (k = (long)i - 1; k >= 0 && lines[(size_t)k].dead; k--)
                ;
            if (k >= 0 && lines[(size_t)k].label[0] == '\0' &&
                lines[(size_t)k].mnem[0] == 'B' &&
                strcmp(lines[(size_t)k].operand, "*+5") == 0)
                lines[(size_t)k].dead = 1;
        }
    }
}

/* Pattern: adjacent width directives with no instruction between.
 *   REP x ; REP x  -> drop 2nd    SEP x ; SEP x  -> drop 2nd
 *   SEP x ; REP x  -> drop both   REP x ; SEP x  -> drop both
 * "adjacent" = the next live instruction line, unlabeled, no op between. */
static void
pat_repsep_adjacent(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j;
        int a_rep, a_sep, b_rep, b_sep;
        if (lines[i].dead) continue;
        a_rep = strcmp(lines[i].mnem, "REP") == 0;
        a_sep = strcmp(lines[i].mnem, "SEP") == 0;
        if (!a_rep && !a_sep) continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j < 0) continue;
        b_rep = strcmp(lines[(size_t)j].mnem, "REP") == 0;
        b_sep = strcmp(lines[(size_t)j].mnem, "SEP") == 0;
        if (!b_rep && !b_sep) continue;
        if (strcmp(lines[i].operand, lines[(size_t)j].operand) != 0) continue;
        if ((a_rep && b_rep) || (a_sep && b_sep)) {
            lines[(size_t)j].dead = 1;          /* duplicate: drop 2nd (unlabeled) */
        } else if (lines[i].label[0] == '\0') {
            /* cancel (SEP<->REP): drop both.  Guard the FIRST line being unlabeled
             * so we never delete a branch-target label.  (NOTE: this adjacent cancel
             * does not re-prove net-zero via MX like pat_empty_width_roundtrip does;
             * it is sound only because fcc never emits an adjacent same-operand
             * SEP/REP from a non-default width -- it always interposes an MX, which
             * routes such wrappers to pat_empty_width_roundtrip instead.  This branch
             * is dead on the real corpus.) */
            lines[i].dead = 1;
            lines[(size_t)j].dead = 1;
        }
    }
}

/* Decode "#<decimal>" in 1..2 (the fcc-emitted small increments), else -1.
 * fcc emits decimal immediates (`ADC #1`); the #$/#%/#' guards are defensive. */
static int
small_imm(const char *op)
{
    int v = 0;
    const char *p = op;
    if (*p != '#') return -1;
    p++;
    if (*p == '$' || *p == '%' || *p == '\'') return -1;   /* hex/bin/char imm */
    if (*p < '0' || *p > '9') return -1;
    for (; *p >= '0' && *p <= '9'; p++) v = v * 10 + (*p - '0');
    if (*p != '\0') return -1;                              /* trailing junk */
    return (v >= 1 && v <= 2) ? v : -1;
}

/* Pattern: CLC ; ADC #k (k in 1..2, carry output dead) -> k× INC ;
 *          SEC ; SBC #k                                -> k× DEC.
 * INC/DEC here are the IMPLIED-accumulator forms (Merlin32 spelling — it does
 * not accept the INA/DEA mnemonics); they do NOT affect carry, so the fold is
 * valid only when the add/sub's carry is provably dead (carry_dead_after).  A
 * labelled CLC/SEC is a branch target and is never folded.  Drops the CLC/SEC
 * (a byte + a cycle); common on pointer and index increments in hot loops. */
/* Defined further down; pat_clcadc_to_ina follows paths with them when the
 * label table exists. */
static int dead_on_paths(Line *lines, size_t n, size_t from, int depth,
                         int (*eff)(const Line *));
static int carry_effect(const Line *L);
static int peep_have_labels(void);

static void
pat_clcadc_to_ina(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j;
        int k, is_add, is_sub;
        const char *mn;
        char buf[PH_TOK + 16];
        char *d1, *d2;
        if (lines[i].dead) continue;
        if (lines[i].label[0] != '\0') continue;        /* branch target — skip */
        is_add = strcmp(lines[i].mnem, "CLC") == 0;
        is_sub = strcmp(lines[i].mnem, "SEC") == 0;
        if (!is_add && !is_sub) continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j < 0) continue;
        if (is_add && strcmp(lines[(size_t)j].mnem, "ADC") != 0) continue;
        if (is_sub && strcmp(lines[(size_t)j].mnem, "SBC") != 0) continue;
        k = small_imm(lines[(size_t)j].operand);
        if (k < 0) continue;
        if (!carry_dead_after(lines, n, (size_t)j) &&
            !(peep_have_labels() && dead_on_paths(lines, n, (size_t)j + 1, 4, carry_effect)))
            continue;
        if (!v_dead_after(lines, n, (size_t)j)) continue;

        mn = is_add ? "INC" : "DEC";                    /* implied-A (Merlin32) */
        snprintf(buf, sizeof buf, "                %s", mn);
        /* Allocate everything before mutating, so an OOM leaves the pair
         * untouched (never a half-fold that adds the wrong amount). */
        d1 = dup_range(buf, strlen(buf));
        d2 = (k == 2) ? dup_range(buf, strlen(buf)) : NULL;
        if (!d1 || (k == 2 && !d2)) { free(d1); free(d2); continue; }

        free(lines[i].raw);                             /* CLC/SEC -> INC/DEC */
        lines[i].raw = d1;
        parse_fields(&lines[i]);
        if (k == 2) {                                   /* ADC/SBC #2 -> 2nd INC/DEC */
            free(lines[(size_t)j].raw);
            lines[(size_t)j].raw = d2;
            parse_fields(&lines[(size_t)j]);
        } else {                                        /* ADC/SBC #1 -> drop it */
            lines[(size_t)j].dead = 1;
        }
    }
}

/* Memory-reading mnemonics (operand value is read).  PEI pushes the WORD
 * at its DP operand — a read (P3-2.2: the FPR arg pushes `PEI _fcc_fprK/
 * +2`; missing it made pat_dead_store delete a live bank store between
 * two same-slot stores, which broke every string arg in jsh). */
static int reads_mem(const char *m)
{
    return strcmp(m,"LDA")==0||strcmp(m,"ADC")==0||strcmp(m,"SBC")==0||
           strcmp(m,"CMP")==0||strcmp(m,"CPX")==0||strcmp(m,"CPY")==0||
           strcmp(m,"ORA")==0||strcmp(m,"AND")==0||strcmp(m,"EOR")==0||
           strcmp(m,"BIT")==0||strcmp(m,"LDX")==0||strcmp(m,"LDY")==0||
           strcmp(m,"PEI")==0;
}
/* Read-modify-write mnemonics (read loc, then write it). */
static int is_rmw(const char *m)
{
    return strcmp(m,"INC")==0||strcmp(m,"DEC")==0||strcmp(m,"ASL")==0||
           strcmp(m,"LSR")==0||strcmp(m,"ROL")==0||strcmp(m,"ROR")==0||
           strcmp(m,"TRB")==0||strcmp(m,"TSB")==0;
}
/* A plain store target: a named DP/abs location, no index, no indirect. */
static int is_plain_loc(const char *op)
{
    return op[0] != '\0' && strchr(op,'[')==NULL &&
           strchr(op,'(')==NULL && strchr(op,',')==NULL;
}
/* True if line L READS location `loc`.  THE safety-critical core -- must be
 * complete (a missed read => a removed live store => a miscompile):
 *   (1) direct/indexed read by a memory-reading or RMW mnemonic: operand is
 *       loc, "loc,X", or "loc,Y";
 *   (2) INDIRECT through loc by ANY mnemonic (incl. STA [loc],Y): operand has a
 *       [base]/(base) and loc is base, "base+1", or "base+2" (the 24-bit [dp]
 *       reads all three bytes; the bank `_fcc_ptr+2` IS read by `[_fcc_ptr]`).
 *       The exact-suffix test avoids conflating a different scratch (`_fcc_ptr2`
 *       is NOT read by `[_fcc_ptr]`). */
static int reads_loc(const Line *L, const char *loc)
{
    const char *op = L->operand;
    size_t ll = strlen(loc);
    if (reads_mem(L->mnem) || is_rmw(L->mnem)) {
        if (strcmp(op, loc) == 0) return 1;
        if (strncmp(op, loc, ll) == 0 &&
            (strcmp(op+ll, ",X")==0 || strcmp(op+ll, ",Y")==0)) return 1;
    }
    {
        const char *lb = strchr(op, '[');
        const char *rb = lb ? strchr(lb, ']') : NULL;
        if (!lb) { lb = strchr(op, '('); rb = lb ? strchr(lb, ')') : NULL; }
        if (lb && rb && rb > lb + 1) {
            char base[PH_TOK];
            size_t bl = (size_t)(rb - lb - 1);
            if (bl < PH_TOK) {
                memcpy(base, lb+1, bl); base[bl] = '\0';
                if (strcmp(loc, base) == 0) return 1;
                {
                    size_t bbl = strlen(base);
                    unsigned bn, ln;
                    if (strncmp(loc, base, bbl) == 0 &&
                        (strcmp(loc+bbl,"+1")==0 || strcmp(loc+bbl,"+2")==0)) return 1;
                    /* An img pair holding a pointer is two word cells, so
                     * the bank byte `[_fcc_img{n}]' reads is the next
                     * cell's: _fcc_img{n+1} by name, not _fcc_img{n}+2. */
                    if (sscanf(base, "_fcc_img%u", &bn) == 1 &&
                        sscanf(loc, "_fcc_img%u", &ln) == 1 && ln == bn + 1) {
                        char nm[PH_TOK];
                        snprintf(nm, sizeof nm, "_fcc_img%u", ln);
                        if (strcmp(loc, nm) == 0) return 1;
                    }
                }
            }
        }
    }
    return 0;
}

/* --- option C: A-register liveness (deletion of dead loads) ------------------
 * Mnemonics that OVERWRITE A WITHOUT reading the prior A (so an unread prior A is
 * dead here): LDA/PLA/TXA/TYA/TSC/TDC. */
static int defines_a(const char *m)
{
    return strcmp(m,"LDA")==0||strcmp(m,"PLA")==0||strcmp(m,"TXA")==0||
           strcmp(m,"TYA")==0||strcmp(m,"TSC")==0||strcmp(m,"TDC")==0;
}

/* A line that PROVABLY neither reads nor writes A and is not a control/P-state/
 * WIDTH barrier -- safe to scan PAST while proving a prior A dead.  POSITIVE
 * allowlist: anything not listed (unknown mnemonic, macro, A-reader, branch,
 * PHP/PLP, MVN/MVP, DO/ELSE/FIN) is opaque -> the scan stops and KEEPS the load
 * (fail-safe). */
static int is_a_neutral(const Line *L)
{
    const char *m = L->mnem;
    /* REP (widen) + MX (assemble-time annotation) are neutral.  SEP is NOT: a
     * width NARROWING means a later defines_a redefine may execute at 8-bit = a
     * PARTIAL (low-byte) overwrite, leaving a prior 16-bit A's high byte LIVE, so
     * we must not scan past a narrowing while trusting a later full-overwrite (a
     * REP widening is safe -- a wider redefine fully covers a narrower value). */
    if (strcmp(m,"REP")==0||strcmp(m,"MX")==0) return 1;
    if (strcmp(m,"CLC")==0||strcmp(m,"SEC")==0||strcmp(m,"CLD")==0||
        strcmp(m,"SED")==0||strcmp(m,"CLV")==0||strcmp(m,"CLI")==0||
        strcmp(m,"SEI")==0) return 1;
    if (strcmp(m,"LDX")==0||strcmp(m,"LDY")==0||strcmp(m,"STX")==0||
        strcmp(m,"STY")==0||strcmp(m,"STZ")==0||strcmp(m,"INX")==0||
        strcmp(m,"INY")==0||strcmp(m,"DEX")==0||strcmp(m,"DEY")==0||
        strcmp(m,"CPX")==0||strcmp(m,"CPY")==0||strcmp(m,"PHX")==0||
        strcmp(m,"PHY")==0||strcmp(m,"PLX")==0||strcmp(m,"PLY")==0) return 1;
    if (strcmp(m,"NOP")==0) return 1;
    /* memory RMW (operand form) -- A-neutral.  TSB/TRB are EXCLUDED: even in their
     * memory form they READ A (M |= A / M &= ~A), so they are A-readers, not
     * neutral (kept in is_rmw for the dead-store read scan, which is correct). */
    if ((strcmp(m,"INC")==0||strcmp(m,"DEC")==0||strcmp(m,"ASL")==0||
         strcmp(m,"LSR")==0||strcmp(m,"ROL")==0||strcmp(m,"ROR")==0)
        && L->operand[0]!='\0')
        return 1;
    return 0;
}

/* True if the accumulator DEFINED by line `idx` is provably dead: scanning the
 * fall-through path, A is redefined (defines_a) before being read, with only
 * is_a_neutral lines between.  Any label, A-reader, barrier, or unknown line stops
 * the scan and keeps the load.  Mirrors nz_dead_after / carry_dead_after. */
static int
dead_a_after(Line *lines, size_t n, size_t idx)
{
    size_t j;
    for (j = idx + 1; j < n; j++) {
        Line *L = &lines[j];
        if (L->dead) continue;
        if (L->raw[0] == '\0') continue;             /* blank */
        if (L->mnem[0] == '\0') {
            if (L->label[0] != '\0') return 0;       /* label-only = barrier */
            continue;                                /* comment-only */
        }
        if (L->label[0] != '\0') return 0;           /* labeled insn = branch target */
        if (defines_a(L->mnem)) return 1;            /* A overwritten unread -> dead */
        if (is_a_neutral(L)) continue;               /* provably no A touch -> skip */
        return 0;                                    /* A-reader / barrier / unknown -> keep */
    }
    return 0;                                         /* fell off end: A may be live-out */
}

/* Index of the (unlabeled) MX directive immediately following `from` (skipping
 * blank/comment/dead), or -1 if the next real line isn't an MX or is a labeled MX
 * (a labeled MX is a branch target -> never delete it -> bail). */
static long
mx_after(Line *lines, size_t n, size_t from)
{
    size_t j;
    for (j = from + 1; j < n; j++) {
        if (lines[j].dead) continue;
        if (lines[j].raw[0] == '\0') continue;
        if (lines[j].mnem[0] == '\0') { if (lines[j].label[0]!='\0') return -1; continue; }
        return (strcmp(lines[j].mnem,"MX")==0 && lines[j].label[0]=='\0') ? (long)j : -1;
    }
    return -1;
}

/* Index of the prevailing MX directive in effect just before line `i` (the most
 * recent MX, scanning back, before any BB boundary), or -1 if none in this BB. */
static long
mx_before(Line *lines, size_t n, size_t i)
{
    long j;
    (void)n;
    for (j = (long)i - 1; j >= 0; j--) {
        Line *L = &lines[(size_t)j];
        if (L->dead) continue;
        if (L->raw[0] == '\0') continue;
        if (L->mnem[0] == '\0') { if (L->label[0]!='\0') return -1; continue; }
        if (strcmp(L->mnem,"MX")==0) return j;
        if (L->label[0] != '\0') return -1;          /* BB boundary */
        if (is_control(L->mnem)) return -1;          /* BB boundary */
    }
    return -1;
}

/* Pattern: empty width round-trip.  A `SEP #$k` .. `REP #$k` (or REP..SEP) pair
 * with NO real instruction between (only MX/dead/comment) assembled nothing in the
 * toggled width.  It is removable iff the prevailing MX BEFORE the block equals the
 * MX after it (the assembler's own width ground-truth) -> net-zero -> dropping the
 * SEP, the REP, and their MX annotations leaves both merlin32's MX model and the
 * runtime P-width unchanged.  (Same-operand SEP/REP is NOT sufficient: if the bit
 * was already set, the pair is a net change.)  The adjacent (no-MX-between) case is
 * handled separately by pat_repsep_adjacent; this catches the MX-separated wrapper
 * around a removed bank store (which pat_repsep_adjacent's adjacency test misses). */
static void
pat_empty_width_roundtrip(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j; size_t k; int a_sep, a_rep;
        if (lines[i].dead) continue;
        if (lines[i].label[0] != '\0') continue;
        a_sep = strcmp(lines[i].mnem,"SEP")==0;
        a_rep = strcmp(lines[i].mnem,"REP")==0;
        if (!a_sep && !a_rep) continue;
        j = -1;
        for (k = i + 1; k < n; k++) {
            Line *L = &lines[k];
            if (L->dead) continue;
            if (L->raw[0] == '\0') continue;
            if (L->mnem[0] == '\0') { if (L->label[0]!='\0') { j = -1; break; } continue; }
            if (strcmp(L->mnem,"MX")==0) {               /* skip width annotation */
                if (L->label[0]!='\0') { j = -1; break; }  /* labeled MX = barrier */
                continue;
            }
            j = (long)k; break;
        }
        if (j < 0) continue;
        {
            Line *J = &lines[(size_t)j];
            int b_sep = strcmp(J->mnem,"SEP")==0;
            int b_rep = strcmp(J->mnem,"REP")==0;
            long emx, xmx; size_t t;
            if (J->label[0] != '\0') continue;
            if (!((a_sep && b_rep) || (a_rep && b_sep))) continue;   /* must be opposite */
            emx = mx_before(lines, n, i);
            xmx = mx_after(lines, n, (size_t)j);
            if (emx < 0 || xmx < 0) continue;                        /* can't prove net-zero */
            if (strcmp(lines[(size_t)emx].operand, lines[(size_t)xmx].operand) != 0) continue;
            lines[i].dead = 1;
            J->dead = 1;
            /* EVERY MX strictly between the SEP and the REP (all unlabeled -- the
             * scan bailed on a labeled one), plus the exit MX after the REP.
             * Deleting ALL interior MX (not just the first) keeps the assembler's
             * width consistent even if more than one ever appears. */
            for (t = i + 1; t < (size_t)j; t++)
                if (!lines[t].dead && strcmp(lines[t].mnem,"MX")==0)
                    lines[t].dead = 1;
            lines[(size_t)xmx].dead = 1;                 /* MX annotating the removed REP */
        }
    }
}

/* Pattern: dead LDA.  An unlabeled `LDA <x>` whose loaded value is never read
 * before A is redefined -> drop it.  Runs AFTER pat_dead_store so the feeding
 * `LDA #k` left by a removed `STA _fcc_ptr+2` becomes dead here. */
static void
pat_dead_lda(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        if (lines[i].dead) continue;
        if (strcmp(lines[i].mnem, "LDA") != 0) continue;
        if (lines[i].label[0] != '\0') continue;     /* labeled = branch target */
        if (dead_a_after(lines, n, i)) lines[i].dead = 1;
    }
}

/* (option C pattern 3 "redundant value re-store" was implemented + measured here:
 * 0 corpus yield -- fcc emits no LDA loc/STA loc or same-value re-store the prior
 * passes don't already cover -- so it was DROPPED.  Design retained in the plan
 * doc 2026-06-29-fcc2-deadcode-size-peephole-plan.md if ever revisited.) */

/* Pattern: dead store.  `STA <plain loc>` whose value is overwritten by a later
 * `STA <same loc>` in the same basic block, with NO read of loc between, is dead.
 * Conservative barriers (keep the store): a labeled line (branch target), any
 * control transfer (is_control), FGX2_FARCALL (far call), PHP/PLP (P-state),
 * MVN/MVP (block move may touch loc), an `STA loc,X`/`loc,Y` (ambiguous overwrite
 * of base==loc), or ANY read of loc (reads_loc, incl. [loc]/[loc],Y indirect and
 * STA [loc],Y).
 * INVARIANT: each scratch loc is stored at a single consistent M-width (fcc holds
 * _fcc_ptr/_fcc_img* at 16-bit, the bank byte _fcc_ptr+2 at 8-bit), so
 * the later STA fully overwrites the earlier one.  A SEP/REP between two same-loc
 * stores does not break this (both execute at the loc's fixed width).  If future
 * codegen ever stores the SAME loc at mixed widths with no read between, an 8-bit
 * STA would only partially overwrite a 16-bit one -> add M-width tracking then. */
static void
pat_dead_store(Line *lines, size_t n)
{
    size_t i, j;
    for (i = 0; i < n; i++) {
        const char *loc; size_t ll; int do_depth;
        if (lines[i].dead) continue;
        if (strcmp(lines[i].mnem, "STA") != 0) continue;
        if (lines[i].label[0] != '\0') continue;             /* never drop a labeled (branch-target) store */
        if (!is_plain_loc(lines[i].operand)) continue;
        /* correctness queue: ONLY fcc-internal scratch cells are dead-store
         * candidates.  A USER global's address can escape (`gpp = &gs`),
         * making a later read INDIRECT (`LDA [ptr]`) — textually invisible
         * to reads_loc, so the "no read between" proof is unsound for any
         * loc whose address can be taken.  Scratch (_fcc_*) addresses never
         * escape, which is the invariant this pass was designed around
         * (caught by M34/depth2: `gs = gbuf` dropped across an aliased
         * `(*gpp)[0]` read -> stale pointer). */
        if (strncmp(lines[i].operand, "_fcc_", 5) != 0) continue;
        loc = lines[i].operand; ll = strlen(loc);
        do_depth = 0;
        for (j = i + 1; j < n; j++) {
            Line *L = &lines[j];
            if (L->dead) continue;
            if (L->raw[0] == '\0') continue;                 /* blank */
            if (L->mnem[0] == '\0') {
                if (L->label[0] != '\0') break;              /* label = barrier */
                continue;                                    /* comment-only */
            }
            if (L->label[0] != '\0') break;                  /* labeled insn = barrier */
            if (reads_loc(L, loc)) break;                    /* loc read (any branch) -> keep */
            /* merlin32 conditional-assembly nesting (DO/ELSE/FIN): only one branch
             * assembles.  Scan THROUGH a block (a read in either branch already kept
             * us, above), but an overwrite is a SOUND dead-proof only at depth 0
             * (unconditional); a conditional overwrite (depth>0) might not assemble,
             * so keep scanning for a later depth-0 overwrite (or a read). */
            if (strcmp(L->mnem,"DO")==0)  { do_depth++; continue; }
            if (strcmp(L->mnem,"FIN")==0) { if (do_depth>0) do_depth--; continue; }
            if (strcmp(L->mnem,"ELSE")==0) continue;
            if (strcmp(L->mnem, "STA") == 0 && strcmp(L->operand, loc) == 0) {
                if (do_depth == 0) { lines[i].dead = 1; break; } /* unconditional -> dead */
                continue;                                    /* conditional overwrite -> keep looking */
            }
            if (is_control(L->mnem)) break;                  /* branch/call/return */
            /* FGX2 far call (--far-calls): emitted as the macro `FGX2_FARCALL fn`,
             * NOT a JSL, so is_control misses it.  It is a real cross-bank call whose
             * callee may read loc from memory -> a hard barrier (else a live store
             * before a far call, overwritten after, is wrongly dropped). */
            if (strcmp(L->mnem,"FGX2_FARCALL")==0) break;
            if (strcmp(L->mnem,"PHP")==0 || strcmp(L->mnem,"PLP")==0) break;
            if (strcmp(L->mnem,"MVN")==0 || strcmp(L->mnem,"MVP")==0) break;
            if (strcmp(L->mnem, "STA") == 0 &&
                strncmp(L->operand, loc, ll) == 0 &&
                (strcmp(L->operand+ll, ",X")==0 || strcmp(L->operand+ll, ",Y")==0))
                break;                                       /* STA loc,X/,Y ambiguous */
            /* else: does not touch loc (incl. STA loc+2, a different byte) -> continue */
        }
    }
}

/* "#<decimal>" or "#$<hex>" -> its value in 0..65535, else -1.  Anything
 * else (a symbol, an expression, a char or binary literal) is left alone. */
static long
imm16(const char *op)
{
    long v = 0;
    const char *p = op;
    if (*p++ != '#') return -1;
    if (*p == '$') {
        p++;
        if (!isxdigit((unsigned char)*p)) return -1;
        for (; isxdigit((unsigned char)*p); p++)
            v = v * 16 + (isdigit((unsigned char)*p) ? *p - '0'
                                                     : (toupper((unsigned char)*p) - 'A' + 10));
    } else {
        if (*p < '0' || *p > '9') return -1;
        for (; *p >= '0' && *p <= '9'; p++) v = v * 10 + (*p - '0');
    }
    if (*p != '\0' || v > 0xFFFFL) return -1;
    return v;
}

/* Replace a line's text with `                <mn>     <op>`. */
static int
set_insn(Line *L, const char *mn, const char *op)
{
    char buf[PH_TOK * 2 + 32];
    char *d;
    if (op[0])
        snprintf(buf, sizeof buf, "                %-7s %s", mn, op);
    else
        snprintf(buf, sizeof buf, "                %s", mn);
    d = dup_range(buf, strlen(buf));
    if (!d) return 0;
    free(L->raw);
    L->raw = d;
    parse_fields(L);
    return 1;
}

/* Pattern: a negated literal.  `LDA #k ; EOR #$FFFF ; INC` is -k computed at
 * run time; `LDA #(-k & $FFFF)` loads it and sets N and Z from the same value.
 * fcc spells a negative literal this way (`c != -1').  The EOR #$FFFF fixes
 * the width at 16 bits. */
static void
pat_neg_const(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j, k, v;
        char op[16];
        if (lines[i].dead || lines[i].label[0] != '\0') continue;
        if (strcmp(lines[i].mnem, "LDA") != 0) continue;
        if ((v = imm16(lines[i].operand)) < 0) continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j < 0 || strcmp(lines[j].mnem, "EOR") != 0 ||
            strcmp(lines[j].operand, "#$FFFF") != 0) continue;
        k = next_insn_no_label(lines, n, (size_t)j + 1);
        if (k < 0 || strcmp(lines[k].mnem, "INC") != 0 ||
            lines[k].operand[0] != '\0') continue;
        snprintf(op, sizeof op, "#$%04lX", (0x10000L - v) & 0xFFFFL);
        if (!set_insn(&lines[i], "LDA", op)) continue;
        lines[j].dead = 1;
        lines[k].dead = 1;
    }
}

/* The fcc runtime routines that take _fcc_tmp_b as an input (fcc_runtime.s:
 * every routine that loads it, and every routine that calls one of those). */
static int
tmpb_reader_call(const Line *L)
{
    static const char *t[] = {
        "_fcc_divs16", "_fcc_divu16", "_fcc_mods16", "_fcc_modu16",
        "_fcc_udiv16", "_fcc_mul16", "_fcc_eq16", "_fcc_ne16",
        "_fcc_lts16", "_fcc_les16", "_fcc_gts16", "_fcc_ges16",
        "_fcc_ltu16", "_fcc_leu16", "_fcc_gtu16", "_fcc_geu16",
        "_fcc_shl16", "_fcc_shr16", "_fcc_shrs16", NULL
    };
    int i;
    if (strcmp(L->mnem, "JSR") != 0 && strcmp(L->mnem, "JSL") != 0 &&
        strcmp(L->mnem, "FGX2_FARCALL") != 0) return 0;
    for (i = 0; t[i]; i++) if (strcmp(L->operand, t[i]) == 0) return 1;
    return 0;
}

static int
reads_tmpb(const Line *L)
{
    return reads_loc(L, "_fcc_tmp_b") || tmpb_reader_call(L);
}

static int
defines_tmpb(const Line *L)
{
    return (strcmp(L->mnem, "STA") == 0 || strcmp(L->mnem, "STX") == 0 ||
            strcmp(L->mnem, "STY") == 0 || strcmp(L->mnem, "STZ") == 0) &&
           strcmp(L->operand, "_fcc_tmp_b") == 0;
}

/* A label or a branch, jump or return ends a basic block.  A call does not:
 * fcc's code resumes after it.  DO/ELSE/FIN (conditional assembly) are
 * straight-line code. */
static int
ends_block(const Line *L)
{
    return L->label[0] != '\0' ||
           (is_control(L->mnem) && strcmp(L->mnem, "JSR") != 0 &&
            strcmp(L->mnem, "JSL") != 0);
}

/* _fcc_tmp_b IS NEVER LIVE ACROSS A BASIC BLOCK in fcc's output: it is the
 * second operand of one 16-bit operation, stored just before that operation
 * reads it.  Measured 2026-10-23 over every fcc-compiled file in the tree --
 * 23,776 reads in 381 tool and library files, 3,448 in 45 kernel files, each
 * preceded by a store in its own block.  The rules below rely on that, so each
 * unit is CHECKED for it first, and a unit where any read lacks an in-block
 * store gets none of them.  A line of an __asm block carries a sentinel
 * label, so it starts a block of its own: a read there fails the check. */
static int
tmpb_block_local(Line *lines, size_t n)
{
    size_t i;
    int defined = 0, in_asm = 0;
    for (i = 0; i < n; i++) {
        Line *L = &lines[i];
        if (L->dead || L->raw[0] == '\0') continue;
        if (strncmp(L->raw, ";__ASM", 6) == 0) {     /* __asm: a block, whose */
            in_asm = strncmp(L->raw, ";__ASM_END", 10) != 0;   /* every line is labeled */
            defined = 0;
            continue;
        }
        if (L->label[0] != '\0' && !in_asm) defined = 0;
        if (L->mnem[0] == '\0') continue;
        if (reads_tmpb(L) && !defined) return 0;
        if (defines_tmpb(L)) defined = 1;
        if (ends_block(L) && !in_asm) defined = 0;
    }
    return 1;
}

/* After line `idx`, is _fcc_tmp_b's value dead?  Given tmpb_block_local, it is
 * dead at the end of the block; inside it, a store kills it and a read keeps
 * it. */
static int
tmpb_dead_after(Line *lines, size_t n, size_t idx)
{
    size_t j;
    for (j = idx + 1; j < n; j++) {
        Line *L = &lines[j];
        if (L->dead || L->raw[0] == '\0') continue;
        if (L->label[0] != '\0') return 1;
        if (L->mnem[0] == '\0') continue;
        if (reads_tmpb(L)) return 0;
        if (defines_tmpb(L)) return 1;
        if (ends_block(L)) return 1;
    }
    return 1;
}

/* Pattern: a constant passed through _fcc_tmp_b.  fcc materialises the
 * second operand of a 16-bit operation there even when it is a literal:
 *   LDA #k ; STA _fcc_tmp_b ; TXA ; CMP _fcc_tmp_b
 * The reader takes the literal instead -- `CMP #k', `SBC #k', `AND #k',
 * `LDX #k' -- and the store goes, when _fcc_tmp_b is dead after the reader.
 * An immediate operand gives the reader the same value and the same flags.
 * Between the store and the reader there may be no label, no control
 * transfer, no other store to _fcc_tmp_b and no width change (an 8-bit store
 * read at 16 bits is not the literal).  `LDA #k' itself is left for
 * pat_dead_lda, which drops it when A is overwritten unread, as it is by the
 * TXA above; when the load sat alone between a PHA and a PLA, the pair goes
 * with it. */
static int
imm_reader(const Line *L)
{
    static const char *t[] = { "CMP", "SBC", "ADC", "AND", "ORA", "EOR",
                               "LDA", "LDX", "LDY", "CPX", "CPY", NULL };
    int i;
    if (strcmp(L->operand, "_fcc_tmp_b") != 0) return 0;
    for (i = 0; t[i]; i++) if (strcmp(L->mnem, t[i]) == 0) return 1;
    return 0;
}

static void
pat_tmpb_const(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long b, r = -1, p, q;
        size_t j;
        if (lines[i].dead || lines[i].label[0] != '\0') continue;
        if (strcmp(lines[i].mnem, "LDA") != 0 || imm16(lines[i].operand) < 0)
            continue;
        b = next_insn_no_label(lines, n, i + 1);
        if (b < 0 || strcmp(lines[b].mnem, "STA") != 0 ||
            strcmp(lines[b].operand, "_fcc_tmp_b") != 0) continue;
        for (j = (size_t)b + 1; j < n; j++) {
            Line *L = &lines[j];
            if (L->dead || L->raw[0] == '\0') continue;
            if (L->label[0] != '\0') break;
            if (L->mnem[0] == '\0') continue;
            if (reads_tmpb(L)) { r = (long)j; break; }
            if (defines_tmpb(L) || ends_block(L) || is_control(L->mnem)) break;
            if (strcmp(L->mnem, "SEP") == 0 || strcmp(L->mnem, "REP") == 0 ||
                strcmp(L->mnem, "MX") == 0) break;
            if (strcmp(L->mnem, "DO") == 0 || strcmp(L->mnem, "ELSE") == 0 ||
                strcmp(L->mnem, "FIN") == 0) break;
        }
        if (r < 0 || !imm_reader(&lines[r])) continue;
        if (!tmpb_dead_after(lines, n, (size_t)r)) continue;
        if (!set_insn(&lines[r], lines[r].mnem, lines[i].operand)) continue;
        lines[b].dead = 1;
        if (!dead_a_after(lines, n, i)) continue;
        lines[i].dead = 1;
        /* A PHA ; LDA #k ; PLA bracket with nothing else inside is now empty. */
        p = -1;
        for (j = i; j-- > 0; ) {
            if (lines[j].dead || lines[j].raw[0] == '\0') continue;
            if (lines[j].mnem[0] == '\0' && lines[j].label[0] == '\0') continue;
            p = (long)j;
            break;
        }
        q = next_insn_no_label(lines, n, i + 1);
        if (p >= 0 && q >= 0 && lines[p].label[0] == '\0' &&
            strcmp(lines[p].mnem, "PHA") == 0 && strcmp(lines[q].mnem, "PLA") == 0 &&
            nz_dead_after(lines, n, (size_t)q)) {
            lines[p].dead = 1;
            lines[q].dead = 1;
        }
    }
}

/* Pattern: a store to _fcc_tmp_b that nothing reads.  pat_dead_store needs a
 * second store to prove the first dead; given tmpb_block_local, the end of the
 * block proves it too. */
static void
pat_tmpb_dead_store(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        if (lines[i].dead || lines[i].label[0] != '\0') continue;
        if (defines_tmpb(&lines[i]) && tmpb_dead_after(lines, n, i))
            lines[i].dead = 1;
    }
}

/* --- branch relaxation --- */

static int
mn_is(const char *m, const char *const *t)
{
    for (; *t; t++) if (strcmp(m, *t) == 0) return 1;
    return 0;
}

static const char *const ph_cond_br[] = {
    "BEQ","BNE","BCC","BCS","BMI","BPL","BVC","BVS", NULL
};

/* === direct-page globals (fcc --dp) ========================================
 *
 * A global in the direct page is read and written in two bytes and four clocks
 * where the data bank takes three and five, and a pointer there needs no copy
 * in a far-pointer register to be read through (pat_img_fpr_alias).  It has no
 * address a data pointer could hold and no indexed form, so it is a scalar
 * whose address the program does not take: dp_misuse says where it does. */
static struct { char name[PH_TOK]; int size; } g_dpg[64];
static int g_n_dpg;

const char *
dp_list_load(const char *path)
{
    char line[256];
    int at = DP_FIRST;
    FILE *f = fopen(path, "r");
    if (!f) return "cannot be read";
    while (fgets(line, sizeof line, f)) {
        char nm[PH_TOK], rest[8];
        int size, k;
        char *h = strchr(line, '#');
        if (h) *h = '\0';
        k = sscanf(line, "%63s %d %7s", nm, &size, rest);
        if (k <= 0) continue;
        if (k != 2 || size < 1 || size > 4) { fclose(f); return "has a line that is not `name size'"; }
        if (dp_global(nm)) { fclose(f); return "names a global twice"; }
        if (g_n_dpg >= 64 || at + size > DP_LIMIT) { fclose(f); return "has more than $10-$6D holds"; }
        strcpy(g_dpg[g_n_dpg].name, nm);
        g_dpg[g_n_dpg++].size = size;
        at += size;
    }
    fclose(f);
    return NULL;
}

int
dp_global(const char *name)
{
    int i;
    for (i = 0; i < g_n_dpg; i++)
        if (strcmp(g_dpg[i].name, name) == 0) return g_dpg[i].size;
    return 0;
}

const char *
dp_misuse(const char *asm_text, char *buf, size_t bn)
{
    static const char *const ok[] = {
        "LDA","STA","STZ","INC","DEC","CMP","ADC","SBC","AND","ORA","EOR",
        "LDX","LDY","STX","STY","CPX","CPY","BIT","ASL","LSR","ROL","ROR",
        "TSB","TRB","PEI", NULL
    };
    size_t n, i;
    Line *lines;
    const char *bad = NULL;
    int moved = 0;                  /* between TCD and PLD D is not the program's */
    if (!g_n_dpg || (lines = split_lines(asm_text, &n)) == NULL) return NULL;
    for (i = 0; i < n && !bad; i++) {
        Line *L = &lines[i];
        const char *p = L->operand;
        if (strcmp(L->mnem, "TCD") == 0) moved = 1;
        if (strcmp(L->mnem, "PLD") == 0 || strcmp(L->mnem, "ENT") == 0) moved = 0;
        while (*p && !bad) {
            char nm[PH_TOK];
            size_t l = 0;
            int size;
            while (*p && !(isalpha((unsigned char)*p) || *p == '_')) p++;
            while (isalnum((unsigned char)p[l]) || p[l] == '_') l++;
            if (l == 0) break;
            snprintf(nm, sizeof nm, "%.*s", (int)l, p);
            size = p > L->operand && strchr("@:]", p[-1]) ? 0 : dp_global(nm);  /* @x: a label */
            if (size) {
                const char *o = L->operand, *e = p + l;
                long k = 0;
                int fine = mn_is(L->mnem, ok);
                if (*o == '[') {                      /* [p] or [p],Y */
                    fine = fine && p == o + 1 && size == 4 &&
                           (strcmp(e, "]") == 0 || strcmp(e, "],Y") == 0);
                } else {
                    if (*e == '+') k = strtol(e + 1, (char **)&e, 10);
                    fine = fine && p == o && *e == '\0' && k >= 0 && k < size;
                }
                if (!fine || moved) {
                    snprintf(buf, bn, "%s %s%s", L->mnem, L->operand, moved ? " after TCD" : "");
                    bad = buf;
                }
            }
            p += l;
        }
        if (!bad && L->label[0] && dp_global(L->label) && strcmp(L->mnem, "EQU")) {
            snprintf(buf, bn, "%s as a label", L->label);
            bad = buf;
        }
    }
    free_lines(lines, n);
    return bad;
}

/* The runtime's direct-page cells (fcc_runtime.s): an operand naming one,
 * with or without a +k, assembles to a one-byte address. */
static int
dp_operand(const char *o)
{
    static const char *const dp[] = {
        "_fcc_fb","_fcc_sfp","_fcc_stkfloor","_fcc_ptr","_fcc_ptr2",
        "_fcc_fp","_fcc_long_hi","_fcc_long_b_lo","_fcc_long_b_hi", NULL
    };
    char nm[PH_TOK];
    size_t k = 0;
    while (o[k] && o[k] != '+' && o[k] != ',' && k + 1 < sizeof nm) {
        nm[k] = o[k];
        k++;
    }
    nm[k] = '\0';
    if ((strncmp(nm, "_fcc_fpr", 8) == 0 && nm[8] >= '0' && nm[8] <= '7' && !nm[9]) ||
        (strncmp(nm, "_fcc_img", 8) == 0 && isdigit((unsigned char)nm[8])))
        return 1;
    if (dp_global(nm)) return 1;
    return mn_is(nm, dp);
}

/* An upper bound on the bytes Merlin32 assembles line L to, or -1 when this
 * does not know the line. */
static int
insn_size_ub(const Line *L)
{
    static const char *const none[] = {
        "MX","ENT","EQU","=","ANOP","FGX2_EXPORT","FGX_SECT","FGX_ENDS",
        "FGX2_MODE","FGX2_RELOC_COUNT", NULL
    };
    static const char *const one[] = {
        "CLC","SEC","CLI","SEI","CLV","CLD","SED","TAX","TAY","TXA","TYA",
        "TSX","TXS","TCS","TSC","TCD","TDC","TXY","TYX","XBA","XCE","INX",
        "INY","DEX","DEY","NOP","PHA","PLA","PHX","PLX","PHY","PLY","PHB",
        "PLB","PHD","PLD","PHK","PHP","PLP","RTS","RTL","RTI","INA","DEA", NULL
    };
    static const char *const acc[] = {
        "INC","DEC","ASL","LSR","ROL","ROR", NULL
    };
    static const char *const longable[] = {
        "LDA","STA","ADC","SBC","AND","ORA","EOR","CMP", NULL
    };
    static const char *const mem[] = {
        "LDX","LDY","STX","STY","STZ","INC","DEC","ASL","LSR","ROL","ROR",
        "BIT","CPX","CPY","TSB","TRB", NULL
    };
    static const char *const lng[] = {
        "LDAL","STAL","ADCL","SBCL","ANDL","ORAL","EORL","CMPL","JSL","JML",
        "FGX2_FARCALL", NULL
    };
    const char *m = L->mnem, *o = L->operand;
    size_t ml = strlen(m);

    if (!m[0] || mn_is(m, none)) return 0;
    if (mn_is(m, one)) return 1;
    if (mn_is(m, acc) && (!o[0] || strcmp(o, "A") == 0)) return 1;
    if (mn_is(m, ph_cond_br) || strcmp(m, "BRA") == 0) return 2;
    if (strcmp(m, "BRL") == 0 || strcmp(m, "PER") == 0 ||
        strcmp(m, "PEA") == 0 || strcmp(m, "JSR") == 0) return 3;
    if (strcmp(m, "PEI") == 0 || strcmp(m, "REP") == 0 ||
        strcmp(m, "SEP") == 0) return 2;
    if (mn_is(m, lng) || strcmp(m, "JMP") == 0) return 4;
    if (!o[0]) return -1;
    if (ml > 1 && m[ml - 1] == ':') return 3;      /* forced absolute */
    if (!mn_is(m, longable) && !mn_is(m, mem)) return -1;
    if (o[0] == '#') return 3;
    if (o[0] == '(' || o[0] == '[' || strstr(o, ",S")) return 2;
    if (dp_operand(o)) return 2;
    return mn_is(m, longable) && !strstr(o, ",Y") ? 4 : 3;
}

/* A lower bound on the same, 0 when not known. */
static int
insn_size_lb(const Line *L)
{
    static const char *const exact[] = {
        "BRL","PER","PEA","JSR","LDAL","STAL","ADCL","SBCL","ANDL","ORAL",
        "EORL","CMPL","JSL","JML","FGX2_FARCALL", NULL
    };
    int ub = insn_size_ub(L);
    if (ub <= 1) return ub < 0 ? 0 : ub;
    return mn_is(L->mnem, exact) ? ub : 2;
}

typedef struct { const char *name; size_t line; } LabelRef;

static int
labelref_cmp(const void *a, const void *b)
{
    return strcmp(((const LabelRef *)a)->name, ((const LabelRef *)b)->name);
}

/* The unit's code labels, sorted by name.  Labels are never added, removed
 * or moved by a pattern, so one table serves the whole run. */
static LabelRef *g_lab;
static size_t    g_nlab;
static int peep_have_labels(void) { return g_lab != NULL; }

static int
labels_build(Line *lines, size_t n)
{
    size_t i;
    g_nlab = 0;
    g_lab = malloc((n + 1) * sizeof *g_lab);
    if (!g_lab) return 0;
    for (i = 0; i < n; i++)
        if (lines[i].label[0] && strcmp(lines[i].mnem, "EQU") != 0 &&
            strcmp(lines[i].mnem, "=") != 0) {
            g_lab[g_nlab].name = lines[i].label;
            g_lab[g_nlab].line = i;
            g_nlab++;
        }
    qsort(g_lab, g_nlab, sizeof *g_lab, labelref_cmp);
    return 1;
}

/* The line a code label is defined on, or -1 if none or more than one. */
static long
label_line(const char *name)
{
    LabelRef key, *r;
    if (!g_lab) return -1;
    key.name = name;
    r = bsearch(&key, g_lab, g_nlab, sizeof *g_lab, labelref_cmp);
    if (!r) return -1;
    if ((r > g_lab && strcmp(r[-1].name, name) == 0) ||
        (r + 1 < g_lab + g_nlab && strcmp(r[1].name, name) == 0))
        return -1;
    return (long)r->line;
}

/* What a stretch of code does to the carry first: C_READ, C_WRITE, or
 * C_NONE when it does neither. */
enum { C_NONE, C_WRITE, C_READ };

static int
carry_effect(const Line *L)
{
    const char *m = L->mnem;
    if (reads_carry(m)) return C_READ;
    if (writes_carry(m) || strcmp(m, "ASL") == 0 || strcmp(m, "LSR") == 0)
        return C_WRITE;
    return C_NONE;
}

/* What a line does to X first, as carry_effect does for the carry.  A call
 * may take an argument in X -- setjmp and longjmp take the jmp_buf there --
 * and a caller may read it after a return, so dead_on_paths counts both as
 * reads; only a write on every path makes X dead. */
static int
x_effect(const Line *L)
{
    static const char *const r[] = {
        "TXA","TXY","TXS","STX","PHX","CPX","INX","DEX","MVN","MVP",
        "RTL","RTS","RTI", NULL
    };
    static const char *const w[] = {
        "LDX","TAX","TSX","TYX","PLX", NULL
    };
    if (mn_is(L->mnem, r) || strncmp(L->mnem, "FGX2_", 5) == 0 ||
        strstr(L->operand, ",X") || strstr(L->operand, ",x"))
        return C_READ;
    if (mn_is(L->mnem, w)) return C_WRITE;
    return C_NONE;
}

/* The first effect `eff' finds in the arms of the DO at line `d': C_WRITE
 * when both write before reading, C_READ when either may read (or holds what
 * this does not follow), else C_NONE.  *fin is the line of its FIN. */
static int
do_arms_effect(Line *lines, size_t n, size_t d, size_t *fin,
               int (*eff)(const Line *))
{
    int arm[2] = { C_NONE, C_NONE }, k = 0;
    size_t i;
    for (i = d + 1; i < n; i++) {
        const Line *L = &lines[i];
        if (L->dead || !L->mnem[0]) {
            if (L->label[0]) return C_READ;
            continue;
        }
        if (L->label[0]) return C_READ;
        if (strcmp(L->mnem, "ELSE") == 0) { k = 1; continue; }
        if (strcmp(L->mnem, "FIN") == 0) {
            *fin = i;
            if (arm[0] == C_READ || arm[1] == C_READ) return C_READ;
            return arm[0] == C_WRITE && arm[1] == C_WRITE ? C_WRITE : C_NONE;
        }
        if (strcmp(L->mnem, "DO") == 0 || L->mnem[0] == 'B' ||
            is_control(L->mnem) || insn_size_ub(L) < 0)
            return C_READ;
        if (arm[k] == C_NONE) arm[k] = eff(L);
    }
    return C_READ;
}

/* True if what `eff' tracks (the carry, X) is dead at line `from' on every
 * path: written, or the function returned, before anything reads it.  A
 * conditional branch that does not read it is followed to its label as well
 * as through, and BRA/BRL to theirs, `depth' branches deep.  A call `eff'
 * does not name, a jump, `__asm' text or a line this does not know reads it.
 * The yield at the head of a loop (fcc_runtime.s, _fcc_safepoint) is walked
 * past: it takes nothing in a register or a scratch cell, and what is dead on
 * the far side of it is dead on this one. */
static int is_helper_call(const Line *L);
/* Set while the img alias asks: an _fcc_ runtime helper touches only the
 * runtime's own cells ($E8 and up), so it is walked past like any other line. */
static int g_dop_helpers_pass;

static int g_dop_note = -1;       /* the far-pointer register asked about, if one is */
static int fpr_dead_note(const Line *L, unsigned kn);

static int
dead_on_paths(Line *lines, size_t n, size_t from, int depth,
              int (*eff)(const Line *))
{
    size_t i, fin;
    for (i = from; i < n && i < from + 512; i++) {
        Line *L = &lines[i];
        const char *m = L->mnem;
        if (strcmp(L->label, "@__asm") == 0) return 0;
        if (g_dop_note >= 0 && !L->dead && !m[0] && fpr_dead_note(L, (unsigned)g_dop_note))
            return 1;                                /* the emitter says so */
        if (L->dead || !m[0]) continue;
        if (strcmp(m, "DO") == 0) {
            int e = do_arms_effect(lines, n, i, &fin, eff);
            if (e != C_NONE) return e == C_WRITE;
            i = fin;
            continue;
        }
        if (strcmp(m, "ELSE") == 0 || strcmp(m, "FIN") == 0) return 0;
        switch (eff(L)) {
        case C_READ:  return 0;
        case C_WRITE: return 1;
        }
        if (is_return(m)) return 1;
        if (reads_nz(m) || strcmp(m, "BVC") == 0 || strcmp(m, "BVS") == 0 ||
            strcmp(m, "BRA") == 0 || strcmp(m, "BRL") == 0) {
            const char *tgt = L->operand;
            long t;
            if (strcmp(tgt, "*+5") == 0 && m[1] != 'R') {  /* `B!cc *+5 ; BRL L' */
                long j = next_insn_no_label(lines, n, i + 1);
                if (j >= 0 && strcmp(lines[j].mnem, "JSR") == 0 &&
                    strcmp(lines[j].operand, "_fcc_safepoint") == 0) {
                    i = (size_t)j;             /* a loop's yield: see below */
                    continue;
                }
                if (j < 0 || strcmp(lines[j].mnem, "BRL") != 0) return 0;
                tgt = lines[j].operand;
                i = (size_t)j;                 /* the fall-through is past it */
            }
            if (depth == 0 || tgt[0] == '*') return 0;
            t = label_line(tgt);
            if (t < 0 || !dead_on_paths(lines, n, (size_t)t, depth - 1, eff))
                return 0;
            if (L->mnem[1] == 'R') return 1;   /* BRA/BRL: no fall-through */
            continue;
        }
        if (g_dop_helpers_pass && is_helper_call(L)) continue;
        if (is_control(m) || insn_size_ub(L) < 0) return 0;
    }
    return 0;
}

/* Sets N and Z from the value it leaves in A, at A's width. */
static int
sets_nz_from_a(const Line *L)
{
    static const char *const t[] = {
        "LDA","PLA","TXA","TYA","TDC","TSC","AND","ORA","EOR","ADC","SBC", NULL
    };
    static const char *const acc[] = {
        "ASL","LSR","ROL","ROR","INC","DEC", NULL
    };
    if (mn_is(L->mnem, t)) return 1;
    return mn_is(L->mnem, acc) && (!L->operand[0] || strcmp(L->operand, "A") == 0);
}

/* Leaves A, N and Z as they were: a store or a push. */
static int
keeps_a_and_nz(const Line *L)
{
    static const char *const t[] = {
        "STA","STX","STY","STZ","PHA","PHX","PHY","PHB","PHK","PHD","PEI",
        "PEA", NULL
    };
    return mn_is(L->mnem, t);
}

/* The live instruction line before `i', or -1 if a label or the start of the
 * buffer comes first. */
static long
prev_insn(Line *lines, size_t i)
{
    while (i-- > 0) {
        if (lines[i].dead) continue;
        if (lines[i].mnem[0]) return (long)i;
        if (lines[i].label[0]) return -1;
    }
    return -1;
}

/* Pattern: `CMP #0' after an instruction that set N and Z from A, with only
 * stores and pushes between.  The
 * compare sets the same N and Z (A - 0 is A), so it is needed only for the
 * carry it sets, and goes when nothing reads that. */
static void
pat_cmp_zero_after_nz(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long p;
        if (lines[i].dead || lines[i].label[0] ||
            strcmp(lines[i].mnem, "CMP") != 0 ||
            strcmp(lines[i].operand, "#0") != 0) continue;
        p = prev_insn(lines, i);
        while (p >= 0 && keeps_a_and_nz(&lines[p]))
            p = prev_insn(lines, (size_t)p);
        if (p < 0 || !sets_nz_from_a(&lines[p])) continue;
        if (dead_on_paths(lines, n, i + 1, 4, carry_effect))
            lines[i].dead = 1;
    }
}

/* Pattern: `TAX ; TXA' -- the allocator's register home for a push popped
 * at once.  TXA puts back what A already holds and sets N and Z as TAX did.
 * fcc never narrows X outside `__asm' text, so the round trip is exact. */
static void
pat_tax_txa(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j;
        if (lines[i].dead || strcmp(lines[i].mnem, "TAX") != 0) continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j >= 0 && strcmp(lines[j].mnem, "TXA") == 0)
            lines[j].dead = 1;
    }
}

/* Pattern: a `TAX' whose X nothing reads -- what is left of a register home
 * once its `TXA' has gone.  TAX also sets N and Z, so it goes only when
 * those are dead after it. */
static void
pat_dead_tax(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        if (lines[i].dead || lines[i].label[0] ||
            strcmp(lines[i].mnem, "TAX") != 0) continue;
        if (nz_dead_after(lines, n, i) &&
            dead_on_paths(lines, n, i + 1, 4, x_effect))
            lines[i].dead = 1;
    }
}

/* ---- Loop-shape patterns (OpenTyrian Phase 0 B.4, 2026-12-21) ----
 * The game's hottest code is `for (b = 0; b < 100; b++) if (avail[b] == 0)'
 * over mostly empty slots: 71 cycles an iteration, of which these remove a
 * duplicated byte mask, an X copy made through A, and `b++' done in A. */

static int is_call(const Line *L);

/* A call of a C function takes its arguments on the stack and hands back what
 * it will in A, so what A held is dead.  The runtime's helpers (_fcc_) and the
 * setjmp family take theirs in registers. */
static int
is_c_call(const Line *L)
{
    return strcmp(L->mnem, "FGX2_FARCALL") == 0 &&
           strncmp(L->operand, "_fcc_", 5) != 0 && !strstr(L->operand, "jmp");
}

/* What a line does to A first, for dead_on_paths: a branch does not touch A,
 * a full redefine writes it, an A-neutral line passes, anything else -- a
 * return included, since A carries the result -- reads it.  A redefine is a
 * full one: the walk starts where A is 16 bits wide (the caller checks), and
 * only SEP or PLP narrows it, which stop the walk as reads. */
static int
a_effect(const Line *L)
{
    static const char *const br[] = {
        "BCC","BCS","BEQ","BNE","BMI","BPL","BVC","BVS","BRA","BRL", NULL
    };
    if (mn_is(L->mnem, br)) return C_NONE;
    if (strcmp(L->mnem, "SEP") == 0) return C_READ;
    if (defines_a(L->mnem) || is_c_call(L)) return C_WRITE;
    if (strcmp(L->mnem, "LDAL") == 0) return C_WRITE;
    if (strcmp(L->mnem, "PEI") == 0 || strcmp(L->mnem, "PEA") == 0) return C_NONE;
    if (is_a_neutral(L)) return C_NONE;
    return C_READ;
}

/* Pattern: `AND #k ; AND #k' -- the byte mask of a char load and again of the
 * test that reads it.  The second gives the same A and the same N and Z. */
static void
pat_and_dup(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j;
        if (lines[i].dead || strcmp(lines[i].mnem, "AND") != 0 ||
            lines[i].operand[0] != '#') continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j >= 0 && strcmp(lines[j].mnem, "AND") == 0 &&
            strcmp(lines[j].operand, lines[i].operand) == 0)
            lines[j].dead = 1;
    }
}

/* Is the accumulator 16 bits wide at line i?  The most recent MX before it
 * says, back to the function's ENT, which fcc opens at %00. */
static int
m16_at(Line *lines, size_t i)
{
    long j;
    for (j = (long)i - 1; j >= 0; j--) {
        const Line *L = &lines[(size_t)j];
        if (L->dead) continue;
        if (strcmp(L->mnem, "MX") == 0)
            return strcmp(L->operand, "%00") == 0 || strcmp(L->operand, "%01") == 0;
        if (strcmp(L->mnem, "ENT") == 0) return 1;
    }
    return 0;
}

/* Pattern: `LDA m ; TAX ; LDA ...' -> `LDX m ; LDA ...': an index fetched
 * through A that the next line overwrites.  X gets the same 16 bits (A is 16
 * wide, so TAX moved all of it), A and N/Z come from the second LDA either
 * way.  m is a plain location or an immediate: LDX has no stack-relative,
 * indirect or long form. */
static void
pat_ldx_index(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j, k;
        const char *op = lines[i].operand;
        if (lines[i].dead || strcmp(lines[i].mnem, "LDA") != 0) continue;
        if (!(op[0] == '#' || (is_plain_loc(op) && op[0] != '>'))) continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j < 0 || strcmp(lines[j].mnem, "TAX") != 0) continue;
        k = next_insn_no_label(lines, n, (size_t)j + 1);
        if (k < 0 || strcmp(lines[k].mnem, "TXA") == 0 ||
            !(defines_a(lines[k].mnem) || strcmp(lines[k].mnem, "LDA:") == 0))
            continue;
        if (!m16_at(lines, i)) continue;
        if (!set_insn(&lines[i], "LDX", op)) continue;
        lines[j].dead = 1;
    }
}

/* Pattern: `LDA m ; INC ; STA m' -> `INC m' (and DEC), when A is 16 bits wide
 * and dead after the store on every path.  N and Z come out the same; the carry and V were
 * already dead (pat_clcadc_to_ina made the INC only then). */
static void
pat_inc_mem(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j, k;
        const char *op = lines[i].operand;
        const char *mn;
        if (lines[i].dead || strcmp(lines[i].mnem, "LDA") != 0 ||
            op[0] == '#' || op[0] == '>' || !is_plain_loc(op)) continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j < 0 || lines[j].operand[0] != '\0') continue;
        mn = lines[j].mnem;
        if (strcmp(mn, "INC") != 0 && strcmp(mn, "DEC") != 0) continue;
        k = next_insn_no_label(lines, n, (size_t)j + 1);
        if (k < 0 || strcmp(lines[k].mnem, "STA") != 0 ||
            strcmp(lines[k].operand, op) != 0) continue;
        if (!m16_at(lines, i)) continue;
        if (!dead_on_paths(lines, n, (size_t)k + 1, 4, a_effect)) continue;
        {
            char opbuf[PH_TOK];
            snprintf(opbuf, sizeof opbuf, "%s", op);
            if (!set_insn(&lines[i], mn, opbuf)) continue;
        }
        lines[j].dead = 1;
        lines[k].dead = 1;
    }
}

/* Pattern: a far branch whose target is in reach.  `B!cc *+5 ; BRL L'
 * becomes `Bcc L', and a lone `BRL L' becomes `BRA L', when L lies within
 * a branch's -128..+127.  The distance is summed from an upper bound on each
 * line's size, and a DO/ELSE/FIN block counts as its larger arm, so the real
 * distance is never greater; shortening a branch only shrinks the others, so
 * each pass stays sound and a second one finds what the first enabled.  A
 * line this cannot size refuses every branch across it.  A branch inside the
 * reach of a `*+N' or `*-N' is left as it is: the skip counts its bytes. */
static void
pat_relax_branches(Line *lines, size_t n)
{
    long     *off = malloc((n + 1) * sizeof *off);
    long     *unk = malloc((n + 1) * sizeof *unk);
    char     *pinned = calloc(n + 1, 1);
    size_t    i;
    int       pass, changed = 1;

    if (!off || !unk || !pinned) goto out;

    for (i = 0; i < n; i++) {                  /* the `*+N' skips' reach */
        const char *o = lines[i].operand;
        long span, at;
        size_t j;
        if (lines[i].dead || lines[i].mnem[0] != 'B' || o[0] != '*') continue;
        span = strtol(o + 2, NULL, 10);
        if (o[1] == '-') {                     /* every line it may cross */
            for (j = i; j-- > 0 && span > 0; )
                if (lines[j].mnem[0]) { pinned[j] = 1; span--; }
            continue;
        }
        /* Forward: a line is inside while its offset is surely below N.  An
         * instruction with an operand is at least 2 bytes; a line this does
         * not size, or a directive, counts 0; past a DO/ELSE/FIN every line
         * the walk reaches is pinned. */
        at = 2;
        for (j = i + 1; j < n && j < i + 64 && at < span; j++) {
            if (lines[j].dead || !lines[j].mnem[0]) continue;
            pinned[j] = 1;
            if (strcmp(lines[j].mnem, "DO") == 0 ||
                strcmp(lines[j].mnem, "ELSE") == 0 ||
                strcmp(lines[j].mnem, "FIN") == 0)
                at = -64 * 4;          /* an arm may not assemble: pin on */
            else
                at += insn_size_lb(&lines[j]);
        }
    }
    for (pass = 0; pass < 4 && changed; pass++) {
        long pos = 0, nunk = 0, base[16], arm[16];
        int  depth = 0;
        changed = 0;
        for (i = 0; i < n; i++) {
            const char *m = lines[i].mnem;
            int sz;
            off[i] = pos;
            unk[i] = nunk;
            if (lines[i].dead || !m[0]) continue;
            if (strcmp(m, "DO") == 0) {
                if (depth == 16) goto out;     /* nested this deep: none */
                base[depth] = pos;
                arm[depth++] = -1;
                continue;
            }
            if (strcmp(m, "ELSE") == 0 && depth > 0) {
                arm[depth - 1] = pos - base[depth - 1];
                pos = base[depth - 1];
                continue;
            }
            if (strcmp(m, "FIN") == 0 && depth > 0) {
                long b = pos - base[--depth];
                if (arm[depth] > b) b = arm[depth];
                pos = base[depth] + b;
                continue;
            }
            sz = insn_size_ub(&lines[i]);
            if (sz < 0) nunk++;
            else        pos += sz;
        }
        off[n] = pos;
        unk[n] = nunk;
        if (depth != 0) goto out;

        for (i = 0; i < n; i++) {
            long j = -1, t, d, lo, hi;
            int  pair;
            if (lines[i].dead || pinned[i]) continue;
            pair = mn_is(lines[i].mnem, ph_cond_br) &&
                   strcmp(lines[i].operand, "*+5") == 0;
            if (pair) {
                j = next_insn_no_label(lines, n, i + 1);
                if (j < 0 || strcmp(lines[j].mnem, "BRL") != 0)
                    continue;
            } else if (strcmp(lines[i].mnem, "BRL") != 0) {
                continue;
            }
            t = label_line(lines[pair ? (size_t)j : i].operand);
            if (t < 0) continue;
            lo = t < (long)i ? t : (long)i;
            hi = t < (long)i ? (long)i : t;
            if (unk[hi] != unk[lo]) continue;
            d = off[t] - (off[i] + 2);
            if (d < -128 || d > 127) continue;
            if (pair) {
                static const char *const inv[] = {
                    "BNE","BEQ","BCS","BCC","BPL","BMI","BVS","BVC"
                };
                size_t c;
                for (c = 0; strcmp(ph_cond_br[c], lines[i].mnem) != 0; c++)
                    ;
                if (!set_insn(&lines[i], inv[c], lines[j].operand)) goto out;
                lines[j].dead = 1;
            } else {
                char op[PH_TOK];
                snprintf(op, sizeof op, "%s", lines[i].operand);
                if (!set_insn(&lines[i], "BRA", op)) goto out;
            }
            changed = 1;
        }
    }
out:
    free(off);
    free(unk);
    free(pinned);
}

/* --- a promoted pointer's register copy, read in place ----------------------
 *
 * A pointer held in an img pair (ir.c's promotion) reaches member and element
 * access through a far-pointer register the load fills:
 *
 *      LDA _fcc_img{s+1} / STA _fcc_fpr{k}+2 / LDA _fcc_img{s} / STA _fcc_fpr{k}
 *
 * The pair is itself a direct-page pointer, so the register's readers can read
 * it instead: `[_fcc_fpr{k}],Y' becomes `[_fcc_img{s}],Y', and the copy goes,
 * all but the `LDA _fcc_img{s}' that leaves the offset in A as the load
 * promised.  Eight bytes per load.
 *
 * The readers taken are the ones up to the register's next write, the pair's
 * next write (a reader past it would see the new pointer), or any line this
 * does not follow (a label, a branch, a call, unknown text) -- and only if the
 * register is then dead on every path, so no reader is left wanting the copy.
 * A C call clobbers the far-pointer registers without reading them (they are
 * caller-saved and arguments travel on the stack); an `_fcc_' runtime helper
 * may read one, and a return reads _fcc_fpr0, the pointer return register. */

static char g_al_lo[PH_TOK], g_al_hi[PH_TOK];   /* the register's two words */
static int  g_al_k0;                             /* the register is _fcc_fpr0 */

static int
is_store_mn(const char *m)
{
    return strcmp(m, "STA") == 0 || strcmp(m, "STZ") == 0 ||
           strcmp(m, "STX") == 0 || strcmp(m, "STY") == 0;
}

static int
is_call(const Line *L)
{
    const char *m = L->mnem;
    return strcmp(m, "JSL") == 0 || strcmp(m, "JSR") == 0 ||
           strcmp(m, "FGX2_FARCALL") == 0;
}

/* A call to an _fcc_ runtime helper, which touches only the runtime's own
 * direct-page cells ($E8 and up): never a far-pointer register or an img. */
static int
is_helper_call(const Line *L)
{
    return is_call(L) && strncmp(L->operand, "_fcc_", 5) == 0;
}

static int
al_effect(const Line *L, const char *loc)
{
    if (reads_loc(L, loc)) return C_READ;
    if (is_store_mn(L->mnem) && strcmp(L->operand, loc) == 0) return C_WRITE;
    if (is_helper_call(L)) return C_NONE;
    if (is_call(L)) return C_WRITE;
    if (is_return(L->mnem) && g_al_k0) return C_READ;
    return C_NONE;
}
static int al_effect_lo(const Line *L) { return al_effect(L, g_al_lo); }
static int al_effect_hi(const Line *L) { return al_effect(L, g_al_hi); }

/* 1 iff operand `op' names `reg' in any form; *form gets which: 1 `reg',
 * 2 `reg+2', 3 `[reg]', 4 `[reg],Y', 0 anything else that mentions it. */
static int
names_reg(const char *op, const char *reg, int *form)
{
    char b[PH_TOK + 8];
    const char *hit = strstr(op, reg);
    size_t rl = strlen(reg);
    *form = 0;
    while (hit && isalnum((unsigned char)hit[rl]))      /* _fcc_img1 vs _fcc_img16 */
        hit = strstr(hit + 1, reg);
    if (!hit) return 0;
    if (strcmp(op, reg) == 0) { *form = 1; return 1; }
    snprintf(b, sizeof b, "%s+2", reg);
    if (strcmp(op, b) == 0) { *form = 2; return 1; }
    snprintf(b, sizeof b, "[%s]", reg);
    if (strcmp(op, b) == 0) { *form = 3; return 1; }
    snprintf(b, sizeof b, "[%s],Y", reg);
    if (strcmp(op, b) == 0) { *form = 4; return 1; }
    return 1;
}

/* 1 iff line L may write img word `w' (a store or read-modify-write naming it
 * directly, or any form this does not recognise as a read). */
static int
writes_word(const Line *L, const char *w)
{
    int form;
    if (!names_reg(L->operand, w, &form)) return 0;
    if (form == 3 || form == 4) return 0;               /* through it: a read */
    if (form == 1 && (reads_mem(L->mnem) && !is_rmw(L->mnem))) return 0;
    return 1;
}

/* 1 iff the `*+N' at line `sk' lands at or before line `at': the exact sizes
 * of the lines it skips reach N first.  0 when a size is not exact. */
static int
skip_lands_by(Line *lines, size_t n, size_t sk, size_t at)
{
    long want, got = 0;
    size_t j;
    if (strncmp(lines[sk].operand, "*+", 2) != 0) return 0;
    want = strtol(lines[sk].operand + 2, NULL, 10);
    got = insn_size_ub(&lines[sk]);
    if (got != insn_size_lb(&lines[sk])) return 0;
    for (j = sk + 1; j <= at && j < n; j++) {
        int ub, lb;
        if (got == want) return 1;
        if (got > want) return 0;
        if (lines[j].dead) continue;
        ub = insn_size_ub(&lines[j]);
        lb = insn_size_lb(&lines[j]);
        if (ub < 0 || ub != lb) return 0;
        got += ub;
    }
    return got == want;
}

/* 1 iff L is the emitter's note that register `kn' is free from here on
 * every path (emit_ptr_cmp_branch writes one after a comparison's last read). */
static int
fpr_dead_note(const Line *L, unsigned kn)
{
    unsigned a, b;
    return sscanf(L->raw, ";__FPRDEAD %u %u", &a, &b) == 2 && (a == kn || b == kn);
}

/* 1 iff L opens a comparison of register `kn' (see emit_ptr_cmp_branch). */
static int
fpr_cmp_note(const Line *L, unsigned kn)
{
    unsigned a, b;
    return sscanf(L->raw, ";__FPRCMP %u %u", &a, &b) == 2 && (a == kn || b == kn);
}

static void
pat_img_fpr_alias(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i + 3 < n; i++) {
        Line *a = &lines[i], *b = &lines[i + 1], *c = &lines[i + 2], *d = &lines[i + 3];
        char k[PH_TOK], s0[PH_TOK], s1[PH_TOK + 2];
        unsigned sn, kn;
        size_t j, e, back, rd[256], last = i + 3;
        int nrd = 0, ok = 1, form, noted = 0, in_cmp = 0, t;
        if (g_n_dpg && strcmp(a->mnem, "SEP") == 0 && i + 7 < n) {
            /* the global pointer's load: SEP #$20 / MX / LDA g+2 / STA r+2 /
             * REP #$20 / MX / LDA g / STA r */
            if (strcmp(a->operand, "#$20") || strcmp(b->mnem, "MX") ||
                strcmp(lines[i + 4].mnem, "REP") || strcmp(lines[i + 4].operand, "#$20") ||
                strcmp(lines[i + 5].mnem, "MX") || dp_global(lines[i + 6].operand) != 4)
                continue;
            for (t = 0; t < 8 && !lines[i + (size_t)t].dead && !lines[i + (size_t)t].label[0]; t++) ;
            if (t < 8) continue;
            a = &lines[i + 2]; b = &lines[i + 3]; c = &lines[i + 6]; d = &lines[i + 7];
            last = i + 7;
        }
        if (a->dead || b->dead || c->dead || d->dead) continue;
        if (a->label[0] || b->label[0] || c->label[0] || d->label[0]) continue;
        if (strcmp(a->mnem, "LDA") || strcmp(b->mnem, "STA") ||
            strcmp(c->mnem, "LDA") || strcmp(d->mnem, "STA")) continue;
        if (sscanf(d->operand, "_fcc_fpr%u", &kn) != 1) continue;
        if (dp_global(c->operand) == 4) {
            snprintf(s0, sizeof s0, "%s", c->operand);
            snprintf(s1, sizeof s1, "%s+2", c->operand);
        } else {
            if (sscanf(c->operand, "_fcc_img%u", &sn) != 1) continue;
            snprintf(s0, sizeof s0, "_fcc_img%u", sn);
            snprintf(s1, sizeof s1, "_fcc_img%u", sn + 1);
        }
        snprintf(k, sizeof k, "_fcc_fpr%u", kn);
        snprintf(g_al_lo, sizeof g_al_lo, "%s", k);
        snprintf(g_al_hi, sizeof g_al_hi, "%s+2", k);
        if (strcmp(c->operand, s0) || strcmp(a->operand, s1) ||
            strcmp(d->operand, g_al_lo) || strcmp(b->operand, g_al_hi)) continue;
        g_al_k0 = (kn == 0);
        /* a `*+N' skip may land past lines this deletes */
        for (back = i; back > 0 && back + 8 > i; back--)
            if (lines[back - 1].operand[0] == '*' &&
                !skip_lands_by(lines, n, back - 1, i)) { ok = 0; break; }
        if (!ok) continue;
        for (j = last + 1; j < n; j++) {
            Line *L = &lines[j];
            if (L->label[0]) break;
            if (!L->dead && fpr_dead_note(L, kn)) { noted = 1; break; }
            if (!L->dead && fpr_cmp_note(L, kn)) in_cmp = 1;
            if (L->dead || !L->mnem[0]) continue;
            if (in_cmp && L->mnem[0] == 'B' && strcmp(L->mnem, "BIT")) continue;
            if (strcmp(L->mnem, "DO") == 0) {          /* a frame gate: see through */
                size_t f;
                for (f = j + 1; f < n && strcmp(lines[f].mnem, "FIN"); f++) {
                    int fm;
                    if (lines[f].label[0] || is_control(lines[f].mnem) ||
                        names_reg(lines[f].operand, k, &fm) ||
                        names_reg(lines[f].operand, s0, &fm) ||
                        names_reg(lines[f].operand, s1, &fm))
                        break;
                }
                if (f >= n || strcmp(lines[f].mnem, "FIN")) break;
                j = f;
                continue;
            }
            if (writes_word(L, s0) || writes_word(L, s1)) break;
            if (names_reg(L->operand, k, &form)) {
                if (is_store_mn(L->mnem) && (form == 1 || form == 2)) break;
                if (form == 0 || is_rmw(L->mnem)) { ok = 0; break; }
                if (nrd >= 256) { ok = 0; break; }
                rd[nrd++] = j;
                continue;
            }
            if (is_helper_call(L)) continue;
            if (is_call(L) || is_control(L->mnem) ||
                strcmp(L->mnem, "ELSE") == 0 || strcmp(L->mnem, "FIN") == 0 ||
                insn_size_ub(L) < 0)
                break;
        }
        if (!ok || (in_cmp && !noted)) continue;
        e = j;
        g_dop_helpers_pass = 1;
        g_dop_note = (int)kn;
        ok = noted || (e < n && dead_on_paths(lines, n, e, 4, al_effect_lo) &&
                       dead_on_paths(lines, n, e, 4, al_effect_hi));
        g_dop_helpers_pass = 0;
        g_dop_note = -1;
        if (!ok)
            continue;
        for (j = 0; j < (size_t)nrd; j++) {
            Line *L = &lines[rd[j]];
            char op[PH_TOK + 8];
            names_reg(L->operand, k, &form);
            snprintf(op, sizeof op, form == 1 ? "%s" : form == 2 ? "%s" :
                                    form == 3 ? "[%s]" : "[%s],Y",
                     form == 2 ? s1 : s0);
            set_insn(L, L->mnem, op);
        }
        for (j = i; j <= last; j++)
            if (&lines[j] != c) lines[j].dead = 1;     /* c keeps A = offset */
        i = last;
    }
}

/* --- a global pointer's register copy, read in place -------------------------
 *
 * A pointer in a global reaches a comparison through a register too:
 *
 *      SEP #$20 / LDA g+2 / STA _fcc_fpr{k}+2 / REP #$20 / LDA g / STA _fcc_fpr{k}
 *
 * A reader that takes the register's value, `CMP _fcc_fpr{k}' or `SBC
 * _fcc_fpr{k}+2', can take the global's instead, and the copy goes, all but
 * the `LDA g' that leaves the offset in A.  The readers taken are the ones up
 * to the register's next write or anything that could store to the global: a
 * line naming it other than to read it, a store through a pointer, a call, a
 * label or a branch.  A reader that goes THROUGH the register keeps the copy,
 * the global not being a direct-page pointer.  The register must then be
 * free, by the emitter's note or on every path. */
static int
is_plain_symbol(const char *op)
{
    const char *p = op;
    if (!(isalpha((unsigned char)*p) || *p == '_')) return 0;
    for (; *p; p++)
        if (!(isalnum((unsigned char)*p) || *p == '_')) return 0;
    return strncmp(op, "_fcc_", 5) != 0;
}

static void
pat_glob_fpr_alias(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i + 7 < n; i++) {
        Line *l = &lines[i];
        char k[PH_TOK], g0[PH_TOK], g2[PH_TOK + 8];
        unsigned kn;
        size_t j, e, back, rd[64];
        int nrd = 0, ok = 1, form, noted = 0, in_cmp = 0, t;
        for (t = 0; t < 8; t++)
            if (l[t].dead || l[t].label[0]) break;
        if (t < 8) continue;
        if (strcmp(l[0].mnem, "SEP") || strcmp(l[0].operand, "#$20") ||
            strcmp(l[1].mnem, "MX")  ||
            strcmp(l[2].mnem, "LDA") || strcmp(l[3].mnem, "STA") ||
            strcmp(l[4].mnem, "REP") || strcmp(l[4].operand, "#$20") ||
            strcmp(l[5].mnem, "MX")  ||
            strcmp(l[6].mnem, "LDA") || strcmp(l[7].mnem, "STA")) continue;
        if (!is_plain_symbol(l[6].operand) ||
            sscanf(l[7].operand, "_fcc_fpr%u", &kn) != 1) continue;
        snprintf(g0, sizeof g0, "%s", l[6].operand);
        snprintf(g2, sizeof g2, "%s+2", g0);
        snprintf(k, sizeof k, "_fcc_fpr%u", kn);
        snprintf(g_al_lo, sizeof g_al_lo, "%s", k);
        snprintf(g_al_hi, sizeof g_al_hi, "%s+2", k);
        if (strcmp(l[2].operand, g2) || strcmp(l[3].operand, g_al_hi) ||
            strcmp(l[7].operand, g_al_lo)) continue;
        g_al_k0 = (kn == 0);
        for (back = i; back > 0 && back + 8 > i; back--)
            if (lines[back - 1].operand[0] == '*' &&
                !skip_lands_by(lines, n, back - 1, i)) { ok = 0; break; }
        if (!ok) continue;
        for (j = i + 8; j < n; j++) {
            Line *L = &lines[j];
            if (L->label[0]) break;
            if (!L->dead && fpr_dead_note(L, kn)) { noted = 1; break; }
            if (!L->dead && fpr_cmp_note(L, kn)) in_cmp = 1;
            if (L->dead || !L->mnem[0]) continue;
            if (in_cmp && L->mnem[0] == 'B' && strcmp(L->mnem, "BIT")) continue;
            if (names_reg(L->operand, k, &form)) {
                if (is_store_mn(L->mnem) && (form == 1 || form == 2)) break;
                if ((form != 1 && form != 2) || is_rmw(L->mnem) ||
                    !reads_mem(L->mnem) || strcmp(L->mnem, "PEI") == 0 ||
                    nrd >= 64) { ok = 0; break; }
                rd[nrd++] = j;
                continue;
            }
            if (names_reg(L->operand, g0, &form)) {
                if ((form == 1 || form == 2) && reads_mem(L->mnem) &&
                    !is_rmw(L->mnem)) continue;
                break;
            }
            if ((is_store_mn(L->mnem) || is_rmw(L->mnem)) &&
                (strchr(L->operand, '[') || strchr(L->operand, '('))) break;
            if (is_call(L) || is_control(L->mnem) || insn_size_ub(L) < 0 ||
                strcmp(L->mnem, "DO") == 0 || strcmp(L->mnem, "ELSE") == 0 ||
                strcmp(L->mnem, "FIN") == 0 || strcmp(L->mnem, "MVN") == 0 ||
                strcmp(L->mnem, "MVP") == 0)
                break;
        }
        if (!ok || nrd == 0 || (in_cmp && !noted)) continue;
        e = j;
        ok = noted || (e < n && dead_on_paths(lines, n, e, 4, al_effect_lo) &&
                       dead_on_paths(lines, n, e, 4, al_effect_hi));
        if (!ok) continue;
        for (j = 0; j < (size_t)nrd; j++) {
            Line *L = &lines[rd[j]];
            names_reg(L->operand, k, &form);
            set_insn(L, L->mnem, form == 2 ? g2 : g0);
        }
        for (t = 0; t < 8; t++)
            if (t != 6) l[t].dead = 1;                  /* l[6] keeps A = offset */
        i += 7;
    }
}


/* === code density (OpenTyrian: 11 code banks into 7) ========================
 *
 * Shapes the emitter writes everywhere, each a few bytes longer than it needs
 * to be, and each kept to where the shorter one is provably the same program:
 *
 *  D1  SEP #$20 / LDA x+2 / STA r+2 / REP #$20     ->  LDA x+2 / STA r+2
 *  D2  SEP #$20 / LDA #0  / STA r+2 / REP #$20     ->  STZ r+2
 *      r is a scratch pointer cell (_fcc_fpr{k}, _fcc_ptr, _fcc_fp), four bytes
 *      apart, whose fourth byte is padding nothing reads as part of the
 *      pointer -- the emitter itself already stores it as a word
 *      (emit_far_slot_fp's STZ _fcc_fp+2).  The word move also reads x+3,
 *      a read with no effect.  A and N/Z must be dead after, and M clear
 *      before (else dropping the REP would leave the code after narrow).
 *  D3  LDA #n / PHA                                ->  PEA n
 *  D4  STA r / PEI r+2 / PEI r                     ->  PEI r+2 / PHA
 *      when r's low word is dead after (a C call clobbers it; a return reads
 *      _fcc_fpr0).
 *  D5  TAY / LDA _fcc_long_hi / PHA / TYA / PHA    ->  PEI _fcc_long_hi / PHA
 *      when Y and N/Z are dead after.
 *  D6  a frame of 0 bytes: the prologue's SEC / SBC #0 / TCS and the
 *      epilogue's TSC / CLC / ADC #0 / TCS do nothing; they go.
 * All of them need M clear (16-bit A) where they stand, and none touches a
 * line a `*+N' skip may cross. */

/* The width the assembler holds at line i is the last MX above it in the
 * text, whatever labels lie between: Merlin's MX is lexical, and the emitter
 * keeps every label's width the same on every path into it. */
static int
m_clear_before(Line *lines, size_t n, size_t i)
{
    long j;
    (void)n;
    for (j = (long)i - 1; j >= 0; j--) {
        const Line *L = &lines[(size_t)j];
        if (L->dead || strcmp(L->mnem, "MX")) continue;
        return L->operand[0] == '%' && L->operand[1] == '0';
    }
    return 0;
}

/* No `*+N' skip in the few lines above `i' lands past it. */
static int
no_skip_across(Line *lines, size_t n, size_t i)
{
    size_t back;
    for (back = i; back > 0 && back + 8 > i; back--)
        if (lines[back - 1].operand[0] == '*' &&
            !skip_lands_by(lines, n, back - 1, i))
            return 0;
    return 1;
}

static int
is_scratch_ptr(const char *op, char *base, size_t bl)
{
    unsigned k;
    char tail[8];
    if (sscanf(op, "_fcc_fpr%u%7s", &k, tail) == 2 && strcmp(tail, "+2") == 0) {
        snprintf(base, bl, "_fcc_fpr%u", k);
        return 1;
    }
    if (strcmp(op, "_fcc_ptr+2") == 0) { snprintf(base, bl, "_fcc_ptr"); return 1; }
    if (strcmp(op, "_fcc_fp+2") == 0)  { snprintf(base, bl, "_fcc_fp"); return 1; }
    return 0;
}

static int
y_effect(const Line *L)
{
    static const char *const r[] = {
        "TYA","TYX","STY","PHY","CPY","INY","DEY","MVN","MVP", NULL
    };
    static const char *const w[] = { "LDY","TAY","TXY","PLY", NULL };
    if (mn_is(L->mnem, r) || strstr(L->operand, ",Y") || strstr(L->operand, ",y"))
        return C_READ;
    if (mn_is(L->mnem, w)) return C_WRITE;
    if (is_helper_call(L)) return C_READ;       /* a helper may take Y */
    if (is_call(L)) return C_WRITE;             /* a C call: arguments on the stack */
    if (strncmp(L->mnem, "FGX2_", 5) == 0) return C_READ;
    return C_NONE;
}

/* Next live, unlabeled, real instruction at or after `from', or -1. */
static long
next_real(Line *lines, size_t n, size_t from)
{
    size_t j;
    for (j = from; j < n; j++) {
        if (lines[j].dead) continue;
        if (!lines[j].mnem[0]) { if (lines[j].label[0]) return -1; continue; }
        if (lines[j].label[0]) return -1;
        return (long)j;
    }
    return -1;
}

static int
is_zero_imm(const char *op)
{
    return strcmp(op, "#0") == 0 || strcmp(op, "#$00") == 0 ||
           strcmp(op, "#$0000") == 0;
}

static int
plain_imm(const char *op)
{
    const char *p = op;
    if (*p++ != '#') return 0;
    if (*p == '$') {
        p++;
        if (!*p) return 0;
        for (; *p; p++) if (!isxdigit((unsigned char)*p)) return 0;
        return 1;
    }
    if (*p == '-') p++;
    if (!*p) return 0;
    for (; *p; p++) if (!isdigit((unsigned char)*p)) return 0;
    return 1;
}

static long
frame_size_of(Line *lines, size_t n, const char *fn, const char *what)
{
    char want[PH_TOK + 16];
    size_t j;
    snprintf(want, sizeof want, "%s_%s", fn, what);
    for (j = 0; j < n; j++)
        if (strcmp(lines[j].label, want) == 0 && strcmp(lines[j].mnem, "EQU") == 0)
            return strtol(lines[j].operand, NULL, 10);
    return -1;
}

static void
pat_density(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        Line *a = &lines[i];
        long j1, j2, j3, j4, j5;
        char base[PH_TOK];
        if (a->dead || a->label[0] || !a->mnem[0]) continue;

        /* D1 / D2 */
        if (strcmp(a->mnem, "SEP") == 0 && strcmp(a->operand, "#$20") == 0) {
            long mx1 = mx_after(lines, n, i);
            if (mx1 < 0 || strcmp(lines[mx1].operand, "%10")) continue;
            j1 = next_real(lines, n, (size_t)mx1 + 1);
            if (j1 < 0) continue;
            j2 = next_real(lines, n, (size_t)j1 + 1);
            if (j2 < 0) continue;
            j3 = next_real(lines, n, (size_t)j2 + 1);
            if (j3 < 0) continue;
            if (strcmp(lines[j1].mnem, "PHB") == 0 && strcmp(lines[j2].mnem, "PLA") == 0 &&
                strcmp(lines[j3].mnem, "STA") == 0) {
                /* D7  SEP #$20 / PHB / PLA / STA r+2 / REP #$20
                 *  -> PHB / PHB / PLA / STA r+2: the bank byte twice, pulled
                 *     as a word; r+3 (padding) gets the second copy. */
                long j6 = next_real(lines, n, (size_t)j3 + 1), mx2;
                if (j6 < 0 || strcmp(lines[j6].mnem, "REP") ||
                    strcmp(lines[j6].operand, "#$20")) continue;
                mx2 = mx_after(lines, n, (size_t)j6);
                if (mx2 < 0 || strcmp(lines[mx2].operand, "%00")) continue;
                if (!is_scratch_ptr(lines[j3].operand, base, sizeof base)) continue;
                if (!m_clear_before(lines, n, i) || !no_skip_across(lines, n, i)) continue;
                if (!dead_a_after(lines, n, (size_t)mx2) ||
                    !nz_dead_after(lines, n, (size_t)mx2)) continue;
                set_insn(a, "PHB", "");
                lines[mx1].dead = 1;
                lines[j6].dead = 1;
                lines[mx2].dead = 1;
                continue;
            }
            if (strcmp(lines[j1].mnem, "LDA") || strcmp(lines[j2].mnem, "STA") ||
                strcmp(lines[j3].mnem, "REP") || strcmp(lines[j3].operand, "#$20"))
                continue;
            {
                long mx2 = mx_after(lines, n, (size_t)j3);
                if (mx2 < 0 || strcmp(lines[mx2].operand, "%00")) continue;
                if (!is_scratch_ptr(lines[j2].operand, base, sizeof base)) continue;
                if (!m_clear_before(lines, n, i) || !no_skip_across(lines, n, i)) continue;
                if (!dead_a_after(lines, n, (size_t)mx2) ||
                    !nz_dead_after(lines, n, (size_t)mx2)) continue;
                if (is_zero_imm(lines[j1].operand)) {                   /* D2 */
                    set_insn(&lines[j2], "STZ", lines[j2].operand);
                    lines[j1].dead = 1;
                } else {                                                /* D1 */
                    const char *x = lines[j1].operand;
                    size_t xl = strlen(x);
                    char xb[PH_TOK];
                    if (xl < 3 || strcmp(x + xl - 2, "+2")) continue;
                    snprintf(xb, sizeof xb, "%.*s", (int)(xl - 2), x);
                    if (!is_plain_symbol(xb) &&
                        strncmp(xb, "_fcc_img", 8) && strncmp(xb, "_fcc_fpr", 8))
                        continue;
                }
                a->dead = 1;
                lines[mx1].dead = 1;
                lines[j3].dead = 1;
                lines[mx2].dead = 1;
            }
            continue;
        }

        /* D8: LDA #0 / STA m  ->  STZ m   (also across SEP #$20 .. REP #$20) */
        if (strcmp(a->mnem, "LDA") == 0 && is_zero_imm(a->operand)) {
            long st, last;
            const char *op;
            j1 = next_real(lines, n, i + 1);
            if (j1 < 0) continue;
            st = j1; last = j1;
            if (strcmp(lines[j1].mnem, "SEP") == 0 && strcmp(lines[j1].operand, "#$20") == 0) {
                long mx1 = mx_after(lines, n, (size_t)j1), rp, mx2;
                if (mx1 < 0) continue;
                st = next_real(lines, n, (size_t)mx1 + 1);
                if (st < 0) continue;
                rp = next_real(lines, n, (size_t)st + 1);
                if (rp < 0 || strcmp(lines[rp].mnem, "REP") ||
                    strcmp(lines[rp].operand, "#$20")) continue;
                mx2 = mx_after(lines, n, (size_t)rp);
                if (mx2 < 0) continue;
                last = mx2;
            }
            if (strcmp(lines[st].mnem, "STA")) continue;
            op = lines[st].operand;
            if (!op[0] || strpbrk(op, "[(,#*") != NULL) continue;
            if (!(isalpha((unsigned char)op[0]) || op[0] == '_')) continue;
            if (!m_clear_before(lines, n, i) || !no_skip_across(lines, n, i)) continue;
            if (!dead_a_after(lines, n, (size_t)last) ||
                !nz_dead_after(lines, n, (size_t)last)) continue;
            set_insn(&lines[st], "STZ", op);
            a->dead = 1;
            continue;
        }

        /* D3: LDA #n / PHA */
        if (strcmp(a->mnem, "LDA") == 0 && plain_imm(a->operand)) {
            j1 = next_real(lines, n, i + 1);
            if (j1 < 0 || strcmp(lines[j1].mnem, "PHA")) continue;
            if (!m_clear_before(lines, n, i) || !no_skip_across(lines, n, i)) continue;
            if (!dead_a_after(lines, n, (size_t)j1) ||
                !nz_dead_after(lines, n, (size_t)j1)) continue;
            set_insn(&lines[j1], "PEA", a->operand + 1);
            a->dead = 1;
            continue;
        }

        /* D4: STA r / PEI r+2 / PEI r */
        if (strcmp(a->mnem, "STA") == 0 && strncmp(a->operand, "_fcc_fpr", 8) == 0) {
            unsigned kn;
            char hi[PH_TOK + 4];
            if (sscanf(a->operand, "_fcc_fpr%u", &kn) != 1) continue;
            snprintf(base, sizeof base, "_fcc_fpr%u", kn);
            if (strcmp(a->operand, base)) continue;
            snprintf(hi, sizeof hi, "%s+2", base);
            j1 = next_real(lines, n, i + 1);
            if (j1 < 0) continue;
            j2 = next_real(lines, n, (size_t)j1 + 1);
            if (j2 < 0) continue;
            if (strcmp(lines[j1].mnem, "PEI") || strcmp(lines[j1].operand, hi) ||
                strcmp(lines[j2].mnem, "PEI") || strcmp(lines[j2].operand, base))
                continue;
            if (!m_clear_before(lines, n, i) || !no_skip_across(lines, n, i)) continue;
            snprintf(g_al_lo, sizeof g_al_lo, "%s", base);
            g_al_k0 = (kn == 0);
            if (!dead_on_paths(lines, n, (size_t)j2 + 1, 4, al_effect_lo)) continue;
            a->dead = 1;
            set_insn(&lines[j2], "PHA", "");
            continue;
        }

        /* D5: TAY / LDA _fcc_long_hi / PHA / TYA / PHA */
        if (strcmp(a->mnem, "TAY") == 0) {
            j1 = next_real(lines, n, i + 1);
            if (j1 < 0) continue;
            j2 = next_real(lines, n, (size_t)j1 + 1);
            if (j2 < 0) continue;
            j3 = next_real(lines, n, (size_t)j2 + 1);
            if (j3 < 0) continue;
            j4 = next_real(lines, n, (size_t)j3 + 1);
            if (j4 < 0) continue;
            if (strcmp(lines[j1].mnem, "LDA") || strcmp(lines[j1].operand, "_fcc_long_hi") ||
                strcmp(lines[j2].mnem, "PHA") || strcmp(lines[j3].mnem, "TYA") ||
                strcmp(lines[j4].mnem, "PHA"))
                continue;
            if (!m_clear_before(lines, n, i) || !no_skip_across(lines, n, i)) continue;
            if (!nz_dead_after(lines, n, (size_t)j4) ||
                !dead_on_paths(lines, n, (size_t)j4 + 1, 4, y_effect)) continue;
            a->dead = 1;
            set_insn(&lines[j1], "PEI", "_fcc_long_hi");
            lines[j2].dead = 1;
            lines[j3].dead = 1;
            continue;
        }

        /* D6, epilogue: TSC / CLC / ADC #f_FRAMESIZE / TCS with the frame 0 */
        if (strcmp(a->mnem, "TSC") == 0) {
            const char *op;
            size_t ol;
            char fn[PH_TOK];
            j1 = next_real(lines, n, i + 1);
            if (j1 < 0) continue;
            j2 = next_real(lines, n, (size_t)j1 + 1);
            if (j2 < 0) continue;
            j3 = next_real(lines, n, (size_t)j2 + 1);
            if (j3 < 0) continue;
            op = lines[j2].operand;
            ol = strlen(op);
            if (strcmp(lines[j1].mnem, "CLC") || strcmp(lines[j2].mnem, "ADC") ||
                strcmp(lines[j3].mnem, "TCS") || op[0] != '#' || ol < 12 ||
                strcmp(op + ol - 10, "_FRAMESIZE"))
                continue;
            snprintf(fn, sizeof fn, "%.*s", (int)(ol - 11), op + 1);
            if (frame_size_of(lines, n, fn, "FRAMESIZE") != 0) continue;
            j4 = next_real(lines, n, (size_t)j3 + 1);       /* PLA: A is set again */
            if (j4 < 0 || strcmp(lines[j4].mnem, "PLA")) continue;
            if (!no_skip_across(lines, n, i)) continue;
            /* the carry ADC wrote: the rest of the epilogue does not read it */
            if (!carry_dead_after(lines, n, (size_t)j3)) continue;
            a->dead = lines[j1].dead = lines[j2].dead = lines[j3].dead = 1;
            continue;
        }

        /* D6, prologue: SEC / SBC #f_FRAMESIZE / DO f_STKGUARD..FIN / f_stkok TCS */
        if (strcmp(a->mnem, "SEC") == 0) {
            const char *op;
            size_t ol;
            char fn[PH_TOK];
            j1 = next_real(lines, n, i + 1);
            if (j1 < 0 || strcmp(lines[j1].mnem, "SBC")) continue;
            op = lines[j1].operand;
            ol = strlen(op);
            if (op[0] != '#' || ol < 12 || strcmp(op + ol - 10, "_FRAMESIZE")) continue;
            snprintf(fn, sizeof fn, "%.*s", (int)(ol - 11), op + 1);
            if (frame_size_of(lines, n, fn, "FRAMESIZE") != 0 ||
                frame_size_of(lines, n, fn, "STKGUARD") != 0) continue;
            /* DO f_STKGUARD .. FIN, then the labeled TCS */
            j2 = (long)j1 + 1;
            while ((size_t)j2 < n && (lines[j2].dead || !lines[j2].mnem[0])) j2++;
            if ((size_t)j2 >= n) continue;
            j5 = j2;
            if (strcmp(lines[j2].mnem, "DO") == 0) {     /* else pat_frame_gates had it */
                j3 = j2;
                while ((size_t)j3 < n && strcmp(lines[j3].mnem, "FIN")) j3++;
                if ((size_t)j3 >= n) continue;
                j5 = j3 + 1;
            }
            while ((size_t)j5 < n && (lines[j5].dead || !lines[j5].mnem[0])) j5++;
            if ((size_t)j5 >= n || strcmp(lines[j5].mnem, "TCS")) continue;
            {
                long s2 = next_real(lines, n, (size_t)j5 + 1);
                if (s2 < 0 || strcmp(lines[s2].mnem, "STA") ||
                    strcmp(lines[s2].operand, "_fcc_fb")) continue;
                /* the carry SEC / SBC left: nothing after reads it unwritten */
                if (!carry_dead_after(lines, n, (size_t)j5)) continue;
            }
            a->dead = 1;
            lines[j1].dead = 1;
            /* keep the label (the dead guard names it); drop the TCS */
            if (lines[j5].label[0]) {
                char lb[PH_TOK];
                snprintf(lb, sizeof lb, "%s", lines[j5].label);
                free(lines[j5].raw);
                lines[j5].raw = dup_range(lb, strlen(lb));
                parse_fields(&lines[j5]);
            } else {
                lines[j5].dead = 1;
            }
            continue;
        }
    }
}


/* === frames ================================================================
 *
 * Every function is recorded with the whole frame: the caller's _fcc_fb
 * pushed, _fcc_fb = S + 1, and both undone at each return.  _fcc_fb is there
 * for `&local' alone (`LDA _fcc_fb / CLC / ADC #n'), which most functions
 * never form: locals and parameters are `n,S'.  This pass takes a frame base
 * nothing reads out of a function,
 *
 *      PEI _fcc_fb ... STA _fcc_fb / INC _fcc_fb ... PLA / STA _fcc_fb
 *
 * and lowers its parameters' `N+f_FRAMESIZE' by the two bytes no longer
 * pushed (the `b=' of stack_check.py's note with them).  A callee that leaves
 * _fcc_fb alone preserves it, so a caller that does form an address still
 * finds its own; setjmp's copy is the nearest such caller's, as before.
 *
 * With the seed gone nothing needs S in A, and a frame of one or two words
 * whose guard is off is pushed and pulled by the word:
 *
 *      TSC / SEC / SBC #f_FRAMESIZE / f_stkok TCS   ->  PHA / f_stkok
 *      TAY / TSC / CLC / ADC #f_FRAMESIZE / TCS / PLA / STA img / TYA / RTL
 *                                       ->  PLX / PLX / STX img / RTL
 *
 * A then holds the return value throughout.  X and Y belong to the callee.
 * The last word on what a function looks like is stack_check.py's: it counts
 * what the prologue pushes and what each return pulls. */

#define FR_MAXRET 512

/* Is the identifier `id' in the line's code (not its comment)?  Its offset
 * from `from', or -1. */
static long
fr_find(const char *raw, const char *id, size_t from)
{
    size_t l = strlen(id), i, end;
    const char *sc = strchr(raw, ';');
    end = sc ? (size_t)(sc - raw) : strlen(raw);
    for (i = from; i + l <= end; i++) {
        if (strncmp(raw + i, id, l)) continue;
        if (i > 0 && (isalnum((unsigned char)raw[i - 1]) || raw[i - 1] == '_')) continue;
        if (isalnum((unsigned char)raw[i + l]) || raw[i + l] == '_') continue;
        return (long)i;
    }
    return -1;
}

/* `N+f_FRAMESIZE' at each mention of `fs' in the line: 1 if every mention has
 * that form with N >= 6, and with `by', N is lowered by it (and the b= of the
 * line's stack_check note). */
static int
fr_param_refs(Line *L, const char *fs, int by)
{
    long at;
    size_t from = 0, l = strlen(fs);
    while ((at = fr_find(L->raw, fs, from)) >= 0) {
        size_t d = (size_t)at;
        long v;
        if (d < 2 || L->raw[d - 1] != '+') return 0;
        d--;
        while (d > 0 && isdigit((unsigned char)L->raw[d - 1])) d--;
        if (d == (size_t)at - 1) return 0;
        if (d > 0 && (isalnum((unsigned char)L->raw[d - 1]) || strchr("_+-$%", L->raw[d - 1])))
            return 0;
        v = strtol(L->raw + d, NULL, 10);
        if (v < 6) return 0;
        if (by) {
            char  *r = malloc(strlen(L->raw) + 1);
            size_t w;
            if (!r) return 0;
            w = (size_t)sprintf(r, "%.*s%ld", (int)d, L->raw, v - by);
            strcpy(r + w, L->raw + at - 1);
            free(L->raw);
            L->raw = r;
            from = w + 1 + l;
        } else
            from = (size_t)at + l;
    }
    if (by) {
        char *b = strstr(L->raw, "; fccstk d="), *e, lab[PH_TOK];
        if (b && (b = strstr(b, " b=")) != NULL && (e = strstr(b, " fs")) != NULL) {
            long v = strtol(b + 3, NULL, 10);
            char *r = malloc(strlen(L->raw) + 1);
            if (r) {
                sprintf(r, "%.*s b=%ld%s", (int)(b - L->raw), L->raw, v - by, e);
                free(L->raw);
                L->raw = r;
            }
        }
        /* a sentinel or real label stays what it was */
        memcpy(lab, L->label, sizeof lab);
        parse_fields(L);
        memcpy(L->label, lab, sizeof lab);
    }
    return 1;
}

static int
fr_is(const Line *L, const char *mn, const char *op)
{
    return strcmp(L->mnem, mn) == 0 && strcmp(L->operand, op) == 0;
}

/* `#f_FRAMESIZE' or `#f_FRAMESIZE-n': n, or -1. */
static long
fr_size_op(const char *op, const char *fs)
{
    size_t l = strlen(fs);
    if (op[0] != '#' || strncmp(op + 1, fs, l)) return -1;
    op += 1 + l;
    if (*op == '\0') return 0;
    if (*op != '-' || !isdigit((unsigned char)op[1])) return -1;
    return strtol(op + 1, NULL, 10);
}

static void
fr_function(Line *lines, size_t n, size_t s, size_t e)
{
    char   fn[PH_TOK], fs[PH_TOK + 16], lab[PH_TOK + 16], bandx[PH_TOK + 16];
    struct { long tay, tsc, brl, pull, npull, fb, tya; } r[FR_MAXRET];
    size_t i;
    long   j, k, pei, ok = -1, seed = -1, inc = -1, frame, guard, sub, tail = -1;
    long   ptsc = -1, psec = -1, psbc = -1, words;
    int    nr = 0, band = 0, used = 0, soft = 0, small, t;

    snprintf(fn, sizeof fn, "%s", lines[s].label);
    if (strlen(fn) + 14 >= PH_TOK) return;       /* its operands may be cut */
    snprintf(fs, sizeof fs, "%s_FRAMESIZE", fn);
    snprintf(bandx, sizeof bandx, "%s_bandx", fn);

    /* ---- the prologue: PEI _fcc_fb, the band, the locals, the seed */
    pei = next_real(lines, n, s + 1);
    if (pei < 0 || (size_t)pei >= e || !fr_is(&lines[pei], "PEI", "_fcc_fb")) return;
    j = next_real(lines, n, (size_t)pei + 1);
    while (j >= 0 && strcmp(lines[j].mnem, "PEI") == 0 &&
           strncmp(lines[j].operand, "_fcc_img", 8) == 0) {
        band++;
        j = next_real(lines, n, (size_t)j + 1);
    }
    if (j < 0 || strcmp(lines[j].mnem, "TSC")) return;
    ptsc = j;
    j = next_real(lines, n, (size_t)j + 1);          /* -1: f_stkok, with no locals */
    if (j >= 0 && strcmp(lines[j].mnem, "SEC") == 0) {
        psec = j;
        j = next_real(lines, n, (size_t)j + 1);
        if (j < 0 || strcmp(lines[j].mnem, "SBC") ||
            fr_size_op(lines[j].operand, fs) != 2 * band) return;
        psbc = j;
    }
    snprintf(lab, sizeof lab, "%s_stkok", fn);
    for (i = (size_t)ptsc + 1; i < e; i++)
        if (!lines[i].dead && strcmp(lines[i].label, lab) == 0) { ok = (long)i; break; }
    if (ok < 0) return;
    if (lines[ok].mnem[0] && strcmp(lines[ok].mnem, "TCS")) return;
    if ((psbc >= 0) != (lines[ok].mnem[0] != '\0')) return;
    seed = next_real(lines, n, (size_t)ok + 1);
    if (seed < 0 || !fr_is(&lines[seed], "STA", "_fcc_fb")) return;
    inc = next_real(lines, n, (size_t)seed + 1);
    if (inc < 0 || !fr_is(&lines[inc], "INC", "_fcc_fb")) return;

    frame = frame_size_of(lines, n, fn, "FRAMESIZE");
    guard = frame_size_of(lines, n, fn, "STKGUARD");
    sub = frame - 2 * band;                      /* the locals' bytes */
    if (frame < 0 || guard < 0 || sub < 0 || (psbc < 0 && sub != 0)) return;

    /* ---- the returns, and every other mention of _fcc_fb and FRAMESIZE */
    for (i = (size_t)inc + 1; i < e; i++) {
        Line *L = &lines[i];
        if (L->dead || !L->mnem[0]) {
            if (!L->dead && strcmp(L->label, bandx) == 0) tail = (long)i;
            continue;
        }
        if (strstr(L->raw, "_SOFTSIZE")) soft = 1;
        if (fr_is(L, "STA", "_fcc_fb")) {
            /* PLA / STA _fcc_fb / TYA / RTL */
            long a = (long)i, y, x;
            while (--a > inc && (lines[a].dead || !lines[a].mnem[0]))
                if (!lines[a].dead && lines[a].label[0]) return;
            if (a <= inc || strcmp(lines[a].mnem, "PLA") || lines[a].label[0] || L->label[0])
                return;
            y = next_real(lines, n, i + 1);
            if (y < 0 || strcmp(lines[y].mnem, "TYA")) return;
            x = next_real(lines, n, (size_t)y + 1);
            if (x < 0 || (strcmp(lines[x].mnem, "RTL") && strcmp(lines[x].mnem, "RTS"))) return;
            if (nr >= FR_MAXRET) return;
            r[nr].fb = a;
            r[nr].tya = y;
            r[nr].brl = -1;
            nr++;
        } else if (fr_find(L->raw, "_fcc_fb", 0) >= 0) {
            used = 1;
        }
    }
    if (used || nr == 0) return;
    /* a function with a shared tail has the one return */
    if (tail >= 0 && nr != 1) return;
    for (i = (size_t)inc + 1; i < e; i++) {
        Line *L = &lines[i];
        if (L->dead || !L->mnem[0]) continue;
        if (fr_find(L->raw, fs, 0) < 0) continue;
        if (strcmp(L->label, fs) == 0) continue;                     /* the EQU */
        if (strcmp(L->mnem, "ADC") == 0 && fr_size_op(L->operand, fs) == 2 * band) continue;
        if (!fr_param_refs(L, fs, 0)) return;
    }

    /* ---- what each return pulls: back from the PLA of _fcc_fb over the band
     * and the ADC that frees the locals, to the TAY */
    small = guard == 0 && !soft && sub <= 4;
    for (t = 0; t < nr; t++) {
        long at = r[t].fb;
        int  b;
        r[t].tay = r[t].tsc = -1;
        r[t].pull = at;
        for (b = 0; b < band; b++) {
            long st = at, pl;
            while (--st > inc && (lines[st].dead || !lines[st].mnem[0]))
                if (!lines[st].dead && lines[st].label[0]) return;
            pl = st;
            while (--pl > inc && (lines[pl].dead || !lines[pl].mnem[0]))
                if (!lines[pl].dead && lines[pl].label[0]) return;
            if (pl <= inc || strcmp(lines[st].mnem, "STA") ||
                strncmp(lines[st].operand, "_fcc_img", 8) || strcmp(lines[pl].mnem, "PLA"))
                return;
            at = pl;
        }
        r[t].pull = at;
    }
    /* the frees: each ADC #f_FRAMESIZE[-n], TSC / CLC before it, TCS after,
     * then the pulls of some return, or the shared tail's label */
    if (psbc >= 0) {
        int nfree = 0;                 /* a frame of no locals may have none */
        for (i = (size_t)inc + 1; i < e; i++) {
            long c, p, x, nx;
            if (lines[i].dead || strcmp(lines[i].mnem, "ADC") ||
                fr_size_op(lines[i].operand, fs) != 2 * band) continue;
            c = (long)i;
            do c--; while (c > inc && lines[c].dead);
            p = c;
            do p--; while (p > inc && lines[p].dead);
            x = next_real(lines, n, i + 1);
            if (c <= inc || p <= inc || strcmp(lines[c].mnem, "CLC") ||
                strcmp(lines[p].mnem, "TSC") || x < 0 || strcmp(lines[x].mnem, "TCS")) return;
            if (lines[p].label[0] || lines[c].label[0] || lines[i].label[0]) return;
            nx = next_real(lines, n, (size_t)x + 1);
            for (t = 0; t < nr; t++)
                if (r[t].pull == nx) break;
            if (nx < 0 || t == nr) return;
            r[t].tsc = p;
            nfree++;
        }
        if (nfree != nr && !(sub == 0 && nfree == 0)) return;
    }
    /* the TAY of each: right before the free, or before the branch to the
     * shared tail */
    if (small && tail < 0)
        for (t = 0; t < nr; t++) {
            long y = r[t].tsc >= 0 ? r[t].tsc : r[t].pull;
            do y--; while (y > inc && (lines[y].dead || (!lines[y].mnem[0] && !lines[y].label[0])));
            if (y <= inc || strcmp(lines[y].mnem, "TAY")) { small = 0; break; }
            r[t].tay = y;
        }
    if (small && tail >= 0)
        for (i = (size_t)inc + 1; i < e; i++) {
            long y;
            if (lines[i].dead) continue;
            if ((long)i == tail) {                    /* falls into the tail */
                y = (long)i;
                do y--; while (y > inc && (lines[y].dead || (!lines[y].mnem[0] && !lines[y].label[0])));
                if (y <= inc || strcmp(lines[y].mnem, "BRL") == 0 ||
                    strcmp(lines[y].mnem, "BRA") == 0) continue;
            } else {
                if (strcmp(lines[i].operand, bandx)) continue;
                if (strcmp(lines[i].mnem, "BRL") && strcmp(lines[i].mnem, "BRA")) { small = 0; break; }
                y = (long)i;
                do y--; while (y > inc && (lines[y].dead || (!lines[y].mnem[0] && !lines[y].label[0])));
            }
            if (y <= inc || strcmp(lines[y].mnem, "TAY") || lines[y].label[0]) { small = 0; break; }
        }
    /* nothing may count its way over a line that goes */
    for (t = 0; t < nr; t++)
        for (j = r[t].tay >= 0 ? r[t].tay : r[t].tsc >= 0 ? r[t].tsc : r[t].pull; j <= r[t].tya; j++)
            if (!lines[j].dead && lines[j].mnem[0] && !no_skip_across(lines, n, (size_t)j)) return;

    /* ==== nothing below fails ==== */
    lines[pei].dead = lines[seed].dead = lines[inc].dead = 1;
    for (i = (size_t)inc + 1; i < e; i++) {
        Line *L = &lines[i];
        if (L->dead || !L->mnem[0] || strcmp(L->label, fs) == 0) continue;
        if (fr_find(L->raw, fs, 0) < 0) continue;
        if (strcmp(L->mnem, "ADC") == 0 && fr_size_op(L->operand, fs) >= 0) continue;
        fr_param_refs(L, fs, 2);
    }
    words = sub / 2;
    if (guard == 0 && sub <= 4) {
        if (words > 0) set_insn(&lines[ptsc], "PHA", "");
        else           lines[ptsc].dead = 1;
        if (psbc >= 0) {
            if (words > 1) set_insn(&lines[psec], "PHA", "");
            else           lines[psec].dead = 1;
            lines[psbc].dead = 1;
            if (lines[ok].mnem[0]) {                  /* the label stays: the guard names it */
                char *d = dup_range(lab, strlen(lab));
                if (d) {
                    free(lines[ok].raw);
                    lines[ok].raw = d;
                    lines[ok].mnem[0] = lines[ok].operand[0] = '\0';
                }
            }
        }
    }
    for (t = 0; t < nr; t++) {
        long st;
        lines[r[t].fb].dead = 1;                      /* PLA / STA _fcc_fb */
        lines[next_real(lines, n, (size_t)r[t].fb + 1)].dead = 1;
        if (!small) continue;
        for (j = r[t].pull; j < r[t].fb; j++) {       /* the band, by X */
            if (lines[j].dead || !lines[j].mnem[0]) continue;
            st = next_real(lines, n, (size_t)j + 1);
            set_insn(&lines[j], "PLX", "");
            {
                char op[PH_TOK];
                snprintf(op, sizeof op, "%s", lines[st].operand);
                set_insn(&lines[st], "STX", op);
            }
            j = st;
        }
        if (r[t].tsc >= 0) {
            long c = next_real(lines, n, (size_t)r[t].tsc + 1);
            long a = next_real(lines, n, (size_t)c + 1), x = next_real(lines, n, (size_t)a + 1);
            if (words > 0) set_insn(&lines[r[t].tsc], "PLX", "");
            else           lines[r[t].tsc].dead = 1;
            if (words > 1) set_insn(&lines[c], "PLX", "");
            else           lines[c].dead = 1;
            lines[a].dead = lines[x].dead = 1;
        }
        lines[r[t].tya].dead = 1;
        if (r[t].tay >= 0) {
            if (lines[r[t].tay].label[0]) {
                char *d = dup_range(lines[r[t].tay].label, strlen(lines[r[t].tay].label));
                if (d) {
                    free(lines[r[t].tay].raw);
                    lines[r[t].tay].raw = d;
                    lines[r[t].tay].mnem[0] = '\0';
                }
            } else
                lines[r[t].tay].dead = 1;
        }
    }
    if (small && tail >= 0)
        for (i = (size_t)inc + 1; i <= (size_t)tail; i++) {
            if (lines[i].dead || ((long)i != tail && strcmp(lines[i].operand, bandx))) continue;
            k = (long)i;
            do k--; while (k > inc && (lines[k].dead || (!lines[k].mnem[0] && !lines[k].label[0])));
            if (k > inc && strcmp(lines[k].mnem, "TAY") == 0 && !lines[k].label[0]) lines[k].dead = 1;
        }
}

/* A parameter access is written twice, near (n,S) and far, and the assembler
 * picks: `DO N+f_FRAMESIZE/256 ... ELSE ... FIN'; so is the stack guard, `DO
 * f_STKGUARD ... FIN'.  Both constants are in the text by now, so the choice
 * is made here, and every pattern after this one reads straight code. */
static void
pat_frame_gates(Line *lines, size_t n)
{
    size_t i, j;
    long   els, fin;
    for (i = 0; i < n; i++) {
        char fn[PH_TOK], *u, *e;
        const char *o = lines[i].operand;
        long v, k = 0;
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "DO")) continue;
        if (strlen(o) + 1 >= PH_TOK) continue;           /* cut short */
        if (isdigit((unsigned char)o[0])) {
            k = strtol(o, &e, 10);
            if (*e != '+' || !(u = strstr(e, "_FRAMESIZE/256")) || strcmp(u, "_FRAMESIZE/256")) continue;
            snprintf(fn, sizeof fn, "%.*s", (int)(u - e - 1), e + 1);
            if ((v = frame_size_of(lines, n, fn, "FRAMESIZE")) < 0) continue;
            v = (k + v) / 256;
        } else {
            if (!(u = strstr((char *)o, "_STKGUARD")) || strcmp(u, "_STKGUARD")) continue;
            snprintf(fn, sizeof fn, "%.*s", (int)(u - o), o);
            if ((v = frame_size_of(lines, n, fn, "STKGUARD")) < 0) continue;
        }
        els = fin = -1;
        for (j = i + 1; j < n; j++) {
            if (lines[j].dead) continue;
            if (strcmp(lines[j].mnem, "DO") == 0) break;         /* they do not nest */
            if (strcmp(lines[j].mnem, "ELSE") == 0) els = (long)j;
            if (strcmp(lines[j].mnem, "FIN") == 0) { fin = (long)j; break; }
        }
        if (fin < 0) continue;
        if (els < 0) els = fin;
        for (j = i; j <= (size_t)fin; j++)
            if (j == i || j == (size_t)els || j == (size_t)fin ||
                (v ? j > (size_t)els : j < (size_t)els)) lines[j].dead = 1;
        i = (size_t)fin;
    }
}

static void
pat_frames(Line *lines, size_t n)
{
    size_t i, e;
    if (getenv("FCC_NO_FRAMES")) return;
    for (i = 0; i < n; i = e) {
        e = i + 1;
        if (lines[i].dead || strcmp(lines[i].mnem, "ENT") || !lines[i].label[0]) continue;
        while (e < n && (lines[e].dead || strcmp(lines[e].mnem, "ENT"))) e++;
        fr_function(lines, n, i, e);
    }
}


/* === constants and the scratch cell =======================================
 *
 * Three shapes the walker leaves, all in one block with M clear:
 *
 *  - a constant put through a stride: `player[0].x' scales its 0 at run time,
 *        LDA #7 / STA _fcc_tmp_b / ASL / ASL / CLC / ADC _fcc_tmp_b ...
 *    becomes LDA #n (pat_const_chain); and LDA #n / CLC / ADC m, with m a
 *    register, LDA m / CLC / ADC #n, or LDA m when n is 0;
 *  - an operand that goes by way of the cell with A kept in X,
 *        TAX / LDA m / STA _fcc_tmp_b / TXA / [CLC|SEC] / op _fcc_tmp_b
 *    becomes [CLC|SEC] / op m (pat_tmpb_operand);
 *  - the two operands changing places through the cell,
 *        TAX / LDA m / STA _fcc_tmp_b / TXA / LDX _fcc_tmp_b / STA _fcc_tmp_b / TXA
 *    is STA _fcc_tmp_b / LDA m, and STA _fcc_tmp_b / PLA / LDX _fcc_tmp_b /
 *    STA _fcc_tmp_b / TXA is PLX / STX _fcc_tmp_b (pat_tmpb_swap).
 *
 * What they leave otherwise -- X, the cell, the flags -- must be dead. */

/* `src's operand, comment and all (stack_check.py reads a slot's), on `L'. */
static int
set_insn_operand_of(Line *L, const char *mn, const Line *src)
{
    const char *p = src->raw;
    char *buf;
    size_t n;
    while (*p == ' ' || *p == '\t') p++;
    while (*p && *p != ' ' && *p != '\t') p++;
    while (*p == ' ' || *p == '\t') p++;
    n = strlen(p) + 40;
    if ((buf = malloc(n)) == NULL) return 0;
    snprintf(buf, n, "                %-7s %s", mn, p);
    free(L->raw);
    L->raw = buf;
    parse_fields(L);
    return 1;
}

/* As x_effect, but a return does not hand X on -- it is no part of a value,
 * and an epilogue pulls through it (pat_frames) -- and a call of a C function,
 * whose arguments are on the stack, loses it; setjmp and longjmp take theirs
 * in X. */
static int
x_effect_ret(const Line *L)
{
    if (is_return(L->mnem)) return C_NONE;
    if (strcmp(L->mnem, "FGX2_FARCALL") == 0 && !strstr(L->operand, "jmp")) return C_WRITE;
    return x_effect(L);
}

/* Y the same: caller-saved, and no part of a value. */
static int
y_effect_ret(const Line *L)
{
    if (is_return(L->mnem)) return C_NONE;
    if (strcmp(L->mnem, "FGX2_FARCALL") == 0 && !strstr(L->operand, "jmp")) return C_WRITE;
    return y_effect(L);
}

static int
x_dead_after(Line *lines, size_t n, size_t i)
{
    return dead_on_paths(lines, n, i + 1, 4, x_effect_ret);
}

static int
no_skips_over(Line *lines, size_t n, size_t a, size_t b)
{
    size_t i;
    for (i = a; i <= b; i++)
        if (!lines[i].dead && lines[i].mnem[0] && !no_skip_across(lines, n, i)) return 0;
    return 1;
}

static void
pat_const_chain(Line *lines, size_t n, int tmpb_ok)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long a, t = -1, j, last = -1, val = 0;
        int  c = -1, ops = 0, uses_t = 0, last_c = 1;
        size_t k;
        char op[24];
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "LDA") ||
            (a = imm16(lines[i].operand)) < 0) continue;
        if (!m_clear_before(lines, n, i)) continue;
        for (j = next_real(lines, n, i + 1); j >= 0; j = next_real(lines, n, (size_t)j + 1)) {
            const char *m = lines[j].mnem, *o = lines[j].operand;
            long v;
            int  arith = 1;
            if (strcmp(m, "STA") == 0 && strcmp(o, "_fcc_tmp_b") == 0) {
                t = a; uses_t = 1; continue;
            }
            if (strcmp(m, "CLC") == 0) { c = 0; last_c = 0; continue; }
            if (strcmp(m, "SEC") == 0) { c = 1; last_c = 0; continue; }
            if (!o[0] && strcmp(m, "ASL") == 0)      { c = (a >> 15) & 1; a = (a << 1) & 0xFFFF; }
            else if (!o[0] && strcmp(m, "LSR") == 0) { c = a & 1; a >>= 1; }
            else if (!o[0] && strcmp(m, "INC") == 0) { a = (a + 1) & 0xFFFF; arith = 0; }
            else if (!o[0] && strcmp(m, "DEC") == 0) { a = (a - 1) & 0xFFFF; arith = 0; }
            else {
                v = strcmp(o, "_fcc_tmp_b") == 0 ? t : imm16(o);
                if (v < 0) break;
                if (strcmp(m, "ADC") == 0 && c >= 0)      { a += v + c; c = a > 0xFFFF; a &= 0xFFFF; }
                else if (strcmp(m, "SBC") == 0 && c >= 0) { a += (v ^ 0xFFFF) + c; c = a > 0xFFFF; a &= 0xFFFF; }
                else if (strcmp(m, "AND") == 0) { a &= v; arith = 0; }
                else if (strcmp(m, "ORA") == 0) { a |= v; arith = 0; }
                else if (strcmp(m, "EOR") == 0) { a ^= v; arith = 0; }
                else break;
            }
            last = j; val = a; ops++;
            if (arith) last_c = 0;                   /* the carry is the chain's */
        }
        if (ops == 0) goto add;
        if (uses_t && !(tmpb_ok && tmpb_dead_after(lines, n, (size_t)last))) continue;
        if (!last_c && !(carry_dead_after(lines, n, (size_t)last) ||
                         dead_on_paths(lines, n, (size_t)last + 1, 4, carry_effect))) continue;
        if (!v_dead_after(lines, n, (size_t)last)) continue;
        if (!no_skips_over(lines, n, i, (size_t)last)) continue;
        for (k = i + 1; k <= (size_t)last; k++)
            if (lines[k].mnem[0]) lines[k].dead = 1;
        snprintf(op, sizeof op, "#%ld", val);
        set_insn(&lines[i], "LDA", op);
        a = val;
add:    {   /* LDA #n / CLC / ADC m */
            long cl = next_real(lines, n, i + 1), ad, st;
            unsigned r;
            char reg[PH_TOK];
            if (imm16(lines[i].operand) < 0) continue;
            a = imm16(lines[i].operand);
            if (cl < 0 || strcmp(lines[cl].mnem, "CLC")) continue;
            ad = next_real(lines, n, (size_t)cl + 1);
            if (ad < 0 || strcmp(lines[ad].mnem, "ADC")) continue;
            snprintf(reg, sizeof reg, "%s", lines[ad].operand);
            if (sscanf(reg, "_fcc_fpr%u", &r) != 1 && sscanf(reg, "_fcc_img%u", &r) != 1) continue;
            if (strpbrk(reg, "+,[(")) continue;
            if (!no_skips_over(lines, n, i, (size_t)ad)) continue;
            if (a != 0) {
                snprintf(op, sizeof op, "#%ld", a);
                set_insn(&lines[i], "LDA", reg);
                set_insn(&lines[ad], "ADC", op);
                continue;
            }
            if (!(carry_dead_after(lines, n, (size_t)ad) ||
                  dead_on_paths(lines, n, (size_t)ad + 1, 4, carry_effect)) ||
                !v_dead_after(lines, n, (size_t)ad)) continue;
            set_insn(&lines[i], "LDA", reg);
            lines[cl].dead = lines[ad].dead = 1;
            st = next_real(lines, n, (size_t)ad + 1);
            if (st >= 0 && strcmp(lines[st].mnem, "STA") == 0 && strcmp(lines[st].operand, reg) == 0 &&
                no_skip_across(lines, n, (size_t)st))
                lines[st].dead = 1;                  /* back where it came from */
        }
    }
}

static void
pat_tmpb_swap(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long s[7];
        int  k;
        if (lines[i].dead || lines[i].label[0]) continue;
        if (strcmp(lines[i].mnem, "TAX") == 0) {
            int z;
            s[0] = (long)i;
            for (k = 1; k < 6; k++)
                if ((s[k] = next_real(lines, n, (size_t)s[k - 1] + 1)) < 0) break;
            if (k < 6) continue;
            z = strcmp(lines[s[1]].mnem, "STZ") == 0;
            if (z) {
                if (!fr_is(&lines[s[1]], "STZ", "_fcc_tmp_b")) continue;
                s[6] = s[5]; s[5] = s[4]; s[4] = s[3]; s[3] = s[2]; s[2] = s[1];
            } else {
                if (strcmp(lines[s[1]].mnem, "LDA") || strstr(lines[s[1]].operand, "_fcc_tmp_b") ||
                    strstr(lines[s[1]].operand, ",X") || !fr_is(&lines[s[2]], "STA", "_fcc_tmp_b") ||
                    (s[6] = next_real(lines, n, (size_t)s[5] + 1)) < 0) continue;
            }
            if (!fr_is(&lines[s[3]], "TXA", "") || !fr_is(&lines[s[4]], "LDX", "_fcc_tmp_b") ||
                !fr_is(&lines[s[5]], "STA", "_fcc_tmp_b") || !fr_is(&lines[s[6]], "TXA", "")) continue;
            if (!m_clear_before(lines, n, i) || !x_dead_after(lines, n, (size_t)s[6]) ||
                !no_skips_over(lines, n, i, (size_t)s[6])) continue;
            if (z) {
                set_insn(&lines[s[2]], "LDA", "#0");
            } else {
                lines[s[2]].dead = 1;                /* s[1], the LDA, stays */
            }
            set_insn(&lines[i], "STA", "_fcc_tmp_b");
            lines[s[3]].dead = lines[s[4]].dead = lines[s[5]].dead = lines[s[6]].dead = 1;
        } else if (fr_is(&lines[i], "STA", "_fcc_tmp_b")) {
            s[0] = (long)i;
            for (k = 1; k < 5; k++)
                if ((s[k] = next_real(lines, n, (size_t)s[k - 1] + 1)) < 0) break;
            if (k < 5 || !fr_is(&lines[s[1]], "PLA", "") || !fr_is(&lines[s[2]], "LDX", "_fcc_tmp_b") ||
                !fr_is(&lines[s[3]], "STA", "_fcc_tmp_b") || !fr_is(&lines[s[4]], "TXA", "")) continue;
            if (!m_clear_before(lines, n, i) || !x_dead_after(lines, n, (size_t)s[4]) ||
                !nz_dead_after(lines, n, (size_t)s[4]) ||
                !no_skips_over(lines, n, i, (size_t)s[4])) continue;
            set_insn(&lines[i], "PLX", "");
            set_insn(&lines[s[1]], "STX", "_fcc_tmp_b");
            lines[s[2]].dead = lines[s[3]].dead = lines[s[4]].dead = 1;
        }
    }
}

/* `x > 0' of a signed x is 0 - x taken below zero, overflow and all:
 *      STA _fcc_tmp_b / LDA #0 / SEC / SBC _fcc_tmp_b / BVC l / EOR #$8000 /
 *      l / BPL t               ->   CMP #0 / BMI t / BEQ t
 *                    BMI t     ->   CMP #0 / BEQ *+4 / BPL t
 * with nothing left of the difference to read.  pat_cmp_zero_after_nz takes
 * the CMP where the value was just loaded. */
static void
pat_above_zero(Line *lines, size_t n)
{
    size_t i, j;
    for (i = 0; i < n; i++) {
        long s[6], l, b, t;
        int  k, refs = 0;
        char tgt[PH_TOK], mn[8];
        if (lines[i].dead || lines[i].label[0] || !fr_is(&lines[i], "STA", "_fcc_tmp_b")) continue;
        s[0] = (long)i;
        for (k = 1; k < 6; k++)
            if ((s[k] = next_real(lines, n, (size_t)s[k - 1] + 1)) < 0) break;
        if (k < 6 || strcmp(lines[s[1]].mnem, "LDA") || !is_zero_imm(lines[s[1]].operand) ||
            strcmp(lines[s[2]].mnem, "SEC") || !fr_is(&lines[s[3]], "SBC", "_fcc_tmp_b") ||
            strcmp(lines[s[4]].mnem, "BVC") || !fr_is(&lines[s[5]], "EOR", "#$8000")) continue;
        l = label_line(lines[s[4]].operand);
        for (j = (size_t)s[5] + 1; j < n && (lines[j].dead || (!lines[j].mnem[0] && !lines[j].label[0])); j++) ;
        if (l < 0 || (size_t)l != j || lines[l].mnem[0]) continue;
        for (j = 0; j < n; j++)
            if (!lines[j].dead && strcmp(lines[j].operand, lines[l].label) == 0) refs++;
        if (refs != 1) continue;
        b = next_real(lines, n, (size_t)l + 1);
        if (b < 0 || (strcmp(lines[b].mnem, "BPL") && strcmp(lines[b].mnem, "BMI")) ||
            lines[b].operand[0] == '*' || (t = label_line(lines[b].operand)) < 0) continue;
        if (!m_clear_before(lines, n, i) || !tmpb_dead_after(lines, n, (size_t)b) ||
            !no_skips_over(lines, n, i, (size_t)b)) continue;
        /* A, the carry and V on both ways out */
        if (!dead_on_paths(lines, n, (size_t)b + 1, 4, a_effect) ||
            !dead_on_paths(lines, n, (size_t)t, 4, a_effect) ||
            !dead_on_paths(lines, n, (size_t)b + 1, 4, carry_effect) ||
            !dead_on_paths(lines, n, (size_t)t, 4, carry_effect)) continue;
        snprintf(tgt, sizeof tgt, "%s", lines[b].operand);
        snprintf(mn, sizeof mn, "%s", lines[b].mnem);
        set_insn(&lines[i], "CMP", "#0");
        if (strcmp(mn, "BPL") == 0) {
            set_insn(&lines[s[1]], "BMI", tgt);
            set_insn(&lines[s[2]], "BEQ", tgt);
        } else {
            set_insn(&lines[s[1]], "BEQ", "*+4");
            set_insn(&lines[s[2]], "BPL", tgt);
        }
        lines[s[3]].dead = lines[s[4]].dead = lines[s[5]].dead = lines[b].dead = 1;
        i = (size_t)b;
    }
}

/* LDA #n / CLC / ADC #sym -> LDA #sym+n.  Last: pat_elem_cse knows an
 * element's address by the longer form. */
static void
pat_sym_offset(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long v, c, a;
        char op[PH_TOK + 8];
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "LDA") ||
            (v = imm16(lines[i].operand)) < 0) continue;
        if ((c = next_real(lines, n, i + 1)) < 0 || strcmp(lines[c].mnem, "CLC") ||
            (a = next_real(lines, n, (size_t)c + 1)) < 0 || strcmp(lines[a].mnem, "ADC") ||
            lines[a].operand[0] != '#' || !is_plain_symbol(lines[a].operand + 1)) continue;
        if (!m_clear_before(lines, n, i) || !no_skips_over(lines, n, i, (size_t)a) ||
            !(carry_dead_after(lines, n, (size_t)a) ||
              dead_on_paths(lines, n, (size_t)a + 1, 4, carry_effect)) ||
            !v_dead_after(lines, n, (size_t)a)) continue;
        if (v) snprintf(op, sizeof op, "%s+%ld", lines[a].operand, v);
        else   snprintf(op, sizeof op, "%s", lines[a].operand);
        set_insn(&lines[i], "LDA", op);
        lines[c].dead = lines[a].dead = 1;
    }
}

static void
pat_tmpb_operand(Line *lines, size_t n)
{
    static const char *const ops[] = { "CMP","SBC","ADC","AND","ORA","EOR", NULL };
    size_t i;
    for (i = 0; i < n; i++) {
        long l, s, x, c, o;
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "TAX")) continue;
        if ((l = next_real(lines, n, i + 1)) < 0 || strcmp(lines[l].mnem, "LDA") ||
            strstr(lines[l].operand, "_fcc_tmp_b") || strstr(lines[l].operand, ",X") ||
            (s = next_real(lines, n, (size_t)l + 1)) < 0 || !fr_is(&lines[s], "STA", "_fcc_tmp_b") ||
            (x = next_real(lines, n, (size_t)s + 1)) < 0 || !fr_is(&lines[x], "TXA", "") ||
            (o = next_real(lines, n, (size_t)x + 1)) < 0) continue;
        c = -1;
        if (strcmp(lines[o].mnem, "CLC") == 0 || strcmp(lines[o].mnem, "SEC") == 0) {
            c = o;
            if ((o = next_real(lines, n, (size_t)o + 1)) < 0) continue;
        }
        if (!mn_is(lines[o].mnem, ops) || strcmp(lines[o].operand, "_fcc_tmp_b")) continue;
        if (c >= 0 && strcmp(lines[o].mnem, strcmp(lines[c].mnem, "CLC") ? "SBC" : "ADC")) continue;
        if (!m_clear_before(lines, n, i) || !tmpb_dead_after(lines, n, (size_t)o) ||
            !x_dead_after(lines, n, (size_t)o) || !no_skips_over(lines, n, i, (size_t)o)) continue;
        if (!set_insn_operand_of(&lines[o], lines[o].mnem, &lines[l])) continue;
        lines[i].dead = lines[l].dead = lines[s].dead = lines[x].dead = 1;
    }
}

/* === element-address CSE (OpenTyrian: `enemy[i].f' everywhere) =============
 *
 * fcc builds the address of a data-bank array element from scratch for every
 * member it reads or writes:
 *
 *      LDA _fcc_img{n}                 the index, a register local
 *      STA _fcc_tmp_b / ASL / CLC / ADC _fcc_tmp_b ...     times the stride
 *      CLC / ADC #sym                  + the array
 *      STA _fcc_fpr{k} / PHB / PHB / PLA / STA _fcc_fpr{k}+2     the data bank
 *
 * so `enemy[i].ey += enemy[i].fixedmovey' builds &enemy[i] twice, and the
 * next statement twice more.  This pass follows, along every path through
 * the function (a forward dataflow, meeting at each label and each `*+N'
 * landing), which such value each register holds: one (index register,
 * stride chain, array) per register, forgotten when the register or the
 * index is written, at a call (but an _fcc_ helper's), at anything it does
 * not understand, and inside __asm.  A build of a value the register already
 * holds goes; one another register holds becomes a copy (LDA/STA twice).
 * What the build leaves behind -- A, _fcc_tmp_b, N/Z, C, V -- must be dead,
 * and no `*+N' may skip across it. */

#define EC_NFPR  8
#define EC_TOP   (-2)           /* no path has reached here yet */
#define EC_BOT   (-1)           /* unknown */
#define EC_MAXK  512

static char (*g_ec_key)[200];
static int   g_ec_nkey;

static int
ec_key_id(const char *k)
{
    int i;
    for (i = 0; i < g_ec_nkey; i++)
        if (strcmp(g_ec_key[i], k) == 0) return i;
    if (g_ec_nkey >= EC_MAXK) return EC_BOT;
    snprintf(g_ec_key[g_ec_nkey], sizeof g_ec_key[0], "%s", k);
    return g_ec_nkey++;
}

/* The source register of key `id' (the text before its first '|'). */
static void
ec_key_src(int id, char *out)
{
    const char *bar = strchr(g_ec_key[id], '|');
    size_t l = bar ? (size_t)(bar - g_ec_key[id]) : strlen(g_ec_key[id]);
    if (l >= PH_TOK) l = PH_TOK - 1;
    memcpy(out, g_ec_key[id], l);
    out[l] = '\0';
}

static size_t
ec_next_live(Line *lines, size_t n, size_t j)
{
    while (j < n && (lines[j].dead || lines[j].mnem[0] == '\0')) {
        if (!lines[j].dead && lines[j].label[0]) return n;   /* a label-only line */
        j++;
    }
    return j;
}

/* The build at line i, if one starts there: its register in *k, its key, the
 * index of its last line in *end and every one of its lines in ln[] (*nl). */
static int
ec_match(Line *lines, size_t n, size_t i, unsigned *k, char *key, size_t *end,
         size_t *ln, int *nl)
{
    char chain[160] = "", kk[PH_TOK], kk2[PH_TOK + 4], sym[PH_TOK];
    unsigned src;
    size_t j = i;
    int c = 0, m = 0;
    char srcs[PH_TOK];
    int mul = 0, ldx = 0;
    if (lines[i].dead) return 0;
    if (strcmp(lines[i].mnem, "LDA") == 0 &&
        sscanf(lines[i].operand, "_fcc_img%u", &src) == 1) {
        snprintf(srcs, sizeof srcs, "_fcc_img%u", src);     /* a register local */
        if (strcmp(srcs, lines[i].operand)) return 0;
    } else if ((strcmp(lines[i].mnem, "LDA") == 0 && lines[i].operand[0] == '#') ||
               (strcmp(lines[i].mnem, "STZ") == 0 &&
                strcmp(lines[i].operand, "_fcc_tmp_b") == 0)) {
        srcs[0] = '\0';                                     /* a constant */
    } else
        return 0;
    c += snprintf(chain + c, sizeof chain - (size_t)c, "%s %s;", lines[i].mnem, lines[i].operand);
    ln[m++] = i;
    for (;;) {                                   /* the stride chain */
        Line *L;
        j = ec_next_live(lines, n, j + 1);
        if (j >= n || lines[j].label[0] || m >= 40) return 0;
        L = &lines[j];
        if (strcmp(L->mnem, "ADC") == 0 && L->operand[0] == '#') break;
        if (!((strcmp(L->mnem, "STA") == 0 && strcmp(L->operand, "_fcc_tmp_b") == 0) ||
              ((strcmp(L->mnem, "ADC") == 0 || strcmp(L->mnem, "SBC") == 0) &&
               strcmp(L->operand, "_fcc_tmp_b") == 0) ||
              ((strcmp(L->mnem, "ASL") == 0 || strcmp(L->mnem, "LSR") == 0) &&
               L->operand[0] == '\0') ||
              strcmp(L->mnem, "CLC") == 0 || strcmp(L->mnem, "SEC") == 0 ||
              (strcmp(L->mnem, "XBA") == 0) ||
              ((strcmp(L->mnem, "DEC") == 0 || strcmp(L->mnem, "INC") == 0) &&
               L->operand[0] == '\0') ||
              (strcmp(L->mnem, "AND") == 0 && L->operand[0] == '#') ||
              (strcmp(L->mnem, "LDA") == 0 && L->operand[0] == '#') ||
              (strcmp(L->mnem, "LDX") == 0 && L->operand[0] == '#' && ++ldx) ||
              (strcmp(L->mnem, "STX") == 0 && strcmp(L->operand, "_fcc_tmp_b") == 0) ||
              (strcmp(L->mnem, "JSR") == 0 && strcmp(L->operand, "_fcc_mul16") == 0 && ++mul)))
            return 0;
        c += snprintf(chain + c, sizeof chain - (size_t)c, "%s %s;", L->mnem, L->operand);
        if (c >= (int)sizeof chain) return 0;
        ln[m++] = j;
    }
    /* the ADC #sym must follow a CLC of the chain; an LDX leaves X set
     * unless the multiply after it clobbers X anyway */
    if (m < 2 || strcmp(lines[ln[m - 1]].mnem, "CLC")) return 0;
    if (ldx && !mul) return 0;
    snprintf(sym, sizeof sym, "%s", lines[j].operand);
    ln[m++] = j;
    j = ec_next_live(lines, n, j + 1);
    if (j >= n || lines[j].label[0] || strcmp(lines[j].mnem, "STA") ||
        sscanf(lines[j].operand, "_fcc_fpr%u", k) != 1 || *k >= EC_NFPR) return 0;
    snprintf(kk, sizeof kk, "_fcc_fpr%u", *k);
    snprintf(kk2, sizeof kk2, "%s+2", kk);
    if (strcmp(lines[j].operand, kk)) return 0;
    ln[m++] = j;
    {
        static const char *const tail[] = { "PHB", "PHB", "PLA" };
        int t;
        for (t = 0; t < 3; t++) {
            j = ec_next_live(lines, n, j + 1);
            if (j >= n || lines[j].label[0] || strcmp(lines[j].mnem, tail[t]) ||
                lines[j].operand[0]) return 0;
            ln[m++] = j;
        }
    }
    j = ec_next_live(lines, n, j + 1);
    if (j >= n || lines[j].label[0] || strcmp(lines[j].mnem, "STA") ||
        strcmp(lines[j].operand, kk2)) return 0;
    ln[m++] = j;
    *end = j;
    *nl = m;
    snprintf(key, 200, "%s|%s|%s", srcs, chain, sym);
    return 1;
}

static int
ec_meet(int a, int b)
{
    if (a == EC_TOP) return b;
    if (b == EC_TOP) return a;
    return a == b ? a : EC_BOT;
}

static int
ec_is_branch(const char *m)
{
    return (m[0] == 'B' && strcmp(m, "BIT") != 0) ||
           strcmp(m, "JMP") == 0 || strcmp(m, "JML") == 0;
}

static int
ec_uncond(const char *m)
{
    return strcmp(m, "BRA") == 0 || strcmp(m, "BRL") == 0 ||
           strcmp(m, "JMP") == 0 || strcmp(m, "JML") == 0;
}

/* The line a `*+N' at line b lands on, or -1. */
static long
ec_skip_target(Line *lines, size_t n, size_t b)
{
    long want, got;
    size_t j;
    want = strtol(lines[b].operand + 2, NULL, 10);
    got = insn_size_ub(&lines[b]);
    if (got < 0 || got != insn_size_lb(&lines[b])) return -1;
    for (j = b + 1; j < n; j++) {
        int ub, lb;
        if (got == want) return (long)j;
        if (got > want) return -1;
        if (lines[j].dead) continue;
        if (lines[j].label[0] && lines[j].mnem[0] == '\0') continue;
        ub = insn_size_ub(&lines[j]);
        lb = insn_size_lb(&lines[j]);
        if (ub < 0 || ub != lb) return -1;
        got += ub;
    }
    return -1;
}


/* === a multiply of two constants ===========================================
 *
 * `player[0].x' scales the index 0 by the element size at run time:
 *
 *      STZ _fcc_tmp_b / LDA #214 / JSR _fcc_mul16      ->  LDA #0
 *      LDA #a / LDX #b / STX _fcc_tmp_b / JSR _fcc_mul16 ->  LDA #(a*b)
 *      LDA #a / STA _fcc_tmp_b / LDA #b / JSR _fcc_mul16 ->  LDA #(a*b)
 *
 * _fcc_mul16 leaves A = A * _fcc_tmp_b (mod 2^16), with N/Z from it, and
 * clobbers X, _fcc_tmp_b and its own cells: so _fcc_tmp_b and the carry must
 * be dead after, and nothing may read the X it leaves (a clobber). */
static void
pat_mul_const(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        size_t a, b, c, d;
        long x, y;
        if (lines[i].dead || lines[i].label[0]) continue;
        a = i;
        b = ec_next_live(lines, n, a + 1);
        if (b >= n || lines[b].label[0]) continue;
        c = ec_next_live(lines, n, b + 1);
        if (c >= n || lines[c].label[0]) continue;
        if (strcmp(lines[a].mnem, "STZ") == 0 && strcmp(lines[a].operand, "_fcc_tmp_b") == 0 &&
            strcmp(lines[b].mnem, "LDA") == 0 && imm16(lines[b].operand) >= 0 &&
            strcmp(lines[c].mnem, "JSR") == 0 && strcmp(lines[c].operand, "_fcc_mul16") == 0) {
            if (!tmpb_dead_after(lines, n, c) || !carry_dead_after(lines, n, c)) continue;
            set_insn(&lines[a], "LDA", "#0");
            lines[b].dead = lines[c].dead = 1;
            continue;
        }
        d = ec_next_live(lines, n, c + 1);
        if (d >= n || lines[d].label[0]) continue;
        if ((strcmp(lines[a].mnem, "LDA") == 0 && (x = imm16(lines[a].operand)) >= 0 &&
             strcmp(lines[b].mnem, "LDX") == 0 && (y = imm16(lines[b].operand)) >= 0 &&
             strcmp(lines[c].mnem, "STX") == 0 && strcmp(lines[c].operand, "_fcc_tmp_b") == 0 &&
             strcmp(lines[d].mnem, "JSR") == 0 && strcmp(lines[d].operand, "_fcc_mul16") == 0) ||
            (strcmp(lines[a].mnem, "LDA") == 0 && (x = imm16(lines[a].operand)) >= 0 &&
             strcmp(lines[b].mnem, "STA") == 0 && strcmp(lines[b].operand, "_fcc_tmp_b") == 0 &&
             strcmp(lines[c].mnem, "LDA") == 0 && (y = imm16(lines[c].operand)) >= 0 &&
             strcmp(lines[d].mnem, "JSR") == 0 && strcmp(lines[d].operand, "_fcc_mul16") == 0)) {
            char op[32];
            if (!tmpb_dead_after(lines, n, d) || !carry_dead_after(lines, n, d)) continue;
            snprintf(op, sizeof op, "#%ld", (x * y) & 0xFFFFL);
            set_insn(&lines[a], "LDA", op);
            lines[b].dead = lines[c].dead = lines[d].dead = 1;
        }
    }
}

static void
pat_elem_cse(Line *lines, size_t n)
{
    long *tgt;                      /* a branch's target line, -1 none, -2 unknown */
    unsigned char *join, *esc, *opaque;
    int (*edge)[EC_NFPR];
    int cur[EC_NFPR];
    size_t i;
    int pass, changed, final = 0;

    if (getenv("FCC_NO_ELEMCSE")) return;
    tgt = malloc(n * sizeof *tgt);
    join = calloc(n, 1); esc = calloc(n, 1); opaque = calloc(n, 1);
    edge = malloc(n * sizeof *edge);
    g_ec_key = malloc(EC_MAXK * sizeof *g_ec_key);
    g_ec_nkey = 0;
    if (!tgt || !join || !esc || !opaque || !edge || !g_ec_key) goto out;

    {   /* __asm regions, labels, branch targets, labels used any other way */
        int in_asm = 0;
        for (i = 0; i < n; i++) {
            Line *L = &lines[i];
            tgt[i] = -1;
            if (strncmp(L->raw, ";__ASM_END", 10) == 0) { in_asm = 0; opaque[i] = 1; continue; }
            if (strncmp(L->raw, ";__ASM", 6) == 0) { in_asm = 1; opaque[i] = 1; continue; }
            if (in_asm) opaque[i] = 1;
            if (L->label[0] && strcmp(L->mnem, "EQU") && strcmp(L->mnem, "=")) {
                join[i] = 1;
                if (label_line(L->label) != (long)i) esc[i] = 1;   /* not unique */
                if (strcmp(L->mnem, "ENT") == 0) esc[i] = 1;
            }
        }
        for (i = 0; i < n; i++) {
            Line *L = &lines[i];
            if (L->dead || !L->mnem[0] || opaque[i]) continue;
            if (ec_is_branch(L->mnem)) {
                long t;
                if (strncmp(L->operand, "*+", 2) == 0) {
                    t = ec_skip_target(lines, n, i);
                    if (t < 0) goto out;                       /* cannot follow it */
                    join[t] = 1;
                    tgt[i] = t;
                } else if ((t = label_line(L->operand)) >= 0) {
                    tgt[i] = t;
                } else {
                    tgt[i] = -2;                               /* somewhere unknown */
                }
                continue;
            }
            /* any other mention of a code label: it may be reached from anywhere */
            if (L->operand[0]) {
                char tok[PH_TOK];
                const char *p = L->operand;
                while (*p) {
                    size_t l = 0;
                    while (*p && !(isalnum((unsigned char)*p) || *p == '_' || *p == '@' || *p == ']')) p++;
                    while (p[l] && (isalnum((unsigned char)p[l]) || p[l] == '_' || p[l] == '@' || p[l] == ']')) l++;
                    if (l == 0) break;
                    if (l < PH_TOK) {
                        long t;
                        memcpy(tok, p, l); tok[l] = '\0';
                        if ((t = label_line(tok)) >= 0) esc[t] = 1;
                    }
                    p += l;
                }
            }
        }
        /* A jump to a name that is not one code label here leaves the code
         * this follows (JMP _fcc_stkoflow), or lands on a label defined more
         * than once, which is already unknown at every definition. */
    }

    for (i = 0; i < n; i++) {
        int k;
        for (k = 0; k < EC_NFPR; k++) edge[i][k] = EC_TOP;
    }

    /* Iterate to the fixed point without changing anything, then once more,
     * changing what the settled states allow. */
    for (pass = 0; ; pass++) {
        int fall = 1;               /* the previous line falls into this one */
        int k;
        changed = 0;
        for (k = 0; k < EC_NFPR; k++) cur[k] = EC_BOT;
        for (i = 0; i < n; i++) {
            Line *L = &lines[i];
            unsigned kb;
            char key[200];
            size_t end, ln[48];
            int nl;
            if (join[i]) {
                for (k = 0; k < EC_NFPR; k++)
                    cur[k] = ec_meet(fall ? cur[k] : EC_TOP, edge[i][k]);
                if (esc[i])
                    for (k = 0; k < EC_NFPR; k++) cur[k] = EC_BOT;
                fall = 1;
            }
            if (opaque[i]) {
                for (k = 0; k < EC_NFPR; k++) cur[k] = EC_BOT;
                fall = 1;
                continue;
            }
            if (L->dead || !L->mnem[0]) continue;
            if (!fall)                       /* unreached by falling in: nothing known yet */
                for (k = 0; k < EC_NFPR; k++) cur[k] = EC_TOP;
            fall = 1;
            if (ec_match(lines, n, i, &kb, key, &end, ln, &nl)) {
                int id = ec_key_id(key);
                if (final && id >= 0 && !L->label[0]) {
                    int t, lab = 0, other = -1;
                    for (t = 1; t < nl; t++) if (lines[ln[t]].label[0]) lab = 1;
                    for (k = 0; k < EC_NFPR; k++)
                        if ((unsigned)k != kb && cur[k] == id) other = k;
                    if (!lab && (cur[kb] == id || other >= 0)) {
                        size_t b2;
                        int skipped = 0;
                        /* no `*+N' skips over this build */
                        for (b2 = 0; b2 < n; b2++)
                            if (tgt[b2] >= 0 && strncmp(lines[b2].operand, "*+", 2) == 0 &&
                                b2 < i && (size_t)tgt[b2] > i) { skipped = 1; break; }
                        if (!skipped &&
                            (dead_a_after(lines, n, end) ||
                             dead_on_paths(lines, n, end + 1, 4, a_effect)) &&
                            tmpb_dead_after(lines, n, end) &&
                            (carry_dead_after(lines, n, end) ||
                             dead_on_paths(lines, n, end + 1, 4, carry_effect)) &&
                            v_dead_after(lines, n, end) &&
                            (cur[kb] == id ? nz_dead_after(lines, n, end) : 1)) {
                            if (cur[kb] == id) {
                                for (t = 0; t < nl; t++) lines[ln[t]].dead = 1;
                            } else {
                                char a0[PH_TOK], a2[PH_TOK + 4], b0[PH_TOK], bb2[PH_TOK + 4];
                                snprintf(a0, sizeof a0, "_fcc_fpr%d", other);
                                snprintf(a2, sizeof a2, "_fcc_fpr%d+2", other);
                                snprintf(b0, sizeof b0, "_fcc_fpr%u", kb);
                                snprintf(bb2, sizeof bb2, "_fcc_fpr%u+2", kb);
                                set_insn(&lines[ln[0]], "LDA", a0);
                                set_insn(&lines[ln[1]], "STA", b0);
                                set_insn(&lines[ln[2]], "LDA", a2);
                                set_insn(&lines[ln[3]], "STA", bb2);
                                for (t = 4; t < nl; t++) lines[ln[t]].dead = 1;
                            }
                        }
                    }
                }
                /* the build writes fpr{kb} (both words), A and tmp_b only */
                cur[kb] = id >= 0 ? id : EC_BOT;
                i = end;
                continue;
            }
            /* any other line */
            if (strcmp(L->mnem, "DO") == 0 || strcmp(L->mnem, "ELSE") == 0 ||
                strcmp(L->mnem, "FIN") == 0) {
                /* conditional assembly: both arms' lines are scanned in turn */
            } else if (is_call(L)) {
                /* The runtime's helpers leave the registers alone, but a loop's
                 * safepoint yields, and a signal's handler may run there: C
                 * code, which is free to use every one of them. */
                if (!is_helper_call(L) || strcmp(L->operand, "_fcc_safepoint") == 0)
                    for (k = 0; k < EC_NFPR; k++) cur[k] = EC_BOT;
            } else if (strcmp(L->mnem, "TCD") == 0 || strcmp(L->mnem, "PLD") == 0 ||
                       strcmp(L->mnem, "MVN") == 0 || strcmp(L->mnem, "MVP") == 0 ||
                       strcmp(L->mnem, "RTI") == 0 ||
                       (insn_size_ub(L) < 0 && !ec_is_branch(L->mnem))) {
                for (k = 0; k < EC_NFPR; k++) cur[k] = EC_BOT;
            } else if (L->operand[0]) {
                for (k = 0; k < EC_NFPR; k++) {
                    char reg[PH_TOK];
                    snprintf(reg, sizeof reg, "_fcc_fpr%d", k);
                    if (writes_word(L, reg)) cur[k] = EC_BOT;
                    else if (cur[k] >= 0) {
                        char src[PH_TOK];
                        ec_key_src(cur[k], src);
                        if (src[0] && writes_word(L, src)) cur[k] = EC_BOT;
                    }
                }
            }
            if (ec_is_branch(L->mnem)) {
                if (tgt[i] >= 0) {
                    for (k = 0; k < EC_NFPR; k++) {
                        int m2 = ec_meet(edge[tgt[i]][k], cur[k]);
                        if (m2 != edge[tgt[i]][k]) { edge[tgt[i]][k] = m2; changed = 1; }
                    }
                }
                if (ec_uncond(L->mnem)) fall = 0;
            } else if (strcmp(L->mnem, "RTS") == 0 || strcmp(L->mnem, "RTL") == 0) {
                fall = 0;
            }
        }
        if (final) break;
        if (!changed) final = 1;
        else if (pass >= 30) goto out;            /* did not settle: leave it be */
    }
out:
    free(tgt); free(join); free(esc); free(opaque); free(edge);
    free(g_ec_key); g_ec_key = NULL;
}

/* === an object in the data bank, without a pointer to it ====================
 *
 * An element's or a member's address is made a 24-bit pointer to go through:
 *
 *      <A = the offset> / STA _fcc_fpr{k} / PHB / PHB / PLA / STA _fcc_fpr{k}+2
 *      LDY #n / LDA [_fcc_fpr{k}],Y
 *
 * The bank is the data bank, which absolute addressing uses anyway.  So where
 * the register does no more than that until it is free,
 *
 *      LDA #sym+v / STA ...  / LDY #n / LDA [_fcc_fpr{k}],Y   ->  LDA sym+(v+n)
 *      <A> / STA ...         / LDY #n / LDA [_fcc_fpr{k}],Y   ->  TAX / LDA: n,X
 *
 * The first needs nothing; the second needs X, from there to the last use.
 * The uses taken are those up to a label, a branch, a call, the register's
 * next write or, for the second, another use of X, with Y a constant at each;
 * the register must then be dead, and so must Y if an LDY goes. */
static void
pat_data_ptr(Line *lines, size_t n, int computed)
{
    size_t i;
    if (getenv("FCC_NO_DATAPTR")) return;
    for (i = 0; i < n; i++) {
        static const char *const xs[] = {
            "TAX","TXA","TXY","TYX","TSX","TXS","LDX","STX","CPX","INX","DEX","PHX","PLX","MVN","MVP", NULL
        };
        static const char *const ys[] = { "TAY","TYA","TXY","TYX","STY","CPY","PHY","PLY","MVN","MVP", NULL };
        static const char *const via[] = { "LDA","STA","ADC","SBC","CMP","AND","ORA","EOR", NULL };
        unsigned k;
        long s[5], src, use[64], off[64], yl[64], y = -1;
        char reg[16], hi[20], sym[PH_TOK] = "";
        long v = 0;
        size_t j, e;
        int t, nu = 0, ny = 0, ok = 1, needy = 0, isconst;
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "STA") ||
            sscanf(lines[i].operand, "_fcc_fpr%u", &k) != 1 || k > 7) continue;
        snprintf(reg, sizeof reg, "_fcc_fpr%u", k);
        snprintf(hi, sizeof hi, "%s+2", reg);
        if (strcmp(lines[i].operand, reg)) continue;
        s[0] = (long)i;
        for (t = 1; t < 5; t++)
            if ((s[t] = next_real(lines, n, (size_t)s[t - 1] + 1)) < 0) break;
        if (t < 5 || strcmp(lines[s[1]].mnem, "PHB") || strcmp(lines[s[2]].mnem, "PHB") ||
            strcmp(lines[s[3]].mnem, "PLA") || !fr_is(&lines[s[4]], "STA", hi)) continue;
        if (!m_clear_before(lines, n, i)) continue;
        /* a constant address? */
        for (src = (long)i - 1; src >= 0 && (lines[src].dead || (!lines[src].mnem[0] && !lines[src].label[0])); src--) ;
        isconst = src >= 0 && !lines[src].label[0] && strcmp(lines[src].mnem, "LDA") == 0 &&
                  lines[src].operand[0] == '#';
        if (isconst) {
            const char *o = lines[src].operand + 1, *plus = strchr(o, '+');
            size_t l = plus ? (size_t)(plus - o) : strlen(o);
            char *end;
            if (l >= sizeof sym) continue;
            memcpy(sym, o, l);
            sym[l] = '\0';
            if (plus) { v = strtol(plus + 1, &end, 10); if (*end) isconst = 0; }
            if (!is_plain_symbol(sym)) isconst = 0;
        }
        if (!isconst && !computed) continue;
        /* the uses */
        for (j = (size_t)s[4] + 1; j < n; j++) {
            Line *L = &lines[j];
            int form;
            if (L->label[0]) break;
            if (!L->dead && fpr_dead_note(L, k)) break;
            if (L->dead || !L->mnem[0]) continue;
            if (strcmp(L->mnem, "LDY") == 0) {
                y = imm16(L->operand);
                if (ny < 64) yl[ny++] = (long)j; else ok = 0;
                continue;
            }
            if (strcmp(L->mnem, "INY") == 0 || strcmp(L->mnem, "DEY") == 0) {
                if (y >= 0) y += L->mnem[0] == 'I' ? 1 : -1;
                if (ny < 64) yl[ny++] = (long)j; else ok = 0;
                continue;
            }
            if (names_reg(L->operand, reg, &form)) {
                if (is_store_mn(L->mnem) && (form == 1 || form == 2)) break;
                if ((form != 3 && form != 4) || !mn_is(L->mnem, via) || nu >= 64 ||
                    (form == 4 && y < 0)) { ok = 0; break; }
                off[nu] = form == 4 ? y : 0;
                use[nu++] = (long)j;
                continue;
            }
            if (is_control(L->mnem) || is_call(L) || is_return(L->mnem) ||
                strcmp(L->mnem, "DO") == 0 || strcmp(L->mnem, "ELSE") == 0 ||
                strcmp(L->mnem, "FIN") == 0 || strcmp(L->mnem, "PLB") == 0 ||
                strcmp(L->mnem, "TCD") == 0 || strcmp(L->mnem, "PLD") == 0 ||
                insn_size_ub(L) < 0) break;
            if (strstr(L->operand, ",Y") || mn_is(L->mnem, ys)) needy = 1;
            if (!isconst && (strstr(L->operand, ",X") || mn_is(L->mnem, xs))) break;
        }
        e = j;
        if (!ok || nu == 0 || e >= n) continue;
        snprintf(g_al_lo, sizeof g_al_lo, "%s", reg);
        snprintf(g_al_hi, sizeof g_al_hi, "%s", hi);
        g_al_k0 = (k == 0);
        g_dop_helpers_pass = 1;
        g_dop_note = (int)k;
        ok = dead_on_paths(lines, n, e, 4, al_effect_lo) &&
             dead_on_paths(lines, n, e, 4, al_effect_hi);
        g_dop_helpers_pass = 0;
        g_dop_note = -1;
        if (!ok) continue;
        if (!isconst && !x_dead_after(lines, n, (size_t)s[4])) continue;
        if (!nz_dead_after(lines, n, (size_t)s[4]) || !dead_a_after(lines, n, (size_t)s[4])) continue;
        if (!no_skips_over(lines, n, i, (size_t)use[nu - 1])) continue;
        for (t = 0; t < nu; t++) {
            Line *L = &lines[use[t]];
            char op[PH_TOK + 24], mn[8];
            if (isconst) {
                if (v + off[t]) snprintf(op, sizeof op, "%s+%ld", sym, v + off[t]);
                else            snprintf(op, sizeof op, "%s", sym);
                snprintf(mn, sizeof mn, "%s", L->mnem);
            } else {
                snprintf(op, sizeof op, "%ld,X", off[t]);
                snprintf(mn, sizeof mn, "%.3s:", L->mnem);       /* n is not a direct-page one */
            }
            set_insn(L, mn, op);
        }
        if (isconst) lines[i].dead = 1;
        else         set_insn(&lines[i], "TAX", "");
        for (t = 1; t < 5; t++) lines[s[t]].dead = 1;
        if (isconst && dead_a_after(lines, n, (size_t)src) && no_skip_across(lines, n, (size_t)src))
            lines[src].dead = 1;
        /* the LDYs that were for these */
        if (!needy && ny > 0 && dead_on_paths(lines, n, e, 4, y_effect_ret))
            for (t = 0; t < ny; t++) lines[yl[t]].dead = 1;
    }
}

/* ---- what a loop's yield and a C call leave dead ---------------------------
 * The passes below ask dead_on_paths about one cell of the runtime's direct
 * page: _fcc_ptr and _fcc_ptr+2, where a pointer's value passes from one
 * expression to the next, or a far-pointer register. */
static const char *g_cell;                       /* the cell asked about */
static Line *g_cell_lines;

/* What a line does to g_cell first.  A C call neither takes it nor keeps it; a
 * helper may take it.  _fcc_fpr0 holds the value of a function that returns a
 * pointer, and _fcc_ptr no function's.  A store of one byte leaves the other, so
 * it does not count as a write. */
static int
cell_effect(const Line *L)
{
    if (reads_loc(L, g_cell)) return C_READ;
    if (is_store_mn(L->mnem) && strcmp(L->operand, g_cell) == 0)
        return m16_at(g_cell_lines, (size_t)(L - g_cell_lines)) ? C_WRITE : C_READ;
    if (is_c_call(L)) return C_WRITE;
    if (is_call(L)) return C_READ;
    if (is_return(L->mnem) && strncmp(g_cell, "_fcc_ptr", 8) != 0) return C_READ;
    return C_NONE;
}

static int
cell_dead(Line *lines, size_t n, size_t from, const char *cell)
{
    g_cell = cell;
    g_cell_lines = lines;
    return dead_on_paths(lines, n, from, 4, cell_effect);
}

/* N and Z as line `i' leaves them are not read: in the lines after it that stay,
 * something sets them or leaves the function before a branch on them. */
static int
nz_dead(Line *lines, size_t n, size_t i)
{
    for (i++; i < n; i++) {
        const Line *L = &lines[i];
        if (L->dead || (!L->mnem[0] && !L->label[0])) continue;
        if (L->label[0] || reads_nz(L->mnem)) return 0;
        if (is_return(L->mnem) || is_c_call(L) || sets_nz(L->mnem)) return 1;
        if (is_control(L->mnem)) return 0;
    }
    return 0;
}

static int
a_dead(Line *lines, size_t n, size_t i)
{
    return dead_on_paths(lines, n, i + 1, 4, a_effect);
}

/* Pattern: a store of _fcc_ptr or its bank that nothing reads.  `p++' as a
 * statement leaves the pointer there for an expression around it.  K&R
 * A.7.3.4: "The value of the expression is the value of the operand.  After
 * the value is noted, the operand is incremented"; with nothing to note it
 * for, the store goes, and pat_inc_mem makes the rest one INC. */
static void
pat_dead_ptr_store(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        Line *L = &lines[i];
        if (L->dead || L->label[0] ||
            (strcmp(L->mnem, "STA") != 0 && strcmp(L->mnem, "STZ") != 0)) continue;
        if (strcmp(L->operand, "_fcc_ptr") != 0 && strcmp(L->operand, "_fcc_ptr+2") != 0)
            continue;
        if (!m16_at(lines, i)) continue;
        if (cell_dead(lines, n, i + 1, L->operand)) L->dead = 1;
    }
}

/* Pattern: a load whose value no path reads, across branches, a loop's yield
 * and the calls it is left over from: `LDA p ; PEI p+2 ; PEI p ; call'. */
static void
pat_dead_lda_paths(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "LDA") != 0) continue;
        if (!m16_at(lines, i)) continue;
        if (nz_dead(lines, n, i) && a_dead(lines, n, i)) lines[i].dead = 1;
    }
}

/* Pattern: `LDA #a ; ORA #b' (AND, EOR) -> `LDA #(a|b)'.  K&R A.7.19 has a
 * constant expression evaluated by the compiler where one is required; here it
 * is only cheaper. */
static void
pat_const_fold(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "LDA") != 0 ||
            !m16_at(lines, i)) continue;
        for (;;) {
            long a = imm16(lines[i].operand), b, j = next_insn_no_label(lines, n, i + 1);
            char op[16];
            if (a < 0 || j < 0 || (b = imm16(lines[j].operand)) < 0) break;
            if (strcmp(lines[j].mnem, "ORA") == 0) a |= b;
            else if (strcmp(lines[j].mnem, "AND") == 0) a &= b;
            else if (strcmp(lines[j].mnem, "EOR") == 0) a ^= b;
            else break;
            snprintf(op, sizeof op, "#%ld", a);
            if (!set_insn(&lines[i], "LDA", op)) break;
            lines[j].dead = 1;
        }
    }
}

/* Pattern: a constant on its way to the stack.  `LDA #n ; PHA' -> `PEA n', and
 * a constant pointer through a far-pointer register,
 *     LDA #n ; STA fpr ; STZ fpr+2 ; PEI fpr+2 ; PEI fpr  ->  PEA 0 ; PEA n. */
static void
pat_push_const(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long v, j[4];
        int k;
        char op[16], hi[PH_TOK + 4];
        const char *f;
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "LDA") != 0 ||
            (v = imm16(lines[i].operand)) < 0 || !m16_at(lines, i)) continue;
        snprintf(op, sizeof op, "%ld", v);
        j[0] = next_insn_no_label(lines, n, i + 1);
        if (j[0] < 0) continue;
        if (strcmp(lines[j[0]].mnem, "PHA") == 0) {
            if (!nz_dead(lines, n, (size_t)j[0]) || !a_dead(lines, n, (size_t)j[0])) continue;
            if (set_insn(&lines[i], "PEA", op)) lines[j[0]].dead = 1;
            continue;
        }
        f = lines[j[0]].operand;
        if (strcmp(lines[j[0]].mnem, "STA") != 0 || strncmp(f, "_fcc_fpr", 8) != 0 ||
            strchr(f, '+')) continue;
        snprintf(hi, sizeof hi, "%s+2", f);
        for (k = 1; k < 4; k++)
            if ((j[k] = next_insn_no_label(lines, n, (size_t)j[k - 1] + 1)) < 0) break;
        if (k < 4 || strcmp(lines[j[1]].mnem, "STZ") != 0 || strcmp(lines[j[1]].operand, hi) != 0 ||
            strcmp(lines[j[2]].mnem, "PEI") != 0 || strcmp(lines[j[2]].operand, hi) != 0 ||
            strcmp(lines[j[3]].mnem, "PEI") != 0 || strcmp(lines[j[3]].operand, f) != 0) continue;
        if (!nz_dead(lines, n, (size_t)j[3]) || !a_dead(lines, n, (size_t)j[3]) ||
            !cell_dead(lines, n, (size_t)j[3] + 1, f) ||
            !cell_dead(lines, n, (size_t)j[3] + 1, hi)) continue;
        if (!set_insn(&lines[j[2]], "PEA", "0") || !set_insn(&lines[j[3]], "PEA", op)) continue;
        lines[i].dead = lines[j[0]].dead = lines[j[1]].dead = 1;
    }
}

/* Pattern: a pointer argument out of the frame,
 *     LDA b,S ; STA fpr+2 ; LDA o,S ; PEI fpr+2 ; PHA
 * ->  LDA b,S ; PHA ; LDA o+2,S ; PHA
 * when nothing reads the register's bank after it.  The second load is one
 * push deeper, in its displacement and in the emitter's note of it. */
static void
pat_push_frame_ptr(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j[4];
        int k, disp, d, b, len;
        char sym[PH_TOK], tail[8], buf[PH_TOK * 3], *dup;
        const char *o;
        tail[0] = '\0';
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "LDA") != 0 ||
            !strstr(lines[i].operand, ",S") || !m16_at(lines, i)) continue;
        j[0] = next_insn_no_label(lines, n, i + 1);
        for (k = 1; k < 4 && j[k - 1] >= 0; k++)
            j[k] = next_insn_no_label(lines, n, (size_t)j[k - 1] + 1);
        if (k < 4 || j[3] < 0) continue;
        o = lines[j[0]].operand;
        len = (int)strlen(o);
        if (strcmp(lines[j[0]].mnem, "STA") != 0 || strncmp(o, "_fcc_fpr", 8) != 0 ||
            len < 3 || strcmp(o + len - 2, "+2") != 0 ||
            strcmp(lines[j[1]].mnem, "LDA") != 0 ||
            strcmp(lines[j[2]].mnem, "PEI") != 0 || strcmp(lines[j[2]].operand, o) != 0 ||
            strcmp(lines[j[3]].mnem, "PHA") != 0) continue;
        if (!cell_dead(lines, n, (size_t)j[3] + 1, o)) continue;
        /* o+<sym>_FRAMESIZE,S   ; fccstk d=<delta> b=<base> [fs] */
        if (sscanf(lines[j[1]].operand, "%d+%63[A-Za-z0-9_],S%n", &disp, sym, &len) == 2 &&
            lines[j[1]].operand[len] == '\0')
            ;
        else if (sscanf(lines[j[1]].operand, "%d,S%n", &disp, &len) == 1 &&
                 lines[j[1]].operand[len] == '\0')
            sym[0] = '\0';
        else continue;
        {
            const char *note = strstr(lines[j[1]].raw, "; fccstk d=");
            if (!note || sscanf(note, "; fccstk d=%d b=%d%7[ fs]", &d, &b, tail) < 2) continue;
        }
        if (disp + 2 > 250) continue;
        if (sym[0])
            snprintf(buf, sizeof buf, "                LDA     %d+%s,S   ; fccstk d=%d b=%d%s",
                     disp + 2, sym, d + 2, b, tail);
        else
            snprintf(buf, sizeof buf, "                LDA     %d,S   ; fccstk d=%d b=%d%s",
                     disp + 2, d + 2, b, tail);
        if (!(dup = dup_range(buf, strlen(buf)))) continue;
        if (!set_insn(&lines[j[0]], "PHA", "")) { free(dup); continue; }
        free(lines[j[1]].raw);
        lines[j[1]].raw = dup;
        parse_fields(&lines[j[1]]);
        lines[j[2]].dead = 1;
    }
}

/* Pattern: `LDY #k' with k in Y already, in a straight line. */
static void
pat_ldy_again(Line *lines, size_t n)
{
    static const char *const w[] = { "TAY","TXY","INY","DEY","PLY","SEP","REP","PLP","MVN","MVP", NULL };
    size_t i;
    long y = -1;
    for (i = 0; i < n; i++) {
        Line *L = &lines[i];
        if (L->dead || (!L->mnem[0] && !L->label[0])) continue;
        if (L->label[0]) y = -1;
        if (!L->mnem[0]) continue;
        if (strcmp(L->mnem, "LDY") == 0) {
            long v = imm16(L->operand);
            if (v >= 0 && v == y && !L->label[0] && nz_dead(lines, n, i)) L->dead = 1;
            y = v;
        } else if ((strcmp(L->mnem, "SEP") == 0 || strcmp(L->mnem, "REP") == 0) &&
                   strcmp(L->operand, "#$20") == 0) {
            continue;                                /* A's width alone */
        } else if (mn_is(L->mnem, w) || is_call(L) || is_return(L->mnem) ||
                   (is_control(L->mnem) && !reads_nz(L->mnem)) || insn_size_ub(L) < 0) {
            y = -1;
        }
    }
}

/* Pattern: the byte mask of a char on its way to a byte store,
 *     AND #$00FF ; SEP #$20 ; STA m ; REP #$20
 * goes when the value is masked again after the store, or not read: the store
 * takes the low byte alone.  A step of a pointer may stand between. */
static void
pat_mask_before_byte_store(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j = (long)i;
        int st = 0, narrow = 0, again = 0;
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "AND") != 0 ||
            imm16(lines[i].operand) != 0xFF || !m16_at(lines, i)) continue;
        for (;;) {
            const char *m;
            if ((j = next_insn_no_label(lines, n, (size_t)j + 1)) < 0) break;
            m = lines[j].mnem;
            if (strcmp(m, "MX") == 0) continue;
            if (strcmp(m, "SEP") == 0 && strcmp(lines[j].operand, "#$20") == 0 && !narrow && !st) {
                narrow = 1;
                continue;
            }
            if (strcmp(m, "STA") == 0 && narrow) { st = 1; continue; }
            if (strcmp(m, "REP") == 0 && strcmp(lines[j].operand, "#$20") == 0 && narrow && st) {
                narrow = 0;
                continue;
            }
            if (st && !narrow && lines[j].operand[0] &&
                (strcmp(m, "INC") == 0 || strcmp(m, "DEC") == 0)) continue;
            again = strcmp(m, "AND") == 0 && imm16(lines[j].operand) == 0xFF;
            break;
        }
        if (j < 0 || !st || narrow) continue;
        if (again ? nz_dead(lines, n, i)
                  : nz_dead(lines, n, i) && dead_on_paths(lines, n, (size_t)j, 4, a_effect))
            lines[i].dead = 1;
    }
}

/* Pattern: a word pointer stepped round the value it gave,
 *     PHA ; LDA m ; INC ; INC ; STA m ; PLA  ->  INC m ; INC m
 * (or DEC).  A is the same; N and Z are m's and not A's, so nothing may read
 * them before they are set again. */
static void
pat_step_word(Line *lines, size_t n)
{
    size_t i;
    for (i = 0; i < n; i++) {
        long j[5];
        int k;
        const char *mn;
        char m[PH_TOK];
        if (lines[i].dead || lines[i].label[0] || strcmp(lines[i].mnem, "PHA") != 0 ||
            !m16_at(lines, i)) continue;
        j[0] = next_insn_no_label(lines, n, i + 1);
        for (k = 1; k < 5 && j[k - 1] >= 0; k++)
            j[k] = next_insn_no_label(lines, n, (size_t)j[k - 1] + 1);
        if (k < 5 || j[4] < 0) continue;
        mn = lines[j[1]].mnem;
        if (strcmp(lines[j[0]].mnem, "LDA") != 0 || strncmp(lines[j[0]].operand, "_fcc_img", 8) != 0 ||
            (strcmp(mn, "INC") != 0 && strcmp(mn, "DEC") != 0) || lines[j[1]].operand[0] ||
            strcmp(lines[j[2]].mnem, mn) != 0 || lines[j[2]].operand[0] ||
            strcmp(lines[j[3]].mnem, "STA") != 0 ||
            strcmp(lines[j[3]].operand, lines[j[0]].operand) != 0 ||
            strcmp(lines[j[4]].mnem, "PLA") != 0) continue;
        if (!nz_dead(lines, n, (size_t)j[4])) continue;
        snprintf(m, sizeof m, "%s", lines[j[0]].operand);
        if (!set_insn(&lines[j[1]], mn, m) || !set_insn(&lines[j[2]], lines[j[1]].mnem, m)) continue;
        lines[i].dead = lines[j[0]].dead = lines[j[3]].dead = lines[j[4]].dead = 1;
    }
}

/* Pattern: a branch around a branch, `BEQ X ; BRA Y ; X' -> `BNE Y ; X': the foot
 * of a `while'.  BRA's target is in its reach, and the branch that takes its
 * place is no further from it. */
static void
pat_branch_over(Line *lines, size_t n)
{
    static const char *const pair[][2] = {
        { "BEQ", "BNE" }, { "BNE", "BEQ" }, { "BCC", "BCS" }, { "BCS", "BCC" },
        { "BMI", "BPL" }, { "BPL", "BMI" }, { "BVC", "BVS" }, { "BVS", "BVC" }
    };
    size_t i, k;
    for (i = 0; i < n; i++) {
        long j, t;
        char y[PH_TOK];
        if (lines[i].dead || lines[i].label[0] || lines[i].operand[0] == '*') continue;
        for (k = 0; k < sizeof pair / sizeof pair[0]; k++)
            if (strcmp(lines[i].mnem, pair[k][0]) == 0) break;
        if (k == sizeof pair / sizeof pair[0]) continue;
        j = next_insn_no_label(lines, n, i + 1);
        if (j < 0 || strcmp(lines[j].mnem, "BRA") != 0 || lines[j].operand[0] == '*') continue;
        for (t = j + 1; (size_t)t < n; t++)      /* X: among the labels that come next */
            if (!lines[t].dead && (lines[t].mnem[0] || lines[t].label[0])) {
                if (!lines[t].label[0] || strcmp(lines[t].label, lines[i].operand) == 0 ||
                    lines[t].mnem[0]) break;
            }
        if ((size_t)t >= n || strcmp(lines[t].label, lines[i].operand) != 0) continue;
        snprintf(y, sizeof y, "%s", lines[j].operand);
        if (set_insn(&lines[i], pair[k][1], y)) lines[j].dead = 1;
    }
}

char *
peephole_optimize(const char *asm_text)
{
    size_t n, len = strlen(asm_text);
    int had_nl = (len > 0 && asm_text[len - 1] == '\n');
    Line *lines = split_lines(asm_text, &n);
    char *out;
    int have_labels;
    if (!lines) return NULL;

    {   /* T5-C C4b __asm opacity: every line inside ;__ASM..;__ASM_END
         * gets a sentinel label — every pattern already treats a labeled
         * line as a branch-target barrier and never a candidate, which is
         * exactly the conservative contract a verbatim block needs. */
        size_t i; int in_asm = 0;
        for (i = 0; i < n; i++) {
            if (strncmp(lines[i].raw, ";__ASM_END", 10) == 0) { in_asm = 0; continue; }
            if (strncmp(lines[i].raw, ";__ASM", 6) == 0)      { in_asm = 1; continue; }
            if (in_asm && lines[i].label[0] == '\0')
                snprintf(lines[i].label, sizeof lines[i].label, "@__asm");
        }
    }
    if (!getenv("FCC_NO_FRAMES"))
        pat_frame_gates(lines, n);
    have_labels = labels_build(lines, n);
    if (have_labels) {
        pat_img_fpr_alias(lines, n);
        pat_glob_fpr_alias(lines, n);
    }
    if (have_labels && !getenv("FCC_NO_DENSITY"))
        pat_density(lines, n);
    if (have_labels)
        pat_frames(lines, n);
    pat_bra_to_next(lines, n);
    pat_neg_const(lines, n);
    pat_const_fold(lines, n);
    {
        int local = tmpb_block_local(lines, n);
        if (have_labels) {
            if (!getenv("FCC_NO_MULCONST")) pat_mul_const(lines, n);
            pat_const_chain(lines, n, local);
        }
        if (local) {
            if (have_labels) {
                pat_tmpb_swap(lines, n);
                pat_tmpb_operand(lines, n);
            }
            pat_tmpb_const(lines, n);
            pat_const_fold(lines, n);           /* operands it has just put in place */
            pat_tmpb_const(lines, n);
            pat_tmpb_dead_store(lines, n);
        }
    }
    pat_staload_forward(lines, n);
    pat_repsep_adjacent(lines, n);
    pat_clcadc_to_ina(lines, n);
    pat_dead_store(lines, n);
    if (have_labels) pat_dead_ptr_store(lines, n);
    pat_dead_lda(lines, n);
    pat_empty_width_roundtrip(lines, n);
    pat_and_dup(lines, n);
    pat_ldx_index(lines, n);
    if (have_labels) {
        /* A constant address first, where it can be named outright: a register
         * that keeps it for a later use would be the slower way. */
        pat_sym_offset(lines, n);
        pat_data_ptr(lines, n, 0);
        pat_elem_cse(lines, n);
        pat_sym_offset(lines, n);
        pat_data_ptr(lines, n, 1);
        pat_inc_mem(lines, n);
        pat_step_word(lines, n);
        pat_push_const(lines, n);
        pat_push_frame_ptr(lines, n);
        pat_dead_lda_paths(lines, n);
        pat_ldy_again(lines, n);
        pat_tax_txa(lines, n);
        pat_dead_tax(lines, n);
        pat_relax_branches(lines, n);       /* the carry walk follows Bcc L */
        if (tmpb_block_local(lines, n)) pat_above_zero(lines, n);
        pat_cmp_zero_after_nz(lines, n);
        pat_inc_mem(lines, n);              /* `LDA m ; DEC ; STA m ; CMP #0' had A read */
        pat_mask_before_byte_store(lines, n);
        pat_relax_branches(lines, n);
        pat_branch_over(lines, n);
    }
    {   /* the emitter's notes have been read */
        size_t i;
        unsigned a, b;
        for (i = 0; i < n; i++)
            if (sscanf(lines[i].raw, ";__FPRDEAD %u %u", &a, &b) == 2 ||
                sscanf(lines[i].raw, ";__FPRCMP %u %u", &a, &b) == 2)
                lines[i].dead = 1;
    }
    free(g_lab);
    g_lab = NULL;

    out = render(lines, n, had_nl);
    free_lines(lines, n);
    return out;
}

int
ph_test_nz_dead_after(const char *asm_text, int idx)
{
    size_t n;
    Line *lines = split_lines(asm_text, &n);
    int r;
    if (!lines || idx < 0 || (size_t)idx >= n) { free_lines(lines, n); return 0; }
    r = nz_dead_after(lines, n, (size_t)idx);
    free_lines(lines, n);
    return r;
}

int
ph_test_carry_dead_after(const char *asm_text, int idx)
{
    size_t n;
    Line *lines = split_lines(asm_text, &n);
    int r;
    if (!lines || idx < 0 || (size_t)idx >= n) { free_lines(lines, n); return 0; }
    r = carry_dead_after(lines, n, (size_t)idx);
    free_lines(lines, n);
    return r;
}

int
ph_test_dead_a_after(const char *asm_text, int idx)
{
    size_t n;
    Line *lines = split_lines(asm_text, &n);
    int r;
    if (!lines || idx < 0 || (size_t)idx >= n) { free_lines(lines, n); return 0; }
    r = dead_a_after(lines, n, (size_t)idx);
    free_lines(lines, n);
    return r;
}
