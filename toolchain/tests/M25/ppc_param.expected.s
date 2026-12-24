                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from ppc_param.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT deref2
deref2            ENT
deref2_stkok
                LDA     4+deref2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_ptr
                LDA     6+deref2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                SEP     #$20
                MX      %10
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                PLA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                AND     #$00FF
                RTL
deref2_FRAMESIZE   EQU     0
deref2_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL deref2
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
