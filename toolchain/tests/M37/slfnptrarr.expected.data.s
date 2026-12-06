;---------------------------------------
; fcc 0.0 — data segment for slfnptrarr.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
sl_run_sl_func  FGX2_LONG_PTR _Fa;sl_ten;0
                FGX2_LONG_PTR _Fa;sl_twelve;0
                FGX2_LONG_PTR _Fa;sl_twenty;0
sl_run_sl_two   FGX2_LONG_PTR _Fa;sl_twelve;0
                DA      $0000
                DFB     $00
                DFB     $00
                FGX2_RELOC_COUNT 5
