                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_promote.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _ptr_promote_psum
_ptr_promote_psum            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_ptr_promote_psum_FRAMESIZE
                DO      _ptr_promote_psum_STKGUARD
                BCC     _ptr_promote_psum_stkovf
                CMP     _fcc_stkfloor
                BCS     _ptr_promote_psum_stkok
_ptr_promote_psum_stkovf       JMP     _fcc_stkoflow
                FIN
_ptr_promote_psum_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+_ptr_promote_psum_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_ptr_promote_psum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_ptr_promote_psum_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img1
                DO      6+_ptr_promote_psum_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_ptr_promote_psum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_ptr_promote_psum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img2
                DO      8+_ptr_promote_psum_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_ptr_promote_psum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_ptr_promote_psum_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img0
_ptr_promote_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                TAX
                STZ     _fcc_tmp_b
                TXA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _ptr_promote_L2
                EOR     #$8000
_ptr_promote_L2
                BPL     _ptr_promote_L1
                LDA     _fcc_img0
                PHA
                LDA     [_fcc_img2]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                CLC
                ADC     #1
                STA     _fcc_img2
                DEC     _fcc_img1
                BRA     _ptr_promote_L0
_ptr_promote_L1
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #_ptr_promote_psum_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_promote_psum_FRAMESIZE   EQU     2
_ptr_promote_psum_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #9
                SEP     #$20
                MX      %10
                STA     _ptr_promote_data+0
                REP     #$20
                MX      %00
                LDA     #10
                SEP     #$20
                MX      %10
                STA     _ptr_promote_data+1
                REP     #$20
                MX      %00
                LDA     #11
                SEP     #$20
                MX      %10
                STA     _ptr_promote_data+2
                REP     #$20
                MX      %00
                LDA     #12
                SEP     #$20
                MX      %10
                STA     _ptr_promote_data+3
                REP     #$20
                MX      %00
                LDA     #4
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_promote_data
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _ptr_promote_psum
                PLY
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
