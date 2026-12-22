;---------------------------------------
; fcc 0.0 — data segment for ptr_member_elem.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
g               DS      60
gp              DS      4
text            DFB     $61
                DFB     $62
                DFB     $63
                DFB     $64
                DFB     $65
                DFB     $66
                DFB     $00
nums            DA      $000A
                DA      $0014
                DA      $001E
                DA      $0028
                FGX2_RELOC_COUNT 1
