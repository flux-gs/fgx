;---------------------------------------
; fcc 0.0 — data segment for ternary_struct_deref.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
A               DFB     $01
                DFB     $02
                DFB     $03
                DFB     $04
                FGX2_EXPORT B
B               DFB     $05
                DFB     $06
                DFB     $07
                DFB     $08
T               DFB     $09
                DFB     $09
                DFB     $09
                DFB     $09
                DFB     $0A
                DFB     $0B
                DFB     $0C
                DFB     $0D
P               DA      $0001
                DA      $0002
                DA      $0003
                DA      $0004
                DA      $0005
Q               DA      $0006
                DA      $0007
                DA      $0008
                DA      $0009
                DA      $000A
                FGX2_EXPORT W
W               DFB     $07
                DFB     $07
                DFB     $07
                DFB     $07
                LIBC_DATA_PTR _Ga;B
wp              LIBC_DATA_PTR _Spg;W
                FGX2_RELOC_COUNT 5
