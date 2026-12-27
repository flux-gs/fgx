#ifndef FCC_PEEPHOLE_H
#define FCC_PEEPHOLE_H

/* Optimize a Merlin32 assembly text buffer textually.  Returns a newly
 * malloc'd, NUL-terminated optimized buffer; the caller frees it.  Pure:
 * depends only on the C stdlib, never on fcc internals. */
char *peephole_optimize(const char *asm_text);

/* fcc --dp FILE: the globals that live in the program's direct page.  Each
 * line of FILE is an assembly name and a size in bytes, `#' starts a comment;
 * they lie one after another from DP_FIRST, and end before DP_LIMIT (the free
 * part of the page: fcc_runtime.s's map).  fgx_dyn --dp reads the same file
 * and defines the names.  NULL, or what is wrong with it. */
#define DP_FIRST 0x10
#define DP_LIMIT 0x6E
const char *dp_list_load(const char *path);
/* The size of direct-page global `name', or 0 if it is not one. */
int dp_global(const char *name);
/* The first operand in `asm_text' that a direct-page global cannot be in --
 * its address, an index, a long address, or any once an __asm block has moved
 * D (TCD, until PLD) -- in buf, or NULL. */
const char *dp_misuse(const char *asm_text, char *buf, size_t n);

/* Test-only hook: 1 if the N/Z flags set at line `idx` are provably dead
 * (overwritten before any NZ-reading branch / before a return).  Exposed
 * for unit tests; not used outside the module + tests. */
int ph_test_nz_dead_after(const char *asm_text, int idx);

/* Test-only hook: 1 if the carry flag produced at line `idx` is provably dead
 * (overwritten or unread before a return).  Carry-only liveness (V assumed
 * dead — fcc emits no BVC/BVS).  Exposed for unit tests. */
int ph_test_carry_dead_after(const char *asm_text, int idx);

/* Test-only hook: 1 if the accumulator value defined at line `idx` is provably
 * dead (redefined before any read, only A-neutral lines between).  Exposed for
 * unit tests. */
int ph_test_dead_a_after(const char *asm_text, int idx);

#endif /* FCC_PEEPHOLE_H */
