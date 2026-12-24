;---------------------------------------
; fcc 0.0 — data segment for fnptrwiden.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
                FGX2_EXPORT o
o               FGX2_LONG_PTR _Fa;got;0
op              LIBC_DATA_PTR _Spg;o

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _fnptrwiden_S0
_fnptrwiden_S0             HEX     70,00
                FGX2_EXPORT _fnptrwiden_S1
_fnptrwiden_S1             HEX     71,00
                FGX2_RELOC_COUNT 6
