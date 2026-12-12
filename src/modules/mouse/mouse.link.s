*==============================================================================
*  mouse.link.s - Merlin32 link file for the mouse.mod module.
*  Output: a flat binary containing the FGXM header + text.  Registers
*  /dev/mouse on load (mod_init), the IIgs's ADB mouse as Firm_events.
*==============================================================================

            TYP    $06                       ; ProDOS BIN
            DSK    mouse                     ; output filename
            ORG    $050000

            ASM    mouse.s
            SNA    MouseModule
