# A2N20v2 TODO

## High Priority

- [ ] Investigate the timing of bus sampling in `apple_bus.sv` - some IIgs systems have sporadic issues with garbage data, specifically around when the data byte is sampled (likely too soon or too late)
        This problem started when we began denoising the ph1 clock signal which was necessary to get the Mockingboard implementation to pass mbaudit (https://github.com/tomcw/mb-audit)
- [ ] Constrain the SDRAM read data from the pins to its first register.  No
        timing check covers it, so its delay differs in every build.  Capturing
        it in the I/O cells fixes the delay but costs a cycle per read.
- [ ] Register the 640x360 and text renderer's scan-line decode (`cy_logic_r`
        in `indexed_framebuffer_720p.sv`).  It starts the slowest clk_logic
        path and the slowest request path into the SDRAM controller: 17.9 ns
        of the 18.5 ns there is, at the slow corner, and the SDC excludes that
        path from the timing report.

## Medium Priority

- [ ] Verify all Apple II, //e, and IIgs graphics modes work correctly
- [ ] Test Mockingboard audio output quality
- [ ] Add support for additional virtual slot cards

## Low Priority / Future

- [ ] The card's Ensoniq (DOC) output is full of static on a real IIgs.

- [ ] Improve Super Serial Card compatibility
- [ ] Document button functions (accent/accent reset behavior)
- [ ] Consider migrating proven features from Enhanced version
- [ ] Add scanline effect toggle via button

## Known Issues

- IIgs bus timing may cause sporadic garbage data on some systems (see High Priority)
- The 640x360 indexed mode uses an exact-2x path and has passed its
  hardware test.
- The SHR pages live in SDRAM.  Passive capture of stock SHR, with the
  `$C0B0-$C0BF` extension guard locked, is checked on a real IIgs, still and
  scrolling; `tests/shr_scroll_tb.sv` covers the memory time it needs.
- The five enhanced-text geometries, raw `$C800-$CFFF` upload aperture, and
  planar `$E1:2000-$9FFF` upload path (including the MouseText flags plane)
  still need physical validation with `TEXTMODE.SYSTEM` on a real IIgs.
- The indexed text overlay, transparent-background/eighth-column flags, and
  writable font aperture still need physical validation with
  `OVERLAY.SYSTEM` on a real IIgs.
- The indexed fill/copy blitter and sustained `BLITDEMO.SYSTEM` animation pass
  on a real IIgs. The transparent-copy `COLOR360.SYSTEM` `B`-key exercise and
  new `$C0BE[2]` card-HDMI-VBL status/pacing still need physical validation.
- The locked-by-default `$C0B0-$C0BF` guard is timing-clean in the FPGA build
  and covered by focused simulation, but still needs the real-IIgs ProDOS
  OPEN/READ/CLOSE regression test.

## Build Status

- Last verified build: 2026-12-11 (Gowin EDA 1.9.11.03 Education)
- Timing: all constraints met, 0 setup/hold violations; Fmax clk_sdram 115.2
  of 108 MHz, clk_logic 58.9 of 54, clk_pixel 79.9 of 74.25
- Resources: 11/46 BSRAM (24%), 12650/20736 logic (61%)
- Runs on a real IIgs (ROM 03): the SHR mirror and the 160x45 text console.
