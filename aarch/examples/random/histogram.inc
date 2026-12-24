// =============================================================================
// Project:      asm-linux-maintenance
// File:         histogram.inc
// Description:  Report 255 draws and nine one-byte frequency counters.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    samples, 255
    .section .bss
table:
    .skip   9
report:
    .skip   1024                    // 510 bytes of draws and <=270 of counts
    .section .rodata
heading:
    .ascii  "number of generated "
    .equ    heading_len, .-heading
separator:
    .ascii  "'s : "
    .equ    separator_len, .-separator

    .section .text
    .p2align 2
    .macro  append text
    adr     x1, \text
    mov     x2, #\text\()_len
1:
    ldrb    w3, [x1], #1
    strb    w3, [x20], #1
    subs    x2, x2, #1
    b.ne    1b
    .endm
// No arguments. x19 is the one-based counter base and x20 advances
// through the report. One write_span call returns status via bit 63.
    .global _start
    .type   _start, %function
_start:
    bl      initialize
    adr     x19, table-1
    adr     x20, report
    mov     w21, #samples
.Ldraw:
    mov     x0, #1
    mov     x1, #9
    bl      generate_random
    ldrb    w2, [x19, x0]
    add     w2, w2, #1
    strb    w2, [x19, x0]
    orr     w0, w0, #48
    strb    w0, [x20], #1
    subs    w21, w21, #1
    b.eq    .Lcounts
    mov     w0, #','
    strb    w0, [x20], #1
    b       .Ldraw
.Lcounts:
    mov     w0, #10
    strb    w0, [x20], #1
    mov     w21, #1
.Lline:
    append  heading
    mov     w0, w21
    bl      byte_decimal
    append  separator
    ldrb    w0, [x19, x21]
    bl      byte_decimal
    mov     w0, #10
    strb    w0, [x20], #1
    add     w21, w21, #1
    cmp     w21, #10
    b.lo    .Lline
    adr     x1, report
    sub     x2, x20, x1
    mov     w0, #STDOUT
    bl      write_span
    lsr     x0, x0, #63
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Input x0 lower and x1 upper within 1–9. Return the inclusive
// sample in x0. A zero remainder selects the upper endpoint.
    .type   generate_random, %function
generate_random:
    sub     x0, x0, #1
    sub     x1, x1, x0
    stp     x0, x1, [sp, #-32]!
    str     x30, [sp, #16]
    bl      next_word
    ldr     x30, [sp, #16]
    ldp     x1, x2, [sp], #32
    udiv    x3, x0, x2
    msub    x0, x3, x2, x0
    cmp     x0, #0
    csel    x0, x0, x2, ne
    add     x0, x0, x1
    ret
    .size   generate_random, .-generate_random

// Private helper appends w0 (0–255) at x20. Pack each new digit at
// the high end, then rotate the most significant digit into view.
    .type   byte_decimal, %function
byte_decimal:
    mov     w1, #10
    mov     x2, #0
    mov     w3, #0
.Lpack:
    udiv    w4, w0, w1
    msub    w5, w4, w1, w0
    orr     w5, w5, #48
    extr    x2, x5, x2, #8
    add     w3, w3, #1
    mov     w0, w4
    cbnz    w0, .Lpack
.Lemit:
    ror     x2, x2, #56
    strb    w2, [x20], #1
    subs    w3, w3, #1
    b.ne    .Lemit
    ret
    .size   byte_decimal, .-byte_decimal

    .section .note.GNU-stack,"",%progbits
