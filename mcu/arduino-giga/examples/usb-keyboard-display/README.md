# Standalone USB keyboard text screen (Belgian AZERTY)

The USB-A physical keyboard is read by the M7, with the tested
USBHostGiga transport and the shared GNU-as AZERTY decoder. The M7
hands the display over to the M4 via the existing m4-draw mailbox.
The M4 renders every character, cursor and accent; M7 never writes
the framebuffer after the initial clear and cache handover.

**Only text is displayed.** Typing `clear`, `line red,0,0,800,480`
or any other string literally displays that text and never executes it.

## Build and run

The exact M4 firmware from examples/m4-draw (including text and fillrect
commands) must already be installed. If you have been using the keyboard
probe after testing m4-draw, the M4 has not been overwritten.

    make test
    make check
    make backup
    make flash-run

The build reuses the pinned USBHostGiga checkout and AZERTY assembly
from ../usb-keyboard. The Arduino GigaDisplay GFX library must be
installed in the Arduino CLI library directory (same library as the
existing display examples). Make stages the shared assembly includes
and M4 boot helper under build; only the M7 binary is flashed and verified.

Connect the physical keyboard to the GIGA USB-A host port and power the GIGA
through USB-C or an appropriate supply. No USB-C serial terminal connection
is required. The screen starts black with a white cursor. Type directly.

## Behavior

- 66 columns by 24 rows, 2x 5x7 glyphs, white on black.
- Enter: advance to next row; automatic wrap and upward scroll.
- Backspace: erase the previous cell, including across rows.
- Tab: four-column tab stops.
- Escape: clear the screen and home the cursor.
- Ordinary ASCII and common Belgian accented characters (é, è, à, ç, ù,
  etc.) displayed without replacing the existing M4 font.
- €, £, §, °, ², ³, µ and diaeresis have local glyph patterns drawn by M4.
- Unsupported Unicode appears as ?. No dead-key composition or typematic
  repeat; Caps Lock is software state as in the tested probe.
- If the initial M4 mailbox fails, the keyboard host is not started.
  On later mailbox failure drawing is disabled until reset.

This example does not change m4-draw or the original USB keyboard probe.
The two cores communicate via the previous protocol, with no framebuffer
transfers over USB. Input processing, screen-cell storage and positioning
run on M7; every actual glyph, fill and cursor is rasterized by M4.

## Verification

The mock-host C++ test executes the terminal state machine and checks
literal text, wrap, scroll, Backspace, Tab, accents, duplicate HID key
reports and mailbox errors. All emitted commands are checked against
the existing Python command parser. The shared assembly and M7 mailbox
bridge assembled with LLVM. Arduino CLI linking and combined hardware
testing remain pending. The mock test cannot establish display or USB
hardware behavior.

