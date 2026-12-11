# A2N20v2 TODO

## High Priority

- [ ] Investigate the timing of bus sampling in `apple_bus.sv` - some IIgs systems have sporadic issues with garbage data, specifically around when the data byte is sampled (likely too soon or too late)
        This problem started when we began denoising the ph1 clock signal which was necessary to get the Mockingboard implementation to pass mbaudit (https://github.com/tomcw/mb-audit)

## Medium Priority

- [ ] Verify all Apple II, //e, and IIgs graphics modes work correctly
- [ ] Test Mockingboard audio output quality
- [ ] Add support for additional virtual slot cards

## Low Priority / Future

- [ ] Improve Super Serial Card compatibility
- [ ] Document button functions (accent/accent reset behavior)
- [ ] Consider migrating proven features from Enhanced version
- [ ] Add scanline effect toggle via button

## Known Issues

- IIgs bus timing may cause sporadic garbage data on some systems (see High Priority)
- The dual-clock 640x400 E1-upload line-buffer modes have passed physical
  alternating and stacked tests on a real IIgs. The new cropped 640x360
  full-screen SHR modes still need physical validation; the 640x360 indexed
  mode uses a separate exact-2x path and has also passed its hardware test.
- The dual VGC/SHR pages now have a timing-clean SDRAM-backed prototype that
  reduces BSRAM use from 46/46 to 14/46. Stock-SHR passive capture now remains
  active while the `$C0B0-$C0BF` extension guard is locked; stock-SHR,
  progressive-SHR, and attribute-mode behavior still need physical validation
  on the card.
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

- Last verified build: 2026-07-25 (Gowin EDA 1.9.11.03 Education)
- Timing: All constraints met; 0 setup/hold violations and TNS 0.000
- Resources: 14/46 BSRAM (31%), 11652/20736 logic (57%)
- Hardware validation of the SDRAM-backed VGC pages is required before this
  build replaces the stable card image.
