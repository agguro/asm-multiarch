# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixture.s
# Description:  Check Xlib drawing arguments and simulate two exposures.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../display.inc"
    .section .rodata
title:
    .asciz  "X11 Hello"
events:
    .byte   12, 19, 12, 2
    .section .bss
index:
    .skip   1
    .section .text

# LP64D doubles use volatile state. Reject incorrect window geometry,
# screen tokens or background in the first outgoing stack slot.
    .macro  expect reg, value
    li      t6, \value
    bne     \reg, t6, .Linvalid
    .endm
    entry   XCreateSimpleWindow
    expect  a1, 301
    expect  a2, 10
    expect  a3, 10
    expect  a4, 100
    expect  a5, 100
    expect  a6, 1
    expect  a7, 304
    ld      a7, 0(sp)
    expect  a7, 303
    li      a0, 305
    ret
    .size   XCreateSimpleWindow, .-XCreateSimpleWindow

    entry   XStoreName
    expect  a1, 305
    mv      a0, a2
    lla     a1, title
    addi    sp, sp, -16
    sd      ra, 8(sp)
    call    strcmp
    ld      ra, 8(sp)
    addi    sp, sp, 16
    bnez    a0, .Linvalid
    ret
    .size   XStoreName, .-XStoreName

    entry   XSelectInput
    expect  a1, 305
    li      a3, 0x8001
    bne     a2, a3, .Linvalid
    ret
    .size   XSelectInput, .-XSelectInput

    entry   XMapWindow
    expect  a1, 305
    ret
    .size   XMapWindow, .-XMapWindow

# a1 points at a writable XEvent. Include an unrelated MapNotify.
    entry   XNextEvent
    lla     a2, index
    lbu     a3, 0(a2)
    li      t6, 4
    bgeu    a3, t6, .Linvalid
    lla     a4, events
    add     a4, a4, a3
    lbu     a4, 0(a4)
    sw      a4, 0(a1)
    addi    a3, a3, 1
    sb      a3, 0(a2)
    ret
    .size   XNextEvent, .-XNextEvent

# Trace each rectangle with one byte and each string with its payload.
    entry   XFillRectangle
    expect  a1, 305
    expect  a2, 302
    expect  a3, 20
    expect  a4, 20
    expect  a5, 10
    expect  a6, 10
    lla     a1, title
    li      a2, 1
    j       .Ltrace
    .size   XFillRectangle, .-XFillRectangle

    entry   XDrawString
    expect  a1, 305
    expect  a2, 302
    expect  a3, 10
    expect  a4, 50
    expect  a6, 13
    mv      a1, a5
    mv      a2, a6
.Ltrace:
    li      a0, 1
    li      a7, 64
    ecall
    ret
    .size   XDrawString, .-XDrawString

    .section .note.GNU-stack,"",@progbits
