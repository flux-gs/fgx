*==============================================================================
*  cardmcu.link.s - Merlin32 link file for the cardmcu.mod module.
*  Output: a flat binary containing the FGXM header + text.  Registers
*  /dev/crypto on load (mod_init), if the A2FPGA card is there.
*==============================================================================

            TYP    $06                       ; ProDOS BIN
            DSK    cardmcu                   ; output filename
            ORG    $050000

            ASM    cardmcu.s
            SNA    CardmcuModule
