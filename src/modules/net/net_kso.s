;==============================================================================
; net_kso.s - sockets on the kernel's network stack.  PUT by net.s.
;
; A socket is a 2.11BSD struct socket in the network modules
; (bsdnetd and bsdnet0-3).  net.mod keeps the system-call entry for it, and the
; FCB is its file: FCB_SockSo holds the socket's offset in bsdnetd's bank, as
; 2.11BSD's f_data does, so they are
; as many as memory holds.  _Sock_FdToDesc leaves it in _sockTmpSo.  Every op
; on such an fd comes here first and goes no further in this module:
; _Kso_Do hands the call to bsdnet's bn_sysent with a call block naming the
; syscall's registers, and src/kernel/bsdnet/machine/bn_sys.c turns that into
; the argument block uipc_syscalls.c's body reads.
;
; A forward may sleep, and another process may use this module's scratch
; meanwhile.  _Kso_Do and _Kso_DoIoctl keep the caller's _sockTmpSo on its own
; stack and put it back before they return; nothing else in the scratch is read
; after a forward returns.
;==============================================================================

BN_SYS_OFF      EQU     22              ; bsdnetd: bn_sys, the cell after bn_tap
                                        ;   (tools/build_bsdnet.py)

;------------------------------------------------------------------------------
; _Kso_Is - C=1 if the fd _Sock_FdToDesc last resolved is a kernel socket, whose
; struct socket is then in _sockTmpSo.  MX %00.  Clobbers A.
;------------------------------------------------------------------------------
_Kso_Is         MX      %00
                LDA     _sockTmpSo
                BEQ     @ki_no
                SEC
                RTS
@ki_no          CLC
                RTS

;------------------------------------------------------------------------------
; _Kso_Try - the first thing an op does whose fd is _Sys_SavedX.  In: Y = the
; BNOP_*.  A kernel socket is forwarded and the OP returns from here (RTL);
; anything else RTSes with A, X, Y clobbered.
; JSR'd from the op's first instruction, before it pushes anything.
;------------------------------------------------------------------------------
_Kso_Try        MX      %00
                PHY
                LDA     _Sys_SavedX
                AND     #$00FF
                JSL     SYS_NETKC_SOCKFDTODESC
                BCC     @kt_no                  ; not a socket: the op says so
                JSR     _Kso_Is
                BCC     @kt_no
                PLY
                PLX                             ; the JSR's return: the op is done
                JSR     _Kso_Do
                RTL
@kt_no          PLY
                RTS

;------------------------------------------------------------------------------
; _Kso_TryDir - _Kso_Try for send(2) and recv(2).  The socket with SO_DIRECT has
; a way of its own past the stack (the network modules' machine/w5_asm.s w5_dio,
; which the kernel's _sockDirFn names).  It answers C=1 + A = the bytes, C=0 +
; A = the errno, or C=0 + A = $FFFF for a call that is the stack's after all.
;------------------------------------------------------------------------------
_Kso_TryDir     MX      %00
                PHY
                LDA     _Sys_SavedX
                AND     #$00FF
                JSL     SYS_NETKC_SOCKFDTODESC
                BCC     @ktd_no                  ; not a socket: the op says so
                LDA     _sockTmpSo
                BEQ     @ktd_no
                CMP     _sockDirSo
                BNE     @ktd_so
                LDY     _sockDirFn
                LDA     1,S                     ; the op, for w5_dio's Y
                TAX
                PHK
                PEA     @ktd_ret-1
                SEP     #$20
                MX      %10
                LDA     _sockDirBank
                PHA
                REP     #$20
                MX      %00
                PHY
                TXY
                RTL                             ; -> w5_dio
@ktd_ret        BCS     @ktd_done
                CMP     #$FFFF
                BEQ     @ktd_so
                CLC
@ktd_done       PLY
                PLX                             ; the JSR's return: the op is done
                RTL
@ktd_so         PLY
                PLX
                JSR     _Kso_Do
                RTL
@ktd_no          PLY
                RTS

;------------------------------------------------------------------------------
; _Kso_TryOff - the same for an op whose fd the kernel already resolved with
; _Sock_FdToDesc (read, write, shutdown).  In: Y = the BNOP_*.
;------------------------------------------------------------------------------
_Kso_TryOff     MX      %00
                PHY
                JSR     _Kso_Is
                BCC     @kto_no
                PLY
                PLX
                JSR     _Kso_Do
                RTL
@kto_no         PLY
                RTS

;------------------------------------------------------------------------------
; _Kso_Socket - socket(2)'s datagram arm, BRL'd from net_op_socket: socreate
; with this call's domain, type and protocol, then the FCB that names it.  An
; FCB the process cannot have closes the socket again.  -> RTL, C=1 + A = fd,
; or C=0 + A = errno.
;------------------------------------------------------------------------------
_Kso_Socket     MX      %00
                STZ     _sockTmpSo
                LDY     #BNOP_SOCKET
                JSR     _Kso_Do
                BCS     @ks_have
                RTL
@ks_have        STA     _sockTmpSo
                JSL     SYS_NETKC_FCBALLOC      ; C=1 + A = fd, or C=0 + errno; the
                REP     #$30                    ;   M flag comes back as _Fcb_Alloc's
                MX      %00                     ;   exit path leaves it, so set it
                BCC     @ks_fcbFail
                PHA                             ; the fd
                SEP     #$20
                MX      %10
                LDY     #FCB_Flags
                LDA     #FCB_FL_SOCKET
                STA     [_fcbPtr],Y
                LDY     #FCB_FstIdx
                LDA     #$00
                STA     [_fcbPtr],Y
                REP     #$20
                MX      %00
                LDY     #FCB_SockSo
                LDA     _sockTmpSo
                STA     [_fcbPtr],Y
                PLA
                AND     #$00FF
                SEC
                RTL
@ks_fcbFail     PHA                             ; the errno
                LDY     #BNOP_CLOSE
                JSR     _Kso_Do
                PLA
                AND     #$00FF
                CLC
                RTL

;------------------------------------------------------------------------------
; _Kso_TryA - _Kso_Try for an op whose fd is _Sys_SavedA (listen).  In: Y = the
; BNOP_*.
;------------------------------------------------------------------------------
_Kso_TryA       MX      %00
                PHY
                LDA     _Sys_SavedA
                AND     #$00FF
                JSL     SYS_NETKC_SOCKFDTODESC
                BCC     @kta_no
                JSR     _Kso_Is
                BCC     @kta_no
                PLY
                PLX                             ; the JSR's return: the op is done
                JSR     _Kso_Do
                RTL
@kta_no         PLY
                RTS

;------------------------------------------------------------------------------
; _Kso_Accept - accept(2) on a kernel socket, the first thing net_op_accept
; does; anything else RTSes.  The descriptor is taken FIRST, as 2.11BSD's
; accept() takes it before soqremque: a process with none left gets EMFILE
; and the connection stays queued for the next accept.  BNOP_ACCEPT may sleep,
; so the FCB is found again by its fd afterwards, and on the stack's error
; it is given back.  -> RTL, C=1 + A = the new fd, or C=0 + A = errno.
;------------------------------------------------------------------------------
_Kso_Accept     MX      %00
                LDA     _Sys_SavedA
                AND     #$00FF
                JSL     SYS_NETKC_SOCKFDTODESC
                BCC     @ka_no
                JSR     _Kso_Is
                BCS     @ka_kso
@ka_no          RTS
@ka_kso         PLX                             ; the JSR's return: the op is done
                JSL     SYS_NETKC_FCBALLOC      ; C=1 + A = fd, or C=0 + errno
                REP     #$30
                MX      %00
                BCS     @ka_fd
                RTL
@ka_fd          AND     #$00FF
                PHA                             ; the new fd
                LDY     #BNOP_ACCEPT
                JSR     _Kso_Do
                BCC     @ka_err
                STA     _sockTmpSo              ; the new socket
                LDA     1,S
                LDX     #KSVC_FCBLOOKUPPTR      ; -> _fcbPtr
                JSL     SYS_KCALL
                REP     #$30
                MX      %00
                SEP     #$20
                MX      %10
                LDY     #FCB_Flags
                LDA     #FCB_FL_SOCKET
                STA     [_fcbPtr],Y
                LDY     #FCB_FstIdx
                LDA     #$00
                STA     [_fcbPtr],Y
                REP     #$20
                MX      %00
                LDY     #FCB_SockSo
                LDA     _sockTmpSo
                STA     [_fcbPtr],Y
                PLA                             ; the fd
                SEC
                RTL
@ka_err         PLX                             ; the fd
                PHA                             ; the errno
                TXA
                LDX     #KSVC_FCBFREE
                JSL     SYS_KCALL
                REP     #$30
                MX      %00
                PLA
                CLC
                RTL

;------------------------------------------------------------------------------
; _Kso_Do - call bn_sysent for the socket in _sockTmpSo.  In: Y = BNOP_*.
; Out: C=1 + A = the call's value + X = its second value, or C=0 + A = errno.
;
; The call block goes on this stack, which is the caller's kernel slot, and
; bn_sys.c reads it through a bank-0 pointer as its struct bncall:
;   +0 op  +2 so  +4 A  +6 X  +8 Y  +10 bank  +12 uio  +14 uio bank  +16 nb
; It is pushed last field first, so it reads upward.
;------------------------------------------------------------------------------
_Kso_Do         MX      %00
                LDA     _sockTmpSo              ; this caller's, across a sleep
                PHA
                PEA     0                       ; +16 nb: FIONBIO is SS_NBIO
                LDA     _sockUioBank            ; +14
                PHA
                LDA     _sockUio                ; +12
                PHA
                LDA     _Sys_CallerBank
                AND     #$00FF
                PHA                             ; +10 bank
                LDA     _Sys_SavedY             ; +8
                PHA
                LDA     _Sys_SavedX             ; +6
                PHA
                LDA     _Sys_SavedA             ; +4
                PHA
                JSR     _Kso_SoOp               ; +2 so, +0 op
                JSR     _Kso_Call
                PLY                             ; nine words; PLY keeps A, X and C
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY                             ; _sockTmpSo; STY keeps C
                STY     _sockTmpSo
                RTS

; _Kso_DoIoctl - the 'i' group: the command in X, the ifreq's far pointer in Y
; and bank.  In: _sockTmpSo.  Out as _Kso_Do.
_Kso_DoIoctl    MX      %00
                LDA     _sockTmpSo              ; this caller's, across a sleep
                PHA
                PEA     0                       ; +16 nb
                PEA     0                       ; +14
                PEA     0                       ; +12
                LDA     _Sys_IoctlArgBank
                AND     #$00FF
                PHA                             ; +10 bank
                LDA     _Sys_IoctlArgLo         ; +8 Y
                PHA
                LDA     _Sys_IoctlCmd           ; +6 X
                PHA
                PEA     0                       ; +4 A
                LDY     #BNOP_IOCTL
                JSR     _Kso_SoOp
                JSR     _Kso_Call
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY
                PLY
                STY     _sockTmpSo
                RTS

; _Kso_SoOp - push +2 so and +0 op UNDER this routine's own return address,
; which it moves down, so the caller's block stays contiguous.  In: Y = op.
_Kso_SoOp       MX      %00
                LDX     _sockTmpSo              ; so
                PLA                             ; our return address
                PHX                             ; +2 so
                PHY                             ; +0 op
                PHA                             ; return address on top again
                RTS

;------------------------------------------------------------------------------
; _Kso_Call - JSL bn_sysent with A = the call block's offset in bank 0.  MX %00.
; The block starts above this routine's return address.  bn_sysent's address
; is the far pointer bsdnetd keeps in its bn_sys cell.  With no modules
; registered, or with the cell still 0 -- bsdnetd is found as soon as it loads,
; and bsdnet_init fills the cell only once the other banks are linked and the
; stack is up -- this answers EPROTONOSUPPORT rather than jump nowhere.
;------------------------------------------------------------------------------
_Kso_Call       MX      %00
                LDA     #VT_BSDNET
                LDX     #KSVC_FINDVTABLE
                JSL     SYS_KCALL
                BCS     @kc_have
@kc_none        LDA     #EPROTONOSUPPORT
                CLC
                RTS
@kc_have        CLC
                ADC     #BN_SYS_OFF
                STA     _libcTmp2
                TXA
                SEP     #$20
                MX      %10
                STA     _libcTmp2+2
                REP     #$20
                MX      %00
                LDA     [_libcTmp2]             ; the cell's offset in bsdnetd
                STA     _libcTmp2
                LDY     #2
                LDA     [_libcTmp2],Y           ; bn_sysent's bank
                TAX
                ORA     [_libcTmp2]             ; 0:0, the stack is not up
                BEQ     @kc_none
                LDA     [_libcTmp2]             ; and its offset
                DEC                             ; less one: RTL adds it back
                STA     _libcTmp2
                TXA
                SEP     #$20
                MX      %10
                STA     _libcTmp2+2
                REP     #$20
                MX      %00
                PHK                             ; return to @kc_ret
                PEA     @kc_ret-1
                SEP     #$20
                MX      %10
                LDA     _libcTmp2+2
                PHA                             ; bn_sysent's bank
                REP     #$20
                MX      %00
                PEI     _libcTmp2               ; and offset - 1
                TSC                             ; the block: past these 6 bytes
                CLC                             ;   and our return's 2
                ADC     #6+2+1
                RTL                             ; -> bn_sysent
@kc_ret         RTS
