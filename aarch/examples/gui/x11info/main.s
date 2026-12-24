// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Derived From: Brian Hammond's connect.c, 2/9/96, via the NASM example.
// Source:       nasm-archive/examples/X11/x11info.asm
// Description:  Report the selected display, screen geometry and root depth.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
// Read DISPLAY from the process environment. x19 owns the connection,
// x20 borrows its screen. Exit 1 on open failure and 0 after reporting.
    .global _start
    .type   _start, %function
_start:
    mov     x0, xzr
    bl      XOpenDisplay
    cbz     x0, .Lunavailable
    mov     x19, x0
    xlib_default_screen
    mov     x20, x0
    mov     x0, xzr                 // XDisplayName expects a string or NULL
    bl      XDisplayName
    mov     x1, x0
    adr     x0, .Lreport
    ldr     w2, [x20, #SCREEN_WIDTH]
    ldr     w3, [x20, #SCREEN_HEIGHT]
    ldr     w4, [x19, #DISPLAY_FD]
    bl      printf
    ldr     w0, [x20, #SCREEN_DEPTH]
    bl      print_depth
    mov     x0, x19
    bl      XCloseDisplay
    mov     w0, wzr
    bl      exit
.Lunavailable:
    mov     w0, #1
    bl      exit
    .size   _start, .-_start

// Print root depth w0. Preserve the historical extra newline at depth
// one. Return the stdio result in w0. Volatile state changes.
    .type   print_depth, %function
print_depth:
    cmp     w0, #1
    b.ne    .Lcolored
    adr     x0, .Lmono
    b       puts
.Lcolored:
    mov     w1, w0
    adr     x0, .Lcolor
    b       printf
    .size   print_depth, .-print_depth

    .section .note.GNU-stack,"",%progbits
