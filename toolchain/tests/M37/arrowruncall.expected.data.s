;---------------------------------------
; fcc 0.0 — data segment for arrowruncall.c
;---------------------------------------
                FGX2_MODE 2
_arrowruncall_FA0       FGX2_LONG_PTR _Fa;ar_get;0

;-------------------------------
; M7 globals
;-------------------------------
ar_p            DS      8
ar_v            DS      4
                FGX2_RELOC_COUNT 2
