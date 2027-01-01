;==============================================================================
; libc_start.s - libc's half of program startup (shared libc SP3 spec,
; section 3).  A program's crt0 (crt0_lib.s) calls _libc_start first, and
; its signal stub jumps to _libc_sigtramp: both name libc's own core cells,
; which a program linked against libc.so cannot.  Their scratch cells are in
; libc_start_data.s.
;==============================================================================
_LS_DATA_DP     EQU     $B8                 ; DP byte: the task's data bank (fcc_runtime.s DP map)
_LS_SETMASK     EQU     102                 ; SYS_SIGSETMASK
_LS_PROCMASK    EQU     120                 ; SYS_SIGPROCMASK
_LS_SIG_BLOCK   EQU     1                   ; <signal.h>
_LS_ST_ROOM     EQU     32+2+6              ; _libc_sigtramp: the registers, signum, dispatch

;------------------------------------------------------------------------------
; _libc_start - fill libc's argument, environment and signal cells.
; JSL'd by crt0 before it pushes anything, A = the offset of the program's
; _sig_tramp in segment 0 (the kernel delivers signals there).  After the JSL
; (3 bytes) and the PHP (1) the kernel's argv frame is at caller_S = S+4:
; argc at caller_S+1, argv[i] at +3+4i, envp after argv's NULL.  argv and
; environ are those two arrays where they lie, as in 2.11BSD's crt0
; (usr/lib/libc/pdp/csu/crt0.s).  MX %00 in and out; RTL.
;------------------------------------------------------------------------------
                FGX2_EXPORT _libc_start
_libc_start     MX      %00
                STA     _sig_tramp_off
                PHP
                REP     #$30
                MX      %00
                TSC
                CLC
                ADC     #4+1                    ; X = argc in the kernel's frame
                TAX
                LDAL    $000000,X
                STA     args_argc
                TXA
                INC
                INC
                STA     args_argv               ; argv = &argv[0], in bank 0
                STZ     args_argv+2
                LDA     args_argc
                INC
                ASL
                ASL
                CLC
                ADC     args_argv
                STA     environ                 ; environ = &argv[argc + 1]
                STZ     environ+2
                LDA     #1
                STA     args_optind             ; BSD: optind starts at 1
                STZ     args_optarg
                STZ     args_optopt
                ; __progname = the last part of argv[0]: its bank-0 offset, in
                ; a 2-byte cell.  Nothing dereferences it; err(3) takes the
                ; name from args_argv[0].
                STZ     __progname
                LDX     args_argv
                LDAL    $000000,X
                BEQ     @ls_named               ; argc = 0
                TAX
@ls_base        STX     __progname
@ls_name        LDAL    $000000,X
                AND     #$00FF
                BEQ     @ls_named
                INX
                CMP     #'/'
                BNE     @ls_name
                BRA     @ls_base                ; just past the '/'
@ls_named       ; The task's data bank: for _libc_sigtramp (DP is per-task and
                ; bank-free) and for libc's int->pointer conversions.
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _LS_DATA_DP
                REP     #$20
                MX      %00
                AND     #$00FF
                STA     _fcc_dbr
                PLP
                RTL

;------------------------------------------------------------------------------
; _libc_sigtramp - the fcc signal-handler adapter, reached by JML from the
; program's segment-0 _sig_tramp (crt0_lib.s) with the kernel's delivery
; frame; _libc_start stashes the data bank in DP $B8 (_LS_DATA_DP).
;
; It keeps for the interrupted code what a C function may use freely, as
; 2.11BSD's sendsig() keeps r0 and r1 in the sigcontext, "C routines save all
; registers except r0 & r1 automatically" (usr/sys/pdp/machdep.c,
; usr/lib/libc/pdp/sys/sigaction.s).  Here that is the system call's A, Y and
; carry, and _fcc_img0.._fcc_img15: a loop with no calls keeps its variables
; in them over its safepoint, and the handler runs there.  The runtime's
; other cells hold nothing at a safepoint or over a system call.
;------------------------------------------------------------------------------
                FGX2_EXPORT _libc_sigtramp

_libc_sigtramp  MX      %00
                PHP                                 ; syscall C (+ flags)
                PHX                                 ; syscall return A
                PHY                                 ; syscall return Y
                AND     #$00FF
                TAY                                 ; Y = signum (A dies below)
                PHB                                 ; save delivery-time DBR
                SEP     #$20
                MX      %10
                LDA     _LS_DATA_DP                ; DP $B8 (_libc_start stashed it)
                PHA
                PLB                                 ; DBR = data bank
                REP     #$20
                MX      %00
                ; --- #53: BLOCK THE DELIVERED SIGNAL FOR THIS HANDLER ---
                ; The kernel has already OR'd the bit into its own per-task
                ; mask.  Two things still have to happen here.
                ;
                ; SAVE THE PRE-DELIVERY MASK ON THIS FRAME.  Not in a per-task
                ; kernel cell: a DIFFERENT signal may nest inside this handler,
                ; and each delivery must unwind to its own predecessor.  The
                ; trampoline's own stack gives that for free.
                ;
                ; IT IS THE KERNEL'S MASK, as postsig()'s `returnmask =
                ; p->p_sigmask' is (vendor/2.11BSD/usr/sys/sys/kern_sig.c), and
                ; not libc's shadow.  The two are not the same while sigprocmask(2)
                ; is on its way out: a signal that it lets in is delivered at that
                ; system call's exit, before libc has the shadow right, and a
                ; shadow put back at @st_back would block it again for good.
                ; What the call gives has the delivered bit in it, which the
                ; kernel OR'd in; it was not blocked before, or it would not be
                ; here.
                ;
                ; The same call blocks sigaction(2)'s sa_mask, the set this
                ; handler runs with blocked IN ADDITION to its own signal:
                ; postsig's `p_sigmask |= u.u_sigmask[sig] | mask'.  The table is
                ; sigaction's own static in THIS data bank, hence abs,X off a zero
                ; base with the whole address in X; `_sig_act_maskoff' is 0 unless
                ; the binary called sigaction.
                ;
                ; AND THE SHADOW HAS IT ALL TOO, which is not belt-and-
                ; braces.  libc computes sigblock(m) as sigsetmask(shadow | m),
                ; so a handler calling sigblock(0) -- which is literally tcsh
                ; pintr1's first act, `sigsetmask(sigblock(0) & ~sigmask(SIGINT))`
                ; -- would reinstall a shadow that lacks the kernel's block and
                ; UNBLOCK ITS OWN SIGNAL mid-handler.  The fix would then be
                ; defeated in precisely the case it exists for.
                ;
                ; Another signal may be delivered at this call's exit and nest
                ; here, so the scratch cells are not used until it is over.
                PHY                                 ; the signum
                LDA     _sig_act_maskoff
                BEQ     @st_noSet                   ; A = 0: block nothing more
                TYA
                ASL
                ASL                                 ; sig * 4 (a 32-bit set each)
                CLC
                ADC     _sig_act_maskoff
                TAX
                LDA:    $0002,X
                PHA
                LDA:    $0000,X
                PLX                                 ; A = lo16, X = hi16
                BRA     @st_block
@st_noSet       TAX
@st_block       PHX                                 ; the set, for the shadow
                PHA
                LDY     #_LS_SIG_BLOCK
                JSL     SYS_TRAMP
                DFB     _LS_PROCMASK                ; -> A = old lo16, Y = old hi16
                STA     _ls_old
                STY     _ls_oldHi
                PLA
                ORA     _ls_old
                STA     _sig_curmask
                PLA
                ORA     _ls_oldHi
                STA     _sig_curmask+2
                PLY                                 ; the signum
                LDA     #1
                STA     _ls_sigbit
                STZ     _ls_sigbitHi
                TYA
                DEC                                 ; bit (sig-1)
                BEQ     @st_bitDone                 ; signal 1 -> bit 0, no shift
                TAX
@st_bitL        ASL     _ls_sigbit
                ROL     _ls_sigbitHi
                DEX
                BNE     @st_bitL
@st_bitDone     LDA     _ls_oldHi                   ; set there: EOR clears it
                EOR     _ls_sigbitHi
                PHA
                LDA     _ls_old
                EOR     _ls_sigbit
                PHA                                 ; saved: hi then lo
                ; #45 Fix B2: hard-floor tripwire before dispatching the C
                ; handler.  The handler runs its (possibly UNGUARDED small-frame)
                ; C subtree on top of the interrupted frame + this trampoline.
                ; An unguarded handler skips the prologue STKGUARD floor check,
                ; so trap LOUDLY (exit 134) here if the stack has already reached
                ; the HARD floor StackBase (= _fcc_stkfloor - MARGIN) rather than
                ; let the handler scribble below the arena into a neighbouring
                ; task.  Compare against StackBase, NOT _fcc_stkfloor: the pad
                ; region [StackBase, floor) is LEGAL for non-C users (this
                ; trampoline, IRQ/shim pushes), so a floor compare would false-
                ; trap a normal signal delivered at deep C depth.  _LS_ST_ROOM
                ; covers what is still to be pushed: the sixteen registers, the
                ; signum and the 6 dispatch bytes (PHK/PEA/PHA/PHA) before the
                ; RTL into the handler.  Real room = B1' sizing (stack_measure
                ; signal one-hop reserve); this only backstops an overrun.
                ; (S+MARGIN can't wrap: task arenas are low bank 0.)
                TSC                                 ; A = S (MX %00; A dead here)
                CLC
                ADC     #128-_LS_ST_ROOM            ; S + MARGIN - what is to come
                CMP     _fcc_stkfloor               ; vs StackBase+MARGIN (DP $B9)
                BCS     @st_room
                JMP     _fcc_stkoflow               ; this segment's copy: reports, exits 134
@st_room
                PEI     _fcc_img15
                PEI     _fcc_img14
                PEI     _fcc_img13
                PEI     _fcc_img12
                PEI     _fcc_img11
                PEI     _fcc_img10
                PEI     _fcc_img9
                PEI     _fcc_img8
                PEI     _fcc_img7
                PEI     _fcc_img6
                PEI     _fcc_img5
                PEI     _fcc_img4
                PEI     _fcc_img3
                PEI     _fcc_img2
                PEI     _fcc_img1
                PEI     _fcc_img0
                PHY                                 ; fcc int arg (signum)
                ; Signum -> registered C handler cell.  This set MUST match the
                ; kernel's catchable set (signal.s _SigHndBase) and libc's
                ; signal() dispatch: the kernel schedules THIS trampoline for
                ; any of them, so a signum missing an arm here would fall
                ; through to the SIGINT cell and call the wrong handler.
                ; ONE INDEXED LOAD, not a per-signal CMP chain (apple/fgx#58).
                ; The chain here had one arm per catchable signal and was half
                ; of the five-signal ceiling -- the kernel's five handler
                ; tables were the other half.  _sig_c_tab is the process's own
                ; disposition table (libc_data), BSD's u_signal[NSIG], indexed
                ; by the signum the kernel handed us in Y.
                ;
                ; Y is still the signum and must stay so: it was PHY'd above as
                ; the handler's fcc int argument.
                TYA
                ASL
                ASL                                 ; sig * 4 (far-cell stride)
                TAX
                LDA     _sig_c_tab+2,X              ; bank byte (+ pad)
                PHA
                LDA     _sig_c_tab,X                ; handler offset
                PLX                                 ; X = bank, A = offset --
                                                    ;   the shape @st_have wants
@st_have        CMP     #2                          ; SIG_DFL (0) / SIG_IGN (1)?
                BCS     @st_call                    ;   only with bank 0: a handler
                TAY                                 ;   at bank:$0000 is a function
                TXA                                 ;   (K&R A.6.6: a null pointer
                AND     #$00FF                      ;   is unequal to any pointer
                BEQ     @st_back                    ;   to a function), not a raw
                TYA                                 ;   disposition
@st_call        TAY                                 ; Y = handler offset
                PHK                                 ; return frame: this bank
                PEA     @st_back-1
                SEP     #$20
                MX      %10
                TXA
                PHA                                 ; target bank
                REP     #$20
                MX      %00
                TYA
                DEC
                PHA                                 ; target offset-1
                RTL                                 ; -> C handler (far-call shape)
@st_back        PLA                                 ; pop the signum arg
                PLA
                STA     _fcc_img0
                PLA
                STA     _fcc_img1
                PLA
                STA     _fcc_img2
                PLA
                STA     _fcc_img3
                PLA
                STA     _fcc_img4
                PLA
                STA     _fcc_img5
                PLA
                STA     _fcc_img6
                PLA
                STA     _fcc_img7
                PLA
                STA     _fcc_img8
                PLA
                STA     _fcc_img9
                PLA
                STA     _fcc_img10
                PLA
                STA     _fcc_img11
                PLA
                STA     _fcc_img12
                PLA
                STA     _fcc_img13
                PLA
                STA     _fcc_img14
                PLA
                STA     _fcc_img15
                ; --- #53: undo the handler block ---
                ; (also when no handler ran: the kernel blocked the signal on
                ; delivery, and it would stay blocked.)
                ; Pop the pre-delivery mask (lo then hi -- pushed hi first),
                ; write it back to libc's shadow, and reinstall it in the KERNEL.
                ; The pop order leaves A = lo16 and X = hi16, which is exactly
                ; SYS_SIGSETMASK's convention.  A/X/Y are free here: the
                ; interrupted context's registers are still deeper on the stack
                ; and are pulled at @st_restore.
                ;
                ; This syscall's own exit may deliver a signal that was blocked
                ; and is now pending -- nesting one more trampoline on top of
                ; this one.  That is correct, and it is how a coalesced signal
                ; finally runs.
                PLA                                 ; saved mask lo
                STA     _sig_curmask
                PLX                                 ; saved mask hi
                STX     _sig_curmask+2
                JSL     SYS_TRAMP
                DFB     _LS_SETMASK
                PLB                                 ; restore delivery-time DBR
@st_restore     PLY                                 ; syscall return Y
                PLX                                 ; syscall return A
                PLP                                 ; syscall C (widths saved MX %00)
                TXA                                 ; A = return value (sets N/Z)
                RTL                                 ; pop user JSL frame -> resume
;==============================================================================
; END libc_start.s
;==============================================================================
