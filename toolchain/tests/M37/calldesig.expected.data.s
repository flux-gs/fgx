;---------------------------------------
; fcc 0.0 — data segment for calldesig.c
;---------------------------------------
                FGX2_MODE 2
_calldesig_FA3       FGX2_LONG_PTR _Fa;_calldesig_twice;0
_calldesig_FA4       FGX2_LONG_PTR _Fa;_calldesig_neg;0
_calldesig_FA9       FGX2_LONG_PTR _Fa;_calldesig_twice;0
_calldesig_FA10       FGX2_LONG_PTR _Fa;_calldesig_neg;0
_calldesig_FA13       FGX2_LONG_PTR _Fa;_calldesig_twice;0
_calldesig_FA18       FGX2_LONG_PTR _Fa;_calldesig_twice;0
_calldesig_FA19       FGX2_LONG_PTR _Fa;_calldesig_neg;0
_calldesig_FA24       FGX2_LONG_PTR _Fa;_calldesig_big;0
_calldesig_FA25       FGX2_LONG_PTR _Fa;_calldesig_small;0
_calldesig_FA29       FGX2_LONG_PTR _Fa;_calldesig_big;0
_calldesig_FA30       FGX2_LONG_PTR _Fa;_calldesig_small;0
_calldesig_FA34       FGX2_LONG_PTR _Fa;_calldesig_twice;0
_calldesig_FA35       FGX2_LONG_PTR _Fa;_calldesig_neg;0
_calldesig_FA38       FGX2_LONG_PTR _Fa;_calldesig_twice;0
_calldesig_FA42       FGX2_LONG_PTR _Fa;_calldesig_neg;0
_calldesig_FA46       FGX2_LONG_PTR _Fa;_calldesig_neg;0

;-------------------------------
; M7 globals
;-------------------------------
sel             DA      $0001
                FGX2_RELOC_COUNT 17
