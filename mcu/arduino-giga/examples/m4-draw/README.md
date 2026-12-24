# M4 draw console

Dual-core GNU as example for the Arduino GIGA R1 WiFi and Display Shield.

The Cortex-M7 uses the existing Arduino/Mbed display initialization and
USB CDC. After setting a black background and cleaning/invalidating its
framebuffer cache, it relays complete ASCII lines through D2 shared SRAM.
The Cortex-M4 validates commands, parses colors and coordinates, and writes
the RGB565 framebuffer itself. M7 no longer writes framebuffer pixels after
the handover. M4 uses aligned 32-bit read/modify/write for individual pixels
and 32-bit writes for clear. The LTDC scans the same framebuffer continuously.
There is no hardware UART connection and no GFB2 protocol in this example.

## Build and run

Use the same imported M7 libraries and toolchain as fetch-display.
If the libraries live in the main worktree, pass its absolute lib directory.

    make GIGA_LIBDIR="$HOME/Projects/asm-arduino-giga/lib" check
    make download-m7
    make download-m4
    make GIGA_LIBDIR="$HOME/Projects/asm-arduino-giga/lib" flash-run

Both CPU images are replaced and read-back verified. Keep the two firmware
backups before flashing. No option bytes are changed.

    python3 scripts/console.py --port /dev/ttyACM0

Alternatively use picocom with local echo:

    picocom --echo -b 115200 /dev/ttyACM0

Type commands followed by Enter:

    clear
    pixel white,400,240
    line red,0,0,800,480
    rect green,20,20,200,140
    fillrect blue,30,30,190,130
    square white,230,30,120
    fillsquare cyan,240,40,100
    circle yellow,470,110,80
    fillcircle magenta,680,110,70
    triangle red,100,240,20,430,200,430
    filltriangle green,350,240,250,430,450,430
    text white,500,300,3,Hello, GIGA!

## Commands

| Command | Parameters after color | Semantics |
|---------|------------------------|-----------|
| clear | none (no color either) | black entire display |
| pixel | x,y | single pixel |
| line | x1,y1,x2,y2 | inclusive Bresenham segment |
| rect / fillrect | x1,y1,x2,y2 | inclusive opposite corners, either order |
| square / fillsquare | x,y,side | top-left and side length in pixels |
| circle / fillcircle | cx,cy,radius | center and radius in pixels |
| triangle / filltriangle | x1,y1,x2,y2,x3,y3 | three vertices in any order |
| text | x,y,scale,message | 5x7 ASCII text, transparent background |

Square side 1..800, circle radius 0..800, text scale 1..16.
A side of 1 or a radius of 0 draws one pixel. Outline circles use the
integer midpoint algorithm; filled circles use the exact integer disk.
Filled triangles use oriented edge functions, include the boundary, and
render collinear vertices as their outline. Glyph advance is 6 times the
scale. Text supports all printable ASCII (including spaces and commas);
it is clipped at the right/bottom and does not wrap.
The original 5x7 glyphs are stored in include/font5x7.inc (665 bytes).

Commands return OK or ERR; CR, LF and CRLF are accepted. Input is case-sensitive,
with no whitespace except the single space following the operation and literal
spaces within the final text message. Colors: red, green, blue, white, black,
yellow, cyan, magenta. Empty input is ignored.
A command that exceeds 95 ASCII bytes is discarded. A mailbox timeout (15 s)
returns ERR timeout and requires a reset before another command.

Screen coordinates are landscape 800 x 480, origin top left. Valid pixel
indices are 0..799 and 0..479. For convenience the terminal boundaries 800
and 480 are accepted and clamped to 799 and 479. Other out-of-range explicit
coordinates are rejected before any pixels are modified. Shapes that extend
past the screen (e.g. circles or text near an edge) are clipped. Sizes and
radii are not clamped like coordinates. Lines include both endpoints;
endpoint order is canonicalized so drawing in reverse yields identical pixels.
The native 480 x 800 framebuffer is addressed by x_native = 479 - y,
y_native = x. A native 800 x 480 framebuffer is also supported.
Filled rectangular regions are transformed to native coordinates and written
in contiguous 32-bit words when aligned, with neighboring pixels preserved
at unaligned edges. All calculations run on the M4; the laptop only sends text.

## Verification

    python3 scripts/test_model.py

The reference model checks syntax, bounds, reversed lines, rectangles, circles,
triangles, font glyphs, both native coordinate mappings, atomic rejection of
invalid commands and word-edge preservation. It does not execute MCU instructions.

Optional actual ARM firmware comparison using QEMU user-mode and GNU ARM binutils:

    python3 scripts/test_firmware.py

For the Arduino bundled GNU toolchain:

    python3 scripts/test_firmware.py --cross "$HOME/.arduino15/packages/arduino/tools/arm-none-eabi-gcc/7-2017q4/bin/arm-none-eabi-"

The harness maps synthetic SDRAM and the mailbox at their normal addresses,
calls the actual assembly command parser and drawing routines, and compares
statuses and all pixels against the reference renderer for both geometries.
It requires qemu-arm and the target GNU assembler/linker. **Never flash the
Linux test harness.** It does not simulate real cache behavior, USB or LTDC.

The LLVM ARM assembler accepted the updated M4 modules, M7 relay and test
harness; Python reference tests passed. The QEMU comparison and complete
GNU toolchain build and hardware tests are pending in the target environment.
Scanout can exhibit tearing during drawing or clear; no vsync guarantee.
