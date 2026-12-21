                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pidx_read.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _pidx_read_psum
_pidx_read_psum            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_pidx_read_psum_FRAMESIZE
                DO      _pidx_read_psum_STKGUARD
                BCC     _pidx_read_psum_stkovf
                CMP     _fcc_stkfloor
                BCS     _pidx_read_psum_stkok
_pidx_read_psum_stkovf       JMP     _fcc_stkoflow
                FIN
_pidx_read_psum_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+_pidx_read_psum_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_pidx_read_psum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_pidx_read_psum_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img2
                DO      6+_pidx_read_psum_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_pidx_read_psum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_pidx_read_psum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img3
                DO      8+_pidx_read_psum_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_pidx_read_psum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_pidx_read_psum_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img4
                STZ     _fcc_img1
                LDA     #2
                STA     _fcc_img0
_pidx_read_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img0
                LDA     _fcc_img2
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pidx_read_L3
                EOR     #$8000
_pidx_read_L3
                BPL     _pidx_read_L2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     _fcc_img0
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img1
_pidx_read_L1
                INC     _fcc_img0
                BRA     _pidx_read_L0
_pidx_read_L2
                LDA     _fcc_img1
                TAY
                TSC
                CLC
                ADC     #_pidx_read_psum_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_pidx_read_psum_FRAMESIZE   EQU     4
_pidx_read_psum_STKGUARD    EQU     0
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
                STA     _pidx_read_data+0
                LDA     #10
                STA     _pidx_read_data+2
                LDA     #11
                STA     _pidx_read_data+4
                LDA     #12
                STA     _pidx_read_data+6
                LDA     #4
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pidx_read_data
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _pidx_read_psum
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
