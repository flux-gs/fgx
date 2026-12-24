;---------------------------------------
; fcc 0.0 — data segment for signal_in_loop.c
;---------------------------------------
                FGX2_MODE 3
_signal_in_loop_FA6       FGX2_LONG_PTR _Fa;on_alarm;0

;-------------------------------
; M7 globals
;-------------------------------
sa              DS      48
                FGX2_EXPORT other
other           DS      48
op              LIBC_DATA_PTR _Spg;other
oq              LIBC_DATA_PTR _Spg;other+36
g               DA      $0002
taken           DS      2
                FGX2_RELOC_COUNT 5
