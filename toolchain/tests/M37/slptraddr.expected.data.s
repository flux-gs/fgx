;---------------------------------------
; fcc 0.0 — data segment for slptraddr.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
                FGX2_EXPORT _slptraddr_steps
_slptraddr_steps DFB     $77
                DFB     $00
                DA      $0003
                DFB     $6D
                DFB     $00
                DA      $0005
                DFB     $00
                DFB     $00
                DA      $0000
                FGX2_EXPORT _slptraddr_table
_slptraddr_table DA      $000A
                DA      $0014
                DA      $001E
                DA      $0028
                FGX2_EXPORT _slptraddr_one
_slptraddr_one  DA      $0007
                DFB     $61
                DFB     $62
                DFB     $63
                DFB     $00
_slptraddr_next_sl_s LIBC_DATA_PTR _Spg;_slptraddr_steps
main_sl_third   LIBC_DATA_PTR _Spg;_slptraddr_table+4
main_sl_second  LIBC_DATA_PTR _Spg;_slptraddr_table+2
main_sl_name    LIBC_DATA_PTR _Spg;_slptraddr_one+2
main_sl_cast    LIBC_DATA_PTR _Spg;_slptraddr_one
                FGX2_EXPORT main_sl_buf
main_sl_buf     DFB     $68
                DFB     $65
                DFB     $6C
                DFB     $6C
                DFB     $6F
                DFB     $00
main_sl_last    LIBC_DATA_PTR _Spg;main_sl_buf+4
                FGX2_RELOC_COUNT 11
