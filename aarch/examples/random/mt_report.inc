// =============================================================================
// Project:      asm-linux-maintenance
// File:         mt_report.inc
// Description:  Agguro (2013), timed Mersenne Twister output in ten columns.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Source:       http://www.math.sci.hiroshima-u.ac.jp/~m-mat/MT/emt.html
// =============================================================================

    .equ    samples, 1000000
    .ifdef  wide
    .equ    width, 20
    .equ    word_bytes, 8
    .else
    .equ    width, 12
    .equ    word_bytes, 4
    .endif
    .equ    columns, 10

    .include "../../math/timed.inc"
title:
    .ifdef  wide
    .ascii  "Implementation of the 64 bits Mersenne Twister.\nby Agguro - Adapted\n"
    .else
    .ascii  "Implementation of the 32 bits Mersenne Twister.\nby Agguro - 2013\n"
    .endif
    .equ    title_len, .-title
elapsed:
    .ascii  "\nExecution time to generate and store 1000000 integers: "
    .equ    elapsed_len, .-elapsed
suffix:
    .ascii  "s\n"
    .equ    suffix_len, .-suffix

    .section .bss
    .balign 8
state:
    .skip   word_bytes*state_size
index:
    .skip   8
row:
    .skip   (width+1)*columns
    .balign 8
values:
    .skip   word_bytes*samples      // Keep short-range labels before this array

    .section .text
    .p2align 2
// No arguments. Measure only generation and storage. x19 walks the
// sample array, x20 counts draws then rows and x21 advances within a
// row. Exit with status one for a clock or output failure.
    .global _start
    .type   _start, %function
_start:
    literal title
    .ifdef  fixture
    mov     x0, #5489
    .else
    timestamp begin_time
    adr     x9, begin_time
    ldp     x0, x1, [x9]
    mul     x0, x0, x1              // Narrow Initialize consumes only w0
    .endif
    bl      Initialize
    timestamp begin_time
    adr     x19, values
    ldr     w20, =samples
.Ldraw:
    bl      ExtractNumber
    .ifdef  wide
    str     x0, [x19], #8
    .else
    str     w0, [x19], #4
    .endif
    subs    w20, w20, #1
    b.ne    .Ldraw
    timestamp end_time

    adr     x19, values
    ldr     w20, =(samples/columns)
.Lrow:
    adr     x21, row
    mov     w22, #columns
.Lfield:
    .ifdef  wide
    ldr     x0, [x19], #8
    .else
    ldr     w0, [x19], #4
    .endif
    bl      ConvertToDecimal
    mov     x3, #width
    subs    x3, x3, x2
    b.eq    .Lcopy
    mov     w4, #32
.Lspace:
    strb    w4, [x21], #1
    subs    x3, x3, #1
    b.ne    .Lspace
.Lcopy:
    ldrb    w4, [x1], #1
    strb    w4, [x21], #1
    subs    x2, x2, #1
    b.ne    .Lcopy
    mov     w4, #','
    strb    w4, [x21], #1
    subs    w22, w22, #1
    b.ne    .Lfield
    mov     w4, #10                 // Replace the last comma with LF
    strb    w4, [x21, #-1]
    adr     x1, row
    mov     x2, #((width+1)*columns)
    output
    subs    w20, w20, #1
    b.ne    .Lrow
    literal elapsed
    duration
    literal suffix
    mov     w0, #0
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start
