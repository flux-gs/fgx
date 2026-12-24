;---------------------------------------
; fcc 0.0 — data segment for decl_shapes2.c
;---------------------------------------
                FGX2_MODE 3
_decl_shapes2_FA2       FGX2_LONG_PTR _Fa;twice;0
_decl_shapes2_FA3       FGX2_LONG_PTR _Fa;thrice;0

;-------------------------------
; M7 globals
;-------------------------------
sc              DS      12
_decl_shapes2_bv FGX2_LONG_PTR _Sa;_decl_shapes2_S0;0
                FGX2_LONG_PTR _Sa;_decl_shapes2_S1;0
                FGX2_LONG_PTR _Sa;_decl_shapes2_S2;0
                FGX2_LONG_PTR _Sa;_decl_shapes2_S3;0
                FGX2_LONG_PTR _Sa;_decl_shapes2_S4;0
                DA      $0000
                DFB     $00
                DFB     $00
mi              DS      72
lc              DS      120

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _decl_shapes2_S0
_decl_shapes2_S0             HEX     30,00
                FGX2_EXPORT _decl_shapes2_S1
_decl_shapes2_S1             HEX     31,00
                FGX2_EXPORT _decl_shapes2_S2
_decl_shapes2_S2             HEX     6E,6F,00
                FGX2_EXPORT _decl_shapes2_S3
_decl_shapes2_S3             HEX     79,65,73,00
                FGX2_EXPORT _decl_shapes2_S4
_decl_shapes2_S4             HEX     78,00
                FGX2_EXPORT _decl_shapes2_S5
_decl_shapes2_S5             HEX     61,62,63,00
                FGX2_RELOC_COUNT 14
