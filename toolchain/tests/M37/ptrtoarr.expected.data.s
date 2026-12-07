;---------------------------------------
; fcc 0.0 — data segment for ptrtoarr.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
_ptrtoarr_x_tab DS      4
_ptrtoarr_x_atab DS      4
_ptrtoarr_ip    DS      4
ftab            DS      24
atab            DS      64
itab            DS      24
s1              DFB     $6F
                DFB     $6E
                DFB     $65
                DFB     $00
                FGX2_RELOC_COUNT 1
