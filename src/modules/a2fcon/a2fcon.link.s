*==============================================================================
*  a2fcon.link.s - Merlin32 link file for the A2FPGA console module.
*  Output: a flat binary containing the FGXM header + text.
*  The ORG here is DEAD: a2fcon.s sets its own from MODP_ORG (generated), and
*  the inner ORG is what governs.  See tools/gen_modplace.py.
*==============================================================================
            TYP    $06                       ; ProDOS BIN
            DSK    a2fcon                    ; output filename (no extension)
            ORG    $050000
            ASM    a2fcon.s
            SNA    A2fconModule
