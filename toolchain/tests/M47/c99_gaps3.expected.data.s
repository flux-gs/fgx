;---------------------------------------
; fcc 0.0 — data segment for c99_gaps3.c
;---------------------------------------
                FGX2_MODE 3
_c99_gaps3_FA0       FGX2_LONG_PTR _Fa;_c99_gaps3_twice;0

;-------------------------------
; M7 globals
;-------------------------------
_c99_gaps3_menus DA      $0000
                DFB     $00
                DFB     $00
                DA      $FFFF
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
                FGX2_LONG_PTR _Sa;_c99_gaps3_S0;0
                DA      $0007
                FGX2_LONG_PTR _Sa;_c99_gaps3_S1;0
                FGX2_LONG_PTR _Fa;_c99_gaps3_twice;0
                DA      $FFFF
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
                FGX2_LONG_PTR _Sa;_c99_gaps3_S2;0
                DA      $0001
                FGX2_LONG_PTR _Sa;_c99_gaps3_S3;0
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0002
                FGX2_LONG_PTR _Sa;_c99_gaps3_S4;0
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0003
                FGX2_LONG_PTR _Sa;_c99_gaps3_S5;0
                DA      $0000
                DFB     $00
                DFB     $00
s2              DA      $0001
                DA      $0001
                DA      $0002
                DA      $0003
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0004
                DA      $0005
                DA      $0000
                FGX2_EXPORT _c99_gaps3_jys
_c99_gaps3_jys  DS      252
_c99_gaps3_jp   LIBC_DATA_PTR _Spg;_c99_gaps3_jys

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _c99_gaps3_S0
_c99_gaps3_S0             HEX     53,65,74,75,70,00
                FGX2_EXPORT _c99_gaps3_S1
_c99_gaps3_S1             HEX     61,00
                FGX2_EXPORT _c99_gaps3_S2
_c99_gaps3_S2             HEX     46,75,6C,6C,00
                FGX2_EXPORT _c99_gaps3_S3
_c99_gaps3_S3             HEX     78,00
                FGX2_EXPORT _c99_gaps3_S4
_c99_gaps3_S4             HEX     79,00
                FGX2_EXPORT _c99_gaps3_S5
_c99_gaps3_S5             HEX     7A,00
                FGX2_RELOC_COUNT 17
