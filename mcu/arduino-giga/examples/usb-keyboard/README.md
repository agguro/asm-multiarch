# USB keyboard probe (Belgian AZERTY)

First hardware validation of a USB-A keyboard on the GIGA. The M7 hosts the
keyboard and reads USB HID reports through Arduino USBHostGiga. GNU-as code
in azerty.S translates physical HID usages to Belgian AZERTY Unicode.
The small Arduino sketch supplies USB transport, press-edge detection,
UTF-8 serial diagnostics and a 95-codepoint line buffer.

This is deliberately a separate example: it does not yet send keyboard
commands to the M4 drawing console. The USB-C serial port displays the
test output. M4 flash remains unchanged, and the M4 is not started by
this example's application. No framebuffer access.

## Build and hardware test

Prerequisites: Arduino CLI, installed Arduino Mbed GIGA core 4.6.0,
GNU ARM toolchain (Arduino package), git, dfu-util, picocom. USBHostGiga
is an experimental Arduino library with low-speed keyboard support.
Make fetches the pinned upstream revision into ignored build/ storage,
so a successful upstream build on this exact board package is still to
be demonstrated. The first dependency download needs network access.

    make check
    make backup
    make flash-run

Back up the current M7 before flashing. Connect the laptop to USB-C,
and connect the physical keyboard to USB-A. Never connect the board's
USB-A host socket directly to a laptop USB port.

    picocom -b 115200 /dev/ttyACM0

Type AZERTY, Shift+number row, AltGr+2, punctuation and Enter on the
physical keyboard. The USB-C serial monitor reports HID usage, modifier
mask and Unicode codepoint; Enter shows the accumulated input line.
Backspace edits this line, Escape clears it. USB-C input is not the
keyboard source.

Caps Lock is local software state (no LED control). The layout includes
ASCII, common accented Belgian characters, printable AltGr combinations
and keypad digits. Dead keys are emitted as literal accents, not composed;
no auto-repeat, Num Lock handling or full AltGr/Shift+AltGr repertoire.
Report protocol compatibility and reconnect behavior require hardware
testing. The M4 console currently accepts ASCII, not UTF-8.

## Restore M4 drawing demo

    cd ../m4-draw
    make GIGA_LIBDIR="$HOME/Projects/asm-arduino-giga/lib" flash-m7-run

Or restore the saved keyboard-example M7 backup using the existing DFU
script's write-m7 command. This reuses the already installed M4 image.

## Tests

    make test

The ARM decoder was assembled using LLVM; the Python test validates
keymap and modifier behavior, not execution of the actual ARM code.
Arduino CLI compile/link and physical USB test remain pending on tux.

Upstream transport: https://github.com/arduino-libraries/USBHostGiga
Board USB guide: https://docs.arduino.cc/tutorials/giga-r1-wifi/giga-usb/
