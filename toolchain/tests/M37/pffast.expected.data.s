;---------------------------------------
; fcc 0.0 — data segment for pffast.c
;---------------------------------------
                FGX2_MODE 2

;-------------------------------
; M7 globals
;-------------------------------
a               DS      80
b               DS      80
bad             DS      2
sizes           DA      $0040
                DA      $0001
                DA      $0002
                DA      $0004
                DA      $0007
ifmt            FGX2_LONG_PTR _Sa;_pffast_S1;0
                FGX2_LONG_PTR _Sa;_pffast_S2;0
                FGX2_LONG_PTR _Sa;_pffast_S3;0
                FGX2_LONG_PTR _Sa;_pffast_S4;0
                FGX2_LONG_PTR _Sa;_pffast_S5;0
                FGX2_LONG_PTR _Sa;_pffast_S6;0
                FGX2_LONG_PTR _Sa;_pffast_S7;0
                FGX2_LONG_PTR _Sa;_pffast_S8;0
                FGX2_LONG_PTR _Sa;_pffast_S9;0
                FGX2_LONG_PTR _Sa;_pffast_S10;0
                FGX2_LONG_PTR _Sa;_pffast_S11;0
                FGX2_LONG_PTR _Sa;_pffast_S12;0
                FGX2_LONG_PTR _Sa;_pffast_S13;0
                FGX2_LONG_PTR _Sa;_pffast_S14;0
                FGX2_LONG_PTR _Sa;_pffast_S15;0
                FGX2_LONG_PTR _Sa;_pffast_S16;0
                FGX2_LONG_PTR _Sa;_pffast_S17;0
                FGX2_LONG_PTR _Sa;_pffast_S18;0
                FGX2_LONG_PTR _Sa;_pffast_S19;0
                FGX2_LONG_PTR _Sa;_pffast_S20;0
                FGX2_LONG_PTR _Sa;_pffast_S21;0
                FGX2_LONG_PTR _Sa;_pffast_S22;0
                FGX2_LONG_PTR _Sa;_pffast_S23;0
                FGX2_LONG_PTR _Sa;_pffast_S24;0
                FGX2_LONG_PTR _Sa;_pffast_S25;0
ival            DA      $0000
                DA      $0001
                DA      $FFFF
                DA      $0009
                DA      $000A
                DA      $0063
                DA      $0064
                DA      $03E7
                DA      $03E8
                DA      $270F
                DA      $2710
                DA      $7FFF
                DA      $8000
                DA      $CFC7
                DA      $0051
lfmt            FGX2_LONG_PTR _Sa;_pffast_S26;0
                FGX2_LONG_PTR _Sa;_pffast_S27;0
                FGX2_LONG_PTR _Sa;_pffast_S28;0
                FGX2_LONG_PTR _Sa;_pffast_S29;0
                FGX2_LONG_PTR _Sa;_pffast_S30;0
                FGX2_LONG_PTR _Sa;_pffast_S31;0
                FGX2_LONG_PTR _Sa;_pffast_S32;0
                FGX2_LONG_PTR _Sa;_pffast_S33;0
                FGX2_LONG_PTR _Sa;_pffast_S34;0
                FGX2_LONG_PTR _Sa;_pffast_S35;0
                FGX2_LONG_PTR _Sa;_pffast_S36;0
lval            DA      $0000
                DA      $0000
                DA      $0001
                DA      $0000
                DA      $FFFF
                DA      $FFFF
                DA      $FFFF
                DA      $0000
                DA      $0000
                DA      $0001
                DA      $869F
                DA      $0001
                DA      $86A0
                DA      $0001
                DA      $423F
                DA      $000F
                DA      $4240
                DA      $000F
                DA      $967F
                DA      $0098
                DA      $9680
                DA      $0098
                DA      $E0FF
                DA      $05F5
                DA      $E100
                DA      $05F5
                DA      $C9FF
                DA      $3B9A
                DA      $CA00
                DA      $3B9A
                DA      $FFFF
                DA      $7FFF
                DA      $0000
                DA      $8000
                DA      $FFFF
                DA      $FFFF
                DA      $CD15
                DA      $075B
                DA      $EE90
                DA      $FFFE
sfmt            FGX2_LONG_PTR _Sa;_pffast_S37;0
                FGX2_LONG_PTR _Sa;_pffast_S38;0
                FGX2_LONG_PTR _Sa;_pffast_S39;0
                FGX2_LONG_PTR _Sa;_pffast_S40;0
                FGX2_LONG_PTR _Sa;_pffast_S41;0
                FGX2_LONG_PTR _Sa;_pffast_S42;0
                FGX2_LONG_PTR _Sa;_pffast_S43;0
                FGX2_LONG_PTR _Sa;_pffast_S44;0
                FGX2_LONG_PTR _Sa;_pffast_S45;0
                FGX2_LONG_PTR _Sa;_pffast_S46;0
                FGX2_LONG_PTR _Sa;_pffast_S47;0
                FGX2_LONG_PTR _Sa;_pffast_S48;0
sval            FGX2_LONG_PTR _Sa;_pffast_S49;0
                FGX2_LONG_PTR _Sa;_pffast_S50;0
                FGX2_LONG_PTR _Sa;_pffast_S51;0
                FGX2_LONG_PTR _Sa;_pffast_S52;0

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _pffast_S0
_pffast_S0             HEX     25,73,3A,20,5B,25,73,5D,20,25,64,2C,20,43,20,5B,25,73,5D,20,25,64,0A,00
                FGX2_EXPORT _pffast_S1
_pffast_S1             HEX     25,64,00
                FGX2_EXPORT _pffast_S2
_pffast_S2             HEX     25,35,64,00
                FGX2_EXPORT _pffast_S3
_pffast_S3             HEX     25,2D,35,64,7C,00
                FGX2_EXPORT _pffast_S4
_pffast_S4             HEX     25,30,35,64,00
                FGX2_EXPORT _pffast_S5
_pffast_S5             HEX     25,2D,30,35,64,7C,00
                FGX2_EXPORT _pffast_S6
_pffast_S6             HEX     25,31,64,00
                FGX2_EXPORT _pffast_S7
_pffast_S7             HEX     25,31,32,64,00
                FGX2_EXPORT _pffast_S8
_pffast_S8             HEX     25,69,00
                FGX2_EXPORT _pffast_S9
_pffast_S9             HEX     25,75,00
                FGX2_EXPORT _pffast_S10
_pffast_S10            HEX     25,37,75,00
                FGX2_EXPORT _pffast_S11
_pffast_S11            HEX     25,30,37,75,00
                FGX2_EXPORT _pffast_S12
_pffast_S12            HEX     25,2D,37,75,7C,00
                FGX2_EXPORT _pffast_S13
_pffast_S13            HEX     78,25,64,79,00
                FGX2_EXPORT _pffast_S14
_pffast_S14            HEX     25,33,64,2C,00
                FGX2_EXPORT _pffast_S15
_pffast_S15            HEX     25,63,00
                FGX2_EXPORT _pffast_S16
_pffast_S16            HEX     25,33,63,00
                FGX2_EXPORT _pffast_S17
_pffast_S17            HEX     25,2D,33,63,7C,00
                FGX2_EXPORT _pffast_S18
_pffast_S18            HEX     25,30,33,63,00
                FGX2_EXPORT _pffast_S19
_pffast_S19            HEX     25,2E,32,64,00
                FGX2_EXPORT _pffast_S20
_pffast_S20            HEX     25,30,32,2E,32,64,00
                FGX2_EXPORT _pffast_S21
_pffast_S21            HEX     25,35,2E,33,64,00
                FGX2_EXPORT _pffast_S22
_pffast_S22            HEX     25,2D,36,2E,34,64,7C,00
                FGX2_EXPORT _pffast_S23
_pffast_S23            HEX     25,2E,30,64,7C,00
                FGX2_EXPORT _pffast_S24
_pffast_S24            HEX     25,2E,31,75,00
                FGX2_EXPORT _pffast_S25
_pffast_S25            HEX     25,30,38,2E,33,64,00
                FGX2_EXPORT _pffast_S26
_pffast_S26            HEX     25,6C,64,00
                FGX2_EXPORT _pffast_S27
_pffast_S27            HEX     25,38,6C,64,00
                FGX2_EXPORT _pffast_S28
_pffast_S28            HEX     25,2D,31,32,6C,64,7C,00
                FGX2_EXPORT _pffast_S29
_pffast_S29            HEX     25,30,31,32,6C,64,00
                FGX2_EXPORT _pffast_S30
_pffast_S30            HEX     25,6C,75,00
                FGX2_EXPORT _pffast_S31
_pffast_S31            HEX     25,31,31,6C,75,00
                FGX2_EXPORT _pffast_S32
_pffast_S32            HEX     25,6C,69,00
                FGX2_EXPORT _pffast_S33
_pffast_S33            HEX     3C,25,6C,64,3E,00
                FGX2_EXPORT _pffast_S34
_pffast_S34            HEX     25,2D,33,6C,75,7C,00
                FGX2_EXPORT _pffast_S35
_pffast_S35            HEX     25,2E,35,6C,64,00
                FGX2_EXPORT _pffast_S36
_pffast_S36            HEX     25,31,34,2E,31,32,6C,64,7C,00
                FGX2_EXPORT _pffast_S37
_pffast_S37            HEX     25,73,00
                FGX2_EXPORT _pffast_S38
_pffast_S38            HEX     25,35,73,00
                FGX2_EXPORT _pffast_S39
_pffast_S39            HEX     25,2D,35,73,7C,00
                FGX2_EXPORT _pffast_S40
_pffast_S40            HEX     25,2E,33,73,00
                FGX2_EXPORT _pffast_S41
_pffast_S41            HEX     25,2D,39,2E,39,73,7C,00
                FGX2_EXPORT _pffast_S42
_pffast_S42            HEX     25,31,30,2E,32,73,00
                FGX2_EXPORT _pffast_S43
_pffast_S43            HEX     25,2E,30,73,7C,00
                FGX2_EXPORT _pffast_S44
_pffast_S44            HEX     25,30,35,73,00
                FGX2_EXPORT _pffast_S45
_pffast_S45            HEX     5B,25,73,5D,00
                FGX2_EXPORT _pffast_S46
_pffast_S46            HEX     25,2E,73,7C,00
                FGX2_EXPORT _pffast_S47
_pffast_S47            HEX     25,32,30,73,00
                FGX2_EXPORT _pffast_S48
_pffast_S48            HEX     25,2D,32,30,73,7C,00
                FGX2_EXPORT _pffast_S49
_pffast_S49            HEX     00
                FGX2_EXPORT _pffast_S50
_pffast_S50            HEX     61,00
                FGX2_EXPORT _pffast_S51
_pffast_S51            HEX     68,65,6C,6C,6F,00
                FGX2_EXPORT _pffast_S52
_pffast_S52            HEX     61,62,63,64,65,66,67,68,69,6A,6B,6C,6D,6E,6F,70,00
                FGX2_EXPORT _pffast_S53
_pffast_S53            HEX     61,25,64,62,25,78,63,25,73,64,25,2B,64,65,25,75,66,25,6C,64,67,25,63,68,00
                FGX2_EXPORT _pffast_S54
_pffast_S54            HEX     73,00
                FGX2_EXPORT _pffast_S55
_pffast_S55            HEX     6D,69,78,65,64,00
                FGX2_EXPORT _pffast_S56
_pffast_S56            HEX     25,33,64,2C,25,34,64,20,25,73,25,73,25,73,7C,25,2D,39,2E,39,73,7C,25,38,6C,64,7C,25,35,25,7C,25,25,7C,25,2D,36,75,7C,25,2E,33,64,00
                FGX2_EXPORT _pffast_S57
_pffast_S57            HEX     62,63,00
                FGX2_EXPORT _pffast_S58
_pffast_S58            HEX     6C,6F,6E,67,65,72,20,74,68,61,6E,20,6E,69,6E,65,00
                FGX2_EXPORT _pffast_S59
_pffast_S59            HEX     6C,73,00
                FGX2_EXPORT _pffast_S60
_pffast_S60            HEX     25,73,7C,25,73,7C,25,64,7C,25,6C,75,7C,25,63,00
                FGX2_EXPORT _pffast_S61
_pffast_S61            HEX     78,00
                FGX2_EXPORT _pffast_S62
_pffast_S62            HEX     6E,75,6C,6C,00
                FGX2_EXPORT _pffast_S63
_pffast_S63            HEX     25,68,64,20,25,6C,6C,64,20,25,2A,64,20,25,2D,2A,64,7C,20,25,6F,20,25,23,78,20,25,65,00
                FGX2_EXPORT _pffast_S64
_pffast_S64            HEX     6F,74,68,65,72,73,00
                FGX2_RELOC_COUNT 118
