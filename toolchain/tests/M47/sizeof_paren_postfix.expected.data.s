;---------------------------------------
; fcc 0.0 — data segment for sizeof_paren_postfix.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
                FGX2_EXPORT g
g               DS      190
gp              LIBC_DATA_PTR _Spg;g
t               DS      56
names           DS      20
                FGX2_RELOC_COUNT 3
