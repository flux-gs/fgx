;---------------------------------------
; fcc 0.0 — data segment for fnptrwalk.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
fw_tab          FGX2_LONG_PTR _Fa;fw_one;0
                FGX2_LONG_PTR _Fa;fw_two;0
                FGX2_LONG_PTR _Fa;fw_big;0
                DA      $0000
                DFB     $00
                DFB     $00
                FGX2_RELOC_COUNT 4
