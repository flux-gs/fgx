;---------------------------------------
; fcc 0.0 — data segment for strcspnops.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
scs_line        DS      16

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _strcspnops_S0
_strcspnops_S0             HEX     47,45,54,20,2F,61,2E,62,0D,0A,00
                FGX2_EXPORT _strcspnops_S1
_strcspnops_S1             HEX     0D,0A,00
                FGX2_EXPORT _strcspnops_S2
_strcspnops_S2             HEX     78,79,7A,00
                FGX2_EXPORT _strcspnops_S3
_strcspnops_S3             HEX     47,00
                FGX2_RELOC_COUNT 5
