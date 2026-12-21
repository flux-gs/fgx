                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from libso_addr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT deref
deref            ENT
                PEI     _fcc_fb
                TSC
                DO      deref_STKGUARD
                BCC     deref_stkovf
                CMP     _fcc_stkfloor
                BCS     deref_stkok
deref_stkovf       JMP     _fcc_stkoflow
                FIN
deref_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+deref_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+deref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+deref_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_ptr
                DO      8+deref_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+deref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+deref_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
deref_FRAMESIZE   EQU     0
deref_STKGUARD    EQU     0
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
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _libc_blk_libso_addr
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL deref
                PLY
                PLY
                TAX
                CMP     #5
                BNE     _libso_addr_L0
                LDA     #42
                BRA     _libso_addr_L1
_libso_addr_L0
                LDA     #1
_libso_addr_L1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
