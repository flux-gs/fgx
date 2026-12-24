                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from deref_long_rmw.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT pop
pop            ENT
pop_stkok
                LDA     #$FFFF
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     6+pop_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+pop_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                JSR     _fcc_long_add
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                RTL
pop_FRAMESIZE   EQU     0
pop_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
main_stkok        TCS
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g_v
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                STA     g_v
                TAY
                LDA     _fcc_long_hi
                STA     g_v+2
                TYA
                LDA     #$FFFF
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDA     [_fcc_img16]
                JSR     _fcc_long_add
                STA     [_fcc_img16]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_img16],Y
                TXA
                LDA     g_v+2
                STA     _fcc_long_hi
                LDA     g_v
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _deref_long_rmw_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _deref_long_rmw_L0
                LDA     #14
                BRA     _deref_long_rmw_L1
_deref_long_rmw_L0
                LDA     #0
_deref_long_rmw_L1
                STA     5,S   ; fccstk d=0 b=5
                STZ     _fcc_long_hi
                LDA     #$FFFF
                STA     g_v
                TAY
                LDA     _fcc_long_hi
                STA     g_v+2
                TYA
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDA     [_fcc_img16]
                JSR     _fcc_long_add
                STA     [_fcc_img16]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_img16],Y
                TXA
                LDA     5,S   ; fccstk d=0 b=5
                PHA
                LDA     g_v+2
                STA     _fcc_long_hi
                LDA     g_v
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _deref_long_rmw_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _deref_long_rmw_L2
                LDA     #14
                BRA     _deref_long_rmw_L3
_deref_long_rmw_L2
                LDA     #0
_deref_long_rmw_L3
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     5,S   ; fccstk d=0 b=5
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                STA     g_v
                TAY
                LDA     _fcc_long_hi
                STA     g_v+2
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g_v
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL pop
                PLY
                PLY
                LDA     5,S   ; fccstk d=0 b=5
                PHA
                LDA     g_v+2
                STA     _fcc_long_hi
                LDA     g_v
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _deref_long_rmw_L4
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _deref_long_rmw_L4
                LDA     #14
                BRA     _deref_long_rmw_L5
_deref_long_rmw_L4
                LDA     #0
_deref_long_rmw_L5
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     5,S   ; fccstk d=0 b=5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
main_FRAMESIZE   EQU     10
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
