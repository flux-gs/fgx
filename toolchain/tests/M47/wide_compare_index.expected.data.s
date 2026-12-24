;---------------------------------------
; fcc 0.0 — data segment for wide_compare_index.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
ca              DFB     $0B
                DFB     $16
ia              DA      $0064
                DA      $00C8
sa              DS      12
p               DA      $0005
                DA      $0000
                DA      $0000
                DA      $0000
q               DA      $0007
                DA      $0000
                DA      $0000
                DA      $0000
x               DA      $0000
                DA      $0000
                DA      $0000
                DA      $3FF8
y               DA      $0000
                DA      $0000
                DA      $0000
                DA      $4004
                FGX2_RELOC_COUNT 1
