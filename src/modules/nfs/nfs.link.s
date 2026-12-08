*==============================================================================
*  nfs.link.s - Merlin32 link file for nfs.mod, the NFS client.
*
*  Structurally identical to isofs.link.s.  The ORG's bank byte is the
*  ordinal $05: the module's own bank comes from modplace.s.
*==============================================================================

            TYP    $06                       ; ProDOS BIN
            DSK    nfs                       ; output filename
            ORG    $050000

            ASM    nfs.s
            SNA    NfsModule
