;---------------------------------------
; fcc 0.0 — data segment for access_anybank.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
there           DFB     $2F
                DFB     $00
gone            DFB     $2F
                DFB     $6E
                DFB     $6F
                DFB     $2F
                DFB     $73
                DFB     $75
                DFB     $63
                DFB     $68
                DFB     $2F
                DFB     $6E
                DFB     $61
                DFB     $6D
                DFB     $65
                DFB     $00

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _access_anybank_S0
_access_anybank_S0             HEX     70,72,6F,62,65,00
                FGX2_RELOC_COUNT 2
