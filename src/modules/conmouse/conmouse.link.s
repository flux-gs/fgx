*==============================================================================
*  conmouse.link.s - Merlin32 link file for the conmouse.mod module.
*  Output: a flat binary containing the FGXM header + text.  Finds mouse.mod on
*  load (mod_init) and has the mouse whenever no program does.
*==============================================================================

            TYP    $06                       ; ProDOS BIN
            DSK    conmouse                  ; output filename
            ORG    $050000

            ASM    conmouse.s
            SNA    ConmouseModule
