*==============================================================================
*  random.link.s - Merlin32 link file for the random.mod module.
*  Output: a flat binary containing the FGXM header + text.  Registers
*  /dev/random on load (mod_init): NetBSD's arc4random.
*==============================================================================

            TYP    $06                       ; ProDOS BIN
            DSK    random                    ; output filename
            ORG    $050000

            ASM    random.s
            SNA    RandomModule
