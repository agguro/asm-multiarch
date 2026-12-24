# GIGA touchscreen drag

Stand-alone touch test, no PC required after flashing. A cyan 64x64
RGB565 square starts at (24,208) on a black 800x480 logical landscape
screen. Touch inside it, drag, and release: the square stays where you
left it. Touching outside the square never teleports it. The original
grab offset is retained and the entire square stays on-screen.

## Build and flash

Same Arduino Mbed GIGA 4.6.0 and GigaDisplay GFX dependencies as m4-draw.
No extra touch library is needed.

    make test
    make flash-run

The shared DFU script checks both images and verifies flash read-back.
No automatic backup. A red square signals GT911 initialization failure.

## Implementation

- M7 owns GT911 I2C via a thin Arduino Wire/GPIO ABI adapter, and
  initializes the display before passing ownership to M4.
- GNU-as reads GT911 module-switch register 0x804d, status 0x814e and
  the first contact at 0x814f. The only post-initialization register
  write is clearing runtime status. Factory configuration is not changed.
- No-ready reports are ignored; ready with zero contacts is release.
  Multiple contacts cancel capture until all fingers are lifted.
- Module-switch bit 6 selects between two known panel coordinate
  configurations: original landscape and alternate portrait. This is
  based on reported GIGA panel variants; physical verification is needed.
  Portrait raw coordinates map to (raw_y, 479-raw_x).
- M4 owns drag state, hit testing, clipping, old-square erase and draw.
  The shared m4-draw primitives map logical landscape to native framebuffer
  coordinates. M7 never writes the framebuffer after handover.
- D2 SRAM mailbox with cache-line separation, M4 completion acknowledgement
  and a bounded three-second producer timeout. Existing ELF overlap guard.

## Verification

Six host tests cover a reference drag model, coordinate mapping,
release, no-ready reports, multi-touch and the actual C++ adapter
against mocked Wire. Both GNU-as application sources were syntax-assembled
with LLVM ARM. Owner verified the full target build, flash, physical dragging and position
retention upon finger release on the GIGA Display Shield. Hardware PASS for
this tested panel; other panel variants remain unverified.

References: Arduino_GigaDisplayTouch 1.0.1 (board reset/address and polling);
ArduinoCore-mbed 4.6.0 Wire; GIGA panel coordinate variants discussed at
https://forum.arduino.cc/t/differences-between-giga-boards-shields/1388364 .
