;==============================================================================
; kcdp.s - the kernel-C register file, copied to and from the running task's
; slot on a context switch.  Far-bank code, for the core bank's room; the
; core's _KcDp_Save and _KcDp_Rest (sched.s) are far calls to the two entries
; here.
;
; FGX-Provenance: none.  Original FGX code.
;
; The band is KC_DP_LO/KC_DP_BYTES from the GENERATED slot map (fcc_dp.s).
; Never a literal: that would be a second copy of the map, and when the copies
; disagree the symptom is C state corrupted across a sleep, appearing in the
; task that was suspended rather than the one that overwrote it.
;
; THESE ARE ROUTINES RATHER THAN LOOPS INLINE IN swtch so that something can
; call them: _KcProbe (main.s) drives them at boot through the same slot
; arithmetic the switch uses, with two slots and an offset-derived pattern, and
; proves they round-trip.  Inline, a wrong stride or bound would stay green
; through every test and surface as corrupted C state in a task that did
; nothing wrong.
;
; In:  MX %00.  D = a kernel direct page (_kHeapCur is used as the cursor).
;      DBR is not relied on: the core's statics are read by patched LDAL.
; Out: A, X, Y clobbered.  Carry undefined.
;==============================================================================

;------------------------------------------------------------------------------
; _KcDp_Slot - _kHeapCur = the save table, Y = the running task's slot base,
; C=1.  C=0 if there is none.
;
; pid 0 is the boot/idle context.  It has no slot and never needs one: the save
; path is not reached for pid 0, and every task pick_next chooses has pid >= 1.
; The guard is for the boot self-test, which drives these before any task
; exists.
;
; _kCurPid, not _curTask: this runs on BOTH sides of the switch's change of
; direct page (save on the outgoing page, restore before the incoming one is
; installed), so it asks who is RUNNING rather than which page it stands on.
;------------------------------------------------------------------------------
_KcDp_Slot      MX      %00
                ; Refuse if the table was never allocated.  Only the BANK byte
                ; is tested: a Kmalloc'd pointer never lands in bank 0.
                SEP     #$20
                MX      %10
_cfp1114        LDAL    _kcDpSaveBase+2
                STA     _kHeapCur+2
                REP     #$20
                MX      %00
                AND     #$00FF
                BEQ     @kdsl_none          ; never allocated -- _AllocKcDpSave
_cfp1115        LDAL    _kcDpSaveBase
                STA     _kHeapCur
_cfp1116        LDAL    _kCurPid
                AND     #$00FF
                BEQ     @kdsl_none
                DEC
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL                             ; *128 = KC_DP_STRIDE
                ; Bound the result against the table.  The boot check catches a
                ; DROPPED shift (slots collide and the patterns fail), but an
                ; ADDED one round-trips two test slots while sending pid 7 and
                ; up past the end of the table.  This turns that into a task
                ; with no slot, which the dispatcher's stamp check reports.
                CMP     #CFG_KERNEL_NPROC*KC_DP_STRIDE
                BCS     @kdsl_none
                TAY
                SEC
                RTS
@kdsl_none      CLC
                RTS

_KcDp_SaveFar   MX      %00
                JSR     _KcDp_Slot
                BCC     @kds_out
                LDX     #0
@kds_lp         LDAL    $000000+FGX_DP_KERNELC+KC_DP_LO,X
                STA     [_kHeapCur],Y
                INX
                INX
                INY
                INY
                CPX     #KC_DP_BYTES
                BCC     @kds_lp
@kds_out        RTL

_KcDp_RestFar   MX      %00
                JSR     _KcDp_Slot
                BCC     @kdr_out
                LDX     #0
@kdr_lp         LDA     [_kHeapCur],Y
                STAL    $000000+FGX_DP_KERNELC+KC_DP_LO,X
                INX
                INX
                INY
                INY
                CPX     #KC_DP_BYTES
                BCC     @kdr_lp
@kdr_out        JSR     _Ex_SwIn                ; the exec area follows the
                RTL                             ;   task in too (exarea.s)
