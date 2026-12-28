;==============================================================================
; libc_start_data.s - libc_start.s's scratch cells, in libc's core (shared
; libc SP3 spec, section 3).  libc_start.s runs from libc's bank, so its
; cells are ordinary core cells.
;==============================================================================
_ls_sigbit      DA      0
_ls_sigbitHi    DA      0
_ls_old         DA      0
_ls_oldHi       DA      0
