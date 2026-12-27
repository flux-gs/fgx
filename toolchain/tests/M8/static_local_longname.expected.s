                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from static_local_longname.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT print_prompt_function_longname
print_prompt_function_longname            ENT
print_prompt_function_longname_stkok
                LDA     print_prompt_functio_sl0
                RTL
print_prompt_function_longname_FRAMESIZE   EQU     0
print_prompt_function_longname_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                FGX2_FARCALL print_prompt_function_longname
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
