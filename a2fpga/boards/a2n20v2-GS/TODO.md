# A2N20v2 TODO

## High Priority

- [ ] Investigate the timing of bus sampling in `apple_bus.sv` - some IIgs systems have sporadic issues with garbage data, specifically around when the data byte is sampled (likely too soon or too late)
        This problem started when we began denoising the ph1 clock signal which was necessary to get the Mockingboard implementation to pass mbaudit (https://github.com/tomcw/mb-audit)

## Medium Priority

- [ ] Hi-res and double hi-res on HDMI.  `iigs_capture` already keeps the pages;
        `mirror_720p` needs the renderer.
- [ ] Test Mockingboard audio output quality
- [ ] Add support for additional virtual slot cards

## Low Priority / Future

- [ ] The card's Ensoniq (DOC) output is full of static on a real IIgs.

- [ ] Improve Super Serial Card compatibility
- [ ] Document button functions (accent/accent reset behavior)
- [ ] Consider migrating proven features from Enhanced version

## Known Issues

- IIgs bus timing may cause sporadic garbage data on some systems (see High Priority)
- The 640x360 indexed mode uses an exact-2x path and has passed its
  hardware test.
- The indexed fill/copy blitter and sustained `BLITDEMO.SYSTEM` animation pass
  on a real IIgs. The transparent-copy `COLOR360.SYSTEM` `B`-key exercise and
  new `$C0BE[2]` card-HDMI-VBL status/pacing still need physical validation.
- The locked-by-default `$C0B0-$C0BF` guard is timing-clean in the FPGA build
  and covered by focused simulation, but still needs the real-IIgs ProDOS
  OPEN/READ/CLOSE regression test.

## Build Status

- Last verified build: 2026-12-12 (Gowin EDA 1.9.11.03 Education)
- Timing: all constraints met, 0 setup/hold violations; Fmax clk_sdram 142.5
  of 108 MHz, clk_logic 86.0 of 54, clk_pixel 98.2 of 74.25
- Resources: 8/46 BSRAM (18%), 9381/20736 logic (45%)
- Runs on a real IIgs (ROM 03): the text and SHR mirror and the 160x45 text
  console.
