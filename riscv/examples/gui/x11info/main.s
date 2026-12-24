# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Derived From: Brian Hammond's connect.c, 2/9/96, via the NASM example.
# Source:       nasm-archive/examples/X11/x11info.asm
# Description:  Report the selected display, screen geometry and root depth.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/xlib.inc"
    .section .rodata
.Lreport:
    .ascii  "The display is %s\nWidth : %d\nHeight : %d\n"
    .asciz  "Connection number is %d\n"
.Lmono:
    .asciz  "You live in prehistoric times\n"
.Lcolor:
    .asciz  "You have got a coloured monitor with depth of %d\n"

    .section .text

    .p2align 2
# Read DISPLAY from the process environment. s1 owns the connection,
# s2 borrows its screen. Exit 1 on open failure and 0 after reporting.
    .global _start
    .type   _start, @function
_start:
    mv      a0, zero
    call    XOpenDisplay
    beqz    a0, .Lunavailable
    mv      s1, a0
    xlib_default_screen
    mv      s2, a0
    mv      a0, zero                # XDisplayName expects a string or NULL
    call    XDisplayName
    mv      a1, a0
    lla     a0, .Lreport
    lw      a2, SCREEN_WIDTH(s2)
    lw      a3, SCREEN_HEIGHT(s2)
    lw      a4, DISPLAY_FD(s1)
    call    printf
    lw      a0, SCREEN_DEPTH(s2)
    call    print_depth
    mv      a0, s1
    call    XCloseDisplay
    mv      a0, zero
    call    exit
.Lunavailable:
    li      a0, 1
    call    exit
    .size   _start, .-_start

# Print root depth a0. Preserve the historical extra newline at depth
# one. Return the stdio result in a0. Volatile state changes.
    .type   print_depth, @function
print_depth:
    li      t6, 1
    bne     a0, t6, .Lcolored
    lla     a0, .Lmono
    tail    puts
.Lcolored:
    mv      a1, a0
    lla     a0, .Lcolor
    tail    printf
    .size   print_depth, .-print_depth

    .section .note.GNU-stack,"",@progbits
