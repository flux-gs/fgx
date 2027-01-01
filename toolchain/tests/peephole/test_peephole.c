#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../src/cc/peephole.h"

static int g_tests = 0, g_fails = 0;

static void check(const char *name, const char *in, const char *want)
{
    char *got = peephole_optimize(in);
    g_tests++;
    if (got == NULL || strcmp(got, want) != 0) {
        g_fails++;
        printf("FAIL %s\n  in:   [%s]\n  want: [%s]\n  got:  [%s]\n",
               name, in, want, got ? got : "(null)");
    } else {
        printf("ok   %s\n", name);
    }
    free(got);
}

int main(void)
{
    check("noop_empty",       "",                "");
    check("noop_passthrough", "                LDA     #5\n",
                              "                LDA     #5\n");

    /* render must reproduce input exactly when nothing is deleted */
    check("render_label_only", "fn_main            ENT\n",
                               "fn_main            ENT\n");
    check("render_multi",
          "                MX      %00\n                LDA     #5\n; tail\n",
          "                MX      %00\n                LDA     #5\n; tail\n");
    check("render_no_trailing_nl",
          "                LDA     #5",
          "                LDA     #5");

    /* BRA to the very next label is a no-op jump -> drop it */
    check("bra_to_next_label",
          "                BRA     L7\nL7                 ENT\n",
          "L7                 ENT\n");
    /* BRA to a non-adjacent label must be kept */
    check("bra_to_far_label_kept",
          "                BRA     L7\n                NOP\nL7                 ENT\n",
          "                BRA     L7\n                NOP\nL7                 ENT\n");
    /* BRL behaves the same */
    check("brl_to_next_label",
          "                BRL     L9\nL9                 ENT\n",
          "L9                 ENT\n");

    /* a lone STA then RTL: nothing to delete; classifier must not misfire */
    check("classify_no_false_delete",
          "                STA     5,s\n                RTL\n",
          "                STA     5,s\n                RTL\n");

    /* LDA then LDA: first LDA's NZ overwritten by second -> dead */
    if (ph_test_nz_dead_after(
            "                LDA     1,s\n                LDA     2,s\n", 0) != 1)
        { g_fails++; g_tests++; printf("FAIL nz_dead_overwritten\n"); }
    else { g_tests++; printf("ok   nz_dead_overwritten\n"); }

    /* LDA then BEQ: NZ read by the branch -> live */
    if (ph_test_nz_dead_after(
            "                LDA     1,s\n                BEQ     L1\n", 0) != 0)
        { g_fails++; g_tests++; printf("FAIL nz_live_branch\n"); }
    else { g_tests++; printf("ok   nz_live_branch\n"); }

    /* LDA then RTL: flags dead at return */
    if (ph_test_nz_dead_after(
            "                LDA     1,s\n                RTL\n", 0) != 1)
        { g_fails++; g_tests++; printf("FAIL nz_dead_return\n"); }
    else { g_tests++; printf("ok   nz_dead_return\n"); }

    /* STA m ; LDA m  with NZ dead (overwritten next) -> drop the LDA */
    check("staload_forward",
          "                STA     5,s\n                LDA     5,s\n                LDA     #0\n",
          "                STA     5,s\n                LDA     #0\n");
    /* STA m ; LDA m  but NZ live (branch follows) -> keep the LDA */
    check("staload_keep_when_nz_live",
          "                STA     5,s\n                LDA     5,s\n                BEQ     L1\n",
          "                STA     5,s\n                LDA     5,s\n                BEQ     L1\n");
    /* different operand -> staload-forward must keep the LDA.  (Trailing store
     * keeps the loaded value LIVE so the option-C dead-LDA pass doesn't remove it
     * for an unrelated reason -- this test isolates staload operand discrimination.) */
    check("staload_keep_diff_operand",
          "                STA     5,s\n                LDA     6,s\n                STA     7,s\n",
          "                STA     5,s\n                LDA     6,s\n                STA     7,s\n");

    /* duplicate REP -> drop the second */
    check("rep_dup",
          "                REP     #$20\n                REP     #$20\n                LDA     #0\n",
          "                REP     #$20\n                LDA     #0\n");
    /* SEP then REP, same operand, adjacent -> cancel both */
    check("sep_rep_cancel",
          "                SEP     #$20\n                REP     #$20\n                LDA     #0\n",
          "                LDA     #0\n");
    /* different operands -> keep both */
    check("sep_rep_diff_kept",
          "                SEP     #$20\n                REP     #$10\n",
          "                SEP     #$20\n                REP     #$10\n");
    /* an instruction between -> keep (something ran in the changed mode) */
    check("rep_nonadjacent_kept",
          "                REP     #$20\n                NOP\n                REP     #$20\n",
          "                REP     #$20\n                NOP\n                REP     #$20\n");

    /* --- Task 1.2: CLC;ADC #k -> INC*k / SEC;SBC #k -> DEC*k (carry dead) ---
     * INC/DEC are the implied-accumulator forms (Merlin32 rejects INA/DEA). */
    check("clcadc_to_ina",
          "                CLC\n                ADC     #1\n                STA     5,s\n                RTL\n",
          "                INC\n                STA     5,s\n                RTL\n");
    check("clcadc_to_ina2",
          "                CLC\n                ADC     #2\n                RTL\n",
          "                INC\n                INC\n                RTL\n");
    check("secsbc_to_dea",
          "                SEC\n                SBC     #1\n                RTL\n",
          "                DEC\n                RTL\n");
    /* carry consumed by a following ADC -> the add's carry is LIVE; keep */
    check("clcadc_keep_carry_live",
          "                CLC\n                ADC     #1\n                ADC     7,s\n                RTL\n",
          "                CLC\n                ADC     #1\n                ADC     7,s\n                RTL\n");
    /* immediate out of {1,2} -> keep */
    check("clcadc_keep_large_imm",
          "                CLC\n                ADC     #100\n                RTL\n",
          "                CLC\n                ADC     #100\n                RTL\n");
    /* labelled CLC is a branch target -> never fold */
    check("clcadc_keep_labeled",
          "L1                 CLC\n                ADC     #1\n                RTL\n",
          "L1                 CLC\n                ADC     #1\n                RTL\n");
    /* carry read across a width toggle must NOT fold: REP/SEP are carry-neutral
     * (M/X width only), so the ADC's carry survives the SEP to the 8-bit ADC. */
    check("clcadc_keep_carry_across_sep",
          "                CLC\n                ADC     #1\n                SEP     #$20\n                ADC     7,s\n                RTL\n",
          "                CLC\n                ADC     #1\n                SEP     #$20\n                ADC     7,s\n                RTL\n");
    /* hook: ADC then BCC reads carry -> carry live (0) */
    if (ph_test_carry_dead_after("                ADC     #1\n                BCC     L1\n", 0) != 0)
        { g_fails++; g_tests++; printf("FAIL carry_live_bcc\n"); }
    else { g_tests++; printf("ok   carry_live_bcc\n"); }

    /* dead store: STA loc then STA loc, no read between -> drop the first */
    check("deadstore_basic",
          "                STA     _fcc_ptr+2\n                LDA     #0\n                STA     _fcc_ptr+2\n",
          "                LDA     #0\n                STA     _fcc_ptr+2\n");
    /* LIVE: [_fcc_ptr] derefs the bank between the two stores -> keep the first */
    check("deadstore_live_indirect_load",
          "                STA     _fcc_ptr+2\n                LDA     [_fcc_ptr]\n                STA     _fcc_ptr+2\n",
          "                STA     _fcc_ptr+2\n                LDA     [_fcc_ptr]\n                STA     _fcc_ptr+2\n");
    /* LIVE: STA [_fcc_ptr],Y stores THROUGH the pointer = reads the bank -> keep */
    check("deadstore_live_indirect_store",
          "                STA     _fcc_ptr+2\n                STA     [_fcc_ptr],Y\n                STA     _fcc_ptr+2\n",
          "                STA     _fcc_ptr+2\n                STA     [_fcc_ptr],Y\n                STA     _fcc_ptr+2\n");
    /* LIVE: indexed deref [_fcc_ptr],Y read -> keep */
    check("deadstore_live_indirect_ldy",
          "                STA     _fcc_ptr+2\n                LDA     [_fcc_ptr],Y\n                STA     _fcc_ptr+2\n",
          "                STA     _fcc_ptr+2\n                LDA     [_fcc_ptr],Y\n                STA     _fcc_ptr+2\n");
    /* different scratch: [_fcc_ptr2] must NOT count as a read of _fcc_ptr -> drop */
    check("deadstore_other_scratch_dropped",
          "                STA     _fcc_ptr\n                LDA     [_fcc_ptr2]\n                STA     _fcc_ptr\n",
          "                LDA     [_fcc_ptr2]\n                STA     _fcc_ptr\n");
    /* offset dead despite interleaved bank store (STA _fcc_ptr+2 != loc) -> drop */
    check("deadstore_offset_across_bank",
          "                STA     _fcc_ptr\n                STA     _fcc_ptr+2\n                STA     _fcc_ptr\n",
          "                STA     _fcc_ptr+2\n                STA     _fcc_ptr\n");
    /* LIVE across a call (callee may read _fcc_ptr) -> keep */
    check("deadstore_live_across_call",
          "                STA     _fcc_ptr+2\n                JSR     foo\n                STA     _fcc_ptr+2\n",
          "                STA     _fcc_ptr+2\n                JSR     foo\n                STA     _fcc_ptr+2\n");
    /* LIVE across a label (branch target) -> keep */
    check("deadstore_live_across_label",
          "                STA     _fcc_ptr+2\nL1                 LDA     #0\n                STA     _fcc_ptr+2\n",
          "                STA     _fcc_ptr+2\nL1                 LDA     #0\n                STA     _fcc_ptr+2\n");
    /* direct LDA loc read -> keep */
    check("deadstore_live_direct_read",
          "                STA     _fcc_ptr+2\n                LDA     _fcc_ptr+2\n                STA     _fcc_ptr+2\n",
          "                STA     _fcc_ptr+2\n                LDA     _fcc_ptr+2\n                STA     _fcc_ptr+2\n");
    /* merlin32 DO/ELSE/FIN: an overwrite inside a conditional-assembly branch is
     * not guaranteed to assemble -> keep the preceding store */
    check("deadstore_keep_across_do",
          "                STA     _fcc_ptr+2\n                DO      1\n                STA     _fcc_ptr+2\n                FIN\n",
          "                STA     _fcc_ptr+2\n                DO      1\n                STA     _fcc_ptr+2\n                FIN\n");
    /* overwrite AFTER the FIN is unconditional (depth 0) -> the first IS dead
     * (scan through the DO/ELSE/FIN block to reach it).  No deref between. */
    check("deadstore_drop_after_fin",
          "                STA     _fcc_ptr+2\n                DO      1\n                NOP\n                FIN\n                STA     _fcc_ptr+2\n",
          "                DO      1\n                NOP\n                FIN\n                STA     _fcc_ptr+2\n");
    /* FGX2 far call (--far-calls): callee may read loc -> barrier, keep the store */
    check("deadstore_keep_across_farcall",
          "                STA     g\n                FGX2_FARCALL foo\n                STA     g\n",
          "                STA     g\n                FGX2_FARCALL foo\n                STA     g\n");
    /* a labeled (branch-target) store must never be dropped (would drop its label) */
    check("deadstore_keep_labeled",
          "L5              STA     g\n                STA     g\n",
          "L5              STA     g\n                STA     g\n");

    /* --- option C, pattern 1: dead LDA --- */
    /* adjacent LDA/LDA: first A is overwritten unread -> drop the first */
    check("dead_lda_basic",
          "                LDA     #0\n                LDA     #3\n",
          "                LDA     #3\n");
    /* width directives between are A-neutral -> still dead (the bank-setup cascade) */
    check("dead_lda_skip_width",
          "                LDA     #1\n                REP     #$20\n                MX      %00\n                LDA     #2\n",
          "                REP     #$20\n                MX      %00\n                LDA     #2\n");
    /* memory RMW (operand form) is A-neutral -> skipped */
    check("dead_lda_skip_mem_inc",
          "                LDA     #5\n                INC     _fcc_img0\n                LDA     #2\n",
          "                INC     _fcc_img0\n                LDA     #2\n");
    /* a store READS A -> live -> keep */
    check("dead_lda_keep_stored",
          "                LDA     #5\n                STA     5,s\n                LDA     #2\n",
          "                LDA     #5\n                STA     5,s\n                LDA     #2\n");
    /* A-ALU reads A -> keep */
    check("dead_lda_keep_alu",
          "                LDA     #5\n                ADC     7,s\n                RTL\n",
          "                LDA     #5\n                ADC     7,s\n                RTL\n");
    /* implied INC = INC A reads A -> keep */
    check("dead_lda_keep_implied_inc",
          "                LDA     #5\n                INC\n                STA     5,s\n",
          "                LDA     #5\n                INC\n                STA     5,s\n");
    /* a branch is a barrier (N/Z may be read) -> keep */
    check("dead_lda_keep_branch",
          "                LDA     #5\n                BEQ     L1\n",
          "                LDA     #5\n                BEQ     L1\n");
    /* the redefining LDA is a branch target (labeled) -> keep (A live-in from elsewhere) */
    check("dead_lda_keep_labeled_redef",
          "                LDA     #5\nL1                 LDA     #2\n",
          "                LDA     #5\nL1                 LDA     #2\n");
    /* TXA redefines A without reading it -> first LDA dead */
    check("dead_lda_redef_txa",
          "                LDA     #5\n                TXA\n",
          "                TXA\n");
    /* PLA redefines A -> first LDA dead */
    check("dead_lda_redef_pla",
          "                LDA     #5\n                PLA\n",
          "                PLA\n");
    /* a labeled LDA is itself a branch target -> never drop */
    check("dead_lda_keep_self_labeled",
          "L9                 LDA     #5\n                LDA     #2\n",
          "L9                 LDA     #5\n                LDA     #2\n");
    /* width NARROWING (SEP): a later 8-bit redefine is a PARTIAL overwrite, so a
     * prior 16-bit LDA's high byte is live -> KEEP across the SEP (review lens A). */
    check("dead_lda_keep_across_sep",
          "                LDA     #$1234\n                SEP     #$20\n                MX      %10\n                LDA     #$56\n                STA     g\n",
          "                LDA     #$1234\n                SEP     #$20\n                MX      %10\n                LDA     #$56\n                STA     g\n");
    /* TSB (memory form) READS A (M |= A) -> the feeding LDA #mask is live -> KEEP
     * (review lens C): TSB/TRB must not be treated as A-neutral. */
    check("dead_lda_keep_before_tsb",
          "                LDA     #$0001\n                TSB     _flag\n                LDA     #5\n",
          "                LDA     #$0001\n                TSB     _flag\n                LDA     #5\n");
    /* hook: LDA then LDA -> dead (1) */
    if (ph_test_dead_a_after("                LDA     #0\n                LDA     #3\n", 0) != 1)
        { g_fails++; g_tests++; printf("FAIL dead_a_overwritten\n"); }
    else { g_tests++; printf("ok   dead_a_overwritten\n"); }
    /* hook: LDA then STA (reads A) -> live (0) */
    if (ph_test_dead_a_after("                LDA     #0\n                STA     5,s\n", 0) != 0)
        { g_fails++; g_tests++; printf("FAIL dead_a_live_store\n"); }
    else { g_tests++; printf("ok   dead_a_live_store\n"); }

    /* --- option C, pattern 2: empty width round-trip --- */
    /* SEP/MX .. REP/MX wrapper, nothing real between, entry MX == exit MX -> drop all 4 */
    check("ewr_drop_wrapper",
          "                MX      %00\n                SEP     #$20\n                MX      %10\n                REP     #$20\n                MX      %00\n                LDA     #1\n",
          "                MX      %00\n                LDA     #1\n");
    /* a real instruction inside the wrapper -> keep (something ran at 8-bit) */
    check("ewr_keep_nonempty",
          "                MX      %00\n                SEP     #$20\n                MX      %10\n                STA     g\n                REP     #$20\n                MX      %00\n",
          "                MX      %00\n                SEP     #$20\n                MX      %10\n                STA     g\n                REP     #$20\n                MX      %00\n");
    /* entry MX (%10) != exit MX (%00) -> NET width change -> keep (unsafe to drop).
     * MX-separated so this exercises pattern 2 (not the adjacent pat_repsep). */
    check("ewr_keep_net_change",
          "                MX      %10\n                SEP     #$20\n                MX      %10\n                REP     #$20\n                MX      %00\n",
          "                MX      %10\n                SEP     #$20\n                MX      %10\n                REP     #$20\n                MX      %00\n");
    /* no prevailing entry MX in the BB (ENT boundary) -> can't prove net-zero -> keep */
    check("ewr_keep_no_entry_mx",
          "main               ENT\n                SEP     #$20\n                MX      %10\n                REP     #$20\n                MX      %00\n",
          "main               ENT\n                SEP     #$20\n                MX      %10\n                REP     #$20\n                MX      %00\n");
    /* TWO interior MX -> BOTH must be deleted (review lens B), else the survivor
     * desyncs the assembler width.  Drop SEP/REP + both interior MX + exit MX. */
    check("ewr_drop_two_interior_mx",
          "                MX      %00\n                SEP     #$20\n                MX      %10\n                MX      %10\n                REP     #$20\n                MX      %00\n                LDA     #1\n",
          "                MX      %00\n                LDA     #1\n");
    /* a LABELED interior MX is a branch target -> bail, keep the whole block (lens C) */
    check("ewr_keep_labeled_mx",
          "                MX      %00\n                SEP     #$20\nL1                 MX      %10\n                REP     #$20\n                MX      %00\n",
          "                MX      %00\n                SEP     #$20\nL1                 MX      %10\n                REP     #$20\n                MX      %00\n");
    /* pat_repsep_adjacent cancel must NOT drop a LABELED first line (lens B): the
     * label would be lost.  Keep both. */
    check("repsep_keep_labeled_cancel",
          "L1                 SEP     #$20\n                REP     #$20\n                LDA     #0\n",
          "L1                 SEP     #$20\n                REP     #$20\n                LDA     #0\n");


    /* pat_neg_const: a negated literal is loaded directly */
    check("neg_const_fold",
          "                LDA     #1\n                EOR     #$FFFF\n                INC\n                STA     x\n", "                LDA     #$FFFF\n                STA     x\n");
    /* ...but never a LABELED load, whose label is a branch target */
    check("neg_const_keep_labeled",
          "L1                 LDA     #1\n                EOR     #$FFFF\n                INC\n                STA     x\n", "L1                 LDA     #1\n                EOR     #$FFFF\n                INC\n                STA     x\n");

    /* pat_tmpb_const: the reader takes the literal; the store and the dead
     * load go */
    check("tmpb_cmp_const",
          "                LDA     #10\n                STA     _fcc_tmp_b\n                TXA\n                CMP     _fcc_tmp_b\n                BEQ     L2\n", "                TXA\n                CMP     #10\n                BEQ     L2\n");
    /* a stacked constant: PHA / LDA #k / STA / PLA / CMP -> CMP #k */
    check("tmpb_cmp_stacked",
          "                PHA\n                LDA     #5\n                STA     _fcc_tmp_b\n                PLA\n                CMP     _fcc_tmp_b\n                BNE     L2\n", "                CMP     #5\n                BNE     L2\n");
    /* SEC between the transfer and the reader */
    check("tmpb_sbc_const",
          "                LDA     #0\n                STA     _fcc_tmp_b\n                TXA\n                SEC\n                SBC     _fcc_tmp_b\n                BVC     L4\n", "                TXA\n                SEC\n                SBC     #0\n                BVC     L4\n");
    /* A is still read (ASL works on the loaded k): the load stays */
    check("tmpb_keep_live_load",
          "                LDA     #3\n                STA     _fcc_tmp_b\n                ASL\n                CLC\n                ADC     _fcc_tmp_b\n                STA     y\n", "                LDA     #3\n                ASL\n                CLC\n                ADC     #3\n                STA     y\n");
    /* _fcc_tmp_b read again later in the block: nothing changes */
    check("tmpb_keep_live_after",
          "                LDA     #10\n                STA     _fcc_tmp_b\n                TXA\n                CMP     _fcc_tmp_b\n                LDA     _fcc_tmp_b\n                STA     y\n", "                LDA     #10\n                STA     _fcc_tmp_b\n                TXA\n                CMP     _fcc_tmp_b\n                LDA     _fcc_tmp_b\n                STA     y\n");
    /* a width change between the store and the reader: nothing changes */
    check("tmpb_keep_width_change",
          "                LDA     #10\n                STA     _fcc_tmp_b\n                SEP     #$20\n                TXA\n                CMP     _fcc_tmp_b\n", "                LDA     #10\n                STA     _fcc_tmp_b\n                SEP     #$20\n                TXA\n                CMP     _fcc_tmp_b\n");
    /* a unit that reads _fcc_tmp_b with no store in the same block breaks
     * the invariant the rules rest on: none of them run */
    check("tmpb_invariant_off",
          "                LDA     _fcc_tmp_b\n                STA     y\n                LDA     #10\n                STA     _fcc_tmp_b\n                TXA\n                CMP     _fcc_tmp_b\n                BEQ     L2\n", "                LDA     _fcc_tmp_b\n                STA     y\n                LDA     #10\n                STA     _fcc_tmp_b\n                TXA\n                CMP     _fcc_tmp_b\n                BEQ     L2\n");

    /* the INC fold keeps an ADC whose V a BVC reads */
    check("clcadc_keep_v_read",
          "                CLC\n                ADC     #1\n                BVC     L5\n", "                CLC\n                ADC     #1\n                BVC     L5\n");

    /* a far conditional within reach becomes the inverse short branch */
    check("relax_pair",
          "                BNE     *+5\n                BRL     L1\n                NOP\nL1                 ENT\n",
          "                BEQ     L1\n                NOP\nL1                 ENT\n");
    /* backward, and a lone BRL becomes BRA */
    check("relax_back_brl",
          "L2                 ENT\n                NOP\n                BRL     L2\n",
          "L2                 ENT\n                NOP\n                BRA     L2\n");
    /* 43 four-byte stores put L3 at 172, beyond +127: the pair stays */
    {
        static char in[4096];
        size_t k;
        strcpy(in, "                BMI     *+5\n                BRL     L3\n");
        for (k = 0; k < 43; k++)
            strcat(in, "                STA     far\n");
        strcat(in, "L3                 ENT\n");
        check("relax_out_of_reach", in, in);
    }
    /* a line it cannot size refuses every branch across it */
    check("relax_unknown_line",
          "                BRL     L4\n                HEX     0102\nL4                 ENT\n",
          "                BRL     L4\n                HEX     0102\nL4                 ENT\n");
    /* a BRL inside the reach of a `*+7' keeps its 3 bytes */
    check("relax_pinned_by_skip",
          "                BEQ     *+7\n                LDA     #0\n                BRL     L5\n                NOP\nL5                 ENT\n",
          "                BEQ     *+7\n                LDA     #0\n                BRL     L5\n                NOP\nL5                 ENT\n");

    /* CMP #0 after LDA: N and Z are already A's, and no path reads C */
    check("cmp0_after_lda",
          "                LDA     x\n                CMP     #0\n                BNE     L6\n                RTL\nL6                 CLC\n                RTL\n",
          "                LDA     x\n                BNE     L6\n                RTL\nL6                 CLC\n                RTL\n");
    /* the taken path reads the compare's carry: kept */
    check("cmp0_keep_carry_at_label",
          "                LDA     x\n                CMP     #0\n                BNE     L7\n                RTL\nL7                 ADC     #1\n                RTL\n",
          "                LDA     x\n                CMP     #0\n                BNE     L7\n                RTL\nL7                 ADC     #1\n                RTL\n");
    /* a DO whose one arm writes C and the other does not: kept */
    check("cmp0_keep_do_one_arm",
          "                LDA     x\n                CMP     #0\n                DO      k\n                CLC\n                ELSE\n                NOP\n                FIN\n                ROL\n",
          "                LDA     x\n                CMP     #0\n                DO      k\n                CLC\n                ELSE\n                NOP\n                FIN\n                ROL\n");
    /* STA leaves N and Z from an earlier value: kept */
    check("cmp0_keep_after_sta",
          "                STA     x\n                CMP     #0\n                BEQ     L8\nL8                 RTL\n",
          "                STA     x\n                CMP     #0\n                BEQ     L8\nL8                 RTL\n");
    /* a far pair out of reach is followed to its label and past its BRL */
    {
        static char in[4096], want[4096];
        size_t k;
        strcpy(in, "                AND     #128\n                CMP     #0\n"
                   "                BNE     *+5\n                BRL     L10\n");
        strcpy(want, "                AND     #128\n"
                     "                BNE     *+5\n                BRL     L10\n");
        for (k = 0; k < 43; k++) {
            strcat(in, "                STA     far\n");
            strcat(want, "                STA     far\n");
        }
        strcat(in, "                RTL\nL10                CLC\n                RTL\n");
        strcat(want, "                RTL\nL10                CLC\n                RTL\n");
        check("cmp0_far_pair", in, want);
    }
    /* a store between leaves A, N and Z as DEC set them */
    check("cmp0_after_store",
          "                DEC\n                STA     [_fcc_fpr0]\n                CMP     #0\n                BMI     L9\n                RTL\nL9                 RTL\n",
          "                DEC\n                STA     [_fcc_fpr0]\n                BMI     L9\n                RTL\nL9                 RTL\n");
    /* TAX ; TXA puts back what A holds */
    check("tax_txa",
          "                TAX\n                TXA\n                AND     #128\n",
          "                TAX\n                AND     #128\n");
    /* a TAX no path reads X from goes; a read on either path keeps it */
    check("dead_tax",
          "                TAX\n                AND     #128\n                BEQ     L9\n                LDX     #0\n                RTL\nL9                 TSX\n                RTL\n",
          "                AND     #128\n                BEQ     L9\n                LDX     #0\n                RTL\nL9                 TSX\n                RTL\n");
    check("tax_before_setjmp",
          "                TAX\n                FGX2_FARCALL setjmp\n                LDX     #0\n                RTL\n",
          "                TAX\n                FGX2_FARCALL setjmp\n                LDX     #0\n                RTL\n");
    check("tax_at_return",
          "                TAX\n                LDA     #0\n                RTL\n",
          "                TAX\n                LDA     #0\n                RTL\n");
    check("tax_read_at_label",
          "                TAX\n                AND     #128\n                BEQ     L9\n                RTL\nL9                 TXA\n                RTL\n",
          "                TAX\n                AND     #128\n                BEQ     L9\n                RTL\nL9                 TXA\n                RTL\n");
    check("tax_before_jsr",
          "                TAX\n                LDA     #1\n                JSR     _fcc_x\n                RTL\n",
          "                TAX\n                LDA     #1\n                JSR     _fcc_x\n                RTL\n");
    check("tax_indexed",
          "                TAX\n                LDAL    $000000,X\n                RTL\n",
          "                TAX\n                LDAL    $000000,X\n                RTL\n");
    check("tax_nz_live",
          "                TAX\n                BEQ     L9\n                RTL\nL9                 RTL\n",
          "                TAX\n                BEQ     L9\n                RTL\nL9                 RTL\n");

    /* A promoted pointer's register copy, read in place (pat_img_fpr_alias):
     * the copy into _fcc_fpr0 goes and its readers read the img pair. */
    check("img_alias",
          "                LDA     _fcc_img1\n                STA     _fcc_fpr0+2\n                LDA     _fcc_img0\n                STA     _fcc_fpr0\n                LDY     #4\n                LDA     [_fcc_fpr0],Y\n                STA     gx\n                LDA     #1\n                STA     _fcc_fpr0\n                STA     _fcc_fpr0+2\n                RTL\n",
          "                LDY     #4\n                LDA     [_fcc_img0],Y\n                STA     gx\n                LDA     #1\n                STA     _fcc_fpr0\n                STA     _fcc_fpr0+2\n                RTL\n");
    /* the pair is written before the reader: the reader wants the OLD
     * pointer, which only the register still holds -- keep the copy */
    check("img_alias_pair_written",
          "                LDA     _fcc_img1\n                STA     _fcc_fpr0+2\n                LDA     _fcc_img0\n                STA     _fcc_fpr0\n                LDA     #9\n                STA     _fcc_img0\n                LDY     #4\n                LDA     [_fcc_fpr0],Y\n                STA     gx\n                STZ     _fcc_fpr0\n                STZ     _fcc_fpr0+2\n                RTL\n",
          "                LDA     _fcc_img1\n                STA     _fcc_fpr0+2\n                LDA     _fcc_img0\n                STA     _fcc_fpr0\n                LDA     #9\n                STA     _fcc_img0\n                LDY     #4\n                LDA     [_fcc_fpr0],Y\n                STA     gx\n                STZ     _fcc_fpr0\n                STZ     _fcc_fpr0+2\n                RTL\n");
    /* _fcc_fpr0 is the pointer return register: a return reads it */
    check("img_alias_return_fpr0",
          "                LDA     _fcc_img1\n                STA     _fcc_fpr0+2\n                LDA     _fcc_img0\n                STA     _fcc_fpr0\n                LDY     #4\n                LDA     [_fcc_fpr0],Y\n                STA     gx\n                RTL\n",
          "                LDA     _fcc_img1\n                STA     _fcc_fpr0+2\n                LDA     _fcc_img0\n                STA     _fcc_fpr0\n                LDY     #4\n                LDA     [_fcc_fpr0],Y\n                STA     gx\n                RTL\n");
    /* an _fcc_ runtime helper touches neither register nor pair */
    check("img_alias_past_helper",
          "                LDA     _fcc_img1\n                STA     _fcc_fpr0+2\n                LDA     _fcc_img0\n                STA     _fcc_fpr0\n                JSR     _fcc_mul16\n                LDY     #4\n                LDA     [_fcc_fpr0],Y\n                STA     gx\n                STZ     _fcc_fpr0\n                STZ     _fcc_fpr0+2\n                RTL\n",
          "                LDA     _fcc_img0\n                JSR     _fcc_mul16\n                LDY     #4\n                LDA     [_fcc_img0],Y\n                STA     gx\n                STZ     _fcc_fpr0\n                STZ     _fcc_fpr0+2\n                RTL\n");
    /* a C call clobbers the far-pointer registers without reading them */
    check("img_alias_c_call",
          "                LDA     _fcc_img1\n                STA     _fcc_fpr0+2\n                LDA     _fcc_img0\n                STA     _fcc_fpr0\n                LDY     #4\n                LDA     [_fcc_fpr0],Y\n                PHA\n                JSL     foo\n                PLY\n                RTL\n",
          "                LDY     #4\n                LDA     [_fcc_img0],Y\n                PHA\n                JSL     foo\n                PLY\n                RTL\n");
    /* `[_fcc_img0]' reads the bank byte in _fcc_img1, so the first store
     * of _fcc_img1 is live, not overwritten unread */
    check("img_bank_cell_read",
          "                LDA     #1\n                STA     _fcc_img1\n                LDY     #2\n                LDA     [_fcc_img0],Y\n                STA     gx\n                LDA     #2\n                STA     _fcc_img1\n                RTL\n",
          "                LDA     #1\n                STA     _fcc_img1\n                LDY     #2\n                LDA     [_fcc_img0],Y\n                STA     gx\n                LDA     #2\n                STA     _fcc_img1\n                RTL\n");

    /* (option C pattern 3 redundant-restore was dropped: 0 corpus yield.) */

    /* a frame base nothing reads goes, and the parameter is two bytes nearer */
    check("frame_no_base",
          "f              ENT\n                PEI     _fcc_fb\n                TSC\n"
          "                SEC\n                SBC     #f_FRAMESIZE\n"
          "f_stkok        TCS\n                STA     _fcc_fb\n                INC     _fcc_fb\n"
          "                LDA     6+f_FRAMESIZE,S   ; fccstk d=0 b=6 fs\n"
          "                STA     1,S\n"
          "                TAY\n                TSC\n                CLC\n"
          "                ADC     #f_FRAMESIZE\n                TCS\n"
          "                PLA\n                STA     _fcc_fb\n                TYA\n                RTL\n"
          "f_FRAMESIZE   EQU     2\nf_STKGUARD    EQU     0\n",
          "f              ENT\n                PHA\nf_stkok\n"
          "                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs\n"
          "                STA     1,S\n                PLX\n                RTL\n"
          "f_FRAMESIZE   EQU     2\nf_STKGUARD    EQU     0\n");
    /* one that is read stays, and so does everything about it */
    {
        const char *kept =
          "f              ENT\n                PEI     _fcc_fb\n                TSC\n"
          "                SEC\n                SBC     #f_FRAMESIZE\n"
          "f_stkok        TCS\n                STA     _fcc_fb\n                INC     _fcc_fb\n"
          "                LDA     _fcc_fb\n                STA     1,S\n"
          "                TAY\n                TSC\n                CLC\n"
          "                ADC     #f_FRAMESIZE\n                TCS\n"
          "                PLA\n                STA     _fcc_fb\n                TYA\n                RTL\n"
          "f_FRAMESIZE   EQU     2\nf_STKGUARD    EQU     0\n";
        check("frame_base_read", kept, kept);
    }
    /* near or far is settled here */
    check("frame_gate_near",
          "                DO      6+f_FRAMESIZE/256\n                TSC\n                ELSE\n"
          "                LDA     6+f_FRAMESIZE,S\n                FIN\n                RTL\nf_FRAMESIZE   EQU     8\n",
          "                LDA     6+f_FRAMESIZE,S\n                RTL\nf_FRAMESIZE   EQU     8\n");
    check("frame_gate_far",
          "                DO      6+f_FRAMESIZE/256\n                TSC\n                ELSE\n"
          "                LDA     6+f_FRAMESIZE,S\n                FIN\n                RTL\nf_FRAMESIZE   EQU     250\n",
          "                TSC\n                RTL\nf_FRAMESIZE   EQU     250\n");
    /* a constant through a stride: 7 * 42 */
    check("const_chain",
          "                MX      %00\n                LDA     #7\n                STA     _fcc_tmp_b\n"
          "                ASL\n                ASL\n                CLC\n                ADC     _fcc_tmp_b\n"
          "                ASL\n                ASL\n                CLC\n                ADC     _fcc_tmp_b\n"
          "                ASL\n                CLC\n                ADC     _fcc_fpr0\n"
          "                STA     _fcc_fpr0\n                CLC\n                RTL\n",
          "                MX      %00\n                LDA     _fcc_fpr0\n                CLC\n"
          "                ADC     #294\n                STA     _fcc_fpr0\n                CLC\n                RTL\n");
    /* the operand in place of the scratch cell */
    check("tmpb_operand",
          "                MX      %00\n                TAX\n                LDA     n\n"
          "                STA     _fcc_tmp_b\n                TXA\n                SEC\n"
          "                SBC     _fcc_tmp_b\n                RTL\n",
          "                MX      %00\n                SEC\n                SBC     n\n                RTL\n");
    /* ... not when X is wanted after */
    check("tmpb_operand_x_live",
          "                MX      %00\n                TAX\n                LDA     n\n"
          "                STA     _fcc_tmp_b\n                TXA\n                SEC\n"
          "                SBC     _fcc_tmp_b\n                STX     m\n                RTL\n",
          "                MX      %00\n                TAX\n                LDA     n\n"
          "                STA     _fcc_tmp_b\n                TXA\n                SEC\n"
          "                SBC     _fcc_tmp_b\n                STX     m\n                RTL\n");
    /* x > 0 */
    check("above_zero",
          "                MX      %00\n                LDA     x\n                TAX\n"
          "                STZ     _fcc_tmp_b\n                TXA\n                LDX     _fcc_tmp_b\n"
          "                STA     _fcc_tmp_b\n                TXA\n                SEC\n"
          "                SBC     _fcc_tmp_b\n                BVC     L1\n                EOR     #$8000\nL1\n"
          "                BPL     L0\n                LDA     #1\n                CLC\n                RTL\n"
          "L0\n                LDA     #2\n                CLC\n                RTL\n",
          "                MX      %00\n                LDA     x\n                BMI     L0\n"
          "                BEQ     L0\nL1\n                LDA     #1\n                CLC\n                RTL\n"
          "L0\n                LDA     #2\n                CLC\n                RTL\n");

    /* the frame of a function with no locals, its conditionals settled */
    check("frame_no_locals",
          "f              ENT\n                PEI     _fcc_fb\n                TSC\n"
          "                SEC\n                SBC     #f_FRAMESIZE\n"
          "                DO      f_STKGUARD\n                BCC     f_stkovf\n                FIN\n"
          "f_stkok        TCS\n                STA     _fcc_fb\n                INC     _fcc_fb\n"
          "                LDA     x\n"
          "                TAY\n                TSC\n                CLC\n"
          "                ADC     #f_FRAMESIZE\n                TCS\n"
          "                PLA\n                STA     _fcc_fb\n                TYA\n                RTL\n"
          "f_FRAMESIZE   EQU     0\nf_STKGUARD    EQU     0\n",
          "f              ENT\nf_stkok\n                LDA     x\n                RTL\n"
          "f_FRAMESIZE   EQU     0\nf_STKGUARD    EQU     0\n");
    /* an object in the data bank: named, or by X */
    check("data_ptr_const",
          "                MX      %00\n                LDA     #p+214\n                STA     _fcc_fpr1\n"
          "                PHB\n                PHB\n                PLA\n                STA     _fcc_fpr1+2\n"
          "                LDY     #2\n                LDA     [_fcc_fpr1],Y\n;__FPRDEAD 1 1\n                RTL\n",
          "                MX      %00\n                LDA     p+216\n                RTL\n");
    check("data_ptr_index",
          "                MX      %00\n                ADC     #p\n                STA     _fcc_fpr1\n"
          "                PHB\n                PHB\n                PLA\n                STA     _fcc_fpr1+2\n"
          "                LDY     #6\n                LDA     [_fcc_fpr1],Y\n                STA     m\n"
          "                LDY     #4\n                LDA     [_fcc_fpr1],Y\n                RTL\n",
          "                MX      %00\n                ADC     #p\n                TAX\n"
          "                LDA:    6,X\n                STA     m\n                LDA:    4,X\n                RTL\n");
    /* not when the pointer itself is wanted, nor in _fcc_fpr0 at a return */
    {
        const char *kept =
          "                MX      %00\n                ADC     #p\n                STA     _fcc_fpr1\n"
          "                PHB\n                PHB\n                PLA\n                STA     _fcc_fpr1+2\n"
          "                LDY     #6\n                LDA     [_fcc_fpr1],Y\n                STA     m\n"
          "                PEI     _fcc_fpr1\n                RTL\n";
        const char *ret =
          "                MX      %00\n                ADC     #p\n                STA     _fcc_fpr0\n"
          "                PHB\n                PHB\n                PLA\n                STA     _fcc_fpr0+2\n"
          "                LDY     #6\n                LDA     [_fcc_fpr0],Y\n                STA     m\n"
          "                RTL\n";
        check("data_ptr_pushed", kept, kept);
        check("data_ptr_returned", ret, ret);
    }


    /* p++ in a loop is one INC, the yield at its head notwithstanding */
    check("loop_ptr_step",
          "f ENT\n"
          "L0\n"
          "                LDAL    KFGX_YIELD_MIRROR\n"
          "                BEQ     *+5\n"
          "                JSR     _fcc_safepoint\n"
          "                LDA     [_fcc_img1]\n"
          "                AND     #$00FF\n"
          "                BEQ     L1\n"
          "                LDA     _fcc_img2\n"
          "                STA     _fcc_ptr+2\n"
          "                LDA     _fcc_img1\n"
          "                CLC\n"
          "                ADC     #1\n"
          "                STA     _fcc_img1\n"
          "                BRA     L0\n"
          "L1\n"
          "                LDA     _fcc_img0\n"
          "                RTL\n",
          "f ENT\n"
          "L0\n"
          "                LDAL    KFGX_YIELD_MIRROR\n"
          "                BEQ     *+5\n"
          "                JSR     _fcc_safepoint\n"
          "                LDA     [_fcc_img1]\n"
          "                AND     #$00FF\n"
          "                BEQ     L1\n"
          "                INC     _fcc_img1\n"
          "                BRA     L0\n"
          "L1\n"
          "                LDA     _fcc_img0\n"
          "                RTL\n");
    /* the noted pointer is read: both stores stay */
    check("ptr_step_value_used",
          "f ENT\n"
          "                LDA     _fcc_img2\n"
          "                STA     _fcc_ptr+2\n"
          "                LDA     _fcc_img1\n"
          "                STA     _fcc_ptr\n"
          "                LDA     [_fcc_ptr]\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     _fcc_img2\n"
          "                STA     _fcc_ptr+2\n"
          "                LDA     _fcc_img1\n"
          "                STA     _fcc_ptr\n"
          "                LDA     [_fcc_ptr]\n"
          "                RTL\n");
    /* a runtime helper may take _fcc_ptr */
    check("ptr_bank_helper_reads",
          "f ENT\n"
          "                LDA     _fcc_img2\n"
          "                STA     _fcc_ptr+2\n"
          "                JSR     _fcc_long_load\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     _fcc_img2\n"
          "                STA     _fcc_ptr+2\n"
          "                JSR     _fcc_long_load\n"
          "                RTL\n");
    /* a C call does not take A */
    check("dead_load_before_call",
          "f ENT\n"
          "                LDA     _fcc_img1\n"
          "                PEI     _fcc_img2\n"
          "                PEI     _fcc_img1\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n",
          "f ENT\n"
          "                PEI     _fcc_img2\n"
          "                PEI     _fcc_img1\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n");
    /* a helper does */
    check("load_before_helper_kept",
          "f ENT\n"
          "                LDA     _fcc_img1\n"
          "                PEI     _fcc_img2\n"
          "                FGX2_FARCALL _fcc_ll_shl\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     _fcc_img1\n"
          "                PEI     _fcc_img2\n"
          "                FGX2_FARCALL _fcc_ll_shl\n"
          "                RTL\n");
    /* so may the setjmp family */
    check("load_before_longjmp_kept",
          "f ENT\n"
          "                LDA     _fcc_img1\n"
          "                PEI     _fcc_img2\n"
          "                FGX2_FARCALL longjmp\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     _fcc_img1\n"
          "                PEI     _fcc_img2\n"
          "                FGX2_FARCALL longjmp\n"
          "                RTL\n");
    /* a constant argument */
    check("push_const",
          "f ENT\n"
          "                LDA     #7\n"
          "                PHA\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n",
          "f ENT\n"
          "                PEA     7\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n");
    /* A is read after the push */
    check("push_const_a_live",
          "f ENT\n"
          "                LDA     #7\n"
          "                PHA\n"
          "                STA     _fcc_img1\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     #7\n"
          "                PHA\n"
          "                STA     _fcc_img1\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n");
    /* a null pointer argument */
    check("push_null",
          "f ENT\n"
          "                LDA     #0\n"
          "                STA     _fcc_fpr0\n"
          "                STZ     _fcc_fpr0+2\n"
          "                PEI     _fcc_fpr0+2\n"
          "                PEI     _fcc_fpr0\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n",
          "f ENT\n"
          "                PEA     0\n"
          "                PEA     0\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n");
    /* the register is a return's value */
    check("push_null_reg_live",
          "f ENT\n"
          "                LDA     #0\n"
          "                STA     _fcc_fpr0\n"
          "                STZ     _fcc_fpr0+2\n"
          "                PEI     _fcc_fpr0+2\n"
          "                PEI     _fcc_fpr0\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     #0\n"
          "                STA     _fcc_fpr0\n"
          "                STZ     _fcc_fpr0+2\n"
          "                PEI     _fcc_fpr0+2\n"
          "                PEI     _fcc_fpr0\n"
          "                RTL\n");
    /* ~(16|1) */
    check("const_fold",
          "f ENT\n"
          "                LDA     #16\n"
          "                ORA     #1\n"
          "                EOR     #$FFFF\n"
          "                STA     _fcc_img1\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     #65518\n"
          "                STA     _fcc_img1\n"
          "                RTL\n");
    /* the same index */
    check("ldy_again",
          "f ENT\n"
          "                LDY     #6\n"
          "                LDA     [_fcc_img1],Y\n"
          "                ORA     #2\n"
          "                LDY     #6\n"
          "                STA     [_fcc_img1],Y\n"
          "                RTL\n",
          "f ENT\n"
          "                LDY     #6\n"
          "                LDA     [_fcc_img1],Y\n"
          "                ORA     #2\n"
          "                STA     [_fcc_img1],Y\n"
          "                RTL\n");
    /* a call loses Y */
    check("ldy_after_call_kept",
          "f ENT\n"
          "                LDY     #6\n"
          "                LDA     [_fcc_img1],Y\n"
          "                PHA\n"
          "                FGX2_FARCALL g\n"
          "                LDY     #6\n"
          "                STA     [_fcc_img1],Y\n"
          "                RTL\n",
          "f ENT\n"
          "                LDY     #6\n"
          "                LDA     [_fcc_img1],Y\n"
          "                PHA\n"
          "                FGX2_FARCALL g\n"
          "                LDY     #6\n"
          "                STA     [_fcc_img1],Y\n"
          "                RTL\n");
    /* a label can be reached with another Y */
    check("ldy_at_label_kept",
          "f ENT\n"
          "                LDY     #6\n"
          "                LDA     [_fcc_img1],Y\n"
          "L4\n"
          "                LDY     #6\n"
          "                STA     [_fcc_img1],Y\n"
          "                BRA     L4\n",
          "f ENT\n"
          "                LDY     #6\n"
          "                LDA     [_fcc_img1],Y\n"
          "L4\n"
          "                LDY     #6\n"
          "                STA     [_fcc_img1],Y\n"
          "                BRA     L4\n");
    /* masked again after the byte store */
    check("mask_before_store_again",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                AND     #$00FF\n"
          "                SEP     #$20\n"
          "                MX      %10\n"
          "                STA     [_fcc_img0]\n"
          "                REP     #$20\n"
          "                MX      %00\n"
          "                INC     _fcc_img0\n"
          "                AND     #$00FF\n"
          "                STA     _fcc_img4\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                SEP     #$20\n"
          "                MX      %10\n"
          "                STA     [_fcc_img0]\n"
          "                REP     #$20\n"
          "                MX      %00\n"
          "                INC     _fcc_img0\n"
          "                AND     #$00FF\n"
          "                STA     _fcc_img4\n"
          "                RTL\n");
    /* the whole word is read after it */
    check("mask_before_store_used",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                AND     #$00FF\n"
          "                SEP     #$20\n"
          "                MX      %10\n"
          "                STA     [_fcc_img0]\n"
          "                REP     #$20\n"
          "                MX      %00\n"
          "                STA     _fcc_img4\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                AND     #$00FF\n"
          "                SEP     #$20\n"
          "                MX      %10\n"
          "                STA     [_fcc_img0]\n"
          "                REP     #$20\n"
          "                MX      %00\n"
          "                STA     _fcc_img4\n"
          "                RTL\n");
    /* a branch reads the mask's Z */
    check("mask_before_store_flags",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                AND     #$00FF\n"
          "                SEP     #$20\n"
          "                MX      %10\n"
          "                STA     [_fcc_img0]\n"
          "                REP     #$20\n"
          "                MX      %00\n"
          "                BEQ     L1\n"
          "                LDA     #1\n"
          "L1\n"
          "                LDA     #0\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                AND     #$00FF\n"
          "                SEP     #$20\n"
          "                MX      %10\n"
          "                STA     [_fcc_img0]\n"
          "                REP     #$20\n"
          "                MX      %00\n"
          "                BEQ     L1\n"
          "                LDA     #1\n"
          "L1\n"
          "                LDA     #0\n"
          "                RTL\n");
    /* the foot of a while */
    check("branch_over",
          "f ENT\n"
          "L0\n"
          "                LDA     _fcc_img1\n"
          "                BEQ     L1\n"
          "                BRA     L0\n"
          "L1\n"
          "                RTL\n",
          "f ENT\n"
          "L0\n"
          "                LDA     _fcc_img1\n"
          "                BNE     L0\n"
          "L1\n"
          "                RTL\n");
    /* the label is not next */
    check("branch_over_elsewhere",
          "f ENT\n"
          "L0\n"
          "                LDA     _fcc_img1\n"
          "                BEQ     L2\n"
          "                BRA     L0\n"
          "L1\n"
          "                INC     _fcc_img1\n"
          "L2\n"
          "                RTL\n",
          "f ENT\n"
          "L0\n"
          "                LDA     _fcc_img1\n"
          "                BEQ     L2\n"
          "                BRA     L0\n"
          "L1\n"
          "                INC     _fcc_img1\n"
          "L2\n"
          "                RTL\n");
    /* *p++ of an int */
    check("step_word",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                PHA\n"
          "                LDA     _fcc_img2\n"
          "                INC\n"
          "                INC\n"
          "                STA     _fcc_img2\n"
          "                PLA\n"
          "                STA     [_fcc_img0]\n"
          "                LDA     #0\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                INC     _fcc_img2\n"
          "                INC     _fcc_img2\n"
          "                STA     [_fcc_img0]\n"
          "                LDA     #0\n"
          "                RTL\n");
    /* a branch reads the value's Z */
    check("step_word_flags",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                PHA\n"
          "                LDA     _fcc_img2\n"
          "                INC\n"
          "                INC\n"
          "                STA     _fcc_img2\n"
          "                PLA\n"
          "                BEQ     L1\n"
          "                INC     _fcc_img5\n"
          "L1\n"
          "                LDA     #0\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     [_fcc_img2]\n"
          "                PHA\n"
          "                LDA     _fcc_img2\n"
          "                INC\n"
          "                INC\n"
          "                STA     _fcc_img2\n"
          "                PLA\n"
          "                BEQ     L1\n"
          "                INC     _fcc_img5\n"
          "L1\n"
          "                LDA     #0\n"
          "                RTL\n");
    /* a pointer argument out of the frame: the second word is a push deeper */
    check("push_frame_ptr",
          "f ENT\n"
          "                LDA     8+f_FRAMESIZE,S   ; fccstk d=2 b=6 fs\n"
          "                STA     _fcc_fpr0+2\n"
          "                LDA     6+f_FRAMESIZE,S   ; fccstk d=2 b=4 fs\n"
          "                PEI     _fcc_fpr0+2\n"
          "                PHA\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n",
          "f ENT\n"
          "                LDA     8+f_FRAMESIZE,S   ; fccstk d=2 b=6 fs\n"
          "                PHA\n"
          "                LDA     8+f_FRAMESIZE,S   ; fccstk d=4 b=4 fs\n"
          "                PHA\n"
          "                FGX2_FARCALL g\n"
          "                RTL\n");

    printf("\n%d/%d passed\n", g_tests - g_fails, g_tests);
    return g_fails ? 1 : 0;
}
