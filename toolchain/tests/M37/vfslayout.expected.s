                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from vfslayout.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #64
                CMP     #64
                BEQ     _vfslayout_L0
                LDA     #1
                PLX
                RTL
_vfslayout_L0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gdi+12
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gdi
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #12
                BEQ     _vfslayout_L1
                LDA     #2
                PLX
                RTL
_vfslayout_L1
                LDA     #100
                LDX     #104
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BCS     _vfslayout_L2
                LDA     #3
                PLX
                RTL
_vfslayout_L2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                BEQ     _vfslayout_L3
                LDA     #4
                PLX
                RTL
_vfslayout_L3
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+36
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CLC
                ADC     #64
                LDX     #100
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _vfslayout_L5
                EOR     #$8000
_vfslayout_L5
                BPL     _vfslayout_L4
                LDA     #5
                PLX
                RTL
_vfslayout_L4
                LDA     #100
                CMP     #100
                BEQ     _vfslayout_L6
                LDA     #6
                PLX
                RTL
_vfslayout_L6
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+8
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #8
                BEQ     _vfslayout_L7
                LDA     #7
                PLX
                RTL
_vfslayout_L7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+12
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #12
                BEQ     _vfslayout_L8
                LDA     #8
                PLX
                RTL
_vfslayout_L8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+16
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #16
                BEQ     _vfslayout_L9
                LDA     #9
                PLX
                RTL
_vfslayout_L9
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+18
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #18
                BEQ     _vfslayout_L10
                LDA     #43
                PLX
                RTL
_vfslayout_L10
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+20
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #20
                BEQ     _vfslayout_L11
                LDA     #10
                PLX
                RTL
_vfslayout_L11
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+22
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #22
                BEQ     _vfslayout_L12
                LDA     #11
                PLX
                RTL
_vfslayout_L12
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+24
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #24
                BEQ     _vfslayout_L13
                LDA     #12
                PLX
                RTL
_vfslayout_L13
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+28
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #28
                BEQ     _vfslayout_L14
                LDA     #13
                PLX
                RTL
_vfslayout_L14
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+32
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #32
                BEQ     _vfslayout_L15
                LDA     #14
                PLX
                RTL
_vfslayout_L15
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gin+36
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gin
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #36
                BEQ     _vfslayout_L16
                LDA     #15
                PLX
                RTL
_vfslayout_L16
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gvn
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gvn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                BEQ     _vfslayout_L17
                LDA     #16
                PLX
                RTL
_vfslayout_L17
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gvn+2
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gvn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #2
                BEQ     _vfslayout_L18
                LDA     #17
                PLX
                RTL
_vfslayout_L18
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gvn+10
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gvn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #10
                BEQ     _vfslayout_L19
                LDA     #18
                PLX
                RTL
_vfslayout_L19
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gvn+14
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gvn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #14
                BEQ     _vfslayout_L20
                LDA     #19
                PLX
                RTL
_vfslayout_L20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gvn+18
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gvn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #18
                BEQ     _vfslayout_L21
                LDA     #20
                PLX
                RTL
_vfslayout_L21
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gvn+22
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gvn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #22
                BEQ     _vfslayout_L22
                LDA     #21
                PLX
                RTL
_vfslayout_L22
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gvn+60
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gvn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #60
                BEQ     _vfslayout_L23
                LDA     #22
                PLX
                RTL
_vfslayout_L23
                PEA     164
                LDA     #60
                CLC
                ADC     #104
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _vfslayout_L24
                LDA     #23
                PLX
                RTL
_vfslayout_L24
                LDA     #164
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gvn+60
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gvn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                CMP     #104
                BEQ     _vfslayout_L25
                LDA     #24
                PLX
                RTL
_vfslayout_L25
                LDA     #100
                CMP     #100
                BEQ     _vfslayout_L26
                LDA     #25
                PLX
                RTL
_vfslayout_L26
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gsf+4
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gsf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #4
                BEQ     _vfslayout_L27
                LDA     #26
                PLX
                RTL
_vfslayout_L27
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gsf+36
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gsf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #36
                BEQ     _vfslayout_L28
                LDA     #27
                PLX
                RTL
_vfslayout_L28
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gsf+68
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gsf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #68
                BEQ     _vfslayout_L29
                LDA     #28
                PLX
                RTL
_vfslayout_L29
                LDA     #130
                CMP     #130
                BEQ     _vfslayout_L30
                LDA     #29
                PLX
                RTL
_vfslayout_L30
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gmn+26
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gmn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #26
                BEQ     _vfslayout_L31
                LDA     #30
                PLX
                RTL
_vfslayout_L31
                LDA     #2048
                STA     gvn+0
                CMP     #2048
                BEQ     _vfslayout_L32
                LDA     #52
                PLX
                RTL
_vfslayout_L32
                LDA     #8192
                STA     gbf+0
                CMP     #8192
                BEQ     _vfslayout_L33
                LDA     #53
                PLX
                RTL
_vfslayout_L33
                LDA     #$0100
                STA     _fcc_long_hi
                LDA     #$0000
                STA     gmn+20
                TAY
                LDA     _fcc_long_hi
                STA     gmn+22
                TYA
                LDA     gmn+22
                STA     _fcc_long_hi
                LDA     gmn+20
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #256
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _vfslayout_L35
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _vfslayout_L34
_vfslayout_L35
                LDA     #54
                PLX
                RTL
_vfslayout_L34
                LDA     #1
                STA     gsi+8
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     gsi+10
                TYA
                LDA     gsi+10
                STA     _fcc_long_hi
                LDA     gsi+8
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _vfslayout_L37
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _vfslayout_L36
_vfslayout_L37
                LDA     #55
                PLX
                RTL
_vfslayout_L36
                LDA     #4
                CMP     #4
                BEQ     _vfslayout_L38
                LDA     #48
                PLX
                RTL
_vfslayout_L38
                LDA     #1024
                CMP     #2048
                BNE     _vfslayout_L39
                LDA     #49
                PLX
                RTL
_vfslayout_L39
                LDA     #256
                CMP     #512
                BNE     _vfslayout_L40
                LDA     #50
                PLX
                RTL
_vfslayout_L40
                LDA     #1
                ORA     #2
                ORA     #4
                ORA     #256
                ORA     #512
                ORA     #1024
                ORA     #2048
                TAX
                LDA     #1
                TAY
                TYA
                INC
                INC
                TAY
                TYA
                CLC
                ADC     #4
                TAY
                TYA
                CLC
                ADC     #256
                TAY
                TYA
                CLC
                ADC     #512
                TAY
                TYA
                CLC
                ADC     #1024
                TAY
                TYA
                CLC
                ADC     #2048
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _vfslayout_L41
                LDA     #51
                PLX
                RTL
_vfslayout_L41
                LDA     #14
                CMP     #14
                BEQ     _vfslayout_L42
                LDA     #56
                PLX
                RTL
_vfslayout_L42
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gsi
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gsi
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                BEQ     _vfslayout_L43
                LDA     #57
                PLX
                RTL
_vfslayout_L43
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gsi+4
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gsi
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #4
                BEQ     _vfslayout_L44
                LDA     #58
                PLX
                RTL
_vfslayout_L44
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gsi+8
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gsi
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #8
                BEQ     _vfslayout_L45
                LDA     #59
                PLX
                RTL
_vfslayout_L45
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gsi+12
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gsi
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #12
                BEQ     _vfslayout_L46
                LDA     #60
                PLX
                RTL
_vfslayout_L46
                LDA     #4
                CMP     #4
                BEQ     _vfslayout_L47
                LDA     #61
                PLX
                RTL
_vfslayout_L47
                LDA     #4
                CMP     #4
                BEQ     _vfslayout_L48
                LDA     #62
                PLX
                RTL
_vfslayout_L48
                LDA     #4
                CMP     #4
                BEQ     _vfslayout_L49
                LDA     #63
                PLX
                RTL
_vfslayout_L49
                LDX     #8
                LDA     #8
                TAY
                TYA
                DEC
                STA     _fcc_tmp_b
                TXA
                AND     _fcc_tmp_b
                BEQ     _vfslayout_L50
                LDA     #64
                PLX
                RTL
_vfslayout_L50
                LDA     #64
                CMP     #64
                BEQ     _vfslayout_L51
                LDA     #65
                PLX
                RTL
_vfslayout_L51
                LDX     #64
                LDA     #64
                TAY
                TYA
                DEC
                STA     _fcc_tmp_b
                TXA
                AND     _fcc_tmp_b
                BEQ     _vfslayout_L52
                LDA     #66
                PLX
                RTL
_vfslayout_L52
                LDA     #158
                CMP     #158
                BEQ     _vfslayout_L53
                LDA     #70
                PLX
                RTL
_vfslayout_L53
                LDA     #128
                CMP     #128
                BEQ     _vfslayout_L54
                LDA     #71
                PLX
                RTL
_vfslayout_L54
                LDA     #2
                SEC
                SBC     #2
                BVC     _vfslayout_L56
                EOR     #$8000
_vfslayout_L56
                BPL     _vfslayout_L55
                LDA     #72
                PLX
                RTL
_vfslayout_L55
                LDA     #28
                CMP     #28
                BEQ     _vfslayout_L57
                LDA     #73
                PLX
                RTL
_vfslayout_L57
                LDA     #4
                CMP     #4
                BEQ     _vfslayout_L58
                LDA     #74
                PLX
                RTL
_vfslayout_L58
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                BEQ     _vfslayout_L59
                LDA     #77
                PLX
                RTL
_vfslayout_L59
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl+2
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #2
                BEQ     _vfslayout_L60
                LDA     #78
                PLX
                RTL
_vfslayout_L60
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl+4
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #4
                BEQ     _vfslayout_L61
                LDA     #79
                PLX
                RTL
_vfslayout_L61
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl+6
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #6
                BEQ     _vfslayout_L62
                LDA     #80
                PLX
                RTL
_vfslayout_L62
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl+8
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #8
                BEQ     _vfslayout_L63
                LDA     #81
                PLX
                RTL
_vfslayout_L63
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl+12
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #12
                BEQ     _vfslayout_L64
                LDA     #82
                PLX
                RTL
_vfslayout_L64
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl+16
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #16
                BEQ     _vfslayout_L65
                LDA     #83
                PLX
                RTL
_vfslayout_L65
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl+20
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #20
                BEQ     _vfslayout_L66
                LDA     #84
                PLX
                RTL
_vfslayout_L66
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gfl+24
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gfl
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #24
                BEQ     _vfslayout_L67
                LDA     #86
                PLX
                RTL
_vfslayout_L67
                LDX     #128
                LDA     #3
                TAY
                TYA
                CLC
                ADC     #32
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _vfslayout_L69
                EOR     #$8000
_vfslayout_L69
                BPL     _vfslayout_L68
                LDA     #75
                PLX
                RTL
_vfslayout_L68
                LDA     #32
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                LDX     #128
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _vfslayout_L71
                EOR     #$8000
_vfslayout_L71
                BMI     _vfslayout_L70
                LDA     #76
                PLX
                RTL
_vfslayout_L70
                LDA     #50
                CMP     #50
                BEQ     _vfslayout_L72
                LDA     #31
                PLX
                RTL
_vfslayout_L72
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gbf+2
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #2
                BEQ     _vfslayout_L73
                LDA     #32
                PLX
                RTL
_vfslayout_L73
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gbf+22
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #22
                BEQ     _vfslayout_L74
                LDA     #33
                PLX
                RTL
_vfslayout_L74
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gbf+24
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #24
                BEQ     _vfslayout_L75
                LDA     #34
                PLX
                RTL
_vfslayout_L75
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gbf+28
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #28
                BEQ     _vfslayout_L76
                LDA     #35
                PLX
                RTL
_vfslayout_L76
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gbf+32
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #32
                BEQ     _vfslayout_L77
                LDA     #44
                PLX
                RTL
_vfslayout_L77
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gbf+38
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #38
                BEQ     _vfslayout_L78
                LDA     #36
                PLX
                RTL
_vfslayout_L78
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gbf+42
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #42
                BEQ     _vfslayout_L79
                LDA     #45
                PLX
                RTL
_vfslayout_L79
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gbf+46
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #46
                BEQ     _vfslayout_L80
                LDA     #46
                PLX
                RTL
_vfslayout_L80
                LDA     #4
                CMP     #4
                BEQ     _vfslayout_L81
                LDA     #47
                PLX
                RTL
_vfslayout_L81
                LDA     #4
                CMP     #4
                BEQ     _vfslayout_L82
                LDA     #37
                PLX
                RTL
_vfslayout_L82
                LDA     #4
                CMP     #4
                BEQ     _vfslayout_L83
                LDA     #43
                PLX
                RTL
_vfslayout_L83
                LDX     #200
                LDA     #32
                TAY
                TYA
                CLC
                ADC     #14
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _vfslayout_L85
                EOR     #$8000
_vfslayout_L85
                BPL     _vfslayout_L84
                LDA     #38
                PLX
                RTL
_vfslayout_L84
                STZ     _fcc_long_hi
                LDA     #$8020
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _vfslayout_L87
                EOR     #$8000
_vfslayout_L87
                BPL     _vfslayout_L86
                LDA     #39
                PLX
                RTL
_vfslayout_L86
                STZ     _fcc_long_hi
                LDA     #$071C
                CLC
                ADC     #3000
                BCC     _vfslayout_L89
                INC     _fcc_long_hi
_vfslayout_L89
                LDX     #32768
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _vfslayout_L90
                EOR     #$8000
_vfslayout_L90
                BPL     _vfslayout_L88
                LDA     #39
                PLX
                RTL
_vfslayout_L88
                LDA     #60
                JSR     _fcc_long_from_int
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _vfslayout_L92
                EOR     #$8000
_vfslayout_L92
                BPL     _vfslayout_L91
                LDA     #40
                PLX
                RTL
_vfslayout_L91
                LDA     #1024
                CMP     #1024
                BEQ     _vfslayout_L93
                LDA     #41
                PLX
                RTL
_vfslayout_L93
                LDA     #16
                CMP     #16
                BEQ     _vfslayout_L94
                LDA     #77
                PLX
                RTL
_vfslayout_L94
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gui
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gui
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                BEQ     _vfslayout_L95
                LDA     #78
                PLX
                RTL
_vfslayout_L95
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gui+4
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gui
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #4
                BEQ     _vfslayout_L96
                LDA     #79
                PLX
                RTL
_vfslayout_L96
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gui+6
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gui
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #6
                BEQ     _vfslayout_L97
                LDA     #80
                PLX
                RTL
_vfslayout_L97
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gui+10
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gui
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #10
                BEQ     _vfslayout_L98
                LDA     #81
                PLX
                RTL
_vfslayout_L98
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gui+12
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gui
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #12
                BEQ     _vfslayout_L99
                LDA     #82
                PLX
                RTL
_vfslayout_L99
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gui+14
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gui
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #14
                BEQ     _vfslayout_L100
                LDA     #83
                PLX
                RTL
_vfslayout_L100
                LDA     #6
                CMP     #6
                BEQ     _vfslayout_L101
                LDA     #84
                PLX
                RTL
_vfslayout_L101
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gui
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gui
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                BEQ     _vfslayout_L102
                LDA     #85
                PLX
                RTL
_vfslayout_L102
                LDA     #42
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
