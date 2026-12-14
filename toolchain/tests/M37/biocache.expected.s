                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from biocache.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT kc_sleep
kc_sleep            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #kc_sleep_FRAMESIZE
                DO      kc_sleep_STKGUARD
                BCC     kc_sleep_stkovf
                CMP     _fcc_stkfloor
                BCS     kc_sleep_stkok
kc_sleep_stkovf       JMP     _fcc_stkoflow
                FIN
kc_sleep_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     _biocache_stub_slept
                INC
                STA     _biocache_stub_slept
                TAY
                TSC
                CLC
                ADC     #kc_sleep_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
kc_sleep_FRAMESIZE   EQU     0
kc_sleep_STKGUARD    EQU     0
                FGX2_EXPORT kc_wakeup
kc_wakeup            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #kc_wakeup_FRAMESIZE
                DO      kc_wakeup_STKGUARD
                BCC     kc_wakeup_stkovf
                CMP     _fcc_stkfloor
                BCS     kc_wakeup_stkok
kc_wakeup_stkovf       JMP     _fcc_stkoflow
                FIN
kc_wakeup_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                TAY
                TSC
                CLC
                ADC     #kc_wakeup_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
kc_wakeup_FRAMESIZE   EQU     0
kc_wakeup_STKGUARD    EQU     0
                FGX2_EXPORT kc_panic
kc_panic            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #kc_panic_FRAMESIZE
                DO      kc_panic_STKGUARD
                BCC     kc_panic_stkovf
                CMP     _fcc_stkfloor
                BCS     kc_panic_stkok
kc_panic_stkovf       JMP     _fcc_stkoflow
                FIN
kc_panic_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     _biocache_stub_panic
                INC
                STA     _biocache_stub_panic
                TAY
                TSC
                CLC
                ADC     #kc_panic_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
kc_panic_FRAMESIZE   EQU     0
kc_panic_STKGUARD    EQU     0
                FGX2_EXPORT kc_cachegrant
kc_cachegrant            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #kc_cachegrant_FRAMESIZE
                DO      kc_cachegrant_STKGUARD
                BCC     kc_cachegrant_stkovf
                CMP     _fcc_stkfloor
                BCS     kc_cachegrant_stkok
kc_cachegrant_stkovf       JMP     _fcc_stkoflow
                FIN
kc_cachegrant_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     _biocache_fake_allow
                LDX     #0
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _biocache_L1
                EOR     #$8000
_biocache_L1
                BMI     _biocache_L0
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #kc_cachegrant_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L0
                LDA     #0
                STA     _fcc_img0
_biocache_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #2
                BVC     _biocache_L5
                EOR     #$8000
_biocache_L5
                BMI     *+5
                BRL     _biocache_L4
                LDA     _fcc_img0
                TAX
                LDA:    _biocache_fake_held,X
                AND     #$00FF
                CMP     #0
                BNE     _biocache_L6
                LDA     #_biocache_fake_held
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #1
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     _biocache_fake_allow
                DEC
                STA     _biocache_fake_allow
                LDA     _biocache_fake_grants
                INC
                STA     _biocache_fake_grants
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #_biocache_fakebank
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                TAY
                TSC
                CLC
                ADC     #kc_cachegrant_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L6
_biocache_L3
                INC     _fcc_img0
                BRL     _biocache_L2
_biocache_L4
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #kc_cachegrant_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
kc_cachegrant_FRAMESIZE   EQU     2
kc_cachegrant_STKGUARD    EQU     0
                FGX2_EXPORT kc_cachefree
kc_cachefree            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #kc_cachefree_FRAMESIZE
                DO      kc_cachefree_STKGUARD
                BCC     kc_cachefree_stkovf
                CMP     _fcc_stkfloor
                BCS     kc_cachefree_stkok
kc_cachefree_stkovf       JMP     _fcc_stkoflow
                FIN
kc_cachefree_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
_biocache_L7
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #2
                BVC     _biocache_L10
                EOR     #$8000
_biocache_L10
                BMI     *+5
                BRL     _biocache_L9
                DO      8+kc_cachefree_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kc_cachefree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kc_cachefree_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+kc_cachefree_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kc_cachefree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kc_cachefree_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #_biocache_fakebank
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L11
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _biocache_L11
                LDA     _fcc_img0
                TAX
                LDA:    _biocache_fake_held,X
                AND     #$00FF
                CMP     #0
                BEQ     _biocache_L11
                LDA     #_biocache_fake_held
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     _biocache_fake_frees
                INC
                STA     _biocache_fake_frees
                TAY
                TSC
                CLC
                ADC     #kc_cachefree_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L11
_biocache_L8
                INC     _fcc_img0
                BRL     _biocache_L7
_biocache_L9
                LDA     _biocache_stub_panic
                INC
                STA     _biocache_stub_panic
                TAY
                TSC
                CLC
                ADC     #kc_cachefree_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
kc_cachefree_FRAMESIZE   EQU     2
kc_cachefree_STKGUARD    EQU     0
                FGX2_EXPORT bio_strategy
bio_strategy            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #bio_strategy_FRAMESIZE-4
                DO      bio_strategy_STKGUARD
                BCC     bio_strategy_stkovf
                CMP     _fcc_stkfloor
                BCS     bio_strategy_stkok
bio_strategy_stkovf       JMP     _fcc_stkoflow
                FIN
bio_strategy_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+bio_strategy_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bio_strategy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bio_strategy_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+bio_strategy_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bio_strategy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bio_strategy_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                LDY     #34
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #32
                LDA     [_fcc_img16],Y
                STA     1,S   ; fccstk d=0 b=1
                BMI     _biocache_L13
                LDA     1,S   ; fccstk d=0 b=1
                SEC
                SBC     #64
                BVC     _biocache_L14
                EOR     #$8000
_biocache_L14
                BMI     _biocache_L12
_biocache_L13
                LDA     [_fcc_img16]
                TAX
                ORA     #4
                STA     [_fcc_img16]
                LDA     #5
                SEP     #$20
                MX      %10
                LDY     #20
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL biodone
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #bio_strategy_FRAMESIZE-4
                TCS
                BRL     bio_strategy_bandx
_biocache_L12
                LDA     [_fcc_img16]
                AND     #1
                BEQ     _biocache_L15
                LDA     _biocache_fake_reads
                INC
                STA     _biocache_fake_reads
                LDY     #24
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                BRA     _biocache_L16
_biocache_L15
                LDA     _biocache_fake_writes
                INC
                STA     _biocache_fake_writes
                LDA     #_biocache_fake_disk
                PHA
                LDA     3,S   ; fccstk d=2 b=1
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDY     #24
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_biocache_L16
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL biodone
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #bio_strategy_FRAMESIZE-4
                TCS
bio_strategy_bandx
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bio_strategy_FRAMESIZE   EQU     6
bio_strategy_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_fake_nop
_biocache_fake_nop            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_fake_nop_FRAMESIZE
                DO      _biocache_fake_nop_STKGUARD
                BCC     _biocache_fake_nop_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_fake_nop_stkok
_biocache_fake_nop_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_fake_nop_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #_biocache_fake_nop_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_fake_nop_FRAMESIZE   EQU     0
_biocache_fake_nop_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_fake_strategy
_biocache_fake_strategy            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_fake_strategy_FRAMESIZE
                DO      _biocache_fake_strategy_STKGUARD
                BCC     _biocache_fake_strategy_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_fake_strategy_stkok
_biocache_fake_strategy_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_fake_strategy_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_biocache_fake_strategy_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_fake_strategy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_fake_strategy_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+_biocache_fake_strategy_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_fake_strategy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_fake_strategy_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bio_strategy
                PLY
                PLY
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #_biocache_fake_strategy_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_fake_strategy_FRAMESIZE   EQU     0
_biocache_fake_strategy_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_bufhashof
_biocache_bufhashof            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_bufhashof_FRAMESIZE
                DO      _biocache_bufhashof_STKGUARD
                BCC     _biocache_bufhashof_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_bufhashof_stkok
_biocache_bufhashof_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_bufhashof_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_biocache_bufhashof_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_bufhashof_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_bufhashof_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+_biocache_bufhashof_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_bufhashof_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_bufhashof_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                PHA
                DO      14+_biocache_bufhashof_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_biocache_bufhashof_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_biocache_bufhashof_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      12+_biocache_bufhashof_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_biocache_bufhashof_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_biocache_bufhashof_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #256
                TAX
                DEC
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #_biocache_bufhashof_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_bufhashof_FRAMESIZE   EQU     0
_biocache_bufhashof_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_bremhash
_biocache_bremhash            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_bremhash_FRAMESIZE
                DO      _biocache_bremhash_STKGUARD
                BCC     _biocache_bremhash_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_bremhash_stkok
_biocache_bremhash_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_bremhash_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_biocache_bremhash_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_bremhash_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_bremhash_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+_biocache_bremhash_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_bremhash_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_bremhash_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                LDY     #6
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr1+2
                PLA
                LDY     #2
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #4
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDY     #2
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
                LDY     #6
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #8
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                TAY
                TSC
                CLC
                ADC     #_biocache_bremhash_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_bremhash_FRAMESIZE   EQU     0
_biocache_bremhash_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_binshash
_biocache_binshash            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_binshash_FRAMESIZE
                DO      _biocache_binshash_STKGUARD
                BCC     _biocache_binshash_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_binshash_stkok
_biocache_binshash_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_binshash_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_biocache_binshash_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_binshash_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_binshash_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+_biocache_binshash_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_binshash_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_binshash_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                DO      10+_biocache_binshash_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_biocache_binshash_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_biocache_binshash_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img2
                DO      12+_biocache_binshash_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_biocache_binshash_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_biocache_binshash_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_img3
                LDY     #2
                LDA     [_fcc_img2],Y
                PHA
                INY
                INY
                LDA     [_fcc_img2],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
                LDY     #2
                STA     [_fcc_img0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #4
                STA     [_fcc_img0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img2
                LDY     #6
                STA     [_fcc_img0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img3
                LDY     #8
                STA     [_fcc_img0],Y
                REP     #$20
                MX      %00
                LDY     #2
                LDA     [_fcc_img2],Y
                PHA
                INY
                INY
                LDA     [_fcc_img2],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_img0
                LDY     #6
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                LDY     #8
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                LDY     #2
                STA     [_fcc_img2],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                LDY     #4
                STA     [_fcc_img2],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #_biocache_binshash_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_binshash_FRAMESIZE   EQU     0
_biocache_binshash_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_bremfree
_biocache_bremfree            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_bremfree_FRAMESIZE
                DO      _biocache_bremfree_STKGUARD
                BCC     _biocache_bremfree_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_bremfree_stkok
_biocache_bremfree_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_bremfree_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_biocache_bremfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_bremfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_bremfree_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+_biocache_bremfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_bremfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_bremfree_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                LDY     #14
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr1+2
                PLA
                LDY     #10
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #12
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDY     #10
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #14
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
                LDY     #14
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #16
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                TAY
                TSC
                CLC
                ADC     #_biocache_bremfree_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_bremfree_FRAMESIZE   EQU     0
_biocache_bremfree_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_binsheadfree
_biocache_binsheadfree            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_binsheadfree_FRAMESIZE
                DO      _biocache_binsheadfree_STKGUARD
                BCC     _biocache_binsheadfree_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_binsheadfree_stkok
_biocache_binsheadfree_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_binsheadfree_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+_biocache_binsheadfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_biocache_binsheadfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_biocache_binsheadfree_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img0
                DO      12+_biocache_binsheadfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_biocache_binsheadfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_biocache_binsheadfree_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_img1
                DO      6+_biocache_binsheadfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_binsheadfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_binsheadfree_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img2
                DO      8+_biocache_binsheadfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_binsheadfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_binsheadfree_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img3
                LDY     #10
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_img2
                LDY     #14
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img3
                LDY     #16
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDY     #10
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
                LDY     #10
                STA     [_fcc_img2],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #12
                STA     [_fcc_img2],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img2
                LDY     #10
                STA     [_fcc_img0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img3
                LDY     #12
                STA     [_fcc_img0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                LDY     #14
                STA     [_fcc_img2],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                LDY     #16
                STA     [_fcc_img2],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #_biocache_binsheadfree_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_binsheadfree_FRAMESIZE   EQU     0
_biocache_binsheadfree_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_binstailfree
_biocache_binstailfree            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_binstailfree_FRAMESIZE
                DO      _biocache_binstailfree_STKGUARD
                BCC     _biocache_binstailfree_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_binstailfree_stkok
_biocache_binstailfree_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_binstailfree_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+_biocache_binstailfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_biocache_binstailfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_biocache_binstailfree_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img0
                DO      12+_biocache_binstailfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_biocache_binstailfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_biocache_binstailfree_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_img1
                DO      6+_biocache_binstailfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_binstailfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_binstailfree_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img2
                DO      8+_biocache_binstailfree_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_binstailfree_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_binstailfree_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img3
                LDY     #14
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_img2
                LDY     #10
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img3
                LDY     #12
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDY     #14
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
                LDY     #14
                STA     [_fcc_img2],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #16
                STA     [_fcc_img2],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img2
                LDY     #14
                STA     [_fcc_img0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img3
                LDY     #16
                STA     [_fcc_img0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                LDY     #10
                STA     [_fcc_img2],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                LDY     #12
                STA     [_fcc_img2],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #_biocache_binstailfree_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_binstailfree_FRAMESIZE   EQU     0
_biocache_binstailfree_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_bufinsvn
_biocache_bufinsvn            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_bufinsvn_FRAMESIZE
                DO      _biocache_bufinsvn_STKGUARD
                BCC     _biocache_bufinsvn_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_bufinsvn_stkok
_biocache_bufinsvn_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_bufinsvn_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_biocache_bufinsvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_bufinsvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_bufinsvn_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+_biocache_bufinsvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_bufinsvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_bufinsvn_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                LDA     _fcc_img0
                DO      10+_biocache_bufinsvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_biocache_bufinsvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_biocache_bufinsvn_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_ptr
                DO      12+_biocache_bufinsvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_biocache_bufinsvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_biocache_bufinsvn_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                SEP     #$20
                MX      %10
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                PLA
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                LDY     #42
                STA     [_fcc_img0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #44
                STA     [_fcc_img0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                DO      12+_biocache_bufinsvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_biocache_bufinsvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_biocache_bufinsvn_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+_biocache_bufinsvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_biocache_bufinsvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_biocache_bufinsvn_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr1
                LDY     #46
                STA     [_fcc_img0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #48
                STA     [_fcc_img0],Y
                REP     #$20
                MX      %00
                LDY     #42
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L17
                LDY     #42
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_fpr1+2
                LDA     _fcc_img0
                CLC
                ADC     #42
                STA     _fcc_fpr1
                LDY     #46
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #48
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
_biocache_L17
                DO      12+_biocache_bufinsvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_biocache_bufinsvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_biocache_bufinsvn_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+_biocache_bufinsvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_biocache_bufinsvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_biocache_bufinsvn_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                TAY
                TSC
                CLC
                ADC     #_biocache_bufinsvn_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_bufinsvn_FRAMESIZE   EQU     0
_biocache_bufinsvn_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_bufremvn
_biocache_bufremvn            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_bufremvn_FRAMESIZE
                DO      _biocache_bufremvn_STKGUARD
                BCC     _biocache_bufremvn_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_bufremvn_stkok
_biocache_bufremvn_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_bufremvn_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_biocache_bufremvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_bufremvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_bufremvn_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+_biocache_bufremvn_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_bufremvn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_bufremvn_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                LDY     #46
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L18
                TAY
                TSC
                CLC
                ADC     #_biocache_bufremvn_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L18
                LDY     #42
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L19
                LDY     #46
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
                LDY     #46
                STA     [_fcc_img2],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #48
                STA     [_fcc_img2],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
_biocache_L19
                LDY     #46
                LDA     [_fcc_img0],Y
                PHA
                INY
                INY
                LDA     [_fcc_img0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_img2
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_img3
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #42
                STA     [_fcc_img0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #44
                STA     [_fcc_img0],Y
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #46
                STA     [_fcc_img0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #48
                STA     [_fcc_img0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #_biocache_bufremvn_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_bufremvn_FRAMESIZE   EQU     4
_biocache_bufremvn_STKGUARD    EQU     0
                FGX2_EXPORT bufinit
bufinit            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                TSC
                SEC
                SBC     #bufinit_FRAMESIZE-10
                DO      bufinit_STKGUARD
                BCC     bufinit_stkovf
                CMP     _fcc_stkfloor
                BCS     bufinit_stkok
bufinit_stkovf       JMP     _fcc_stkoflow
                FIN
bufinit_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img20
_biocache_L20
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #3
                BVC     _biocache_L23
                EOR     #$8000
_biocache_L23
                BPL     _biocache_L22
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bfreelist
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     _fcc_img18
                LDY     #10
                STA     [_fcc_img18],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img19
                LDY     #12
                STA     [_fcc_img18],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
                LDY     #14
                STA     [_fcc_img18],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #16
                STA     [_fcc_img18],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
_biocache_L21
                INC     _fcc_img20
                BRA     _biocache_L20
_biocache_L22
                LDA     #0
                STA     _fcc_img20
_biocache_L24
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #256
                BVC     _biocache_L27
                EOR     #$8000
_biocache_L27
                BPL     _biocache_L26
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bufhash
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     _fcc_img18
                LDY     #2
                STA     [_fcc_img18],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img19
                LDY     #4
                STA     [_fcc_img18],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
                LDY     #6
                STA     [_fcc_img18],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #8
                STA     [_fcc_img18],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
_biocache_L25
                INC     _fcc_img20
                BRA     _biocache_L24
_biocache_L26
                LDA     #0
                STA     _fcc_img20
_biocache_L28
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #48
                BVC     _biocache_L31
                EOR     #$8000
_biocache_L31
                BPL     _biocache_L30
                LDA     #_biocache_bufbankp
                PHA
                LDA     _fcc_img20
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
_biocache_L29
                INC     _fcc_img20
                BRA     _biocache_L28
_biocache_L30
                LDA     #0
                STA     nbufbank
                LDA     #0
                STA     _biocache_bufclock
                LDA     #0
                SEP     #$20
                MX      %10
                STA     _biocache_bufnogrow
                REP     #$20
                MX      %00
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+100
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #0
                STA     _fcc_img20
_biocache_L32
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #44
                BVC     _biocache_L35
                EOR     #$8000
_biocache_L35
                BMI     *+5
                BRL     _biocache_L34
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #buf
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     #2048
                STA     [_fcc_img16]
                LDA     #0
                LDY     #22
                STA     [_fcc_img16],Y
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #38
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #40
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                LDA     #0
                JSR     _fcc_long_from_int
                LDY     #28
                STA     [_fcc_img16],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #30
                STA     [_fcc_img16],Y
                TXA
                LDA     #0
                JSR     _fcc_long_from_int
                LDY     #32
                STA     [_fcc_img16],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #34
                STA     [_fcc_img16],Y
                TXA
                LDA     #1024
                LDY     #18
                STA     [_fcc_img16],Y
                LDA     #0
                SEP     #$20
                MX      %10
                LDY     #20
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     #0
                SEP     #$20
                MX      %10
                LDY     #21
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     #0
                LDY     #36
                STA     [_fcc_img16],Y
                LDA     _fcc_img16
                DO      8+bufinit_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bufinit_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bufinit_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+bufinit_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bufinit_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bufinit_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                LDA     _fcc_img20
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDY     #24
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #26
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                LDY     #2
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #4
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                LDY     #6
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #8
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #42
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #44
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #46
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #48
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_binstailfree
                PLY
                PLY
                PLY
                PLY
_biocache_L33
                INC     _fcc_img20
                BRL     _biocache_L32
_biocache_L34
                TAY
                TSC
                CLC
                ADC     #bufinit_FRAMESIZE-10
                TCS
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bufinit_FRAMESIZE   EQU     20
bufinit_STKGUARD    EQU     0
                FGX2_EXPORT incore
incore            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                TSC
                SEC
                SBC     #incore_FRAMESIZE-16
                DO      incore_STKGUARD
                BCC     incore_stkovf
                CMP     _fcc_stkfloor
                BCS     incore_stkok
incore_stkovf       JMP     _fcc_stkoflow
                FIN
incore_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+incore_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+incore_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+incore_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img20
                DO      8+incore_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+incore_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+incore_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img21
                DO      10+incore_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+incore_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+incore_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img22
                DO      12+incore_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+incore_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+incore_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_img23
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bufhash
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img23
                STA     _fcc_long_hi
                LDA     _fcc_img22
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img20
                FGX2_FARCALL _biocache_bufhashof
                PLY
                PLY
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDY     #2
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_biocache_L36
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                CMP     _fcc_img18
                BNE     _biocache_L39
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BNE     *+5
                BRL     _biocache_L38
_biocache_L39
                LDY     #30
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #28
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img23
                STA     _fcc_long_hi
                LDA     _fcc_img22
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _biocache_L40
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _biocache_L40
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img20
                BNE     _biocache_L40
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img21
                REP     #$20
                MX      %00
                BNE     _biocache_L40
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #2048
                CMP     #0
                BNE     _biocache_L40
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #incore_FRAMESIZE-16
                TCS
                BRA     incore_bandx
_biocache_L40
_biocache_L37
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                BRL     _biocache_L36
_biocache_L38
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #incore_FRAMESIZE-16
                TCS
incore_bandx
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
incore_FRAMESIZE   EQU     24
incore_STKGUARD    EQU     0
                FGX2_EXPORT bufout
bufout            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                TSC
                SEC
                SBC     #bufout_FRAMESIZE-6
                DO      bufout_STKGUARD
                BCC     bufout_stkovf
                CMP     _fcc_stkfloor
                BCS     bufout_stkok
bufout_stkovf       JMP     _fcc_stkoflow
                FIN
bufout_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+bufout_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bufout_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bufout_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+bufout_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bufout_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bufout_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                LDY     #42
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L41
                LDY     #46
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L41
                DO      14+bufout_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+bufout_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+bufout_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                FIN
                TAY
                TSC
                CLC
                ADC     #bufout_FRAMESIZE-6
                TCS
                BRL     bufout_bandx
_biocache_L41
                LDA     #0
                STA     _fcc_img18
_biocache_L42
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                DO      14+bufout_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+bufout_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+bufout_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _biocache_L45
                EOR     #$8000
_biocache_L45
                BPL     _biocache_L44
                DO      12+bufout_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+bufout_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+bufout_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      10+bufout_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+bufout_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+bufout_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img18
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L44
_biocache_L43
                INC     _fcc_img18
                BRA     _biocache_L42
_biocache_L44
                LDA     _fcc_img18
                TAY
                TSC
                CLC
                ADC     #bufout_FRAMESIZE-6
                TCS
bufout_bandx
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bufout_FRAMESIZE   EQU     8
bufout_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_bufgrow
_biocache_bufgrow            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                TSC
                SEC
                SBC     #_biocache_bufgrow_FRAMESIZE-16
                DO      _biocache_bufgrow_STKGUARD
                BCC     _biocache_bufgrow_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_bufgrow_stkok
_biocache_bufgrow_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_bufgrow_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img22
_biocache_L46
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img22
                SEC
                SBC     #48
                BVC     _biocache_L49
                EOR     #$8000
_biocache_L49
                BPL     _biocache_L48
                LDA     _fcc_img22
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    _biocache_bufbankp+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _biocache_bufbankp,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L50
                BRA     _biocache_L48
_biocache_L50
_biocache_L47
                INC     _fcc_img22
                BRA     _biocache_L46
_biocache_L48
                LDA     _fcc_img22
                TAX
                CMP     #48
                BNE     _biocache_L51
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #_biocache_bufgrow_FRAMESIZE-16
                TCS
                BRL     _biocache_bufgrow_bandx
_biocache_L51
                FGX2_FARCALL kc_cachegrant
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     _fcc_img19
                AND     #$00FF
                ORA     _fcc_img18
                BNE     _biocache_L52
                LDA     #1
                SEP     #$20
                MX      %10
                STA     _biocache_bufnogrow
                REP     #$20
                MX      %00
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #_biocache_bufgrow_FRAMESIZE-16
                TCS
                BRL     _biocache_bufgrow_bandx
_biocache_L52
                LDA     #_biocache_bufbankp
                PHA
                LDA     _fcc_img22
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img18
                SEP     #$20
                MX      %10
                LDA     _fcc_img19
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_img18
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                LDA     #_biocache_bufbankuse
                PHA
                LDA     _fcc_img22
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _biocache_bufclock
                INC
                STA     _biocache_bufclock
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     nbufbank
                INC
                STA     nbufbank
                LDA     _fcc_img19
                STA     _fcc_img21
                LDA     _fcc_img18
                STA     _fcc_img20
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #200
                CLC
                ADC     #1023
                PHA
                LDA     #1023
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                TAX
                SEC
                SBC     #1
                STA     _fcc_img23
_biocache_L53
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img23
                BPL     *+5
                BRL     _biocache_L55
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     _fcc_img23
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     #2048
                STA     [_fcc_img16]
                LDA     #0
                LDY     #22
                STA     [_fcc_img16],Y
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #38
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #40
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                LDA     #0
                JSR     _fcc_long_from_int
                LDY     #28
                STA     [_fcc_img16],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #30
                STA     [_fcc_img16],Y
                TXA
                LDA     #0
                JSR     _fcc_long_from_int
                LDY     #32
                STA     [_fcc_img16],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #34
                STA     [_fcc_img16],Y
                TXA
                LDA     #1024
                LDY     #18
                STA     [_fcc_img16],Y
                LDA     #0
                SEP     #$20
                MX      %10
                LDY     #20
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img22
                TAX
                INC
                SEP     #$20
                MX      %10
                LDY     #21
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     #0
                LDY     #36
                STA     [_fcc_img16],Y
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
                LDA     _fcc_img23
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDY     #24
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #26
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                LDY     #2
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #4
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                LDY     #6
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #8
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #42
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #44
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #46
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #48
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+100
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_binsheadfree
                PLY
                PLY
                PLY
                PLY
_biocache_L54
                DEC     _fcc_img23
                BRL     _biocache_L53
_biocache_L55
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #_biocache_bufgrow_FRAMESIZE-16
                TCS
_biocache_bufgrow_bandx
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_bufgrow_FRAMESIZE   EQU     32
_biocache_bufgrow_STKGUARD    EQU     0
                FGX2_EXPORT bufshrink
bufshrink            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img24
                PEI     _fcc_img25
                TSC
                SEC
                SBC     #bufshrink_FRAMESIZE-20
                DO      bufshrink_STKGUARD
                BCC     bufshrink_stkovf
                CMP     _fcc_stkfloor
                BCS     bufshrink_stkok
bufshrink_stkovf       JMP     _fcc_stkoflow
                FIN
bufshrink_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img20
_biocache_L56
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #48
                BVC     _biocache_L59
                EOR     #$8000
_biocache_L59
                BPL     _biocache_L58
                LDA     #bufshrink_sl_skip
                PHA
                LDA     _fcc_img20
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_biocache_L57
                INC     _fcc_img20
                BRA     _biocache_L56
_biocache_L58
                LDA     #0
                STA     _fcc_img23
_biocache_L60
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img23
                TAX
                SEC
                SBC     #48
                BVC     _biocache_L63
                EOR     #$8000
_biocache_L63
                BMI     *+5
                BRL     _biocache_L62
                LDA     #$FFFF
                STA     _fcc_img21
                LDA     #0
                STA     _fcc_img24
                LDA     #0
                STA     _fcc_img22
_biocache_L64
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img22
                TAX
                SEC
                SBC     #48
                BVC     _biocache_L67
                EOR     #$8000
_biocache_L67
                BPL     _biocache_L66
                LDA     _fcc_img22
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    _biocache_bufbankp+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _biocache_bufbankp,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L69
                LDA     _fcc_img22
                TAX
                LDA:    bufshrink_sl_skip,X
                AND     #$00FF
                CMP     #0
                BEQ     _biocache_L68
_biocache_L69
                BRA     _biocache_L65
_biocache_L68
                LDA     _biocache_bufclock
                PHA
                LDA     _fcc_img22
                ASL
                TAX
                LDA:    _biocache_bufbankuse,X
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_img25
                LDA     _fcc_img21
                CMP     #0
                BMI     _biocache_L71
                LDA     _fcc_img25
                TAX
                LDA     _fcc_img24
                STA     _fcc_tmp_b
                TXA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BCS     _biocache_L70
_biocache_L71
                LDA     _fcc_img22
                STA     _fcc_img21
                LDA     _fcc_img25
                STA     _fcc_img24
_biocache_L70
_biocache_L65
                INC     _fcc_img22
                BRL     _biocache_L64
_biocache_L66
                LDA     _fcc_img21
                BPL     _biocache_L72
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #bufshrink_FRAMESIZE-20
                TCS
                BRL     bufshrink_bandx
_biocache_L72
                LDA     #bufshrink_sl_skip
                PHA
                LDA     _fcc_img21
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #1
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     _fcc_img21
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    _biocache_bufbankp+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _biocache_bufbankp,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #0
                STA     _fcc_img20
                DO      6+bufshrink_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bufshrink_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bufshrink_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
_biocache_L73
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                SEC
                SBC     #4
                BVC     _biocache_L76
                EOR     #$8000
_biocache_L76
                BPL     _biocache_L75
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     #8
                TAX
                ORA     #8192
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                BNE     _biocache_L78
                LDA     _fcc_img0
                CMP     #0
                BNE     _biocache_L77
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #512
                CMP     #0
                BEQ     _biocache_L77
_biocache_L78
                BRA     _biocache_L75
_biocache_L77
_biocache_L74
                INC     _fcc_img20
                BRL     _biocache_L73
_biocache_L75
                LDA     _fcc_img0
                DO      6+bufshrink_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #8+bufshrink_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     6+bufshrink_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #4
                BVC     _biocache_L80
                EOR     #$8000
_biocache_L80
                BPL     _biocache_L79
                BRL     _biocache_L61
_biocache_L79
                LDA     #0
                STA     _fcc_img20
_biocache_L81
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #4
                BVC     _biocache_L84
                EOR     #$8000
_biocache_L84
                BPL     _biocache_L83
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #512
                CMP     #0
                BEQ     _biocache_L85
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremfree
                PLY
                PLY
                LDA     [_fcc_img16]
                TAX
                ORA     #8
                STA     [_fcc_img16]
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL bwrite
                PLY
                PLY
_biocache_L85
_biocache_L82
                INC     _fcc_img20
                BRA     _biocache_L81
_biocache_L83
                LDA     #0
                STA     _fcc_img20
_biocache_L86
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                SEC
                SBC     #4
                BVC     _biocache_L89
                EOR     #$8000
_biocache_L89
                BPL     _biocache_L88
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     #8
                ORA     #8192
                TAX
                ORA     #512
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                CMP     #0
                BEQ     _biocache_L90
                BRA     _biocache_L88
_biocache_L90
_biocache_L87
                INC     _fcc_img20
                BRA     _biocache_L86
_biocache_L88
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #4
                BVC     _biocache_L92
                EOR     #$8000
_biocache_L92
                BPL     _biocache_L91
                BRL     _biocache_L61
_biocache_L91
                LDA     #0
                STA     _fcc_img20
_biocache_L93
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #4
                BVC     _biocache_L96
                EOR     #$8000
_biocache_L96
                BPL     _biocache_L95
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremfree
                PLY
                PLY
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L97
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL brelvp
                PLY
                PLY
_biocache_L97
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremhash
                PLY
                PLY
_biocache_L94
                INC     _fcc_img20
                BRA     _biocache_L93
_biocache_L95
                LDA     _fcc_img21
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    _biocache_bufbankp+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _biocache_bufbankp,X
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_cachefree
                PLY
                PLY
                LDA     #_biocache_bufbankp
                PHA
                LDA     _fcc_img21
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                LDA     nbufbank
                DEC
                STA     nbufbank
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #bufshrink_FRAMESIZE-20
                TCS
                BRA     bufshrink_bandx
_biocache_L61
                INC     _fcc_img23
                BRL     _biocache_L60
_biocache_L62
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #bufshrink_FRAMESIZE-20
                TCS
bufshrink_bandx
                PLA
                STA     _fcc_img25
                PLA
                STA     _fcc_img24
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bufshrink_FRAMESIZE   EQU     40
bufshrink_STKGUARD    EQU     0
                FGX2_EXPORT bufroomy
bufroomy            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #bufroomy_FRAMESIZE
                DO      bufroomy_STKGUARD
                BCC     bufroomy_stkovf
                CMP     _fcc_stkfloor
                BCS     bufroomy_stkok
bufroomy_stkovf       JMP     _fcc_stkoflow
                FIN
bufroomy_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     nbufbank
                BNE     _biocache_L98
                LDA     _biocache_bufnogrow
                AND     #$00FF
                BEQ     _biocache_L98
                LDA     #0
                BRA     _biocache_L99
_biocache_L98
                LDA     #1
_biocache_L99
                TAY
                TSC
                CLC
                ADC     #bufroomy_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
bufroomy_FRAMESIZE   EQU     0
bufroomy_STKGUARD    EQU     0
                FGX2_EXPORT buftick
buftick            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #buftick_FRAMESIZE
                DO      buftick_STKGUARD
                BCC     buftick_stkovf
                CMP     _fcc_stkfloor
                BCS     buftick_stkok
buftick_stkovf       JMP     _fcc_stkoflow
                FIN
buftick_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                SEP     #$20
                MX      %10
                STA     _biocache_bufnogrow
                REP     #$20
                MX      %00
                DO      6+buftick_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+buftick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+buftick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                CMP     #0
                BEQ     _biocache_L100
                LDA     nbufbank
                BEQ     _biocache_L100
                LDA     #1
                PHA
                FGX2_FARCALL bufshrink
                PLY
_biocache_L100
                TAY
                TSC
                CLC
                ADC     #buftick_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
buftick_FRAMESIZE   EQU     0
buftick_STKGUARD    EQU     0
                FGX2_EXPORT bufreclaim
bufreclaim            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #bufreclaim_FRAMESIZE
                DO      bufreclaim_STKGUARD
                BCC     bufreclaim_stkovf
                CMP     _fcc_stkfloor
                BCS     bufreclaim_stkok
bufreclaim_stkovf       JMP     _fcc_stkoflow
                FIN
bufreclaim_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     nbufbank
                BNE     _biocache_L101
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #bufreclaim_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L101
                LDA     #0
                PHA
                FGX2_FARCALL bufshrink
                PLY
                TAY
                TSC
                CLC
                ADC     #bufreclaim_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
bufreclaim_FRAMESIZE   EQU     0
bufreclaim_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_getnewbuf
_biocache_getnewbuf            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                TSC
                SEC
                SBC     #_biocache_getnewbuf_FRAMESIZE-10
                DO      _biocache_getnewbuf_STKGUARD
                BCC     _biocache_getnewbuf_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_getnewbuf_stkok
_biocache_getnewbuf_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_getnewbuf_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
_biocache_getnewbuf_uL_again
_biocache_L102
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+100
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDY     #10
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     #0
                STA     _fcc_img20
_biocache_L105
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                CMP     _fcc_img18
                BNE     _biocache_L108
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BEQ     _biocache_L107
_biocache_L108
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #8
                BVC     _biocache_L109
                EOR     #$8000
_biocache_L109
                BPL     _biocache_L107
                LDA     [_fcc_img16]
                TAX
                AND     #2048
                CMP     #0
                BEQ     _biocache_L110
                BRA     _biocache_L107
_biocache_L110
_biocache_L106
                LDY     #10
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                INC     _fcc_img20
                BRA     _biocache_L105
_biocache_L107
                LDA     _fcc_img16
                CMP     _fcc_img18
                BNE     _biocache_L112
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BEQ     _biocache_L111
_biocache_L112
                LDA     [_fcc_img16]
                TAX
                AND     #2048
                BEQ     _biocache_L111
                BRL     _biocache_getnewbuf_uL_take
_biocache_L111
                LDA     _biocache_bufnogrow
                AND     #$00FF
                BNE     _biocache_L113
                FGX2_FARCALL _biocache_bufgrow
                CMP     #0
                BEQ     _biocache_L113
                BRA     _biocache_L103
_biocache_L113
                LDY     #10
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img18
                BNE     _biocache_L114
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BNE     _biocache_L114
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+50
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
_biocache_L114
                LDY     #10
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img18
                BNE     _biocache_L116
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BEQ     _biocache_L115
_biocache_L116
                BRA     _biocache_L104
_biocache_L115
                LDA     [_fcc_img18]
                TAX
                ORA     #64
                STA     [_fcc_img18]
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                FGX2_FARCALL kc_sleep
                PLY
                PLY
_biocache_L103
                BRL     _biocache_L102
_biocache_L104
                LDY     #10
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_biocache_getnewbuf_uL_take
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremfree
                PLY
                PLY
                LDA     [_fcc_img16]
                ORA     #8
                STA     [_fcc_img16]
                LDA     [_fcc_img16]
                TAX
                AND     #512
                CMP     #0
                BEQ     _biocache_L117
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL bwrite
                PLY
                PLY
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     _biocache_getnewbuf_uL_again
_biocache_L117
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L118
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL brelvp
                PLY
                PLY
_biocache_L118
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremhash
                PLY
                PLY
                LDA     _fcc_img16
                LDY     #2
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #4
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                LDY     #6
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #8
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     #8
                STA     [_fcc_img16]
                LDA     #0
                SEP     #$20
                MX      %10
                LDY     #20
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     #0
                LDY     #36
                STA     [_fcc_img16],Y
                LDY     #21
                LDA     [_fcc_img16],Y
                AND     #$00FF
                BEQ     _biocache_L119
                LDA     #_biocache_bufbankuse
                PHA
                LDY     #21
                LDA     [_fcc_img16],Y
                AND     #$00FF
                DEC
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _biocache_bufclock
                CLC
                ADC     #1
                STA     _biocache_bufclock
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_biocache_L119
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                TAY
                TSC
                CLC
                ADC     #_biocache_getnewbuf_FRAMESIZE-10
                TCS
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_getnewbuf_FRAMESIZE   EQU     20
_biocache_getnewbuf_STKGUARD    EQU     0
                FGX2_EXPORT getblk
getblk            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                TSC
                SEC
                SBC     #getblk_FRAMESIZE-16
                DO      getblk_STKGUARD
                BCC     getblk_stkovf
                CMP     _fcc_stkfloor
                BCS     getblk_stkok
getblk_stkovf       JMP     _fcc_stkoflow
                FIN
getblk_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+getblk_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+getblk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+getblk_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img18
                DO      8+getblk_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+getblk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+getblk_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img19
                DO      10+getblk_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+getblk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+getblk_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img22
                DO      12+getblk_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+getblk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+getblk_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_img23
                LDY     #22
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L120
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_biocache_S0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_panic
                PLY
                PLY
_biocache_L120
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bufhash
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img23
                STA     _fcc_long_hi
                LDA     _fcc_img22
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                FGX2_FARCALL _biocache_bufhashof
                PLY
                PLY
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
getblk_uL_loop
                LDY     #2
                LDA     [_fcc_img20],Y
                PHA
                INY
                INY
                LDA     [_fcc_img20],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_biocache_L121
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                CMP     _fcc_img20
                BNE     _biocache_L124
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_img21
                REP     #$20
                MX      %00
                BNE     *+5
                BRL     _biocache_L123
_biocache_L124
                LDY     #30
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #28
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img23
                STA     _fcc_long_hi
                LDA     _fcc_img22
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _biocache_L126
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _biocache_L126
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img18
                BNE     _biocache_L126
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BNE     _biocache_L126
                LDA     [_fcc_img16]
                TAX
                AND     #2048
                CMP     #0
                BEQ     _biocache_L125
_biocache_L126
                BRL     _biocache_L122
_biocache_L125
                LDA     [_fcc_img16]
                TAX
                AND     #8
                CMP     #0
                BEQ     _biocache_L127
                LDA     [_fcc_img16]
                TAX
                ORA     #64
                STA     [_fcc_img16]
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL kc_sleep
                PLY
                PLY
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     getblk_uL_loop
_biocache_L127
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremfree
                PLY
                PLY
                LDA     [_fcc_img16]
                TAX
                ORA     #8
                STA     [_fcc_img16]
                LDY     #21
                LDA     [_fcc_img16],Y
                AND     #$00FF
                BEQ     _biocache_L128
                LDA     #_biocache_bufbankuse
                PHA
                LDY     #21
                LDA     [_fcc_img16],Y
                AND     #$00FF
                DEC
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _biocache_bufclock
                CLC
                ADC     #1
                STA     _biocache_bufclock
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_biocache_L128
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                TAY
                TSC
                CLC
                ADC     #getblk_FRAMESIZE-16
                TCS
                BRL     getblk_bandx
_biocache_L122
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                BRL     _biocache_L121
_biocache_L123
                FGX2_FARCALL _biocache_getnewbuf
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                FGX2_FARCALL bgetvp
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_img23
                STA     _fcc_long_hi
                LDA     _fcc_img22
                LDY     #28
                STA     [_fcc_img16],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #30
                STA     [_fcc_img16],Y
                TXA
                LDA     _fcc_img23
                STA     _fcc_long_hi
                LDA     _fcc_img22
                LDY     #32
                STA     [_fcc_img16],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #34
                STA     [_fcc_img16],Y
                TXA
                LDA     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img20
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_binshash
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                TAY
                TSC
                CLC
                ADC     #getblk_FRAMESIZE-16
                TCS
getblk_bandx
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
getblk_FRAMESIZE   EQU     24
getblk_STKGUARD    EQU     0
                FGX2_EXPORT brelse
brelse            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                TSC
                SEC
                SBC     #brelse_FRAMESIZE-8
                DO      brelse_STKGUARD
                BCC     brelse_stkovf
                CMP     _fcc_stkfloor
                BCS     brelse_stkok
brelse_stkovf       JMP     _fcc_stkoflow
                FIN
brelse_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+brelse_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+brelse_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+brelse_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+brelse_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+brelse_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+brelse_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                LDA     [_fcc_img16]
                TAX
                AND     #64
                BEQ     _biocache_L129
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL kc_wakeup
                PLY
                PLY
_biocache_L129
                LDA     #2
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bfreelist
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                AND     #64
                BEQ     _biocache_L130
                LDA     #2
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bfreelist
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                PHA
                LDA     #64
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                STA     [_fcc_fpr0]
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+100
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_wakeup
                PLY
                PLY
_biocache_L130
                LDA     #1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bfreelist
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                AND     #64
                BEQ     _biocache_L131
                LDA     #1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bfreelist
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                PHA
                LDA     #64
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                STA     [_fcc_fpr0]
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+50
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_wakeup
                PLY
                PLY
_biocache_L131
                LDA     [_fcc_img16]
                AND     #4
                BEQ     _biocache_L132
                LDA     [_fcc_img16]
                ORA     #2048
                STA     [_fcc_img16]
_biocache_L132
                LDA     [_fcc_img16]
                TAX
                AND     #2048
                BEQ     _biocache_L133
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L134
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL brelvp
                PLY
                PLY
_biocache_L134
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremhash
                PLY
                PLY
                LDA     _fcc_img16
                LDY     #2
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #4
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                LDY     #6
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #8
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     [_fcc_img16]
                PHA
                LDA     #512
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                STA     [_fcc_img16]
_biocache_L133
                LDA     [_fcc_img16]
                AND     #2048
                BEQ     _biocache_L135
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+100
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                BRA     _biocache_L136
_biocache_L135
                LDA     [_fcc_img16]
                AND     #8192
                BEQ     _biocache_L137
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                BRA     _biocache_L138
_biocache_L137
                LDA     [_fcc_img16]
                AND     #128
                BEQ     _biocache_L139
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+100
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                BRA     _biocache_L140
_biocache_L139
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+50
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
_biocache_L140
_biocache_L138
_biocache_L136
                LDA     [_fcc_img16]
                PHA
                LDA     #2048
                TAX
                ORA     #128
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                BEQ     _biocache_L141
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_binsheadfree
                PLY
                PLY
                PLY
                PLY
                BRA     _biocache_L142
_biocache_L141
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_binstailfree
                PLY
                PLY
                PLY
                PLY
_biocache_L142
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     #64
                ORA     #8
                ORA     #256
                TAX
                ORA     #128
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                STA     [_fcc_fpr0]
                TAY
                TSC
                CLC
                ADC     #brelse_FRAMESIZE-8
                TCS
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
brelse_FRAMESIZE   EQU     12
brelse_STKGUARD    EQU     0
                FGX2_EXPORT biowait
biowait            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #biowait_FRAMESIZE-4
                DO      biowait_STKGUARD
                BCC     biowait_stkovf
                CMP     _fcc_stkfloor
                BCS     biowait_stkok
biowait_stkovf       JMP     _fcc_stkoflow
                FIN
biowait_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+biowait_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+biowait_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+biowait_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+biowait_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+biowait_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+biowait_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
_biocache_L143
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img16]
                TAX
                AND     #2
                CMP     #0
                BNE     _biocache_L144
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL kc_sleep
                PLY
                PLY
                BRA     _biocache_L143
_biocache_L144
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #4
                BNE     _biocache_L145
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #biowait_FRAMESIZE-4
                TCS
                BRA     biowait_bandx
_biocache_L145
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #20
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                BEQ     _biocache_L146
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #20
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                BRA     _biocache_L147
_biocache_L146
                LDA     #5
_biocache_L147
                TAY
                TSC
                CLC
                ADC     #biowait_FRAMESIZE-4
                TCS
biowait_bandx
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
biowait_FRAMESIZE   EQU     4
biowait_STKGUARD    EQU     0
                FGX2_EXPORT biodone
biodone            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                TSC
                SEC
                SBC     #biodone_FRAMESIZE-8
                DO      biodone_STKGUARD
                BCC     biodone_stkovf
                CMP     _fcc_stkfloor
                BCS     biodone_stkok
biodone_stkovf       JMP     _fcc_stkoflow
                FIN
biodone_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+biodone_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+biodone_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+biodone_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+biodone_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+biodone_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+biodone_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                LDA     [_fcc_img16]
                TAX
                AND     #2
                BEQ     _biocache_L148
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_biocache_S1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_panic
                PLY
                PLY
_biocache_L148
                LDA     [_fcc_img16]
                ORA     #2
                STA     [_fcc_img16]
                LDA     [_fcc_img16]
                AND     #1
                BEQ     *+5
                BRL     _biocache_L149
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     *+5
                BRL     _biocache_L149
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDY     #50
                LDA     [_fcc_img18],Y
                DEC
                LDY     #50
                STA     [_fcc_img18],Y
                LDA     [_fcc_img18]
                AND     #1024
                BEQ     _biocache_L150
                LDY     #50
                LDA     [_fcc_img18],Y
                LDX     #0
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _biocache_L151
                EOR     #$8000
_biocache_L151
                BMI     _biocache_L150
                LDY     #50
                LDA     [_fcc_img18],Y
                BPL     _biocache_L152
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_biocache_S2
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_panic
                PLY
                PLY
_biocache_L152
                LDA     [_fcc_img18]
                PHA
                LDA     #1024
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                STA     [_fcc_img18]
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                CLC
                ADC     #50
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_wakeup
                PLY
                PLY
_biocache_L150
_biocache_L149
                LDA     [_fcc_img16]
                TAX
                AND     #256
                BEQ     _biocache_L153
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL brelse
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #biodone_FRAMESIZE-8
                TCS
                BRA     biodone_bandx
_biocache_L153
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #64
                BEQ     _biocache_L154
                LDA     [_fcc_img16]
                PHA
                LDA     #64
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                STA     [_fcc_img16]
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL kc_wakeup
                PLY
                PLY
_biocache_L154
                TAY
                TSC
                CLC
                ADC     #biodone_FRAMESIZE-8
                TCS
biodone_bandx
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
biodone_FRAMESIZE   EQU     12
biodone_STKGUARD    EQU     0
                FGX2_EXPORT bread
bread            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #bread_FRAMESIZE-4
                DO      bread_STKGUARD
                BCC     bread_stkovf
                CMP     _fcc_stkfloor
                BCS     bread_stkok
bread_stkovf       JMP     _fcc_stkoflow
                FIN
bread_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      12+bread_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+bread_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+bread_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      10+bread_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+bread_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+bread_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      12+bread_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+bread_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+bread_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+bread_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+bread_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+bread_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                DO      16+bread_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+bread_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+bread_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                FIN
                STA     _fcc_fpr0+2
                DO      14+bread_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+bread_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+bread_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_img16
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     #2
                TAX
                ORA     #512
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                BEQ     _biocache_L155
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #bread_FRAMESIZE-4
                TCS
                BRA     bread_bandx
_biocache_L155
                LDA     [_fcc_img16]
                TAX
                ORA     #1
                STA     [_fcc_img16]
                LDA     #0
                LDY     #36
                STA     [_fcc_img16],Y
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #22
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #116
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     5,S
                STA     _fcc_fpr0
                LDA     7,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _biocache_L156-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_biocache_L156
                TAY
                TSC
                CLC
                ADC     #8
                TCS
                TYA
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL biowait
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #bread_FRAMESIZE-4
                TCS
bread_bandx
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bread_FRAMESIZE   EQU     8
bread_STKGUARD    EQU     1
                FGX2_EXPORT bwrite
bwrite            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #bwrite_FRAMESIZE-4
                DO      bwrite_STKGUARD
                BCC     bwrite_stkovf
                CMP     _fcc_stkfloor
                BCS     bwrite_stkok
bwrite_stkovf       JMP     _fcc_stkoflow
                FIN
bwrite_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+bwrite_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bwrite_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bwrite_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+bwrite_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bwrite_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bwrite_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                LDA     [_fcc_img16]
                AND     #256
                STA     3,S   ; fccstk d=0 b=3
                LDA     [_fcc_img16]
                AND     #512
                STA     5,S   ; fccstk d=0 b=5
                LDA     [_fcc_img16]
                PHA
                LDA     #1
                ORA     #2
                ORA     #4
                TAX
                ORA     #512
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                STA     [_fcc_img16]
                LDA     5,S   ; fccstk d=0 b=5
                BEQ     _biocache_L157
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL reassignbuf
                PLY
                PLY
                PLY
                PLY
_biocache_L157
                LDA     #0
                LDY     #36
                STA     [_fcc_img16],Y
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                CLC
                ADC     #50
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                INC
                STA     [_fcc_fpr0]
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #22
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #116
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     5,S
                STA     _fcc_fpr0
                LDA     7,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _biocache_L158-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_biocache_L158
                TAY
                TSC
                CLC
                ADC     #8
                TCS
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                BEQ     _biocache_L159
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #bwrite_FRAMESIZE-4
                TCS
                BRA     bwrite_bandx
_biocache_L159
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL biowait
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #bwrite_FRAMESIZE-4
                TCS
bwrite_bandx
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bwrite_FRAMESIZE   EQU     10
bwrite_STKGUARD    EQU     1
                FGX2_EXPORT bdwrite
bdwrite            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #bdwrite_FRAMESIZE-4
                DO      bdwrite_STKGUARD
                BCC     bdwrite_stkovf
                CMP     _fcc_stkfloor
                BCS     bdwrite_stkok
bdwrite_stkovf       JMP     _fcc_stkoflow
                FIN
bdwrite_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+bdwrite_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bdwrite_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bdwrite_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+bdwrite_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bdwrite_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bdwrite_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                LDA     [_fcc_img16]
                AND     #512
                BNE     _biocache_L160
                LDA     [_fcc_img16]
                TAX
                ORA     #512
                STA     [_fcc_img16]
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL reassignbuf
                PLY
                PLY
                PLY
                PLY
_biocache_L160
                LDA     [_fcc_img16]
                TAX
                ORA     #2
                STA     [_fcc_img16]
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL brelse
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #bdwrite_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bdwrite_FRAMESIZE   EQU     4
bdwrite_STKGUARD    EQU     0
                FGX2_EXPORT bawrite
bawrite            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #bawrite_FRAMESIZE
                DO      bawrite_STKGUARD
                BCC     bawrite_stkovf
                CMP     _fcc_stkfloor
                BCS     bawrite_stkok
bawrite_stkovf       JMP     _fcc_stkoflow
                FIN
bawrite_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+bawrite_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bawrite_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bawrite_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+bawrite_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bawrite_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bawrite_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                ORA     #256
                STA     [_fcc_fpr0]
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bwrite
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #bawrite_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
bawrite_FRAMESIZE   EQU     0
bawrite_STKGUARD    EQU     0
                FGX2_EXPORT bgetvp
bgetvp            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                TSC
                SEC
                SBC     #bgetvp_FRAMESIZE-8
                DO      bgetvp_STKGUARD
                BCC     bgetvp_stkovf
                CMP     _fcc_stkfloor
                BCS     bgetvp_stkok
bgetvp_stkovf       JMP     _fcc_stkoflow
                FIN
bgetvp_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+bgetvp_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bgetvp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bgetvp_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+bgetvp_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bgetvp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bgetvp_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                DO      10+bgetvp_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+bgetvp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+bgetvp_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img18
                DO      12+bgetvp_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+bgetvp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+bgetvp_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_img19
                LDY     #38
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L161
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_biocache_S3
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_panic
                PLY
                PLY
_biocache_L161
                LDA     _fcc_img16
                LDY     #38
                STA     [_fcc_img18],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                LDY     #40
                STA     [_fcc_img18],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDY     #52
                LDA     [_fcc_img16],Y
                TAX
                CMP     #3
                BEQ     _biocache_L163
                LDY     #52
                LDA     [_fcc_img16],Y
                TAX
                CMP     #4
                BNE     _biocache_L162
_biocache_L163
                LDY     #54
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
                LDY     #12
                LDA     [_fcc_fpr1],Y
                LDY     #22
                STA     [_fcc_img18],Y
                BRA     _biocache_L164
_biocache_L162
                LDA     #65535
                LDY     #22
                STA     [_fcc_img18],Y
_biocache_L164
                LDY     #4
                LDA     [_fcc_img16],Y
                INC
                LDY     #4
                STA     [_fcc_img16],Y
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                CLC
                ADC     #42
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                FGX2_FARCALL _biocache_bufinsvn
                PLY
                PLY
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #bgetvp_FRAMESIZE-8
                TCS
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bgetvp_FRAMESIZE   EQU     8
bgetvp_STKGUARD    EQU     0
                FGX2_EXPORT brelvp
brelvp            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                TSC
                SEC
                SBC     #brelvp_FRAMESIZE-8
                DO      brelvp_STKGUARD
                BCC     brelvp_stkovf
                CMP     _fcc_stkfloor
                BCS     brelvp_stkok
brelvp_stkovf       JMP     _fcc_stkoflow
                FIN
brelvp_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+brelvp_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+brelvp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+brelvp_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+brelvp_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+brelvp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+brelvp_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L165
                TAY
                TSC
                CLC
                ADC     #brelvp_FRAMESIZE-8
                TCS
                BRA     brelvp_bandx
_biocache_L165
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bufremvn
                PLY
                PLY
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #38
                STA     [_fcc_img16],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #40
                STA     [_fcc_img16],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDY     #4
                LDA     [_fcc_fpr0],Y
                BEQ     _biocache_L166
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDY     #4
                LDA     [_fcc_fpr0],Y
                SEC
                SBC     #1
                LDY     #4
                STA     [_fcc_fpr0],Y
_biocache_L166
                TAY
                TSC
                CLC
                ADC     #brelvp_FRAMESIZE-8
                TCS
brelvp_bandx
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
brelvp_FRAMESIZE   EQU     12
brelvp_STKGUARD    EQU     0
                FGX2_EXPORT reassignbuf
reassignbuf            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                TSC
                SEC
                SBC     #reassignbuf_FRAMESIZE-8
                DO      reassignbuf_STKGUARD
                BCC     reassignbuf_stkovf
                CMP     _fcc_stkfloor
                BCS     reassignbuf_stkok
reassignbuf_stkovf       JMP     _fcc_stkoflow
                FIN
reassignbuf_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+reassignbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+reassignbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+reassignbuf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img16
                DO      8+reassignbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+reassignbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+reassignbuf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img17
                DO      10+reassignbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+reassignbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+reassignbuf_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img18
                DO      12+reassignbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+reassignbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+reassignbuf_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_img19
                LDA     _fcc_img19
                AND     #$00FF
                ORA     _fcc_img18
                BNE     _biocache_L167
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_biocache_S4
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_panic
                PLY
                PLY
_biocache_L167
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bufremvn
                PLY
                PLY
                LDA     [_fcc_img16]
                TAX
                AND     #512
                BEQ     _biocache_L168
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                CLC
                ADC     #46
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bufinsvn
                PLY
                PLY
                PLY
                PLY
                BRA     _biocache_L169
_biocache_L168
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                CLC
                ADC     #42
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bufinsvn
                PLY
                PLY
                PLY
                PLY
_biocache_L169
                TAY
                TSC
                CLC
                ADC     #reassignbuf_FRAMESIZE-8
                TCS
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
reassignbuf_FRAMESIZE   EQU     8
reassignbuf_STKGUARD    EQU     0
                FGX2_EXPORT vflushbuf
vflushbuf            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                TSC
                SEC
                SBC     #vflushbuf_FRAMESIZE-14
                DO      vflushbuf_STKGUARD
                BCC     vflushbuf_stkovf
                CMP     _fcc_stkfloor
                BCS     vflushbuf_stkok
vflushbuf_stkovf       JMP     _fcc_stkoflow
                FIN
vflushbuf_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+vflushbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+vflushbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+vflushbuf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img18
                DO      8+vflushbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+vflushbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+vflushbuf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img19
                DO      10+vflushbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+vflushbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+vflushbuf_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img22
vflushbuf_uL_loop
                LDY     #46
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_biocache_L170
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                AND     #$00FF
                ORA     _fcc_img16
                BNE     *+5
                BRL     _biocache_L172
                LDY     #42
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                LDA     [_fcc_img16]
                TAX
                AND     #8
                CMP     #0
                BEQ     _biocache_L173
                BRA     _biocache_L171
_biocache_L173
                LDA     [_fcc_img16]
                TAX
                AND     #512
                BNE     _biocache_L174
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_biocache_S5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_panic
                PLY
                PLY
_biocache_L174
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremfree
                PLY
                PLY
                LDA     [_fcc_img16]
                ORA     #8
                STA     [_fcc_img16]
                LDA     _fcc_img22
                TAX
                AND     #2
                CMP     #0
                BNE     _biocache_L175
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL bawrite
                PLY
                PLY
                BRA     _biocache_L176
_biocache_L175
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL bwrite
                PLY
                PLY
                LDA     _fcc_img22
                TAX
                AND     #16384
                CMP     #0
                BEQ     _biocache_L177
                TAY
                TSC
                CLC
                ADC     #vflushbuf_FRAMESIZE-14
                TCS
                BRL     vflushbuf_bandx
_biocache_L177
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     vflushbuf_uL_loop
_biocache_L176
_biocache_L171
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                BRL     _biocache_L170
_biocache_L172
                LDA     _fcc_img22
                AND     #16384
                BEQ     *+5
                BRL     _biocache_L178
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDY     #52
                LDA     [_fcc_fpr0],Y
                CMP     #3
                BEQ     *+5
                BRL     _biocache_L178
                LDY     #54
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #12
                LDA     [_fcc_fpr0],Y
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                AND     #255
                CMP     #3
                BEQ     *+5
                BRL     _biocache_L178
                LDA     #1
                TAX
                ORA     #8
                STA     vflushbuf_sl_none+0
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     vflushbuf_sl_none+38
                TAY
                LDA     _fcc_ptr+2
                STA     vflushbuf_sl_none+40
                TYA
                LDA     #0
                STA     vflushbuf_sl_none+18
                LDA     #0
                STA     vflushbuf_sl_none+32
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     vflushbuf_sl_none+34
                TYA
                LDY     #54
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #12
                LDA     [_fcc_fpr0],Y
                STA     vflushbuf_sl_none+22
                LDY     #22
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #116
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vflushbuf_sl_none
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0
                LDA     7,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _biocache_L179-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_biocache_L179
                TAY
                TSC
                CLC
                ADC     #8
                TCS
                TYA
_biocache_L178
                LDA     _fcc_img22
                TAX
                AND     #2
                BEQ     _biocache_L181
                LDA     _fcc_img22
                TAX
                AND     #16384
                CMP     #0
                BEQ     _biocache_L180
_biocache_L181
                TAY
                TSC
                CLC
                ADC     #vflushbuf_FRAMESIZE-14
                TCS
                BRA     vflushbuf_bandx
_biocache_L180
_biocache_L182
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDY     #50
                LDA     [_fcc_img18],Y
                CMP     #0
                BEQ     _biocache_L183
                LDA     [_fcc_img18]
                TAX
                ORA     #1024
                STA     [_fcc_img18]
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                CLC
                ADC     #50
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_sleep
                PLY
                PLY
                BRA     _biocache_L182
_biocache_L183
                LDY     #46
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L184
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     vflushbuf_uL_loop
_biocache_L184
                TAY
                TSC
                CLC
                ADC     #vflushbuf_FRAMESIZE-14
                TCS
vflushbuf_bandx
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
vflushbuf_FRAMESIZE   EQU     22
vflushbuf_STKGUARD    EQU     1
                FGX2_EXPORT bflush
bflush            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                TSC
                SEC
                SBC     #bflush_FRAMESIZE-6
                DO      bflush_STKGUARD
                BCC     bflush_stkovf
                CMP     _fcc_stkfloor
                BCS     bflush_stkok
bflush_stkovf       JMP     _fcc_stkoflow
                FIN
bflush_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+bflush_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bflush_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bflush_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img18
bflush_uL_loop
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bfreelist
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
_biocache_L185
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #bfreelist+150
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCC     *+5
                BRL     _biocache_L187
                LDY     #10
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_biocache_L188
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr1+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr1
                LDA     _fcc_img16
                CMP     _fcc_fpr1
                BNE     _biocache_L191
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L190
_biocache_L191
                LDA     [_fcc_img16]
                TAX
                AND     #512
                CMP     #0
                BNE     _biocache_L192
                BRA     _biocache_L189
_biocache_L192
                LDA     _fcc_img18
                TAX
                CMP     #65535
                BEQ     _biocache_L193
                LDY     #22
                LDA     [_fcc_img16],Y
                TAX
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L193
                BRA     _biocache_L189
_biocache_L193
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremfree
                PLY
                PLY
                LDA     [_fcc_img16]
                TAX
                ORA     #8
                STA     [_fcc_img16]
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL bwrite
                PLY
                PLY
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     bflush_uL_loop
_biocache_L189
                LDY     #10
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                BRL     _biocache_L188
_biocache_L190
_biocache_L186
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_ptr+2
                LDA     5,S   ; fccstk d=0 b=5
                CLC
                ADC     #50
                STA     5,S   ; fccstk d=0 b=5
                BRL     _biocache_L185
_biocache_L187
                TAY
                TSC
                CLC
                ADC     #bflush_FRAMESIZE-6
                TCS
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bflush_FRAMESIZE   EQU     14
bflush_STKGUARD    EQU     0
                FGX2_EXPORT vinvalbuf
vinvalbuf            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                TSC
                SEC
                SBC     #vinvalbuf_FRAMESIZE-16
                DO      vinvalbuf_STKGUARD
                BCC     vinvalbuf_stkovf
                CMP     _fcc_stkfloor
                BCS     vinvalbuf_stkok
vinvalbuf_stkovf       JMP     _fcc_stkoflow
                FIN
vinvalbuf_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+vinvalbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+vinvalbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+vinvalbuf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img18
                DO      8+vinvalbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+vinvalbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+vinvalbuf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img19
                LDA     #0
                STA     13,S   ; fccstk d=0 b=13
_biocache_L194
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDY     #46
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L197
                BRA     _biocache_L198
_biocache_L197
                LDY     #42
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L199
                BRA     _biocache_L200
_biocache_L199
                BRL     _biocache_L196
_biocache_L200
_biocache_L198
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_biocache_L201
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                AND     #$00FF
                ORA     _fcc_img16
                BNE     *+5
                BRL     _biocache_L203
                LDY     #42
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img23
                LDA     _fcc_fpr0
                STA     _fcc_img22
                LDA     [_fcc_img16]
                TAX
                AND     #8
                CMP     #0
                BEQ     _biocache_L204
                LDA     [_fcc_img16]
                TAX
                ORA     #64
                STA     [_fcc_img16]
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL kc_sleep
                PLY
                PLY
                BRL     _biocache_L203
_biocache_L204
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_bremfree
                PLY
                PLY
                LDA     [_fcc_img16]
                TAX
                ORA     #8
                STA     [_fcc_img16]
                DO      10+vinvalbuf_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+vinvalbuf_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+vinvalbuf_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                CMP     #0
                BEQ     _biocache_L205
                LDA     [_fcc_img16]
                TAX
                AND     #512
                BEQ     _biocache_L205
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #1
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL bwrite
                PLY
                PLY
                BRA     _biocache_L203
_biocache_L205
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img18
                BNE     _biocache_L207
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BEQ     _biocache_L206
_biocache_L207
                LDY     #38
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL reassignbuf
                PLY
                PLY
                PLY
                PLY
                BRA     _biocache_L208
_biocache_L206
                LDA     [_fcc_img16]
                TAX
                ORA     #2048
                STA     [_fcc_img16]
_biocache_L208
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL brelse
                PLY
                PLY
_biocache_L202
                LDA     _fcc_img23
                STA     _fcc_fpr0+2
                LDA     _fcc_img22
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                BRL     _biocache_L201
_biocache_L203
_biocache_L195
                BRL     _biocache_L194
_biocache_L196
                LDY     #46
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L210
                LDY     #42
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L209
_biocache_L210
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_biocache_S6
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kc_panic
                PLY
                PLY
_biocache_L209
                LDA     13,S   ; fccstk d=0 b=13
                TAY
                TSC
                CLC
                ADC     #vinvalbuf_FRAMESIZE-16
                TCS
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
vinvalbuf_FRAMESIZE   EQU     30
vinvalbuf_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_flistlen
_biocache_flistlen            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_flistlen_FRAMESIZE
                DO      _biocache_flistlen_STKGUARD
                BCC     _biocache_flistlen_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_flistlen_stkok
_biocache_flistlen_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_flistlen_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                DO      6+_biocache_flistlen_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_flistlen_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_flistlen_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bfreelist
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img4
                LDA     _fcc_fpr0
                STA     _fcc_img3
                LDY     #10
                LDA     [_fcc_img3],Y
                PHA
                INY
                INY
                LDA     [_fcc_img3],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #14
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img3
                BNE     _biocache_L212
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img4
                REP     #$20
                MX      %00
                BEQ     _biocache_L211
_biocache_L212
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_flistlen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L211
                LDY     #10
                LDA     [_fcc_img3],Y
                PHA
                INY
                INY
                LDA     [_fcc_img3],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
_biocache_L213
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                CMP     _fcc_img3
                BNE     _biocache_L216
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                CMP     _fcc_img4
                REP     #$20
                MX      %00
                BNE     *+5
                BRL     _biocache_L215
_biocache_L216
                LDY     #10
                LDA     [_fcc_img1],Y
                PHA
                INY
                INY
                LDA     [_fcc_img1],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #14
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img1
                BNE     _biocache_L218
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img2
                REP     #$20
                MX      %00
                BEQ     _biocache_L217
_biocache_L218
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_flistlen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L217
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                PHA
                LDA     #44
                PHA
                LDA     #2
                ASL
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     #4
                STA     _fcc_tmp_b
                PLA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _biocache_L220
                EOR     #$8000
_biocache_L220
                BPL     _biocache_L219
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_flistlen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L219
_biocache_L214
                LDY     #10
                LDA     [_fcc_img1],Y
                PHA
                INY
                INY
                LDA     [_fcc_img1],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                BRL     _biocache_L213
_biocache_L215
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #_biocache_flistlen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_flistlen_FRAMESIZE   EQU     10
_biocache_flistlen_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_hashlen
_biocache_hashlen            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_hashlen_FRAMESIZE
                DO      _biocache_hashlen_STKGUARD
                BCC     _biocache_hashlen_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_hashlen_stkok
_biocache_hashlen_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_hashlen_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                DO      6+_biocache_hashlen_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_hashlen_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_hashlen_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bufhash
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img4
                LDA     _fcc_fpr0
                STA     _fcc_img3
                LDY     #2
                LDA     [_fcc_img3],Y
                PHA
                INY
                INY
                LDA     [_fcc_img3],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img3
                BNE     _biocache_L222
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img4
                REP     #$20
                MX      %00
                BEQ     _biocache_L221
_biocache_L222
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_hashlen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L221
                LDY     #2
                LDA     [_fcc_img3],Y
                PHA
                INY
                INY
                LDA     [_fcc_img3],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
_biocache_L223
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                CMP     _fcc_img3
                BNE     _biocache_L226
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                CMP     _fcc_img4
                REP     #$20
                MX      %00
                BNE     *+5
                BRL     _biocache_L225
_biocache_L226
                LDY     #2
                LDA     [_fcc_img1],Y
                PHA
                INY
                INY
                LDA     [_fcc_img1],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img1
                BNE     _biocache_L228
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img2
                REP     #$20
                MX      %00
                BEQ     _biocache_L227
_biocache_L228
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_hashlen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L227
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                PHA
                LDA     #44
                PHA
                LDA     #2
                ASL
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     #4
                STA     _fcc_tmp_b
                PLA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _biocache_L230
                EOR     #$8000
_biocache_L230
                BPL     _biocache_L229
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_hashlen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L229
_biocache_L224
                LDY     #2
                LDA     [_fcc_img1],Y
                PHA
                INY
                INY
                LDA     [_fcc_img1],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                BRL     _biocache_L223
_biocache_L225
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #_biocache_hashlen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_hashlen_FRAMESIZE   EQU     10
_biocache_hashlen_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_totalfree
_biocache_totalfree            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_totalfree_FRAMESIZE
                DO      _biocache_totalfree_STKGUARD
                BCC     _biocache_totalfree_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_totalfree_stkok
_biocache_totalfree_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_totalfree_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                PHA
                FGX2_FARCALL _biocache_flistlen
                PLY
                PHA
                LDA     #1
                PHA
                FGX2_FARCALL _biocache_flistlen
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL _biocache_flistlen
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #_biocache_totalfree_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_totalfree_FRAMESIZE   EQU     0
_biocache_totalfree_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_inbank
_biocache_inbank            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_inbank_FRAMESIZE
                DO      _biocache_inbank_STKGUARD
                BCC     _biocache_inbank_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_inbank_stkok
_biocache_inbank_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_inbank_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_biocache_inbank_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_inbank_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_inbank_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+_biocache_inbank_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_inbank_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_inbank_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                DO      10+_biocache_inbank_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_biocache_inbank_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_biocache_inbank_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #_biocache_fakebank
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCC     _biocache_L231
                LDA     _fcc_img0
                DO      10+_biocache_inbank_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_biocache_inbank_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_biocache_inbank_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #5120
                TAX
                DEC
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #_biocache_fakebank
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCS     _biocache_L231
                LDA     #1
                BRA     _biocache_L232
_biocache_L231
                LDA     #0
_biocache_L232
                TAY
                TSC
                CLC
                ADC     #_biocache_inbank_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_inbank_FRAMESIZE   EQU     4
_biocache_inbank_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_bankrefs
_biocache_bankrefs            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                TSC
                SEC
                SBC     #_biocache_bankrefs_FRAMESIZE-14
                DO      _biocache_bankrefs_STKGUARD
                BCC     _biocache_bankrefs_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_bankrefs_stkok
_biocache_bankrefs_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_bankrefs_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_biocache_bankrefs_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_bankrefs_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_bankrefs_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img22
                LDA     #0
                STA     _fcc_img21
                LDA     #0
                STA     _fcc_img20
_biocache_L233
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #3
                BVC     _biocache_L236
                EOR     #$8000
_biocache_L236
                BMI     *+5
                BRL     _biocache_L235
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bfreelist
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDY     #10
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_biocache_L237
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                CMP     _fcc_img18
                BNE     _biocache_L240
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BEQ     _biocache_L239
_biocache_L240
                LDA     _fcc_img22
                PHA
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_inbank
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L241
                INC     _fcc_img21
_biocache_L241
_biocache_L238
                LDY     #10
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                BRA     _biocache_L237
_biocache_L239
_biocache_L234
                INC     _fcc_img20
                BRL     _biocache_L233
_biocache_L235
                LDA     #0
                STA     _fcc_img20
_biocache_L242
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #256
                BVC     _biocache_L245
                EOR     #$8000
_biocache_L245
                BMI     *+5
                BRL     _biocache_L244
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bufhash
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDY     #2
                LDA     [_fcc_img18],Y
                PHA
                INY
                INY
                LDA     [_fcc_img18],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_biocache_L246
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                CMP     _fcc_img18
                BNE     _biocache_L249
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_img19
                REP     #$20
                MX      %00
                BEQ     _biocache_L248
_biocache_L249
                LDA     _fcc_img22
                PHA
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _biocache_inbank
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L250
                INC     _fcc_img21
_biocache_L250
_biocache_L247
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                BRA     _biocache_L246
_biocache_L248
_biocache_L243
                INC     _fcc_img20
                BRL     _biocache_L242
_biocache_L244
                LDA     _fcc_img21
                TAY
                TSC
                CLC
                ADC     #_biocache_bankrefs_FRAMESIZE-14
                TCS
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_bankrefs_FRAMESIZE   EQU     26
_biocache_bankrefs_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_blklen
_biocache_blklen            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_blklen_FRAMESIZE
                DO      _biocache_blklen_STKGUARD
                BCC     _biocache_blklen_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_blklen_stkok
_biocache_blklen_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_blklen_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                DO      6+_biocache_blklen_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_biocache_blklen_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_biocache_blklen_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_ptr
                DO      8+_biocache_blklen_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_biocache_blklen_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_biocache_blklen_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                SEP     #$20
                MX      %10
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                PLA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
_biocache_L251
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img2
                AND     #$00FF
                ORA     _fcc_img1
                BNE     *+5
                BRL     _biocache_L253
                LDY     #46
                LDA     [_fcc_img1],Y
                PHA
                INY
                INY
                LDA     [_fcc_img1],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L254
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_blklen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L254
                LDY     #46
                LDA     [_fcc_img1],Y
                PHA
                INY
                INY
                LDA     [_fcc_img1],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _fcc_img1
                BNE     _biocache_L256
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_img2
                REP     #$20
                MX      %00
                BEQ     _biocache_L255
_biocache_L256
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_blklen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L255
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                PHA
                LDA     #44
                PHA
                LDA     #2
                ASL
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     #4
                STA     _fcc_tmp_b
                PLA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _biocache_L258
                EOR     #$8000
_biocache_L258
                BPL     _biocache_L257
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_biocache_blklen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_L257
_biocache_L252
                LDY     #42
                LDA     [_fcc_img1],Y
                PHA
                INY
                INY
                LDA     [_fcc_img1],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                BRL     _biocache_L251
_biocache_L253
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #_biocache_blklen_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_blklen_FRAMESIZE   EQU     6
_biocache_blklen_STKGUARD    EQU     0
                FGX2_EXPORT _biocache_vnreset
_biocache_vnreset            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_biocache_vnreset_FRAMESIZE
                DO      _biocache_vnreset_STKGUARD
                BCC     _biocache_vnreset_stkovf
                CMP     _fcc_stkfloor
                BCS     _biocache_vnreset_stkok
_biocache_vnreset_stkovf       JMP     _fcc_stkoflow
                FIN
_biocache_vnreset_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
_biocache_L259
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #3
                BVC     _biocache_L262
                EOR     #$8000
_biocache_L262
                BMI     *+5
                BRL     _biocache_L261
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #1
                LDY     #52
                STA     [_fcc_fpr0],Y
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #fakeops
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                LDY     #22
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #24
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #0
                STA     [_fcc_fpr0]
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #0
                LDY     #4
                STA     [_fcc_fpr0],Y
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #0
                LDY     #50
                STA     [_fcc_fpr0],Y
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #42
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #44
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #46
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #48
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
_biocache_L260
                INC     _fcc_img0
                BRL     _biocache_L259
_biocache_L261
                TAY
                TSC
                CLC
                ADC     #_biocache_vnreset_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_biocache_vnreset_FRAMESIZE   EQU     2
_biocache_vnreset_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img16
_biocache_L263
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #3
                BVC     _biocache_L266
                EOR     #$8000
_biocache_L266
                BMI     *+5
                BRL     _biocache_L265
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #1
                LDY     #52
                STA     [_fcc_fpr0],Y
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #fakeops
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                LDY     #22
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #24
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #0
                LDY     #4
                STA     [_fcc_fpr0],Y
_biocache_L264
                INC     _fcc_img16
                BRL     _biocache_L263
_biocache_L265
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                FGX2_FARCALL _biocache_totalfree
                TAX
                CMP     #44
                BEQ     _biocache_L267
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L267
                LDA     #2
                PHA
                FGX2_FARCALL _biocache_flistlen
                PLY
                TAX
                CMP     #44
                BEQ     _biocache_L268
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L268
                LDA     #0
                STA     _fcc_img16
_biocache_L269
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #256
                BVC     _biocache_L272
                EOR     #$8000
_biocache_L272
                BPL     _biocache_L271
                LDA     _fcc_img16
                PHA
                FGX2_FARCALL _biocache_hashlen
                PLY
                CMP     #0
                BEQ     _biocache_L273
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L273
_biocache_L270
                INC     _fcc_img16
                BRA     _biocache_L269
_biocache_L271
                LDA     #0
                STA     _fcc_img16
_biocache_L274
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #44
                BVC     _biocache_L277
                EOR     #$8000
_biocache_L277
                BMI     *+5
                BRL     _biocache_L276
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #buf
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_img16
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #fixarena
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L279
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L278
_biocache_L279
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L278
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #buf
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                AND     #2048
                CMP     #0
                BNE     _biocache_L280
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L280
_biocache_L275
                INC     _fcc_img16
                BRL     _biocache_L274
_biocache_L276
                LDA     #100
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L281
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L281
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #8
                BNE     _biocache_L282
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L282
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #38
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L284
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L283
_biocache_L284
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L283
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #30
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #28
                LDA     [_fcc_fpr0],Y
                LDX     #100
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _biocache_L286
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _biocache_L285
_biocache_L286
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L285
                FGX2_FARCALL _biocache_totalfree
                PHA
                LDA     #44
                TAX
                DEC
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L287
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L287
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #4
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #1
                BEQ     _biocache_L288
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L288
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #2048
                CMP     #0
                BEQ     _biocache_L289
                LDA     #12
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L289
                LDA     #100
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L290
                LDA     #13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L290
                LDA     #101
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L291
                LDA     #14
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L291
                LDA     #100
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L292
                LDA     #15
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L292
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #8
                BEQ     _biocache_L293
                LDA     #16
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L293
                FGX2_FARCALL _biocache_totalfree
                TAX
                CMP     #44
                BEQ     _biocache_L294
                LDA     #17
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L294
                LDA     #100
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr1+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L296
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L295
_biocache_L296
                LDA     #18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L295
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #4
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #1
                BEQ     _biocache_L297
                LDA     #19
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L297
                LDA     #101
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr1+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L298
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _biocache_L298
                LDA     #20
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L298
                FGX2_FARCALL _biocache_totalfree
                PHA
                LDA     #44
                TAX
                DEC
                DEC
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L299
                LDA     #21
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L299
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #$FFFF
                STA     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_biocache_L300
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                LDA     #256
                ASL
                ASL
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _biocache_L303
                EOR     #$8000
_biocache_L303
                BPL     _biocache_L302
                LDA     _fcc_img16
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_bufhashof
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #7
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_bufhashof
                PLY
                PLY
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _biocache_L304
                LDA     _fcc_img16
                STA     _fcc_img17
                BRA     _biocache_L302
_biocache_L304
_biocache_L301
                INC     _fcc_img16
                BRL     _biocache_L300
_biocache_L302
                LDA     _fcc_img17
                CMP     #0
                BPL     _biocache_L305
                LDA     #38
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L305
                LDA     #7
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_img17
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr1+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L306
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _biocache_L306
                LDA     #22
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L306
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #38
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr1+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr1
                LDY     #38
                LDA     [_fcc_fpr1],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr1],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L307
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _biocache_L307
                LDA     #23
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L307
                LDA     #7
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L308
                LDA     #24
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L308
                LDA     _fcc_img17
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L309
                LDA     #25
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L309
                LDA     #7
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L310
                LDA     _fcc_img17
                TAX
                CMP     #7
                BEQ     _biocache_L310
                LDA     #39
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L310
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #55
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+328
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #2
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #4
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #1
                BEQ     _biocache_L311
                LDA     #26
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L311
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                ORA     #2048
                STA     [_fcc_fpr0]
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #55
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+328
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L312
                LDA     #27
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L312
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #38
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L313
                LDA     #28
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L313
                LDA     #2
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #4
                LDA     [_fcc_fpr0],Y
                BEQ     _biocache_L314
                LDA     #29
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L314
                LDA     #2
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bfreelist
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #10
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr1+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L316
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L315
_biocache_L316
                LDA     #30
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L315
                LDA     #0
                STA     _fcc_img16
_biocache_L317
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #44
                BVC     _biocache_L320
                EOR     #$8000
_biocache_L320
                BPL     _biocache_L319
                LDA     #200
                CLC
                ADC     _fcc_img16
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _biocache_L321
                LDA     #31
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L321
_biocache_L318
                INC     _fcc_img16
                BRA     _biocache_L317
_biocache_L319
                FGX2_FARCALL _biocache_totalfree
                CMP     #0
                BEQ     _biocache_L322
                LDA     #32
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L322
                LDA     _biocache_stub_slept
                CMP     #0
                BEQ     _biocache_L323
                LDA     #33
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L323
                LDA     #0
                STA     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_biocache_L324
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #256
                BVC     _biocache_L327
                EOR     #$8000
_biocache_L327
                BPL     _biocache_L326
                LDA     _fcc_img16
                PHA
                FGX2_FARCALL _biocache_hashlen
                PLY
                CMP     #$FFFF
                BNE     _biocache_L328
                LDA     #40
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L328
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                PHA
                FGX2_FARCALL _biocache_hashlen
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
_biocache_L325
                INC     _fcc_img16
                BRA     _biocache_L324
_biocache_L326
                LDA     _fcc_img17
                TAX
                CMP     #44
                BEQ     _biocache_L329
                LDA     #34
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L329
                LDA     #0
                STA     _fcc_img16
_biocache_L330
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #44
                BVC     _biocache_L333
                EOR     #$8000
_biocache_L333
                BPL     _biocache_L332
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #buf
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
_biocache_L331
                INC     _fcc_img16
                BRA     _biocache_L330
_biocache_L332
                FGX2_FARCALL _biocache_totalfree
                TAX
                CMP     #44
                BEQ     _biocache_L334
                LDA     #35
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L334
                LDA     _biocache_stub_slept
                BEQ     _biocache_L335
                LDA     #36
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L335
                LDA     _biocache_stub_panic
                CMP     #0
                BEQ     _biocache_L336
                LDA     #37
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L336
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                LDA     #0
                STA     _fcc_img16
_biocache_L337
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #64
                BVC     _biocache_L340
                EOR     #$8000
_biocache_L340
                BPL     _biocache_L339
                LDA     #_biocache_fake_disk
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img16
                CLC
                ADC     #1
                AND     #$00FF
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_biocache_L338
                INC     _fcc_img16
                BRA     _biocache_L337
_biocache_L339
                LDA     #0
                STA     _biocache_fake_reads
                LDA     #0
                STA     _biocache_fake_writes
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #5
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _biocache_L341
                LDA     #45
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L341
                LDA     _biocache_fake_reads
                TAX
                CMP     #1
                BEQ     _biocache_L342
                LDA     #46
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L342
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                LDA     #6
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L343
                LDA     #47
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L343
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #2
                BNE     _biocache_L344
                LDA     #48
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L344
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #5
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _biocache_L345
                LDA     #49
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L345
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr1+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L347
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L346
_biocache_L347
                LDA     #50
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L346
                LDA     _biocache_fake_reads
                TAX
                CMP     #1
                BEQ     _biocache_L348
                LDA     #51
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L348
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #6
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _biocache_L349
                LDA     #52
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L349
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #99
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bwrite
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L350
                LDA     #53
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L350
                LDA     _biocache_fake_writes
                TAX
                CMP     #1
                BEQ     _biocache_L351
                LDA     #54
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L351
                LDA     #6
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #99
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L352
                LDA     #55
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L352
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #8
                BEQ     _biocache_L353
                LDA     #56
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L353
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #7
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _biocache_L354
                LDA     #57
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L354
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #77
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                LDA     _biocache_fake_writes
                TAX
                CMP     #1
                BEQ     _biocache_L355
                LDA     #58
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L355
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #512
                BNE     _biocache_L356
                LDA     #59
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L356
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #7
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _biocache_L357
                LDA     #61
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L357
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr1+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L359
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L358
_biocache_L359
                LDA     #62
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L358
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                LDA     #77
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L360
                LDA     #63
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L360
                LDA     #7
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #8
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L361
                LDA     #64
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L361
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #0
                STA     _fcc_img16
_biocache_L362
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #44
                BVC     _biocache_L365
                EOR     #$8000
_biocache_L365
                BPL     _biocache_L364
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #8
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #20
                CLC
                ADC     _fcc_img16
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                CMP     #0
                BNE     _biocache_L366
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
_biocache_L366
_biocache_L363
                INC     _fcc_img16
                BRA     _biocache_L362
_biocache_L364
                LDA     _biocache_fake_writes
                TAX
                CMP     #2
                BEQ     _biocache_L367
                LDA     #65
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L367
                LDA     #7
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #77
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L368
                LDA     #66
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L368
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                LDA     #0
                STA     _biocache_fake_writes
                LDA     #_biocache_fake_disk
                PHA
                LDA     #9
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #9
                AND     #$00FF
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #9
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+328
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _biocache_L369
                LDA     #67
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L369
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #55
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                LDA     #9
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+328
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                ORA     #2048
                STA     [_fcc_fpr0]
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                AND     #512
                CMP     #0
                BEQ     _biocache_L370
                LDA     #68
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L370
                LDA     #0
                STA     _fcc_img16
_biocache_L371
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #44
                BVC     _biocache_L374
                EOR     #$8000
_biocache_L374
                BPL     _biocache_L373
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #8
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #30
                CLC
                ADC     _fcc_img16
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                CMP     #0
                BNE     _biocache_L375
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
_biocache_L375
_biocache_L372
                INC     _fcc_img16
                BRA     _biocache_L371
_biocache_L373
                LDA     _biocache_fake_writes
                BEQ     _biocache_L376
                LDA     #69
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L376
                LDA     #9
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #9
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L377
                LDA     #70
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L377
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                LDA     #11
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #4660
                LDY     #22
                STA     [_fcc_fpr0],Y
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                ORA     #2048
                STA     [_fcc_fpr0]
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #12
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr1+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L379
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L378
_biocache_L379
                LDA     #73
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L378
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDY     #22
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #65535
                BEQ     _biocache_L380
                LDA     #74
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L380
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                FGX2_FARCALL _biocache_vnreset
                LDA     #0
                STA     _biocache_fake_reads
                LDA     #0
                STA     _biocache_fake_writes
                LDA     #1
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L381
                LDA     #75
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L381
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L382
                LDA     #76
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L382
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #42
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr1+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L384
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L383
_biocache_L384
                LDA     #77
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L383
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #46
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L386
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L385
_biocache_L386
                LDA     #78
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L385
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L387
                LDA     #79
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L387
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #38
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L389
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L388
_biocache_L389
                LDA     #80
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L388
                LDA     #2
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L390
                LDA     #81
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L390
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+206
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L391
                LDA     #82
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L391
                LDA     #1
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #90
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L392
                LDA     #83
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L392
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L393
                LDA     #84
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L393
                LDA     _biocache_fake_writes
                CMP     #0
                BEQ     _biocache_L394
                LDA     #85
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L394
                LDA     #1
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L395
                LDA     #86
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L395
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L396
                LDA     #87
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L396
                LDA     #1
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bwrite
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L397
                LDA     #88
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L397
                LDA     _biocache_fake_writes
                TAX
                CMP     #1
                BEQ     _biocache_L398
                LDA     #89
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L398
                LDA     #1
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #90
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L399
                LDA     #90
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L399
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L400
                LDA     #91
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L400
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L401
                LDA     #92
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L401
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #50
                LDA     [_fcc_fpr0],Y
                CMP     #0
                BEQ     _biocache_L402
                LDA     #93
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L402
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                FGX2_FARCALL _biocache_vnreset
                LDA     #3
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #4
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #5
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #3
                BEQ     _biocache_L403
                LDA     #94
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L403
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #42
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr1+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L405
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L404
_biocache_L405
                LDA     #95
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L404
                LDA     #4
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                ORA     #2048
                STA     [_fcc_fpr0]
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #2
                BEQ     _biocache_L406
                LDA     #96
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L406
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #42
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr1+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L408
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L407
_biocache_L408
                LDA     #97
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L407
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDY     #38
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L409
                LDA     #98
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L409
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDY     #46
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _biocache_L410
                LDA     #99
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L410
                LDA     #3
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L411
                LDA     #100
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L411
                LDA     #5
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L412
                LDA     #101
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L412
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                FGX2_FARCALL _biocache_vnreset
                LDA     #0
                STA     _biocache_fake_writes
                LDA     #6
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #17
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                LDA     #7
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #34
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                LDA     #8
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #51
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #2
                BEQ     _biocache_L413
                LDA     #102
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L413
                LDA     #2
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL vflushbuf
                PLY
                PLY
                PLY
                LDA     _biocache_fake_writes
                TAX
                CMP     #2
                BEQ     _biocache_L414
                LDA     #103
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L414
                LDA     #6
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #17
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L415
                LDA     #104
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L415
                LDA     #7
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #34
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L416
                LDA     #105
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L416
                LDA     #8
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #51
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _biocache_L417
                LDA     #106
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L417
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L418
                LDA     #107
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L418
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #2
                BEQ     _biocache_L419
                LDA     #108
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L419
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+210
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L420
                LDA     #109
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L420
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #50
                LDA     [_fcc_fpr0],Y
                CMP     #0
                BEQ     _biocache_L421
                LDA     #110
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L421
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                FGX2_FARCALL _biocache_vnreset
                LDA     #0
                STA     _biocache_fake_writes
                LDA     #9
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #68
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                LDA     #10
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #1
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL vinvalbuf
                PLY
                PLY
                PLY
                STA     _fcc_img17
                TAX
                CMP     #1
                BEQ     _biocache_L422
                LDA     #111
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L422
                LDA     _biocache_fake_writes
                TAX
                CMP     #1
                BEQ     _biocache_L423
                LDA     #112
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L423
                LDA     #9
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #68
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L424
                LDA     #113
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L424
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L425
                LDA     #114
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L425
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L426
                LDA     #115
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L426
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #vn
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #4
                LDA     [_fcc_fpr0],Y
                BEQ     _biocache_L427
                LDA     #116
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L427
                FGX2_FARCALL _biocache_totalfree
                TAX
                CMP     #44
                BEQ     _biocache_L428
                LDA     #117
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L428
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                FGX2_FARCALL _biocache_vnreset
                LDA     #_biocache_fake_disk
                PHA
                LDA     #11
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #119
                AND     #$00FF
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     #0
                STA     _biocache_fake_reads
                LDA     #0
                STA     _biocache_fake_writes
                LDA     #11
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #136
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                LDA     #0
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL vinvalbuf
                PLY
                PLY
                PLY
                STA     _fcc_img17
                CMP     #0
                BEQ     _biocache_L429
                LDA     #118
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L429
                LDA     _biocache_fake_writes
                BEQ     _biocache_L430
                LDA     #119
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L430
                LDA     #11
                TAX
                LDA:    _biocache_fake_disk,X
                AND     #$00FF
                PHA
                LDA     #119
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L431
                LDA     #120
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L431
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+42
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L432
                LDA     #121
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L432
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L433
                LDA     #122
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L433
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #8
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #11
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bread
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _biocache_L434
                LDA     #123
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L434
                LDA     _biocache_fake_reads
                TAX
                CMP     #1
                BEQ     _biocache_L435
                LDA     #124
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L435
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                LDA     #119
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L436
                LDA     #125
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L436
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #fixarena
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bufinit
                PLY
                PLY
                FGX2_FARCALL _biocache_vnreset
                LDA     #0
                STA     _biocache_fake_reads
                LDA     #0
                STA     _biocache_fake_writes
                LDA     #0
                STA     _biocache_fake_grants
                LDA     #0
                STA     _biocache_fake_frees
                LDA     #2
                STA     _biocache_fake_allow
                LDA     #0
                STA     _fcc_img16
_biocache_L437
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #44
                BVC     _biocache_L440
                EOR     #$8000
_biocache_L440
                BPL     _biocache_L439
                LDA     _fcc_img16
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
_biocache_L438
                INC     _fcc_img16
                BRA     _biocache_L437
_biocache_L439
                LDA     nbufbank
                BNE     _biocache_L442
                LDA     _biocache_fake_grants
                CMP     #0
                BEQ     _biocache_L441
_biocache_L442
                LDA     #130
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L441
                LDA     #44
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     nbufbank
                TAX
                CMP     #1
                BNE     _biocache_L444
                LDA     _biocache_fake_grants
                TAX
                CMP     #1
                BEQ     _biocache_L443
_biocache_L444
                LDA     #131
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L443
                LDA     #0
                PHA
                LDA     5,S   ; fccstk d=2 b=3
                STA     _fcc_fpr0+2
                LDA     3,S   ; fccstk d=2 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_inbank
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L445
                LDA     #132
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L445
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #200
                TAX
                CLC
                ADC     #1023
                PHA
                LDA     #1023
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #_biocache_fakebank
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _biocache_L447
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _biocache_L446
_biocache_L447
                LDA     #133
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L446
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #0
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L448
                LDA     #134
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L448
                LDA     #1
                STA     _fcc_img16
_biocache_L449
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #4
                BVC     _biocache_L452
                EOR     #$8000
_biocache_L452
                BPL     _biocache_L451
                LDA     #44
                CLC
                ADC     _fcc_img16
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
_biocache_L450
                INC     _fcc_img16
                BRA     _biocache_L449
_biocache_L451
                LDA     nbufbank
                TAX
                CMP     #1
                BEQ     _biocache_L453
                LDA     #135
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L453
                LDA     #44
                TAX
                CLC
                ADC     #4
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     nbufbank
                TAX
                CMP     #2
                BNE     _biocache_L455
                LDA     #1
                PHA
                LDA     5,S   ; fccstk d=2 b=3
                STA     _fcc_fpr0+2
                LDA     3,S   ; fccstk d=2 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_inbank
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L454
_biocache_L455
                LDA     #136
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L454
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #1
                STA     _fcc_img16
_biocache_L456
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #4
                BVC     _biocache_L459
                EOR     #$8000
_biocache_L459
                BPL     _biocache_L458
                LDA     #44
                TAX
                CLC
                ADC     #4
                CLC
                ADC     _fcc_img16
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
_biocache_L457
                INC     _fcc_img16
                BRA     _biocache_L456
_biocache_L458
                LDA     #900
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     nbufbank
                TAX
                CMP     #2
                BNE     _biocache_L461
                LDA     _biocache_fake_grants
                TAX
                CMP     #2
                BEQ     _biocache_L460
_biocache_L461
                LDA     #137
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L460
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #1
                STA     _biocache_fake_allow
                LDA     #901
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _biocache_fake_grants
                TAX
                CMP     #2
                BEQ     _biocache_L462
                LDA     #138
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L462
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #0
                STA     _biocache_fake_allow
                LDA     #44
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                PHA
                LDA     5,S   ; fccstk d=2 b=3
                STA     _fcc_fpr0+2
                LDA     3,S   ; fccstk d=2 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_inbank
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L463
                LDA     #139
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L463
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDY     #24
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #90
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bdwrite
                PLY
                PLY
                LDA     #44
                TAX
                CLC
                ADC     #4
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     #1
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_fpr0+2
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_inbank
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L464
                LDA     #140
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L464
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #44
                TAX
                CLC
                ADC     #4
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     _biocache_fake_writes
                STA     _fcc_img17
                FGX2_FARCALL bufreclaim
                CMP     #0
                BEQ     _biocache_L465
                LDA     #160
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L465
                LDA     _biocache_fake_writes
                TAX
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BNE     _biocache_L467
                LDA     nbufbank
                TAX
                CMP     #2
                BEQ     _biocache_L466
_biocache_L467
                LDA     #161
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L466
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     _biocache_fake_writes
                STA     _fcc_img17
                LDA     #1
                PHA
                FGX2_FARCALL bufshrink
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L468
                LDA     #141
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L468
                LDA     _biocache_fake_writes
                TAX
                LDA     _fcc_img17
                TAY
                TYA
                INC
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _biocache_L469
                LDA     #142
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L469
                LDA     _biocache_fake_frees
                TAX
                CMP     #1
                BNE     _biocache_L471
                LDA     #0
                TAX
                LDA:    _biocache_fake_held,X
                AND     #$00FF
                BEQ     _biocache_L470
_biocache_L471
                LDA     #143
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L470
                LDA     nbufbank
                TAX
                CMP     #1
                BEQ     _biocache_L472
                LDA     #144
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L472
                LDA     #0
                PHA
                FGX2_FARCALL _biocache_bankrefs
                PLY
                CMP     #0
                BEQ     _biocache_L473
                LDA     #145
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L473
                LDA     #1
                PHA
                FGX2_FARCALL _biocache_flistlen
                PLY
                CMP     #$FFFF
                BEQ     _biocache_L475
                LDA     #2
                PHA
                FGX2_FARCALL _biocache_flistlen
                PLY
                CMP     #$FFFF
                BNE     _biocache_L474
_biocache_L475
                LDA     #146
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L474
                LDA     #44
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL incore
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L476
                LDA     #147
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L476
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+46
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_blklen
                PLY
                PLY
                CMP     #0
                BEQ     _biocache_L477
                LDA     #148
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L477
                LDA     #44
                TAX
                CLC
                ADC     #4
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     #1
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_fpr0+2
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _biocache_inbank
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _biocache_L478
                LDA     #149
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L478
                LDA     #1
                PHA
                FGX2_FARCALL bufshrink
                PLY
                CMP     #0
                BEQ     _biocache_L479
                LDA     #150
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L479
                LDA     nbufbank
                TAX
                CMP     #1
                BNE     _biocache_L481
                LDA     _biocache_fake_frees
                TAX
                CMP     #1
                BEQ     _biocache_L480
_biocache_L481
                LDA     #151
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L480
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #1
                PHA
                FGX2_FARCALL bufshrink
                PLY
                TAX
                CMP     #1
                BEQ     _biocache_L482
                LDA     #152
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L482
                LDA     nbufbank
                BNE     _biocache_L484
                LDA     _biocache_fake_frees
                TAX
                CMP     #2
                BEQ     _biocache_L483
_biocache_L484
                LDA     #153
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L483
                LDA     #1
                PHA
                FGX2_FARCALL _biocache_bankrefs
                PLY
                CMP     #0
                BEQ     _biocache_L485
                LDA     #154
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L485
                FGX2_FARCALL _biocache_totalfree
                TAX
                CMP     #44
                BEQ     _biocache_L486
                LDA     #155
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L486
                LDA     #1
                PHA
                FGX2_FARCALL bufshrink
                PLY
                CMP     #0
                BEQ     _biocache_L487
                LDA     #156
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L487
                LDA     #1
                STA     _biocache_fake_allow
                LDA     #0
                STA     _fcc_img16
_biocache_L488
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                LDA     #44
                TAY
                TYA
                INC
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _biocache_L491
                EOR     #$8000
_biocache_L491
                BPL     _biocache_L490
                LDA     #2000
                CLC
                ADC     _fcc_img16
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
_biocache_L489
                INC     _fcc_img16
                BRA     _biocache_L488
_biocache_L490
                LDA     nbufbank
                CMP     #0
                BEQ     _biocache_L492
                LDA     #157
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_biocache_L492
                LDA     #0
                PHA
                FGX2_FARCALL buftick
                PLY
                LDA     #3000
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #vn+164
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getblk
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     nbufbank
                TAX
                CMP     #1
                BEQ     _biocache_L493
                LDA     #158
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRA     main_bandx
_biocache_L493
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL brelse
                PLY
                PLY
                LDA     #1
                PHA
                FGX2_FARCALL buftick
                PLY
                LDA     nbufbank
                BEQ     _biocache_L494
                LDA     #159
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRA     main_bandx
_biocache_L494
                LDA     _biocache_stub_slept
                BEQ     _biocache_L495
                LDA     #71
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRA     main_bandx
_biocache_L495
                LDA     _biocache_stub_panic
                BEQ     _biocache_L496
                LDA     #72
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRA     main_bandx
_biocache_L496
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
main_bandx
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     20
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 298
