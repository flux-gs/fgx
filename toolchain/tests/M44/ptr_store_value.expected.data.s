;---------------------------------------
; fcc 0.0 — data segment for ptr_store_value.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
a               DS      20
b               DS      20
c               DS      20
ia              DS      16
ib              DS      16
calls           DS      2

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _ptr_store_value_S0
_ptr_store_value_S0             HEX     68,65,6C,6C,6F,00
                FGX2_EXPORT _ptr_store_value_S1
_ptr_store_value_S1             HEX     61,62,63,00
                FGX2_EXPORT _ptr_store_value_S2
_ptr_store_value_S2             HEX     78,79,7A,00
                FGX2_EXPORT _ptr_store_value_S3
_ptr_store_value_S3             HEX     78,79,63,00
                FGX2_EXPORT _ptr_store_value_S4
_ptr_store_value_S4             HEX     61,62,3A,63,64,00
                FGX2_EXPORT _ptr_store_value_S5
_ptr_store_value_S5             HEX     61,62,00
                FGX2_EXPORT _ptr_store_value_S6
_ptr_store_value_S6             HEX     7A,7A,00
                FGX2_EXPORT _ptr_store_value_S7
_ptr_store_value_S7             HEX     3A,63,64,00
                FGX2_RELOC_COUNT 9
