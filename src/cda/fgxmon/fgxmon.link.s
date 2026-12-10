*==============================================================================
*  fgxmon.link.s - Merlin32 link file for the fgxmon desk accessory.
*  Output: an OMF load file of ONE segment, ProDOS type $B9 (a classic desk
*  accessory).  loadcda(8) relocates it, and refuses the SUPER INTERSEG records
*  Merlin32 writes between segments, so this names one.
*==============================================================================

            TYP    $B9
            DSK    fgxmon
            ASM    fgxmon.s
            SNA    fgxmon
