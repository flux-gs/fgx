;---------------------------------------
; fcc 0.0 — data segment for pffast.c
;---------------------------------------
                FGX2_MODE 3

;-------------------------------
; M7 globals
;-------------------------------
a               DS      80
b               DS      80
c               DS      80
bad             DS      2
sizes           DA      $0040
                DA      $0001
                DA      $0002
                DA      $0004
                DA      $0007
ifmt            FGX2_LONG_PTR _Sa;_pffast_S5;0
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
                FGX2_LONG_PTR _Sa;_pffast_S26;0
                FGX2_LONG_PTR _Sa;_pffast_S27;0
                FGX2_LONG_PTR _Sa;_pffast_S28;0
                FGX2_LONG_PTR _Sa;_pffast_S29;0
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
lfmt            FGX2_LONG_PTR _Sa;_pffast_S30;0
                FGX2_LONG_PTR _Sa;_pffast_S31;0
                FGX2_LONG_PTR _Sa;_pffast_S32;0
                FGX2_LONG_PTR _Sa;_pffast_S33;0
                FGX2_LONG_PTR _Sa;_pffast_S34;0
                FGX2_LONG_PTR _Sa;_pffast_S35;0
                FGX2_LONG_PTR _Sa;_pffast_S36;0
                FGX2_LONG_PTR _Sa;_pffast_S37;0
                FGX2_LONG_PTR _Sa;_pffast_S38;0
                FGX2_LONG_PTR _Sa;_pffast_S39;0
                FGX2_LONG_PTR _Sa;_pffast_S40;0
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
sfmt            FGX2_LONG_PTR _Sa;_pffast_S41;0
                FGX2_LONG_PTR _Sa;_pffast_S42;0
                FGX2_LONG_PTR _Sa;_pffast_S43;0
                FGX2_LONG_PTR _Sa;_pffast_S44;0
                FGX2_LONG_PTR _Sa;_pffast_S45;0
                FGX2_LONG_PTR _Sa;_pffast_S46;0
                FGX2_LONG_PTR _Sa;_pffast_S47;0
                FGX2_LONG_PTR _Sa;_pffast_S48;0
                FGX2_LONG_PTR _Sa;_pffast_S49;0
                FGX2_LONG_PTR _Sa;_pffast_S50;0
                FGX2_LONG_PTR _Sa;_pffast_S51;0
                FGX2_LONG_PTR _Sa;_pffast_S52;0
sval            FGX2_LONG_PTR _Sa;_pffast_S53;0
                FGX2_LONG_PTR _Sa;_pffast_S54;0
                FGX2_LONG_PTR _Sa;_pffast_S55;0
                FGX2_LONG_PTR _Sa;_pffast_S56;0
xfmt            FGX2_LONG_PTR _Sa;_pffast_S57;0
                FGX2_LONG_PTR _Sa;_pffast_S58;0
                FGX2_LONG_PTR _Sa;_pffast_S59;0
                FGX2_LONG_PTR _Sa;_pffast_S60;0
                FGX2_LONG_PTR _Sa;_pffast_S61;0
                FGX2_LONG_PTR _Sa;_pffast_S62;0
                FGX2_LONG_PTR _Sa;_pffast_S63;0
                FGX2_LONG_PTR _Sa;_pffast_S64;0
                FGX2_LONG_PTR _Sa;_pffast_S65;0
                FGX2_LONG_PTR _Sa;_pffast_S66;0
                FGX2_LONG_PTR _Sa;_pffast_S67;0
                FGX2_LONG_PTR _Sa;_pffast_S68;0
                FGX2_LONG_PTR _Sa;_pffast_S69;0
                FGX2_LONG_PTR _Sa;_pffast_S70;0
                FGX2_LONG_PTR _Sa;_pffast_S71;0
                FGX2_LONG_PTR _Sa;_pffast_S72;0
                FGX2_LONG_PTR _Sa;_pffast_S73;0
                FGX2_LONG_PTR _Sa;_pffast_S74;0
                FGX2_LONG_PTR _Sa;_pffast_S75;0
                FGX2_LONG_PTR _Sa;_pffast_S76;0
                FGX2_LONG_PTR _Sa;_pffast_S77;0
                FGX2_LONG_PTR _Sa;_pffast_S78;0
Xfmt            FGX2_LONG_PTR _Sa;_pffast_S79;0
                FGX2_LONG_PTR _Sa;_pffast_S80;0
                FGX2_LONG_PTR _Sa;_pffast_S81;0
                FGX2_LONG_PTR _Sa;_pffast_S82;0
                FGX2_LONG_PTR _Sa;_pffast_S83;0
                FGX2_LONG_PTR _Sa;_pffast_S84;0
                FGX2_LONG_PTR _Sa;_pffast_S85;0
                FGX2_LONG_PTR _Sa;_pffast_S86;0
                FGX2_LONG_PTR _Sa;_pffast_S87;0
                FGX2_LONG_PTR _Sa;_pffast_S88;0
                FGX2_LONG_PTR _Sa;_pffast_S89;0
                FGX2_LONG_PTR _Sa;_pffast_S90;0
                FGX2_LONG_PTR _Sa;_pffast_S91;0
                FGX2_LONG_PTR _Sa;_pffast_S92;0
qfmt            FGX2_LONG_PTR _Sa;_pffast_S93;0
                FGX2_LONG_PTR _Sa;_pffast_S94;0
                FGX2_LONG_PTR _Sa;_pffast_S95;0
                FGX2_LONG_PTR _Sa;_pffast_S96;0
                FGX2_LONG_PTR _Sa;_pffast_S97;0
                FGX2_LONG_PTR _Sa;_pffast_S98;0
                FGX2_LONG_PTR _Sa;_pffast_S99;0
                FGX2_LONG_PTR _Sa;_pffast_S100;0
                FGX2_LONG_PTR _Sa;_pffast_S101;0
                FGX2_LONG_PTR _Sa;_pffast_S102;0
                FGX2_LONG_PTR _Sa;_pffast_S103;0
                FGX2_LONG_PTR _Sa;_pffast_S104;0
qval            DA      $0000
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0001
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $FFFF
                DA      $FFFF
                DA      $FFFF
                DA      $FFFF
                DA      $FFFF
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0001
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $FFFF
                DA      $FFFF
                DA      $FFFF
                DA      $FFFF
                DA      $FFFF
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0001
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0001
                DA      $0000
                DA      $A764
                DA      $B6B3
                DA      $0DE0
                DA      $FFFF
                DA      $FFFF
                DA      $FFFF
                DA      $7FFF
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $8000
ffmt            FGX2_LONG_PTR _Sa;_pffast_S105;0
                FGX2_LONG_PTR _Sa;_pffast_S106;0
                FGX2_LONG_PTR _Sa;_pffast_S107;0
                FGX2_LONG_PTR _Sa;_pffast_S108;0
                FGX2_LONG_PTR _Sa;_pffast_S109;0
                FGX2_LONG_PTR _Sa;_pffast_S110;0
                FGX2_LONG_PTR _Sa;_pffast_S111;0
                FGX2_LONG_PTR _Sa;_pffast_S112;0
                FGX2_LONG_PTR _Sa;_pffast_S113;0
                FGX2_LONG_PTR _Sa;_pffast_S114;0
                FGX2_LONG_PTR _Sa;_pffast_S115;0
                FGX2_LONG_PTR _Sa;_pffast_S116;0
                FGX2_LONG_PTR _Sa;_pffast_S117;0
                FGX2_LONG_PTR _Sa;_pffast_S118;0
fval            DA      $0000
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $0000
                DA      $C002
                DA      $76C9
                DA      $9FBE
                DA      $240C
                DA      $40FE
                DA      $8376
                DA      $F40D
                DA      $21F5
                DA      $3E94

;-------------------------------
; M7 string literal pool
;-------------------------------
                FGX2_EXPORT _pffast_S0
_pffast_S0             HEX     30,31,32,33,34,35,36,37,38,39,61,62,63,64,65,66,00
                FGX2_EXPORT _pffast_S1
_pffast_S1             HEX     28,6E,75,6C,6C,29,00
                FGX2_EXPORT _pffast_S2
_pffast_S2             HEX     30,31,32,33,34,35,36,37,38,39,41,42,43,44,45,46,00
                FGX2_EXPORT _pffast_S3
_pffast_S3             HEX     25,73,3A,20,6C,69,6E,65,20,5B,25,73,5D,20,25,64,2C,20,43,20,5B,25,73,5D,20,25,64,0A,00
                FGX2_EXPORT _pffast_S4
_pffast_S4             HEX     25,73,3A,20,5B,25,73,5D,20,25,64,2C,20,43,20,5B,25,73,5D,20,25,64,0A,00
                FGX2_EXPORT _pffast_S5
_pffast_S5             HEX     25,64,00
                FGX2_EXPORT _pffast_S6
_pffast_S6             HEX     25,35,64,00
                FGX2_EXPORT _pffast_S7
_pffast_S7             HEX     25,2D,35,64,7C,00
                FGX2_EXPORT _pffast_S8
_pffast_S8             HEX     25,30,35,64,00
                FGX2_EXPORT _pffast_S9
_pffast_S9             HEX     25,2D,30,35,64,7C,00
                FGX2_EXPORT _pffast_S10
_pffast_S10            HEX     25,31,64,00
                FGX2_EXPORT _pffast_S11
_pffast_S11            HEX     25,31,32,64,00
                FGX2_EXPORT _pffast_S12
_pffast_S12            HEX     25,69,00
                FGX2_EXPORT _pffast_S13
_pffast_S13            HEX     25,75,00
                FGX2_EXPORT _pffast_S14
_pffast_S14            HEX     25,37,75,00
                FGX2_EXPORT _pffast_S15
_pffast_S15            HEX     25,30,37,75,00
                FGX2_EXPORT _pffast_S16
_pffast_S16            HEX     25,2D,37,75,7C,00
                FGX2_EXPORT _pffast_S17
_pffast_S17            HEX     78,25,64,79,00
                FGX2_EXPORT _pffast_S18
_pffast_S18            HEX     25,33,64,2C,00
                FGX2_EXPORT _pffast_S19
_pffast_S19            HEX     25,63,00
                FGX2_EXPORT _pffast_S20
_pffast_S20            HEX     25,33,63,00
                FGX2_EXPORT _pffast_S21
_pffast_S21            HEX     25,2D,33,63,7C,00
                FGX2_EXPORT _pffast_S22
_pffast_S22            HEX     25,30,33,63,00
                FGX2_EXPORT _pffast_S23
_pffast_S23            HEX     25,2E,32,64,00
                FGX2_EXPORT _pffast_S24
_pffast_S24            HEX     25,30,32,2E,32,64,00
                FGX2_EXPORT _pffast_S25
_pffast_S25            HEX     25,35,2E,33,64,00
                FGX2_EXPORT _pffast_S26
_pffast_S26            HEX     25,2D,36,2E,34,64,7C,00
                FGX2_EXPORT _pffast_S27
_pffast_S27            HEX     25,2E,30,64,7C,00
                FGX2_EXPORT _pffast_S28
_pffast_S28            HEX     25,2E,31,75,00
                FGX2_EXPORT _pffast_S29
_pffast_S29            HEX     25,30,38,2E,33,64,00
                FGX2_EXPORT _pffast_S30
_pffast_S30            HEX     25,6C,64,00
                FGX2_EXPORT _pffast_S31
_pffast_S31            HEX     25,38,6C,64,00
                FGX2_EXPORT _pffast_S32
_pffast_S32            HEX     25,2D,31,32,6C,64,7C,00
                FGX2_EXPORT _pffast_S33
_pffast_S33            HEX     25,30,31,32,6C,64,00
                FGX2_EXPORT _pffast_S34
_pffast_S34            HEX     25,6C,75,00
                FGX2_EXPORT _pffast_S35
_pffast_S35            HEX     25,31,31,6C,75,00
                FGX2_EXPORT _pffast_S36
_pffast_S36            HEX     25,6C,69,00
                FGX2_EXPORT _pffast_S37
_pffast_S37            HEX     3C,25,6C,64,3E,00
                FGX2_EXPORT _pffast_S38
_pffast_S38            HEX     25,2D,33,6C,75,7C,00
                FGX2_EXPORT _pffast_S39
_pffast_S39            HEX     25,2E,35,6C,64,00
                FGX2_EXPORT _pffast_S40
_pffast_S40            HEX     25,31,34,2E,31,32,6C,64,7C,00
                FGX2_EXPORT _pffast_S41
_pffast_S41            HEX     25,73,00
                FGX2_EXPORT _pffast_S42
_pffast_S42            HEX     25,35,73,00
                FGX2_EXPORT _pffast_S43
_pffast_S43            HEX     25,2D,35,73,7C,00
                FGX2_EXPORT _pffast_S44
_pffast_S44            HEX     25,2E,33,73,00
                FGX2_EXPORT _pffast_S45
_pffast_S45            HEX     25,2D,39,2E,39,73,7C,00
                FGX2_EXPORT _pffast_S46
_pffast_S46            HEX     25,31,30,2E,32,73,00
                FGX2_EXPORT _pffast_S47
_pffast_S47            HEX     25,2E,30,73,7C,00
                FGX2_EXPORT _pffast_S48
_pffast_S48            HEX     25,30,35,73,00
                FGX2_EXPORT _pffast_S49
_pffast_S49            HEX     5B,25,73,5D,00
                FGX2_EXPORT _pffast_S50
_pffast_S50            HEX     25,2E,73,7C,00
                FGX2_EXPORT _pffast_S51
_pffast_S51            HEX     25,32,30,73,00
                FGX2_EXPORT _pffast_S52
_pffast_S52            HEX     25,2D,32,30,73,7C,00
                FGX2_EXPORT _pffast_S53
_pffast_S53            HEX     00
                FGX2_EXPORT _pffast_S54
_pffast_S54            HEX     61,00
                FGX2_EXPORT _pffast_S55
_pffast_S55            HEX     68,65,6C,6C,6F,00
                FGX2_EXPORT _pffast_S56
_pffast_S56            HEX     61,62,63,64,65,66,67,68,69,6A,6B,6C,6D,6E,6F,70,00
                FGX2_EXPORT _pffast_S57
_pffast_S57            HEX     25,78,00
                FGX2_EXPORT _pffast_S58
_pffast_S58            HEX     25,58,00
                FGX2_EXPORT _pffast_S59
_pffast_S59            HEX     25,23,78,00
                FGX2_EXPORT _pffast_S60
_pffast_S60            HEX     25,23,58,00
                FGX2_EXPORT _pffast_S61
_pffast_S61            HEX     25,6F,00
                FGX2_EXPORT _pffast_S62
_pffast_S62            HEX     25,23,6F,00
                FGX2_EXPORT _pffast_S63
_pffast_S63            HEX     25,23,30,38,78,00
                FGX2_EXPORT _pffast_S64
_pffast_S64            HEX     25,2D,23,38,78,7C,00
                FGX2_EXPORT _pffast_S65
_pffast_S65            HEX     25,2E,36,78,00
                FGX2_EXPORT _pffast_S66
_pffast_S66            HEX     25,23,2E,34,6F,00
                FGX2_EXPORT _pffast_S67
_pffast_S67            HEX     25,2B,64,00
                FGX2_EXPORT _pffast_S68
_pffast_S68            HEX     25,20,64,00
                FGX2_EXPORT _pffast_S69
_pffast_S69            HEX     25,2B,30,36,64,00
                FGX2_EXPORT _pffast_S70
_pffast_S70            HEX     25,20,2D,37,64,7C,00
                FGX2_EXPORT _pffast_S71
_pffast_S71            HEX     25,2B,2E,33,64,00
                FGX2_EXPORT _pffast_S72
_pffast_S72            HEX     25,68,64,00
                FGX2_EXPORT _pffast_S73
_pffast_S73            HEX     25,68,75,00
                FGX2_EXPORT _pffast_S74
_pffast_S74            HEX     25,30,34,58,00
                FGX2_EXPORT _pffast_S75
_pffast_S75            HEX     25,2E,30,78,00
                FGX2_EXPORT _pffast_S76
_pffast_S76            HEX     25,23,2E,30,6F,00
                FGX2_EXPORT _pffast_S77
_pffast_S77            HEX     25,2B,63,00
                FGX2_EXPORT _pffast_S78
_pffast_S78            HEX     25,2B,25,00
                FGX2_EXPORT _pffast_S79
_pffast_S79            HEX     25,6C,78,00
                FGX2_EXPORT _pffast_S80
_pffast_S80            HEX     25,6C,58,00
                FGX2_EXPORT _pffast_S81
_pffast_S81            HEX     25,23,6C,78,00
                FGX2_EXPORT _pffast_S82
_pffast_S82            HEX     25,6C,6F,00
                FGX2_EXPORT _pffast_S83
_pffast_S83            HEX     25,23,6C,6F,00
                FGX2_EXPORT _pffast_S84
_pffast_S84            HEX     25,44,00
                FGX2_EXPORT _pffast_S85
_pffast_S85            HEX     25,4F,00
                FGX2_EXPORT _pffast_S86
_pffast_S86            HEX     25,55,00
                FGX2_EXPORT _pffast_S87
_pffast_S87            HEX     25,70,00
                FGX2_EXPORT _pffast_S88
_pffast_S88            HEX     25,2B,6C,64,00
                FGX2_EXPORT _pffast_S89
_pffast_S89            HEX     25,20,31,32,6C,64,00
                FGX2_EXPORT _pffast_S90
_pffast_S90            HEX     25,23,30,31,32,6C,78,00
                FGX2_EXPORT _pffast_S91
_pffast_S91            HEX     25,32,30,2E,31,35,6C,64,00
                FGX2_EXPORT _pffast_S92
_pffast_S92            HEX     25,23,32,30,2E,31,32,6C,6F,00
                FGX2_EXPORT _pffast_S93
_pffast_S93            HEX     25,6C,6C,64,00
                FGX2_EXPORT _pffast_S94
_pffast_S94            HEX     25,6C,6C,75,00
                FGX2_EXPORT _pffast_S95
_pffast_S95            HEX     25,6C,6C,78,00
                FGX2_EXPORT _pffast_S96
_pffast_S96            HEX     25,6C,6C,58,00
                FGX2_EXPORT _pffast_S97
_pffast_S97            HEX     25,6C,6C,6F,00
                FGX2_EXPORT _pffast_S98
_pffast_S98            HEX     25,71,64,00
                FGX2_EXPORT _pffast_S99
_pffast_S99            HEX     25,71,75,00
                FGX2_EXPORT _pffast_S100
_pffast_S100           HEX     25,23,6C,6C,78,00
                FGX2_EXPORT _pffast_S101
_pffast_S101           HEX     25,23,6C,6C,6F,00
                FGX2_EXPORT _pffast_S102
_pffast_S102           HEX     25,2B,32,34,6C,6C,64,00
                FGX2_EXPORT _pffast_S103
_pffast_S103           HEX     25,2D,32,34,6C,6C,64,7C,00
                FGX2_EXPORT _pffast_S104
_pffast_S104           HEX     25,30,33,30,2E,32,32,6C,6C,64,00
                FGX2_EXPORT _pffast_S105
_pffast_S105           HEX     25,66,00
                FGX2_EXPORT _pffast_S106
_pffast_S106           HEX     25,65,00
                FGX2_EXPORT _pffast_S107
_pffast_S107           HEX     25,67,00
                FGX2_EXPORT _pffast_S108
_pffast_S108           HEX     25,31,30,2E,32,66,7C,00
                FGX2_EXPORT _pffast_S109
_pffast_S109           HEX     25,2D,31,32,2E,33,65,7C,00
                FGX2_EXPORT _pffast_S110
_pffast_S110           HEX     25,2B,2E,31,66,00
                FGX2_EXPORT _pffast_S111
_pffast_S111           HEX     25,20,67,00
                FGX2_EXPORT _pffast_S112
_pffast_S112           HEX     25,30,31,32,2E,34,66,00
                FGX2_EXPORT _pffast_S113
_pffast_S113           HEX     25,2E,30,66,00
                FGX2_EXPORT _pffast_S114
_pffast_S114           HEX     25,47,00
                FGX2_EXPORT _pffast_S115
_pffast_S115           HEX     25,2E,34,35,66,00
                FGX2_EXPORT _pffast_S116
_pffast_S116           HEX     25,2D,2B,39,2E,31,66,7C,00
                FGX2_EXPORT _pffast_S117
_pffast_S117           HEX     25,23,2E,34,32,67,00
                FGX2_EXPORT _pffast_S118
_pffast_S118           HEX     25,45,00
                FGX2_EXPORT _pffast_S119
_pffast_S119           HEX     61,25,64,62,25,78,63,25,73,64,25,2B,64,65,25,75,66,25,6C,64,67,25,63,68,00
                FGX2_EXPORT _pffast_S120
_pffast_S120           HEX     73,00
                FGX2_EXPORT _pffast_S121
_pffast_S121           HEX     6D,69,78,65,64,00
                FGX2_EXPORT _pffast_S122
_pffast_S122           HEX     25,33,64,2C,25,34,64,20,25,73,25,73,25,73,7C,25,2D,39,2E,39,73,7C,25,38,6C,64,7C,25,35,25,7C,25,25,7C,25,2D,36,75,7C,25,2E,33,64,00
                FGX2_EXPORT _pffast_S123
_pffast_S123           HEX     62,63,00
                FGX2_EXPORT _pffast_S124
_pffast_S124           HEX     6C,6F,6E,67,65,72,20,74,68,61,6E,20,6E,69,6E,65,00
                FGX2_EXPORT _pffast_S125
_pffast_S125           HEX     6C,73,00
                FGX2_EXPORT _pffast_S126
_pffast_S126           HEX     25,73,7C,25,73,7C,25,64,7C,25,6C,75,7C,25,63,00
                FGX2_EXPORT _pffast_S127
_pffast_S127           HEX     78,00
                FGX2_EXPORT _pffast_S128
_pffast_S128           HEX     6E,75,6C,6C,00
                FGX2_EXPORT _pffast_S129
_pffast_S129           HEX     25,68,64,20,25,6C,6C,64,20,25,2A,64,20,25,2D,2A,64,7C,20,25,6F,20,25,23,78,20,25,65,00
                FGX2_EXPORT _pffast_S130
_pffast_S130           HEX     66,6C,6F,61,74,00
                FGX2_EXPORT _pffast_S131
_pffast_S131           HEX     25,68,64,20,25,6C,6C,64,25,6E,20,25,2A,64,20,25,2D,2A,64,7C,20,25,2E,2A,73,20,25,6F,20,25,23,78,20,25,00
                FGX2_EXPORT _pffast_S132
_pffast_S132           HEX     61,62,63,00
                FGX2_EXPORT _pffast_S133
_pffast_S133           HEX     6F,74,68,65,72,73,00
                FGX2_EXPORT _pffast_S134
_pffast_S134           HEX     6F,6E,65,0A,74,77,6F,20,25,73,7C,25,64,0A,0A,25,2D,39,73,0A,25,63,25,25,0A,6C,61,73,74,00
                FGX2_EXPORT _pffast_S135
_pffast_S135           HEX     6C,69,0A,6E,65,0A,00
                FGX2_EXPORT _pffast_S136
_pffast_S136           HEX     0A,61,62,00
                FGX2_EXPORT _pffast_S137
_pffast_S137           HEX     6E,65,77,6C,69,6E,65,73,00
                FGX2_RELOC_COUNT 253
