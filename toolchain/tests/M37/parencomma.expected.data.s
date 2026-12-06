;---------------------------------------
; fcc 0.0 — data segment for parencomma.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
pc_a            DFB     $78
                DFB     $61
                DFB     $62
                DFB     $00
pc_b            DFB     $63
                DFB     $64
                DFB     $00
pc_v            DS      12
pc_ready        DS      2
                FGX2_RELOC_COUNT 1
