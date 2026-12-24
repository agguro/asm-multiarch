# =============================================================================
# Project:      asm-linux-maintenance
# File:         xlib.inc
# Source:       nasm-archive/examples/X11/x11hello.asm
# Description:  Access selected Xlib.h fields on Linux LP64.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

# Xlib.h on Linux LP64. Pointer alignment matters after private6,
# nformats, qlen and max_request_size in the XDisplay prefix.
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

# Borrow Display s1. Return its default Screen pointer in a0.
# The array index is a screen number, not an XID. Clobbers a1.
    .macro  xlib_default_screen
    lw      a0, DISPLAY_DEFAULT_SCREEN(s1)
    ld      a1, DISPLAY_SCREENS(s1)
    slli    a0, a0, 7               # Each Screen occupies 128 bytes
    add     a0, a1, a0
    .endm
