;---------------------------------------
; fcc 0.0 — data segment for postincarrow.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
                FGX2_EXPORT v
v               DA      $0001
                DA      $0000
                DFB     $00
                DFB     $00
                DFB     $61
                DFB     $62
                DFB     $00
                DFB     $00
                DA      $0002
                DA      $0000
                DFB     $00
                DFB     $00
                DFB     $63
                DFB     $64
                DFB     $00
                DFB     $00
                DA      $0003
                DA      $0000
                DFB     $00
                DFB     $00
                DFB     $65
                DFB     $66
                DFB     $00
                DFB     $00
                DA      $0004
                DA      $0000
                DFB     $00
                DFB     $00
                DFB     $67
                DFB     $68
                DFB     $00
                DFB     $00
g               LIBC_DATA_PTR _Spg;v
                FGX2_RELOC_COUNT 3
