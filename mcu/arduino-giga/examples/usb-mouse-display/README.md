# USB mouse display

Connect a standard wired USB mouse to the GIGA R1 USB-A host port.
A white crosshair starts in the centre of the black screen (800 x 480
logical landscape). Both native framebuffer orientations are supported.

| Action | Result |
| --- | --- |
| Move | Move the white crosshair, clamped to the screen |
| Left press / drag | Stamp permanent green crosses at the pointer |
| Right press | Open a small informational context menu next to the pointer |
| Right release | Close the menu and restore all pixels underneath |
| Wheel up / down | Increase / decrease the crosshair radius by 2 pixels per detent |
| Middle press | Clear the drawing; keep the pointer visible |

The initial cross is 21 pixels long and 3 pixels thick. Radius is
limited to 2 through 20 pixels (5 through 41 pixels overall). Previously
stamped crosses retain their original sizes. Middle clear has priority;
the context menu suppresses drawing while right is held. The menu
remains anchored until released. Its labels are informational in this
version, not selectable actions.

## Architecture

- M7 initializes the display and runs the existing USBHostGiga USB stack.
- A minimal C++ ABI bridge exposes mouse reports to the M7 GNU-as relay.
- M7 sign-extends 8-bit relative x/y and wheel deltas and sends
  sequence-numbered messages through the D2 SRAM mailbox, with separate
  cache lines for request and acknowledgement.
- M4 integrates and clips coordinates, draws two RGB565 rectangles using
  the existing m4-draw GNU-as rasterizer, and acknowledges the request.
- Cursor and menu have separate save-under buffers in M4 D2 SRAM. The
  cursor is removed before changing the canvas or menu and then drawn
  last. Only aligned word SDRAM accesses are used, including restoration.
  The menu is rendered only when opened or after a clear while held.
- M4 is the sole framebuffer writer after initial ownership transfer.
- No laptop is needed for mouse processing. The USB-C connection is
  only required for development/flashing or powering the board.

USBHostGiga is pinned to 67f538de2a53f89199474b1f15ac9811a40f2d0e,
the same revision used by usb-keyboard. The build stages a separate copy
and corrects the HID callback to dispatch by device type rather than
calling both FIFO-consuming decoders. It also exposes the signed fourth
byte of a conventional ID-less mouse report as wheel movement, checking
the actual USB packet length to prevent stale deltas from short packets.
The original source is unchanged.

## Build and test

Requires the same Arduino CLI, GIGA core, GigaDisplay GFX library,
ARM GNU toolchain and dfu-util as the keyboard and m4-draw examples.

    make test
    make check
    make backup
    make flash-run

Both cores are replaced. The DFU script verifies flash readback.
If the previous program remains visible after DFU leave, press RST once.

Check that the crosshair starts in the middle, follows movement in all four
directions, stops at every screen edge without leaving trails, and:

- Scroll to both size limits.
- Draw green crosses at different sizes; move away and check they remain.
- Hold right over a drawing, move the cursor across the menu, then release.
  All previously drawn pixels must be restored.
- Press middle and verify that only the white cursor remains.
- Disconnect/reconnect the mouse.

## Verification status

The initial moving crosshair version was hardware-tested successfully by
the owner and merged in PR #12.

The new interaction version has eight passing host-side model tests, including
signed movement, both native orientations, clipping, zoom, stamp persistence,
overlapping menu restoration and clear. The actual patched upstream wheel
decoder was also tested with simulated 3- and 4-byte packets, and the M4/M7
assembly syntax was checked by LLVM. Full Arduino/GNU toolchain linking
and physical testing of the new interaction features are pending.

The wheel extension targets conventional ID-less HID reports with a fourth
signed wheel byte. Three-byte reports still move and click normally; mice
with other report layouts may require report-descriptor parsing. Multiple
devices, advanced reports and wireless receivers are not validated.
No mouse acceleration is applied. The existing upstream USB receive queue
can drop reports if it overflows.
