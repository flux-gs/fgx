;---------------------------------------
; fcc 0.0 — data segment for signal_loop_vars.c
;---------------------------------------
                FGX2_MODE 3
_signal_loop_vars_FA20       FGX2_LONG_PTR _Fa;on_alarm;0
_signal_loop_vars_FA23       FGX2_LONG_PTR _Fa;on_second;0

;-------------------------------
; M7 globals
;-------------------------------
taken           DS      2
start           DA      $0001
out             DS      32
total           DS      4
ratio           DS      4
                FGX2_RELOC_COUNT 3
