                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from slocal_struct_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT getpart
getpart            ENT
getpart_stkok
                LDA     getpart_sl_p+2
                STA     _fcc_long_hi
                LDA     getpart_sl_p+0
                PEI     _fcc_long_hi
                PHA
                LDA     getpart_sl_p+6
                STA     _fcc_long_hi
                LDA     getpart_sl_p+4
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                RTL
getpart_FRAMESIZE   EQU     0
getpart_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     main_sl_t+2
                STA     _fcc_long_hi
                LDA     main_sl_t+0
                CMP     #5
                BEQ     _slocal_struct_init_L0
                LDA     #1
                RTL
_slocal_struct_init_L0
                LDA     main_sl_t+6
                STA     _fcc_long_hi
                LDA     main_sl_t+4
                CMP     #7
                BEQ     _slocal_struct_init_L1
                LDA     #2
                RTL
_slocal_struct_init_L1
                FGX2_FARCALL getpart
                CMP     #9
                BEQ     _slocal_struct_init_L2
                LDA     #3
                RTL
_slocal_struct_init_L2
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
