;---------------------------------------
; fcc 0.0 — data segment for fnptrinitcast.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
fi_tab          FGX2_LONG_PTR _Sa;_fnptrinitcast_S0;0
                FGX2_LONG_PTR _Fa;fi_seven;0
                FGX2_LONG_PTR _Fa;fi_nine;0
                DA      $000A
                FGX2_LONG_PTR _Sa;_fnptrinitcast_S1;0
                DA      $0000
                DFB     $00
                DFB     $00
                FGX2_LONG_PTR _Fa;fi_seven;0
                DA      $000B
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _fnptrinitcast_S0
_fnptrinitcast_S0             HEX     61,00
                FGX2_EXPORT _fnptrinitcast_S1
_fnptrinitcast_S1             HEX     62,00
                FGX2_RELOC_COUNT 8
