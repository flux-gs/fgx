                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from block_stmt.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #10
                ASL
                ASL
                STA     _fcc_img0
                INC
                INC
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
