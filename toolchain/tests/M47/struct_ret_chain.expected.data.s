;---------------------------------------
; fcc 0.0 — data segment for struct_ret_chain.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
g_err           DA      $0002

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _struct_ret_chain_S0
_struct_ret_chain_S0             HEX     78,00
                FGX2_EXPORT _struct_ret_chain_S1
_struct_ret_chain_S1             HEX     72,00
                FGX2_EXPORT _struct_ret_chain_S2
_struct_ret_chain_S2             HEX     79,00
                FGX2_EXPORT _struct_ret_chain_S3
_struct_ret_chain_S3             HEX     7A,00
                FGX2_RELOC_COUNT 5
