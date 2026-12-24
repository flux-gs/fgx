                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from jmpbuf_width.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     args_argc
                STA     6+main_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LDA     #0
                SEP     #$20
                MX      %10
                PHB
                PLA
                REP     #$20
                MX      %00
                STA     10+main_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                LDA     #args_argv
                STA     8+main_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                LDA     #23130
                STA     guard
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #env
                TAX
                FGX2_FARCALL setjmp
                CMP     #0
                BNE     _jmpbuf_width_L0
                LDA     guard
                CMP     #23130
                BEQ     _jmpbuf_width_L1
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_jmpbuf_width_L1
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #env
                PHA
                LDA     #7
                PLX
                FGX2_FARCALL longjmp
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_jmpbuf_width_L0
                LDA     guard
                CMP     #23130
                BEQ     _jmpbuf_width_L2
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_jmpbuf_width_L2
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
