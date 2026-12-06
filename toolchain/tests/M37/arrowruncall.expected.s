                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from arrowruncall.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT ar_get
ar_get            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #ar_get_FRAMESIZE
                DO      ar_get_STKGUARD
                BCC     ar_get_stkovf
                CMP     _fcc_stkfloor
                BCS     ar_get_stkok
ar_get_stkovf       JMP     _fcc_stkoflow
                FIN
ar_get_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+ar_get_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+ar_get_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+ar_get_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+ar_get_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+ar_get_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+ar_get_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                TAX
                INC
                TAY
                TSC
                CLC
                ADC     #ar_get_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
ar_get_FRAMESIZE   EQU     0
ar_get_STKGUARD    EQU     0
                FGX2_EXPORT ar_twice
ar_twice            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #ar_twice_FRAMESIZE
                DO      ar_twice_STKGUARD
                BCC     ar_twice_stkovf
                CMP     _fcc_stkfloor
                BCS     ar_twice_stkok
ar_twice_stkovf       JMP     _fcc_stkoflow
                FIN
ar_twice_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+ar_twice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+ar_twice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+ar_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                TAY
                TSC
                CLC
                ADC     #ar_twice_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
ar_twice_FRAMESIZE   EQU     0
ar_twice_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #20
                STA     ar_p+6
                LDA     _arrowruncall_FA0
                SEP     #$20
                MX      %10
                LDA     _arrowruncall_FA0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _arrowruncall_FA0
                STA     ar_p+2
                TAY
                LDA     _fcc_ptr+2
                STA     ar_p+4
                TYA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #ar_p
                STA     _fcc_fpr0
                PLA
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     ar_v+0
                TAY
                LDA     _fcc_ptr+2
                STA     ar_v+2
                TYA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #ar_v
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     #0
                STA     5,S   ; fccstk d=0 b=5
                LDA     [_fcc_img16]
                PHA
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     [_fcc_img16]
                PHA
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0
                LDA     7,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _arrowruncall_L2-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_arrowruncall_L2
                TAY
                TSC
                CLC
                ADC     #8
                TCS
                TYA
                TAX
                CMP     #21
                BNE     _arrowruncall_L1
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CLC
                ADC     #21
                STA     5,S   ; fccstk d=0 b=5
_arrowruncall_L1
                LDA     [_fcc_img16]
                PHA
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     [_fcc_img16]
                PHA
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0
                LDA     7,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _arrowruncall_L4-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_arrowruncall_L4
                TAY
                TSC
                CLC
                ADC     #8
                TCS
                TYA
                PHA
                FGX2_FARCALL ar_twice
                PLY
                TAX
                CMP     #42
                BNE     _arrowruncall_L3
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CLC
                ADC     #21
                STA     5,S   ; fccstk d=0 b=5
_arrowruncall_L3
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     10
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 5
