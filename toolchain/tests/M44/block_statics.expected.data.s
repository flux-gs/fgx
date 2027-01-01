;---------------------------------------
; fcc 0.0 — data segment for block_statics.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
s               DA      $0064
c1_sl_v         DA      $000A
c1_sl0          DA      $0014
c2_sl_v         DA      $0001
c2_sl1          DA      $0002
c3_sl_v         DA      $0004
c4_sl_v         DA      $0005
c5_sl_v         DA      $0007
c6_sl_s         DA      $0008
c7_sl_v         DA      $1170
                DA      $0001
c7_sl2          DFB     $03
c7_sl3          DA      $0004
                DA      $0005
c9_sl_s         DA      $0002
c10_sl_v        DA      $0000
c10_sl4         DA      $0032
c11_sl_v        DA      $0002
                FGX2_EXPORT c12_sl_p
c12_sl_p        LIBC_DATA_PTR _Spg;c12_sl_p
c13_sl_w        DA      $0001
w               DA      $0032
q               DA      $0007
nq              DA      $0002
                FGX2_RELOC_COUNT 3
