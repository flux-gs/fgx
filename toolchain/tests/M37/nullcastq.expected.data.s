;---------------------------------------
; fcc 0.0 — data segment for nullcastq.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
_nullcastq_args FGX2_LONG_PTR _Sa;_nullcastq_S0;0
                FGX2_LONG_PTR _Sa;_nullcastq_S1;0
                DA      $0000
                DFB     $00
                DFB     $00
mixed           DA      $0000
                DFB     $00
                DFB     $00
                FGX2_LONG_PTR _Sa;_nullcastq_S2;0
                DA      $0000
                DFB     $00
                DFB     $00
pr              FGX2_LONG_PTR _Sa;_nullcastq_S3;0
                DA      $0000
                DFB     $00
                DFB     $00
main_sl_local   FGX2_LONG_PTR _Sa;_nullcastq_S4;0
                FGX2_LONG_PTR _Sa;_nullcastq_S5;0
                FGX2_LONG_PTR _Sa;_nullcastq_S6;0
                DA      $0000
                DFB     $00
                DFB     $00

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _nullcastq_S0
_nullcastq_S0             HEX     75,6E,61,6C,69,61,73,00
                FGX2_EXPORT _nullcastq_S1
_nullcastq_S1             HEX     2D,74,61,00
                FGX2_EXPORT _nullcastq_S2
_nullcastq_S2             HEX     79,00
                FGX2_EXPORT _nullcastq_S3
_nullcastq_S3             HEX     78,00
                FGX2_EXPORT _nullcastq_S4
_nullcastq_S4             HEX     61,00
                FGX2_EXPORT _nullcastq_S5
_nullcastq_S5             HEX     62,00
                FGX2_EXPORT _nullcastq_S6
_nullcastq_S6             HEX     63,00
                FGX2_RELOC_COUNT 15
