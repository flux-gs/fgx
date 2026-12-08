;==============================================================================
; nfs_sock.s - nfs.mod's way to the network stack.  PUT by nfs.s.
;
; ONE ROUTINE, nfs_so, WHICH C CALLS.  It hands bsdnet's bn_sysent a call
; block, as net.mod's _Kso_Do and _Kso_Call do for a process's socket call
; (src/modules/net/net_kso.s), and src/kernel/bsdnet/machine/bn_sys.c turns the
; block into the argument block uipc_syscalls.c's body reads.  A socket made
; this way has no descriptor: it is the struct socket's offset in bsdnetd's
; bank, which BNOP_SOCKET answers and every later op is given.
;
; THE BLOCK'S BANK IS THIS MODULE'S.  bn_sys.c reads the block's `a' as an
; offset in the block's bank -- a sockaddr for BIND and CONNECT -- and for READ
; and WRITE the block's uio is `a' too, in the same bank: a struct uio of the
; network stack's layout, whose iovec names a buffer in any bank.  READ and
; WRITE are what read(2) and write(2) on a socket reach, soreceive and sosend
; called directly, without recv's and send's frames and sendit's and recvit's.
;
; WHAT bn_sysent WANTS ON ENTRY (machine/net_asm.s): A = the block's offset in
; bank 0, where the stack is, and DBR on the KERNEL bank, because the first
; thing it reads is |_kCurKStkBase.  The kernel's bank is the bank byte of
; SYS_KCALL's JML in bank 0.  It sets D and DBR for the stack's C itself and
; puts both back.
;
; THE CALL MAY SLEEP, in sbwait or in connect.  Nothing here is kept in a
; static across it: the two words that say where bn_sysent is are on the stack.
;==============================================================================

NFS_BN_SYS_OFF  EQU     22              ; bsdnetd: bn_sys, the cell after bn_tap
                                        ;   (tools/build_bsdnet.py)
NFS_ENXIO       EQU     6

;------------------------------------------------------------------------------
; int nfs_so(op, so, a, x, y) - one BNOP_* on socket `so' (0 for BNOP_SOCKET).
; `a' is the sockaddr, or for READ and WRITE the uio.
; -> 0, with the call's value in nfs_soval, or the errno.  ENXIO when the
; network modules are not loaded or the stack is not up.
;
;   4,S op   6,S so   8,S a   10,S x   12,S y      (on entry)
;------------------------------------------------------------------------------
nfs_so          MX      %00
                PHB                             ; ours, back at the end
                ENTERK
                LDA     #VT_BSDNET
                LDX     #KSVC_FINDVTABLE
                JSL     SYS_KCALL               ; C=1 + A = the table, X = its bank
                LEAVEK
                REP     #$30
                MX      %00
                BCC     @so_none
                TAY
                SEP     #$20
                MX      %10
                TXA
                PHA
                PLB                             ; DBR = bsdnetd
                REP     #$20
                MX      %00
                LDA     |NFS_BN_SYS_OFF,Y       ; the cell's offset there
                TAY
                LDA     |$0002,Y                ; bn_sysent's bank
                TAX
                ORA     |$0000,Y                ; 0:0, the stack is not up
                BEQ     @so_none
                LDA     |$0000,Y                ; and its offset,
                DEC                             ;   less one: RTL adds it back
                PHX                             ; 3,S its bank
                PHA                             ; 1,S its offset - 1

                ; The block, last field first, so it reads upward:
                ;   +0 op  +2 so  +4 a  +6 x  +8 y  +10 bank  +12 uio
                ;   +14 uio bank  +16 nb
                PEA     0                       ; +16 nb
                SEP     #$20
                MX      %10
                LDA     #0
                PHA
                PHK                             ; +14 uio bank: this module's
                REP     #$20
                MX      %00
                LDA     17,S                    ; +12 uio: `a'
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                PHA
                PHK                             ; +10 bank: this module's
                REP     #$20
                MX      %00
                ; The arguments are now at 17,S (op) to 25,S (y).  Each push
                ; moves S down two and brings the next one to the same offset.
                LDA     25,S                    ; +8 y
                PHA
                LDA     25,S                    ; +6 x
                PHA
                LDA     25,S                    ; +4 a
                PHA
                LDA     25,S                    ; +2 so
                PHA
                LDA     25,S                    ; +0 op
                PHA

                ; The block is at 1,S; bn_sysent's offset - 1 at 19,S and its
                ; bank at 21,S.  Return address, then the target, then RTL.
                PHK
                PEA     @so_ret-1
                SEP     #$20
                MX      %10
                LDA     24,S
                PHA                             ; bn_sysent's bank
                LDAL    SYS_KCALL+3
                PHA
                PLB                             ; DBR = the kernel bank
                REP     #$20
                MX      %00
                LDA     23,S
                PHA                             ; and its offset - 1
                TSC
                CLC
                ADC     #7                      ; the block, past these six bytes
                RTL                             ; -> bn_sysent

                ; C=1 + A = the value, or C=0 + A = the errno.
@so_ret         BCS     @so_ok
                TAX
                LDY     #0
                BRA     @so_out
@so_ok          TAY
                LDX     #0
@so_out         TSC
                CLC
                ADC     #22                     ; the block and the two words
                TCS
                PLB                             ; DBR = ours
                STY     |nfs_soval      ; MODBANK-OK: DBR = ours (just restored)
                TXA
                RTL

@so_none        PLB
                LDA     #NFS_ENXIO
                RTL
