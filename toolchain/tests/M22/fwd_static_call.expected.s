                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from fwd_static_call.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT early
early            ENT
early_stkok
                LDA     #3
                PHA
                FGX2_FARCALL _fwd_static_call_helper
                PLY
                PHA
                FGX2_FARCALL _fwd_static_call_tail
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
early_FRAMESIZE   EQU     0
early_STKGUARD    EQU     0
                FGX2_EXPORT _fwd_static_call_helper
_fwd_static_call_helper            ENT
_fwd_static_call_helper_stkok
                LDA     4+_fwd_static_call_helper_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                RTL
_fwd_static_call_helper_FRAMESIZE   EQU     0
_fwd_static_call_helper_STKGUARD    EQU     0
                FGX2_EXPORT _fwd_static_call_tail
_fwd_static_call_tail            ENT
_fwd_static_call_tail_stkok
                FGX2_FARCALL _fwd_static_call_again
                RTL
_fwd_static_call_tail_FRAMESIZE   EQU     0
_fwd_static_call_tail_STKGUARD    EQU     0
                FGX2_EXPORT _fwd_static_call_again
_fwd_static_call_again            ENT
_fwd_static_call_again_stkok
                LDA     #6
                RTL
_fwd_static_call_again_FRAMESIZE   EQU     0
_fwd_static_call_again_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                FGX2_FARCALL early
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                PHA
                FGX2_FARCALL _fwd_static_call_helper
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     3,S   ; fccstk d=0 b=3
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 11
