;---------------------------------------
; fcc 0.0 — data segment for functypedef.c
;---------------------------------------
                FGX2_MODE 2
_functypedef_FA2       FGX2_LONG_PTR _Fa;ft_up;0
_functypedef_FA4       FGX2_LONG_PTR _Fa;ft_less;0

;-------------------------------
; M7 globals
;-------------------------------
ft_n            DS      2
ft_tab          FGX2_LONG_PTR _Sa;_functypedef_S0;0
                FGX2_LONG_PTR _Fa;ft_up;0
                DA      $0000
                FGX2_LONG_PTR _Sa;_functypedef_S1;0
                FGX2_LONG_PTR _Fa;ft_two;0
                DA      $0000
ft_p            DS      4
ft_g            DS      4
ft_c            DS      4

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _functypedef_S0
_functypedef_S0             HEX     75,70,00
                FGX2_EXPORT _functypedef_S1
_functypedef_S1             HEX     74,77,6F,00
                FGX2_RELOC_COUNT 9
