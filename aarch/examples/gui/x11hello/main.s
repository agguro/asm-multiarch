// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Source:       nasm-archive/examples/X11/x11hello.asm
// Description:  Read Xlib screen fields, draw on Expose and quit on KeyPress.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    EXPOSURE_MASK, 1 << 15
    .equ    KEY_PRESS_MASK, 1
    .equ    EXPOSE, 12
    .equ    KEY_PRESS, 2

    .include "macros/xlib.inc"
    .equ    EVENT_SIZE, 24 * 8          // XEvent includes long pad[24]

    .section .rodata
.Lmessage:
    .ascii  "Hello, World!"
    .equ    LENGTH, .-.Lmessage
.Ltitle:
    .asciz  "X11 Hello"

    .section .text

    .p2align 2
// Use DISPLAY from the process environment. x19 display, x20 window,
// x21 display-owned GC. Exit zero on KeyPress, one if opening fails.
    .global _start
    .type   _start, %function
_start:
    mov     x0, xzr
    bl      XOpenDisplay
    cbz     x0, .Lunavailable
    mov     x19, x0
    xlib_default_screen
    ldr     x21, [x0, #SCREEN_DEFAULT_GC]
    ldr     x1, [x0, #SCREEN_ROOT]
    ldr     x7, [x0, #SCREEN_BLACK]
    ldr     x8, [x0, #SCREEN_WHITE]
    str     x8, [sp, #-16]!         // Argument nine, aligned stack
    mov     x0, x19
    mov     w2, #10
    mov     w3, #10
    mov     w4, #100
    mov     w5, #100
    mov     w6, #1
    bl      XCreateSimpleWindow
    add     sp, sp, #16
    mov     x20, x0
    mov     x0, x19
    mov     x1, x20
    adr     x2, .Ltitle
    bl      XStoreName
    mov     x0, x19
    mov     x1, x20
    mov     x2, #(EXPOSURE_MASK | KEY_PRESS_MASK)
    bl      XSelectInput
    mov     x0, x19
    mov     x1, x20
    bl      XMapWindow

    sub     sp, sp, #EVENT_SIZE
.Lnext:
    mov     x0, x19
    mov     x1, sp
    bl      XNextEvent
    ldr     w0, [sp]
    cmp     w0, #KEY_PRESS
    b.eq    .Lclose
    cmp     w0, #EXPOSE
    b.ne    .Lnext

// Redraw the square and fixed-length text for each exposure.
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    mov     w3, #20
    mov     w4, #20
    mov     w5, #10
    mov     w6, #10
    bl      XFillRectangle
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    mov     w3, #10
    mov     w4, #50
    adr     x5, .Lmessage
    mov     w6, #LENGTH
    bl      XDrawString
    b       .Lnext
.Lclose:
    add     sp, sp, #EVENT_SIZE
    mov     x0, x19
    bl      XCloseDisplay
    mov     x0, xzr
    b       .Lexit
.Lunavailable:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
