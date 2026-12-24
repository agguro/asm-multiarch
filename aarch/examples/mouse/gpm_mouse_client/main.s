// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Echo keyboard input and report event types and signed positions.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
kind:
    .ascii  "Event Type: "
x_text:
    .ascii  " at x="
y_text:
    .ascii  " y="
newline:
    .byte   10

// Expand the historical backwards DIV loop. The largest event type has
// ten digits. Negate signed coordinates in a wider register before division.
    .macro  number
    adr     x1, digits+16
    mov     x9, x0
    cmp     x0, #0
    cneg    x0, x0, mi
    mov     x10, #10
1:
    udiv    x11, x0, x10
    msub    x12, x11, x10, x0
    add     w12, w12, #'0'
    strb    w12, [x1, #-1]!
    mov     x0, x11
    cbnz    x0, 1b
    tbz     x9, #63, 2f
    mov     w12, #'-'
    strb    w12, [x1, #-1]!
2:
    adr     x2, digits+16
    sub     x2, x2, x1
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbroken
    .endm
    .section .bss
digits:
    .skip   16

    .macro  on_key
    output  key, 1
    .endm
    .macro  on_event
    output  kind, 12
    ldr     w0, [x24, #12]
    number
    output  x_text, 6
    ldrsh   x0, [x24, #8]
    number
    output  y_text, 3
    ldrsh   x0, [x24, #10]
    number
    output  newline, 1
    .endm
    .include "../gpm.inc"
