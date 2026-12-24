;---------------------------------------
; fcc 0.0 — data segment for array_row_params.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
g               DS      48
names           DS      45
u               DS      8
cube            DS      48
tess            DS      96
fails           DS      2
w               FGX2_LONG_PTR _Sa;_array_row_params_S0;0
                FGX2_LONG_PTR _Sa;_array_row_params_S1;0
                FGX2_LONG_PTR _Sa;_array_row_params_S2;0
                FGX2_LONG_PTR _Sa;_array_row_params_S3;0
sbuf            DS      36

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _array_row_params_S0
_array_row_params_S0             HEX     61,00
                FGX2_EXPORT _array_row_params_S1
_array_row_params_S1             HEX     62,00
                FGX2_EXPORT _array_row_params_S2
_array_row_params_S2             HEX     63,00
                FGX2_EXPORT _array_row_params_S3
_array_row_params_S3             HEX     64,00
                FGX2_RELOC_COUNT 9
