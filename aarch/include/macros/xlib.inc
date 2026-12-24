// =============================================================================
// Project:      asm-linux-maintenance
// File:         xlib.inc
// Source:       nasm-archive/examples/X11/x11hello.asm
// Description:  Access selected Xlib.h fields on Linux LP64.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    // Xlib.h on Linux LP64. Pointer alignment matters after private6,
    // nformats, qlen and max_request_size in the XDisplay prefix.
    .equ    DISPLAY_DEFAULT_SCREEN, 224
    .equ    DISPLAY_SCREENS, 232
    .equ    SCREEN_SIZE, 128
    .equ    SCREEN_ROOT, 16
    .equ    SCREEN_DEFAULT_GC, 72
    .equ    SCREEN_WHITE, 88
    .equ    SCREEN_BLACK, 96
    .equ    DISPLAY_FD, 16
    .equ    SCREEN_WIDTH, 24
    .equ    SCREEN_HEIGHT, 28
    .equ    SCREEN_DEPTH, 56

// Borrow Display x19. Return its default Screen pointer in x0.
// The array index is a screen number, not an XID. Clobbers x1.
    .macro  xlib_default_screen
    ldr     w0, [x19, #DISPLAY_DEFAULT_SCREEN]
    ldr     x1, [x19, #DISPLAY_SCREENS]
    add     x0, x1, x0, lsl #7      // LP64 Screen has 128 bytes
    .endm
