;==============================================================================
; kc_bzero.s - `bzero' for kernel C, in the bank that calls it.
;
; Assembly upstream as well: 4.3BSD-Reno's kernel calls bzero from C
; (kern/vfs_subr.c ndinit: `bzero((caddr_t)ndp, sizeof(struct nameidata))')
; and defines it per machine.  The 65816's block move is MVN.
;
; ONE ZERO BYTE IS SEEDED AND THEN SMEARED.  The first MVN copies the zero at
; @bz_zero to p[0]; the second copies p[0..n-2] onto p[1..n-1], and because
; MVN moves upward a byte at a time each byte it reads is one it has just
; written.
;
; THE BANK BYTES ARE PATCHED INTO THE INSTRUCTIONS, as in uio_copy.s, and the
; same rule makes it safe: callers are filesystem and syscall C, which does
; not sleep between the patch and the move, and no interrupt handler calls
; this.  Each bank that PUTs this file has its own copy and its own operands.
;
; bzero(p, n) - clear n bytes at p.  MX %00 in and out.  fcc's pile call:
; after the PHB below,
;
;    5,S  p offset      7,S  p bank      9,S  n
;
; n = 0 clears nothing.  The caller pops; A, X and Y are clobbered.
;==============================================================================
                MX      %00
bzero           ENT
                MX      %00
                PHB                             ; MVN leaves DBR on the target
                LDA     9,S                     ; n
                BEQ     @bz_done
                SEP     #$20
                MX      %10
                PHK
                PLA
                STA     @bz_seed+2              ; source: this bank
                LDA     7,S
                STA     @bz_seed+1              ; destination: p's bank
                STA     @bz_mvn+1
                STA     @bz_mvn+2
                REP     #$20
                MX      %00
                LDX     #@bz_zero
                LDA     5,S
                TAY
                LDA     #0                      ; MVN moves A+1 bytes
@bz_seed        MVN     $00,$00
                LDA     9,S
                DEC
                BEQ     @bz_done                ; n = 1: the seed was all of it
                DEC
                TYX                             ; Y = p+1 after the seed
                DEX                             ; X = p
@bz_mvn         MVN     $00,$00
@bz_done        PLB
                RTL
@bz_zero        DFB     0
