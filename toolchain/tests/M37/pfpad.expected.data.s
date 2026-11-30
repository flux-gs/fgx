;---------------------------------------
; fcc 0.0 — data segment for pfpad.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
buf             DS      96

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _pfpad_S0
_pfpad_S0             HEX     61,62,63,00
                FGX2_EXPORT _pfpad_S1
_pfpad_S1             HEX     74,6F,74,61,6C,20,25,64,20,6F,66,20,25,64,2C,20,64,6F,6E,65,00
                FGX2_EXPORT _pfpad_S2
_pfpad_S2             HEX     74,6F,74,61,6C,20,37,20,6F,66,20,31,32,2C,20,64,6F,6E,65,00
                FGX2_EXPORT _pfpad_S3
_pfpad_S3             HEX     5B,25,2D,39,2E,39,73,5D,5B,25,2D,39,2E,39,73,5D,00
                FGX2_EXPORT _pfpad_S4
_pfpad_S4             HEX     61,62,63,64,65,66,67,68,69,6A,6B,6C,6D,6E,00
                FGX2_EXPORT _pfpad_S5
_pfpad_S5             HEX     61,62,00
                FGX2_EXPORT _pfpad_S6
_pfpad_S6             HEX     5B,61,62,63,64,65,66,67,68,69,5D,5B,61,62,20,20,20,20,20,20,20,5D,00
                FGX2_EXPORT _pfpad_S7
_pfpad_S7             HEX     5B,25,2E,39,73,5D,5B,25,2E,33,73,5D,5B,25,2E,30,73,5D,5B,25,31,30,73,5D,00
                FGX2_EXPORT _pfpad_S8
_pfpad_S8             HEX     78,79,7A,31,32,33,00
                FGX2_EXPORT _pfpad_S9
_pfpad_S9             HEX     71,00
                FGX2_EXPORT _pfpad_S10
_pfpad_S10            HEX     68,69,00
                FGX2_EXPORT _pfpad_S11
_pfpad_S11            HEX     5B,61,62,5D,5B,78,79,7A,5D,5B,5D,5B,20,20,20,20,20,20,20,20,68,69,5D,00
                FGX2_EXPORT _pfpad_S12
_pfpad_S12            HEX     5B,25,35,64,5D,5B,25,30,35,64,5D,5B,25,2D,36,64,5D,5B,25,2E,35,64,5D,5B,25,38,2E,33,64,5D,00
                FGX2_EXPORT _pfpad_S13
_pfpad_S13            HEX     5B,20,20,20,34,32,5D,5B,30,30,30,34,32,5D,5B,2D,37,20,20,20,20,5D,5B,30,30,30,34,32,5D,5B,20,20,20,20,20,30,30,37,5D,00
                FGX2_EXPORT _pfpad_S14
_pfpad_S14            HEX     5B,25,38,6C,64,5D,5B,25,6C,75,5D,5B,25,2D,38,6C,64,5D,5B,25,30,38,6C,64,5D,00
                FGX2_EXPORT _pfpad_S15
_pfpad_S15            HEX     5B,20,20,20,37,30,30,30,30,5D,5B,33,30,30,30,30,30,30,30,30,30,5D,5B,2D,37,30,30,30,30,20,20,5D,5B,2D,30,30,37,30,30,30,30,5D,00
                FGX2_EXPORT _pfpad_S16
_pfpad_S16            HEX     5B,25,78,5D,5B,25,23,78,5D,5B,25,23,30,36,78,5D,5B,25,6F,5D,5B,25,23,6F,5D,5B,25,58,5D,00
                FGX2_EXPORT _pfpad_S17
_pfpad_S17            HEX     5B,66,66,5D,5B,30,78,66,66,5D,5B,30,78,30,30,66,66,5D,5B,31,30,5D,5B,30,31,30,5D,5B,42,45,45,46,5D,00
                FGX2_EXPORT _pfpad_S18
_pfpad_S18            HEX     5B,25,2B,64,5D,5B,25,20,64,5D,5B,25,2B,35,64,5D,5B,25,2D,2B,35,64,5D,5B,25,63,5D,5B,25,33,63,5D,5B,25,2D,33,63,5D,00
                FGX2_EXPORT _pfpad_S19
_pfpad_S19            HEX     5B,2B,35,5D,5B,20,35,5D,5B,20,20,20,2B,35,5D,5B,2B,35,20,20,20,5D,5B,51,5D,5B,20,20,51,5D,5B,51,20,20,5D,00
                FGX2_EXPORT _pfpad_S20
_pfpad_S20            HEX     25,33,64,2C,25,34,64,20,25,33,64,20,25,73,25,73,25,73,25,73,25,73,00
                FGX2_EXPORT _pfpad_S21
_pfpad_S21            HEX     61,00
                FGX2_EXPORT _pfpad_S22
_pfpad_S22            HEX     00
                FGX2_EXPORT _pfpad_S23
_pfpad_S23            HEX     62,63,00
                FGX2_EXPORT _pfpad_S24
_pfpad_S24            HEX     64,00
                FGX2_EXPORT _pfpad_S25
_pfpad_S25            HEX     20,20,31,2C,20,20,32,32,20,33,33,33,20,61,62,63,64,00
                FGX2_EXPORT _pfpad_S26
_pfpad_S26            HEX     25,64,25,25,20,6F,66,20,25,73,25,63,00
                FGX2_EXPORT _pfpad_S27
_pfpad_S27            HEX     69,74,00
                FGX2_EXPORT _pfpad_S28
_pfpad_S28            HEX     35,30,25,20,6F,66,20,69,74,0A,00
                FGX2_EXPORT _pfpad_S29
_pfpad_S29            HEX     25,34,30,73,7C,25,2D,34,30,73,7C,00
                FGX2_EXPORT _pfpad_S30
_pfpad_S30            HEX     72,00
                FGX2_EXPORT _pfpad_S31
_pfpad_S31            HEX     6C,00
                FGX2_EXPORT _pfpad_S32
_pfpad_S32            HEX     25,2D,31,32,73,7C,25,35,64,00
                FGX2_EXPORT _pfpad_S33
_pfpad_S33            HEX     61,62,63,20,20,20,20,00
                FGX2_EXPORT _pfpad_S34
_pfpad_S34            HEX     5B,25,2E,33,64,5D,5B,25,35,2E,33,64,5D,5B,25,2D,37,2E,34,64,7C,5D,5B,25,2B,2E,33,64,5D,5B,25,23,2E,34,78,5D,5B,25,2E,33,6C,64,5D,5B,25,30,37,2E,33,64,5D,00
                FGX2_EXPORT _pfpad_S35
_pfpad_S35            HEX     5B,2D,30,30,35,5D,5B,20,2D,30,30,35,5D,5B,2D,30,30,31,32,20,20,7C,5D,5B,2B,30,30,35,5D,5B,30,78,30,30,66,66,5D,5B,2D,37,30,30,30,30,5D,5B,20,20,20,2D,30,30,35,5D,00
                FGX2_RELOC_COUNT 37
