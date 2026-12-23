                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from labelarm.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT probe
probe            ENT
                DO      probe_STKGUARD
                BCC     probe_stkovf
                CMP     _fcc_stkfloor
                BCS     probe_stkok
probe_stkovf       JMP     _fcc_stkoflow
                FIN
probe_stkok
                LDA     #0
                STA     r2
                STA     r1
                DO      4+probe_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+probe_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+probe_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                CMP     #0
                BEQ     _labelarm_L0
                DO      6+probe_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+probe_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+probe_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                CMP     #0
                BEQ     _labelarm_L1
                LDA     #99
                STA     r1
                BRA     _labelarm_L2
_labelarm_L1
                DO      8+probe_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+probe_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+probe_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                CMP     #0
                BEQ     _labelarm_L3
                LDA     #1
                STA     r1
                BRA     _labelarm_L4
_labelarm_L3
                BRA     probe_uL_nondes
_labelarm_L4
_labelarm_L2
                BRA     _labelarm_L5
_labelarm_L0
probe_uL_nondes
                DO      10+probe_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+probe_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+probe_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                CMP     #0
                BEQ     _labelarm_L6
                LDA     #1
                STA     r2
                BRA     _labelarm_L7
_labelarm_L6
                LDA     #2
                STA     r2
_labelarm_L7
_labelarm_L5
                LDA     r1
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     r2
                RTL
probe_FRAMESIZE   EQU     0
probe_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                PEA     1
                PEA     1
                LDA     #0
                PHA
                LDA     #1
                PHA
                FGX2_FARCALL probe
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #10
                BEQ     _labelarm_L8
                LDA     #1
                RTL
_labelarm_L8
                PEA     1
                LDA     #0
                PHA
                LDA     #0
                PHA
                LDA     #1
                PHA
                FGX2_FARCALL probe
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _labelarm_L9
                LDA     #2
                RTL
_labelarm_L9
                PEA     1
                LDA     #0
                PHA
                LDA     #0
                PHA
                LDA     #0
                PHA
                FGX2_FARCALL probe
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _labelarm_L10
                LDA     #3
                RTL
_labelarm_L10
                PEA     1
                LDA     #0
                PHA
                PEA     1
                LDA     #1
                PHA
                FGX2_FARCALL probe
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #990
                BEQ     _labelarm_L11
                LDA     #4
                RTL
_labelarm_L11
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 7
