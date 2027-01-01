;---------------------------------------
; fcc 0.0 — data segment for static_grows_globals.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
                FGX2_EXPORT a
a               DA      $0003
b               DA      $0007
c               DFB     $05
l               DA      $1170
                DA      $0001
f_sl_s0         DA      $0001
f_sl_t0         DA      $0002
                DA      $0000
f_sl_s1         DFB     $03
f_sl_p          LIBC_DATA_PTR _Spg;a
                FGX2_RELOC_COUNT 3
