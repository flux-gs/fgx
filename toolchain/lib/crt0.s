;==============================================================================
; crt0.s - userland C-runtime startup for FGX command-line tools.
;
; PUT-included at the top of each user binary's text segment.  Owns the
; FGX1 program-entry contract:
;
;   1. DBR setup (PHK/PLB sets DBR = own bank).  D is whatever the
;      kernel handed off — currently an MM-allocated bank-0 DP page
;      per task (Commit C); user code makes no assumption about which
;      page, just that it has 256 B of DP scratch.
;   2. Point args_argv and environ at the BSD-shaped argv/envp frame the
;      kernel laid on the task's stack, and set args_argc and __progname.
;   3. JSR main.  User code returns A = 8-bit exit status.
;   4. JSL SYS_EXIT — never returns.
;
; The FGX1 header in each binary is updated to point at `_crt0_start`
; (was `xxx_entry`).  User code now lives in a `main` symbol that crt0
; jumps to.  Drop PHK/PLB and JSL SYS_EXIT from main; crt0 owns both.
;
; Stack frame at crt0 entry (kernel posix_spawn convention):
;     1,S    argc                (16-bit)
;     3,S    argv[0]             (far pointer, bank 0)
;     7,S    argv[1]
;     ...
;     3+4*argc,S   NULL          (argv terminator)
;     7+4*argc,S   envp[0]
;     ...
;
; All ptrs reference NUL-terminated strings on the same bank-0 stack page.
; args_argv POINTS AT THEM THERE -- crt0 copies nothing.  The strings sit
; above `saved_S' with the stack growing down away from them, so they outlive
; every use, which is 2.11BSD's arrangement too (apple/fgx#301).
;
; Caller convention (the FGX1 loader's JML to entry):
;   - Native, MX %11.  crt0 immediately REPs to MX %00.
;   - Stack: only the argv frame is on the stack (no return addr above it).
;   - DBR seeded from the resume-frame at TCB_DataBank (own bank); crt0
;     PHK/PLB to normalize.  D is the first page of the task's stack
;     reservation (task.s Task_AllocStack).
;
; Dependencies:
;   - PUT'd binary must define `main` (MX %00 entry) returning A = exit code.
;   - PUT'd binary must define SYS_EXIT and SYS_TRAMP EQUs.
;   - PUT'd binary must also PUT args.s (provides args_argc / args_argv /
;     __progname storage that crt0 writes into).
;==============================================================================

;------------------------------------------------------------------------------
; P3-3 3.3: fcc locals live on the bank-0 HARDWARE stack — each function's
; prologue TSC-seeds the _fcc_fb frame base (S+1, bank 0).  crt0 no longer
; mallocs/seeds a software-stack region; that scaffolding is deleted.
;------------------------------------------------------------------------------

;------------------------------------------------------------------------------
; _crt0_start - entry point.  FGX1 header's entry offset must point here.
;------------------------------------------------------------------------------
_crt0_start     MX      %11
                REP     #$30
                MX      %00
                ; Loader's _Loader_StageArgs (process.s) pre-sets DBR to
                ; the binary's data bank (FGX1: same as PB; multi-bank
                ; FGX2: bank-of-n_data_segment, possibly != PB).  Do
                ; NOT PHK/PLB here — that would force DBR=PB and break
                ; multi-bank's seg0-code-reads-seg1-data invariant.

                JSR     _crt0_setup_argv            ; fills args.s globals

                ; main's argc, argv and envp have their places where a caller
                ; pushes them, and main fills them in itself (parse_stmt.c).
                ; Without this room they would be the kernel's frame.
                TSC
                SEC
                SBC     #2+4+4
                TCS
                JSR     main                        ; user code; A = exit status

                AND     #$00FF                      ; clamp to 8 bits
                JSL     SYS_TRAMP
                DFB     SYS_EXIT
@_crt0_safety   BRA     @_crt0_safety               ; SYS_EXIT does not return

;------------------------------------------------------------------------------
; _crt0_setup_argv - point args_argv and environ at the kernel's frame, and set
; args_argc, __progname and args_optind (BSD getopt convention: 1).
;
; Caller MX %00.  Clobbers A/X.
;------------------------------------------------------------------------------
_crt0_setup_argv MX     %00
                PHP
                REP     #$30
                MX      %00

                ; We entered via JSR (2 bytes) and PHP (1), and argc is above.
                TSC
                CLC
                ADC     #3+1                    ; X = argc in the kernel's frame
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
@ls_named       PLP
                RTS
