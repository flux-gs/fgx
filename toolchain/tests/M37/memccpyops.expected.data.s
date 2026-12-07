;---------------------------------------
; fcc 0.0 — data segment for memccpyops.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
mcc_dst         DS      16

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _memccpyops_S0
_memccpyops_S0             HEX     61,62,3A,63,64,00
                FGX2_RELOC_COUNT 2
