                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from libso_addr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT deref
deref            ENT
deref_stkok
                LDA     4+deref_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_ptr
                LDA     6+deref_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                RTL
deref_FRAMESIZE   EQU     0
deref_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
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
                CMP     #5
                BNE     _libso_addr_L0
                LDA     #42
                BRA     _libso_addr_L1
_libso_addr_L0
                LDA     #1
_libso_addr_L1
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
