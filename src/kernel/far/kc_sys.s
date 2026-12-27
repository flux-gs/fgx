;==============================================================================
; kc_sys.s - the C-TO-KERNEL direction of the kernel-C seam.
;
; include/kernelc.s documents the way IN: KC_ENTER/KC_LEAVE, asm calling C.
; This file is the way BACK OUT -- the primitives fcc-compiled kernel code
; calls when it has to talk to the kernel proper.  vfs_bio.c declares them
; extern and the unit fixture stubs them; these are the real ones.
;
; WHY THEY EXIST AT ALL.  The buffer cache is the first kernel C that must
; BLOCK.  getblk finds a buffer already B_BUSY, marks B_WANTED and waits for
; whoever holds it; brelse hands it on.  That is a sleep and a wakeup issued
; from inside a C frame, which is precisely what seam blocker 2 made
; survivable and what nothing had yet needed.
;
;------------------------------------------------------------------------------
; HOW THEY ARE REACHED, and why they end in RTL.
;
; Kernel C is compiled with --pile, so a call to a function fcc has not already
; seen is the PHK/PEA/PHK/PEA/RTL idiom: a far return frame built by hand,
; targeting the CURRENT bank.  The callee therefore sees exactly what a JSL
; leaves -- a 3-byte return frame -- and must return with RTL.  That matches
; the far bank's own export contract, so tools/check_far_rtl_calls.py already
; polices it.
;
; Arguments sit above that frame: the first is at 4,S.  Every routine here
; takes one fcc pointer, which is FOUR bytes (multi-bank), so 4,S is its
; OFFSET and 6,S its bank.
;
;------------------------------------------------------------------------------
; THE TWO SWITCHES, AND WHICH ONE EACH ROUTINE NEEDS.
;
; Kernel C runs with D = FGX_DP_KERNELC and DBR = the far bank.  The kernel
; proper runs with DBR = the core bank and D = whatever FGX_Entry chose --
; FGX_DP_KKERN under the relocating build, FGX_DP_KERNEL ($0000) only on the
; legacy $02 one.  THERE IS NO CONSTANT FOR IT, which is why the kernel caches
; it in _kFgxDPKernel and _FarSh_KernDP hands it back.  Assuming $0000 here put
; the block layer's parameters on page zero, so dev_table_ptr came back as
; rubbish, the device-state pointer as null, and the SmartPort read went to
; unit 255.  Crossing back needs both restored, but not in the same place:
;
;   D   is switched HERE, because only this side knows the C page is live.
;   DBR is switched by the core-side shim (src/kernel/far_shims.s), because
;       PHK there yields the core bank and PHK here would yield the far one.
;
; kc_panic is the exception and deliberately so: it leaves DBR on the FAR bank
; because its argument is a string literal that lives there, and _FarSh_LogStr
; is the one shim that does not touch DBR for exactly this reason.
;
;------------------------------------------------------------------------------
; THE CHANNEL IS 16 BITS AND THE POINTER IS 32.
;
; _sleep/_wakeup match channels as 16-bit values, so these pass the pointer's
; OFFSET and drop its bank.  Two channels in different banks at the same offset
; would alias.  That is safe here, and the reason is worth writing down rather
; than rediscovering: every waiter in vfs_bio re-tests its condition after
; waking (`kc_sleep(bp); goto loop;`), so an aliased channel costs a spurious
; wakeup and a re-test, never a missed one.  It stops being safe the day a wait
; channel appears in a second bank AND some waiter trusts the wakeup instead of
; re-testing.
;==============================================================================

;------------------------------------------------------------------------------
; kc_sleep(chan) - block until kc_wakeup names the same channel.
;
; UNINTERRUPTIBLE (_sleepUn, BSD's PRIBIO).  A buffer wait has no error path to
; take: the caller re-tests and loops, so an interruptible sleep's "a signal is
; pending, I did not sleep" answer would spin at full speed.  See sched.s.
;------------------------------------------------------------------------------
; kc_curpid() -> the RUNNING process's pid.
;
; The module-side copy of this (src/modules/common/kc_sys.s) goes through
; SYS_KCALL's KSVC_CURPID; the far bank does not have SYS_KCALL, it has the
; _FarSh_* shims, so this is the same read by the other route.  _curTask is a
; DIRECT PAGE cell on the KERNEL's page -- which is the whole reason it is a
; service and not an absolute read -- so the page has to be switched first,
; exactly as kc_sleep does below.
;
; CALL IT EVERY TIME; DO NOT CACHE IT IN A C STATIC.  A pid read before a sleep
; names a different process after one (apple/fgx#41), and here that would index
; another process's descriptors.
kc_curpid       MX      %00
                PHD                             ; save the kernel-C page
_cfp130         JSL     _FarSh_KernDP           ; A = the kernel's REAL page
                TCD
_cfp131         JSL     _FarSh_CurPid           ; A = pid; shim owns the DBR
                PLD                             ; kernel-C page back
                RTL

;------------------------------------------------------------------------------
; kc_memlow() -> 1 when the Memory Manager has under two whole banks free,
; which is the reserve the buffer cache leaves for callers the kernel does not
; see, the toolbox and the desk accessories; else 0.  _FreeMem answers a long,
; and its high word is whole banks.  The call takes nothing from this page or
; this bank: its result space and its answer are on the stack.
;------------------------------------------------------------------------------
kc_memlow       MX      %00
                PHA                             ; result space
                PHA
                LDX     #$1B02                  ; _FreeMem
                JSL     $E10000
                PLA                             ; low word
                PLA                             ; high word
                CMP     #2
                LDA     #0
                BCS     @ml_ok
                INC
@ml_ok          RTL

;------------------------------------------------------------------------------
; What sysctl(2)'s hw node reports of the machine (root_sysctl.c, hw_sysctl).
; No arguments.  The first three are cells the core fills at boot.
;
; kc_ramkb()    -> RAMSizeKB: the Memory Manager's _TotalMem, in kilobytes.
; kc_romver()   -> ROMVersion: 0, 1 or 3.
; kc_cpuspeed() -> CPUSpeedMHz: the measured speed, in tenths of a megahertz.
; kc_freekb()   -> the memory a process can still be given, in kilobytes: what
;   the Memory Manager has free (_FreeMem, as kc_memlow asks it) and the free
;   pages of the coremap, which are 256 bytes each (_Vm_Total, syscall.s).
;------------------------------------------------------------------------------
kc_ramkb        MX      %00
_cfp1110        LDAL    RAMSizeKB
                RTL

kc_romver       MX      %00
_cfp1111        LDAL    ROMVersion
                RTL

kc_cpuspeed     MX      %00
_cfp1112        LDAL    CPUSpeedMHz
                RTL

;------------------------------------------------------------------------------
; kc_blanktime(set, seconds) -> seconds until an idle screen blanks, as it was
; (tty/scrblank.s); with set not 0 it is now seconds.
;
; In (fcc):  4,S set   6,S seconds
;------------------------------------------------------------------------------
kc_blanktime    MX      %00
_cfp1147        LDAL    _kBlankTime
                TAX
                LDA     4,S
                BEQ     @kb_ret
                LDA     6,S
_cfp1148        STAL    _kBlankTime
@kb_ret         TXA
                RTL

;------------------------------------------------------------------------------
; kc_mousespeed(set, speed) -> the mouse's speed, 1 to 9, as it was
; (mouse.mod); with set not 0 it is now speed.
;
; In (fcc):  4,S set   6,S speed
;------------------------------------------------------------------------------
kc_mousespeed   MX      %00
_cfp1152        LDAL    _kMouseSpeed
                TAX
                LDA     4,S
                BEQ     @ks_ret
                LDA     6,S
_cfp1153        STAL    _kMouseSpeed
@ks_ret         TXA
                RTL

;------------------------------------------------------------------------------
; kc_nice(pid, n) -> the process's nice value as it was, plus 20, so 0 to 40;
; -1 when there is no such process.  n, plus 20 too, is the new one, and -1 only
; asks.  A pid is its slot's number, so the row is found without a search.  The
; priority follows when the process next gives way, or within the second.
;
; In (fcc):  4,S pid   6,S n
;------------------------------------------------------------------------------
kc_nice         MX      %00
                LDA     4,S
                DEC
                CMP     #NPROC                  ; unsigned: pid 0 is out too
                BCS     @kp_none
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL                             ; * TCB_SIZE
                ADC     #FGX_TASK_TBL_OFF       ; C is clear from the last ASL
                TAX
_cfp1140        LDAL    TCB_Status,X
                BEQ     @kp_none                ; TASK_UNUSED
                CMP     #TASK_ZOMBIE
                BEQ     @kp_none
_cfp1141        LDAL    TCB_Nice,X
                CLC
                ADC     #20
                AND     #$00FF
                TAY                             ; what it was
                LDA     6,S
                BMI     @kp_ret
                SEC
                SBC     #20
                SEP     #$20
                MX      %10
_cfp1142        STAL    TCB_Nice,X
                REP     #$20
                MX      %00
@kp_ret         TYA
                RTL
@kp_none        LDA     #$FFFF
                RTL
                ERR     TCB_SIZE-64

kc_freekb       MX      %00
                PHA                             ; result space
                PHA
                LDX     #$1B02                  ; _FreeMem
                JSL     $E10000
                PLA                             ; bytes, low word
                XBA
                AND     #$00FF
                LSR
                LSR                             ; low >> 10
                TAX
                PLA                             ; bytes, high word
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL                             ; high << 6
                PHX
                ORA     1,S
                STA     1,S                     ; the Memory Manager's, in kb
                LDY     #0                      ; Y = free coremap pages
                LDX     #0
@fk_map
_cfp1113        LDAL    _coremap,X              ; size; 0 ends the map
                BEQ     @fk_sum
                PHA
                TYA
                CLC
                ADC     1,S
                TAY
                PLA
                INX
                INX
                INX
                INX
                BRA     @fk_map
@fk_sum         TYA
                LSR
                LSR                             ; pages / 4 = kb
                CLC
                ADC     1,S
                PLX
                RTL

;------------------------------------------------------------------------------
; kc_strayck() - say so when an interrupt came that no handler claimed, as
; trap() does: `printf("Random intr ignored\n")' (usr/sys/pdp/trap.c).  The
; ROM leaves such an interrupt through $03FE, where Trap_Init's stub (far.s)
; counts it.  DBR is this bank's, the message's.
;------------------------------------------------------------------------------
kc_strayck      MX      %00
                LDAL    KFGX_STRAY_COUNT
                AND     #$00FF
                BEQ     @sc_none
                SEP     #$20
                MX      %10
                LDA     #0
                STAL    KFGX_STRAY_COUNT
                REP     #$20
                MX      %00
                PHD
_cfp993         JSL     _FarSh_KernDP           ; _conStrPtr is on the kernel's page
                TCD
                LDA     #@sc_msg
                STA     _conStrPtr
_cfp961         JSL     _FarSh_LogStr
                PLD
@sc_none        RTL
@sc_msg         ASC     'Random intr ignored',00

;------------------------------------------------------------------------------
kc_sleep        MX      %00
                LDA     4,S                     ; chan = pointer OFFSET
                PHD                             ; save the kernel-C page
                PHA                             ; TCD needs A, so park chan
_cfp121         JSL     _FarSh_KernDP           ; A = the kernel's REAL direct page
                TCD
                PLA                             ; chan back
_cfp115         JSL     _FarSh_SleepUn          ; shim sets DBR = core bank
                PLD                             ; kernel-C page back
                RTL

;------------------------------------------------------------------------------
; kc_wakeup(chan) - make every task waiting on chan runnable.  Does not switch.
;------------------------------------------------------------------------------
kc_wakeup       MX      %00
                LDA     4,S
                PHD
                PHA
_cfp122         JSL     _FarSh_KernDP           ; kernel's REAL direct page
                TCD
                PLA
_cfp116         JSL     _FarSh_Wakeup
                PLD
                RTL

;------------------------------------------------------------------------------
; kc_cdlookup(name) -> chardev index 0..15, or -1 if there is no such device.
;
; The same service KSVC_CDLOOKUP gives a module, by the far bank's route.  A
; REGISTRY INDEX IS ASSIGNED BY REGISTRATION ORDER, so it is not a constant a
; caller may bake -- this is how a caller finds one, and it is what lets the
; /dev volume's numbers be CHECKED against the live registry rather than
; trusted.
;
; `name' is a 4-byte fcc pointer: offset at 4,S and the bank byte at 6,S.  The
; kernel's direct page has to be established first because _cdKcNamePtr, which
; the core side stages through, is a DP cell -- the same dance kc_sleep and
; kc_blkio do, and for the same reason.
;------------------------------------------------------------------------------
; THE BANK RIDES IN Y AND NOT ON THE STACK, which is not a tidiness choice:
; the first cut parked it with PHA and dropped it with PLA on the way out, and
; PLA LOADS A.  It pulled the parked byte over the answer and every lookup
; came back as the far bank's own number -- $7E, which reads like a plausible
; index until you notice it is where this code lives.  Y survives both JSLs
; (_FarSh_KernDP touches only A and DBR), so there is nothing to park.
kc_cdlookup     MX      %00
                LDA     6,S                     ; the name's bank (+ pad)
                AND     #$00FF
                TAY                             ; Y = bank, all the way through
                LDA     4,S                     ; name offset
                PHD                             ; save the kernel-C page
                PHA                             ; park the offset; TCD needs A
_cfp132         JSL     _FarSh_KernDP           ; A = the kernel's REAL page
                TCD
                PLA                             ; offset back
_cfp133         JSL     _FarSh_CdLookup         ; shim owns the DBR
                BCS     @cdl_hit
                PLD                             ; kernel-C page back
                LDA     #$FFFF                  ; -1: no such device
                RTL
@cdl_hit        PLD                             ; sets N/Z only; A survives
                AND     #$00FF
                RTL

;------------------------------------------------------------------------------
; kc_blkio(dev, blkhi, blklo, addr, isread) -> 0 on success, else errno.
;
; One 512-byte device transfer.  bio_strategy issues two of these per
; filesystem block; see the note there about why the block number's high word
; is an argument rather than something set once.
;
; IT MUST NOT SLEEP, and that is not a style preference: it is the property
; that makes biowait's sleep unreachable and therefore keeps every remaining
; sleep in the filesystem above the block driver.  SmartPort PIO spins and the
; RAM disk copies, so there is nothing here that could block.
; tools/check_fs_sleep_invariant.py holds this file to it.
;
; WHY THE WORK IS SPLIT ACROSS TWO BANKS.  The block layer's parameters are
; DIRECT PAGE cells (_blkNum, _blkNumHi, _blkBuf, _fsCurDevIdx), so they are
; written here, once D is on the kernel page.  _blkBufBank is NOT a direct page
; cell -- $10-$1F was full -- so it lives in the core kernel bank and can only
; be written with DBR there, which is the core-side shim's job.  Hence the
; buffer bank rides in A across the JSL and the shim stores it.
;
; Stack, with the caller's args above our own PHD:
;   6,S dev   8,S blkhi   10,S blklo   12,S addr offset   14,S addr bank
;   16,S isread
;------------------------------------------------------------------------------
kc_blkio        MX      %00
                PHD                             ; save the kernel-C page
_cfp123         JSL     _FarSh_KernDP           ; kernel's REAL direct page
                TCD                             ; the block layer's args are
                                                ;   DP cells, so D must be right
                                                ;   BEFORE they are written
                LDA     10,S                    ; block number, low word
                STA     _blkNum
                LDA     8,S                     ; block number, high word --
                STA     _blkNumHi               ;   consumed and zeroed by the
                                                ;   Blk_* entry latch, so it is
                                                ;   set per transfer, not once
                LDA     12,S                    ; buffer offset
                STA     _blkBuf
                SEP     #$20
                MX      %10
                LDA     6,S                     ; device index (low byte)
                STA     _fsCurDevIdx
                REP     #$30
                MX      %00
                LDA     16,S                    ; isread.  There is no
                TAX                             ;   stack-relative LDX on this
                                                ;   CPU, so it goes via A
                LDA     14,S                    ; buffer BANK -> A, for the shim
                AND     #$00FF
_cfp119         JSL     _FarSh_BlkIo            ; shim sets DBR, stores the
                                                ;   buffer bank, dispatches
                BCS     @kbi_ok
                AND     #$00FF                  ; C=0: A = errno from the driver
                BRA     @kbi_out
@kbi_ok         LDA     #0
@kbi_out        PLD                             ; kernel-C page back
                RTL

;------------------------------------------------------------------------------
; kc_blkreads() -> the kernel's device-read count, low word.
;
; No direct page switch, because nothing here touches a DP cell -- the counter
; is a core-bank static and the shim's DBR is all that is needed.  The other
; routines in this file switch D only because the block layer's parameters
; happen to live there.
;------------------------------------------------------------------------------
kc_blkreads     MX      %00
_cfp120         JSL     _FarSh_BlkReads
                RTL

;------------------------------------------------------------------------------
; kc_panic(msg) - name the failure, then halt.
;
; It HALTS rather than returning, because every caller is a broken-invariant
; check (biodone on a buffer already done; bgetvp on a buffer that is not
; free).  Continuing past one of those corrupts a cache other tasks are
; reading.
;
; The name is printed FIRST.  A halt with no name has cost this project whole
; sessions before -- the same reasoning as _Slp_StkLockPanic in sched.s.
;
; DBR STAYS ON THE FAR BANK across the log call.  msg points at an fcc string
; literal in the far bank's data segment, Kern_LogStr reads it with the
; caller's DBR, and _FarSh_LogStr is the one shim that leaves DBR alone.
; Forcing the core bank here would print whatever sits at the same offset in
; the core kernel.
;------------------------------------------------------------------------------
kc_panic        MX      %00
                LDA     4,S                     ; msg offset, in the FAR bank
                PHD
                PHA
_cfp124         JSL     _FarSh_KernDP           ; kernel's REAL direct page
                TCD                             ; _conStrPtr is a kernel DP cell
                PLA
                STA     _conStrPtr
_cfp117         JSL     _FarSh_LogStr           ; leaves DBR = far, on purpose
_cfp118         JSL     _FarSh_Halt             ; never returns
                PLD                             ; unreachable; present so the
                RTL                             ;   frame reads as balanced


;------------------------------------------------------------------------------
; kc_log(msg) - a line to the kernel log, and back: kc_panic without the halt.
; 2 argument bytes: msg's offset, in this bank.
;------------------------------------------------------------------------------
kc_log          MX      %00
                LDA     4,S
                PHD
                PHA
_cfp1149        JSL     _FarSh_KernDP           ; kernel's REAL direct page
                TCD                             ; _conStrPtr is a kernel DP cell
                PLA
                STA     _conStrPtr
_cfp1150        JSL     _FarSh_LogStr           ; leaves DBR = far, on purpose
                PLD
                RTL

;------------------------------------------------------------------------------
; kc_bootunit() -> the disk the boot program loaded the kernel from: $A0 for
; /dev/sd0, $A1 to $A4 for a partition of the SD card (memmap.s, _BootUnit).
;------------------------------------------------------------------------------
kc_bootunit     MX      %00
_cfp1151        LDAL    _BootUnit
                AND     #$00FF
                RTL

;------------------------------------------------------------------------------
; kc_setfstime(t) -- leave the root superblock's fs_time in the core's
; `_kRootFsTime' for inittodr (tty/kern_time.c), which the core calls once the
; root is mounted: 2.11BSD init_main.c:197's `time.tv_sec = fs->fs_time'.  The
; far bank cannot call the tty bank, so the value waits in the core.
; 4 argument bytes: a long, low word first.
;------------------------------------------------------------------------------
kc_setfstime    MX      %00
                LDA     4,S                     ; t, low word
_cfp997         STAL    _kRootFsTime
                LDA     6,S                     ; t, high word
_cfp998         STAL    _kRootFsTime+2
                RTL

;------------------------------------------------------------------------------
; The FCB side of a descriptor passed over AF_UNIX (vfs_file.c unp_fileop).
; The FCB is the core bank's: these hand its 24-bit pointer -- f_data, an fcc
; pointer, offset at 4,S and bank at 6,S -- to a core shim, which reads it
; through the kernel page's _fcbPtr, so the page is switched first as kc_sleep
; does.  _FarSh_KernDP touches only A and DBR, so X and Y carry the arguments
; across it.
;
; kc_fcbref(fcb, n) -- FCB_RefCount += n.  6 argument bytes.
; kc_fcbsock(fcb) -> the FCB's socket offset, or 0 for a file that is not one.
; kc_fdinstall(fcb) -> the lowest free descriptor, now naming the FCB with no
;   count changed, or -1 for none.
; kc_fsclose(fd) -> Fs_Close's errno: close(2)'s teardown for that descriptor.
;------------------------------------------------------------------------------
kc_fcbref       MX      %00
                LDA     8,S                     ; n
                TAY
                LDA     6,S                     ; the FCB's bank
                AND     #$00FF
                TAX
                LDA     4,S                     ; its offset
                PHD
                PHA
_cfp1006        JSL     _FarSh_KernDP
                TCD
                PLA
_cfp1007        JSL     _FarSh_FcbRef
                PLD
                RTL

kc_fcbsock      MX      %00
                LDA     6,S
                AND     #$00FF
                TAX
                LDA     4,S
                PHD
                PHA
_cfp1008        JSL     _FarSh_KernDP
                TCD
                PLA
_cfp1009        JSL     _FarSh_FcbSock
                PLD
                RTL

kc_fdinstall    MX      %00
                LDA     6,S
                AND     #$00FF
                TAX
                LDA     4,S
                PHD
                PHA
_cfp1010        JSL     _FarSh_KernDP
                TCD
                PLA
_cfp1011        JSL     _FarSh_FdInstall
                PLD
                RTL

kc_fsclose      MX      %00
                LDA     4,S                     ; fd
                PHD
                PHA
_cfp1012        JSL     _FarSh_KernDP
                TCD
                PLA
_cfp1013        JSL     _FarSh_Fs_Close         ; A = fd; shim owns the DBR
                BCC     kcfsc_err               ; C=0: A is the errno
                LDA     #0                      ; C=1: A is not defined
kcfsc_err       PLD
                RTL
