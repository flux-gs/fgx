;---------------------------------------
; fcc 0.0 — data segment for incdec_deref_chain.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
store           DFB     $0A
                DFB     $14
                DFB     $1E
                DFB     $28
player          DS      16
pp              DS      4
                FGX2_RELOC_COUNT 1
