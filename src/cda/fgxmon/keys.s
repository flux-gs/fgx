*==============================================================================
* keys.s -- fgxmon's keyboard: the latch at $C000, cleared at $C010.  FGX's
* heartbeat reads the same latch, which is why fgxmon runs with interrupts
* masked.
*==============================================================================

; KeyWait -- the next key in A, high bit clear.
KeyWait         MX      %00
                SEP     #$20
                MX      %10
@k_w            LDAL    KBD
                BPL     @k_w
                STAL    KBDSTRB
                REP     #$20
                MX      %00
                AND     #$007F
                RTS
