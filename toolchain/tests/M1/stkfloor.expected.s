                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from stkfloor.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT rec
rec            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #rec_FRAMESIZE
                BCC     rec_stkovf
                CMP     _fcc_stkfloor
                BCS     rec_stkok
rec_stkovf       JMP     _fcc_stkoflow
rec_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     8+rec_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #14
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     8+rec_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                LDA     sink
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #14
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     sink
                LDA     6+rec_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                LDA     #1
                SEC
                SBC     _fcc_tmp_b
                BVC     _stkfloor_L1
                EOR     #$8000
_stkfloor_L1
                BPL     _stkfloor_L0
                LDA     6+rec_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                DEC
                PHA
                FGX2_FARCALL rec
                PLY
_stkfloor_L0
                TAY
                TSC
                CLC
                ADC     #rec_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
rec_FRAMESIZE   EQU     16
rec_STKGUARD    EQU     1
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     depth
                PHA
                FGX2_FARCALL rec
                PLY
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
