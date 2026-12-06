;---------------------------------------
; fcc 0.0 — data segment for ptrqual.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
                FGX2_EXPORT i
i               DA      $0007
pi              DS      4
cpi             LIBC_DATA_PTR _Spg;i
buf             DFB     $61
                DFB     $62
                DFB     $63
                DFB     $00
                FGX2_RELOC_COUNT 3
