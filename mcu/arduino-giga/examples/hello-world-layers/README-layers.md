# Hello world — independent LTDC framebuffers

Run from the repository root after one-time configuration:

    ./configure.sh
    make -C examples/hello-world-layers check
    make -C examples/hello-world-layers flash-run

Both cores must be flashed together for this lab, since the mailbox
magic and shared-memory contract differ from the shared-buffer lab.
No extra libraries need to be imported.

M7 initializes the Arduino display driver, obtains the two physical
RGB565 framebuffers, validates their addresses and dimensions, clears
both and draws its text in the lower-address buffer (LTDC layer 1).
It cleans its D-cache, enables both hardware layers with color-key
black on layer 2, and starts M4 after publishing the layer-2 descriptor
in reserved D2 SRAM. M4 clears and draws exclusively in layer 2.
No software composition, RPC, framebuffer copying or buffer flipping.

The native 480 x 800 buffers each occupy 768000 bytes (750 KiB).
The text routine rotates the coordinates for landscape, without
changing the display timing or the physical buffer layout.
The initial owner of display hardware and SDRAM is still M7.
Black in layer 2 is transparent; other colors are opaque.
Do not use the Arduino display drawing or swap APIs after enabling
both layers, since those APIs assume ping-pong buffering.

The LTDC register offsets are from the ST STM32H747 CMSIS header.
This repository is source-only; hardware verification requires the GIGA
and its imported ArduinoCore-mbed 4.6.0 libraries.
