;---------------------------------------
; fcc 0.0 — data segment for dbshapes.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
there           DA      $0001
                FGX2_EXPORT one
one             DA      $0001
                FGX2_EXPORT two
two             DA      $0002
tab             LIBC_DATA_PTR _Ga;one
                DA      $0000
                DA      $0000
                LIBC_DATA_PTR _Ga;two
                DA      $0000
                DA      $0000
part            LIBC_DATA_PTR _Ga;two
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
                DA      $0000
                DFB     $00
                DFB     $00
after           DA      $0009
g               DS      18
room            DS      6

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _dbshapes_S0
_dbshapes_S0             HEX     78,00
                FGX2_RELOC_COUNT 7
