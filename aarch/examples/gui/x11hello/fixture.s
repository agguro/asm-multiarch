// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Check Xlib drawing arguments and simulate two exposures.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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

// AAPCS64 doubles use volatile state. Reject incorrect window geometry,
// screen tokens or background in the first outgoing stack slot.
    .macro  expect reg, value
    cmp     \reg, #\value
    b.ne    .Linvalid
    .endm
    entry   XCreateSimpleWindow
    expect  x1, 301
    expect  w2, 10
    expect  w3, 10
    expect  w4, 100
    expect  w5, 100
    expect  w6, 1
    expect  x7, 304
    ldr     x8, [sp]
    expect  x8, 303
    mov     x0, #305
    ret
    .size   XCreateSimpleWindow, .-XCreateSimpleWindow

    entry   XStoreName
    expect  x1, 305
    mov     x0, x2
    adr     x1, title
    stp     x29, x30, [sp, #-16]!
    bl      strcmp
    ldp     x29, x30, [sp], #16
    cbnz    w0, .Linvalid
    ret
    .size   XStoreName, .-XStoreName

    entry   XSelectInput
    expect  x1, 305
    mov     x3, #0x8001
    cmp     x2, x3
    b.ne    .Linvalid
    ret
    .size   XSelectInput, .-XSelectInput

    entry   XMapWindow
    expect  x1, 305
    ret
    .size   XMapWindow, .-XMapWindow

// x1 points at a writable XEvent. Include an unrelated MapNotify.
    entry   XNextEvent
    adr     x2, index
    ldrb    w3, [x2]
    cmp     w3, #4
    b.hs    .Linvalid
    adr     x4, events
    ldrb    w4, [x4, x3]
    str     w4, [x1]
    add     w3, w3, #1
    strb    w3, [x2]
    ret
    .size   XNextEvent, .-XNextEvent

// Trace each rectangle with one byte and each string with its payload.
    entry   XFillRectangle
    expect  x1, 305
    expect  x2, 302
    expect  w3, 20
    expect  w4, 20
    expect  w5, 10
    expect  w6, 10
    adr     x1, title
    mov     x2, #1
    b       .Ltrace
    .size   XFillRectangle, .-XFillRectangle

    entry   XDrawString
    expect  x1, 305
    expect  x2, 302
    expect  w3, 10
    expect  w4, 50
    expect  w6, 13
    mov     x1, x5
    mov     w2, w6
.Ltrace:
    mov     x0, #1
    mov     x8, #64
    svc     #0
    ret
    .size   XDrawString, .-XDrawString

    .section .note.GNU-stack,"",%progbits
