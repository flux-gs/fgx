                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sigsown.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #120
                SEP     #$20
                MX      %10
                STA     dst+0
                REP     #$20
                MX      %00
                LDA     #0
                SEP     #$20
                MX      %10
                STA     dst+1
                REP     #$20
                MX      %00
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_sigsown_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_sigsown_S0
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #dst
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL fill
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT fill
fill            ENT
                PEI     _fcc_fb
                TSC
fill_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+fill_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     6+fill_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #120
                BNE     _sigsown_L0
                LDA     12+fill_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_ptr+2
                LDA     10+fill_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #98
                BNE     _sigsown_L0
                LDA     16+fill_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_ptr+2
                LDA     14+fill_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #99
                BNE     _sigsown_L0
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sigsown_L0
                LDA     #7
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
fill_FRAMESIZE   EQU     0
fill_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
