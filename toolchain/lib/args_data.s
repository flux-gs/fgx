;==============================================================================
; args_data.s - what a program's start-up leaves for C (libc_start.s; crt0.s in
; the compiler's fixtures).  In the data segment: read through DBR.
;
; args_argv and environ are far pointers {offset16, bank, pad} to the vectors
; in the frame that the kernel laid on the bank-0 stack (include/loader.s), so
; there is no limit here but the kernel's.
;==============================================================================
args_argc       DA      0
args_optind     DA      0
args_optarg     DA      0
args_optopt     DA      0
__progname      DA      0
args_argv       DS      4,0
environ         DS      4,0
