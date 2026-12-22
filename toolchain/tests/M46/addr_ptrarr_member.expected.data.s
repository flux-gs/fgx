;---------------------------------------
; fcc 0.0 — data segment for addr_ptrarr_member.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
rows            DS      120
scr             DS      16
names           FGX2_LONG_PTR _Sa;_addr_ptrarr_member_S0;0
                FGX2_LONG_PTR _Sa;_addr_ptrarr_member_S1;0
                FGX2_LONG_PTR _Sa;_addr_ptrarr_member_S2;0

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _addr_ptrarr_member_S0
_addr_ptrarr_member_S0             HEX     61,62,63,00
                FGX2_EXPORT _addr_ptrarr_member_S1
_addr_ptrarr_member_S1             HEX     64,65,66,00
                FGX2_EXPORT _addr_ptrarr_member_S2
_addr_ptrarr_member_S2             HEX     67,68,69,00
                FGX2_RELOC_COUNT 7
