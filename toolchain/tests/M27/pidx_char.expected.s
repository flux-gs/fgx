                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pidx_char.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _pidx_char_csum
_pidx_char_csum            ENT
                PHA
                PHA
                DO      _pidx_char_csum_STKGUARD
                BCC     _pidx_char_csum_stkovf
                CMP     _fcc_stkfloor
                BCS     _pidx_char_csum_stkok
_pidx_char_csum_stkovf       JMP     _fcc_stkoflow
                FIN
_pidx_char_csum_stkok
                DO      8+_pidx_char_csum_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_pidx_char_csum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_pidx_char_csum_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img2
                DO      4+_pidx_char_csum_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+_pidx_char_csum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+_pidx_char_csum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                STA     _fcc_img3
                DO      6+_pidx_char_csum_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_pidx_char_csum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_pidx_char_csum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img4
                STZ     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_pidx_char_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img0
                LDA     _fcc_img2
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pidx_char_L3
                EOR     #$8000
_pidx_char_L3
                BPL     _pidx_char_L2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img1
_pidx_char_L1
                INC     _fcc_img0
                BRA     _pidx_char_L0
_pidx_char_L2
                LDA     _fcc_img1
                SEC
                SBC     #65
                PLX
                PLX
                RTL
_pidx_char_csum_FRAMESIZE   EQU     4
_pidx_char_csum_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #65
                SEP     #$20
                MX      %10
                STA     _pidx_char_buf+0
                REP     #$20
                MX      %00
                LDA     #66
                SEP     #$20
                MX      %10
                STA     _pidx_char_buf+1
                STZ     _pidx_char_buf+2
                STZ     _pidx_char_buf+3
                REP     #$20
                MX      %00
                LDA     #2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pidx_char_buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _pidx_char_csum
                PLY
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
