# =============================================================================
# Project:      asm-linux-maintenance
# File:         xlib.inc
# Source:       nasm-archive/examples/X11/x11hello.asm
# Description:  Access selected Xlib.h fields on Linux AMD64.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    # Xlib.h on Linux AMD64. Pointer alignment matters after private6,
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

# Macro:        xlib_default_screen
# Input:        r12 = live Display pointer.
# Output:       rax = pointer to the default Screen owned by this display.
# Clobbers:     Flags.
    .macro xlib_default_screen
    # ScreenOfDisplay indexes the array by screen number, not by XID.
    movl    DISPLAY_DEFAULT_SCREEN(%r12), %eax
    imulq   $SCREEN_SIZE, %rax, %rax
    addq    DISPLAY_SCREENS(%r12), %rax
    .endm
