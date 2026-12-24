# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       nasm-archive/examples/X11/x11hello.asm
# Description:  Read Xlib screen fields, draw on Expose and quit on KeyPress.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    EXPOSURE_MASK, 1 << 15
    .equ    KEY_PRESS_MASK, 1
    .equ    EXPOSE, 12
    .equ    KEY_PRESS, 2

    .include "macros/xlib.inc"
    .equ    EVENT_SIZE, 24 * 8      # XEvent includes long pad[24]

    .section .rodata
.Lmessage:
    .ascii  "Hello, World!"
.Lend_message:
.Ltitle:
    .asciz  "X11 Hello"

    .section .text

    .p2align 2
# Use DISPLAY from the process environment. s1 display, s2 window,
# s3 display-owned GC. Exit zero on KeyPress, one if opening fails.
    .global _start
    .type   _start, @function
_start:
    mv      a0, zero
    call    XOpenDisplay
    beqz    a0, .Lunavailable
    mv      s1, a0
    xlib_default_screen
    ld      s3, SCREEN_DEFAULT_GC(a0)
    ld      a1, SCREEN_ROOT(a0)
    ld      a7, SCREEN_BLACK(a0)
    ld      t0, SCREEN_WHITE(a0)
    addi    sp, sp, -16
    sd      t0, 0(sp)               # Background is argument nine
    mv      a0, s1
    li      a2, 10
    li      a3, 10
    li      a4, 100
    li      a5, 100
    li      a6, 1
    call    XCreateSimpleWindow
    addi    sp, sp, 16
    mv      s2, a0
    mv      a0, s1
    mv      a1, s2
    lla     a2, .Ltitle
    call    XStoreName
    mv      a0, s1
    mv      a1, s2
    li      a2, (EXPOSURE_MASK | KEY_PRESS_MASK)
    call    XSelectInput
    mv      a0, s1
    mv      a1, s2
    call    XMapWindow

    addi    sp, sp, -EVENT_SIZE
.Lnext:
    mv      a0, s1
    mv      a1, sp
    call    XNextEvent
    lw      a0, 0(sp)
    li      t6, KEY_PRESS
    beq     a0, t6, .Lclose
    li      t6, EXPOSE
    bne     a0, t6, .Lnext

# Redraw the square and fixed-length text for each exposure.
    mv      a0, s1
    mv      a1, s2
    mv      a2, s3
    li      a3, 20
    li      a4, 20
    li      a5, 10
    li      a6, 10
    call    XFillRectangle
    mv      a0, s1
    mv      a1, s2
    mv      a2, s3
    li      a3, 10
    li      a4, 50
    lla     a5, .Lmessage
    lla     a6, .Lend_message
    sub     a6, a6, a5
    call    XDrawString
    j       .Lnext
.Lclose:
    addi    sp, sp, EVENT_SIZE
    mv      a0, s1
    call    XCloseDisplay
    mv      a0, zero
    j       .Lexit
.Lunavailable:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
