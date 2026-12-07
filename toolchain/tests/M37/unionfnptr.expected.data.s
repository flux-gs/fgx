;---------------------------------------
; fcc 0.0 — data segment for unionfnptr.c
;---------------------------------------
                FGX2_MODE 2
_unionfnptr_FA1       FGX2_LONG_PTR _Fa;uf_one;0
_unionfnptr_FA4       FGX2_LONG_PTR _Fa;uf_one;0
_unionfnptr_FA6       FGX2_LONG_PTR _Fa;uf_one;0

;-------------------------------
; M7 globals
;-------------------------------
uf_g            DS      8
uf_gt           DS      4
                FGX2_RELOC_COUNT 4
