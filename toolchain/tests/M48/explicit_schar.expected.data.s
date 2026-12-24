;---------------------------------------
; fcc 0.0 — data segment for explicit_schar.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
lb              DFB     $9D
chg             DS      1
sc              DFB     $FF
                DFB     $7F
                DFB     $80
plain           DFB     $F0
str             DFB     $80
                DFB     $61
                DFB     $00
                DFB     $00
u               DFB     $F0
s               DFB     $FD
                DFB     $E0
                FGX2_RELOC_COUNT 1
