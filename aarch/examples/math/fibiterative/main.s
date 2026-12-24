// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Iterative Fibonacci by Agguro (2013), through 128-bit overflow.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../timed.inc"
title:
    .ifdef  short_name
    .ascii  "Fibonaccinumbers - by Agguro - 2013\n"
    .else
    .ascii  "Fibonacci numbers (iteration) - by Agguro - 2013\n"
    .endif
    .equ    title_len, .-title
separator:
    .ascii  " : "
    .equ    separator_len, .-separator
newline:
    .ascii  "\n"
    .equ    newline_len, .-newline
count:
    .ascii  "Number of calculations: "
    .equ    count_len, .-count
elapsed:
    .ascii  "\nExecution time : "
    .equ    elapsed_len, .-elapsed
suffix:
    .ascii  "s\n"
    .equ    suffix_len, .-suffix

    .section .text
    .p2align 2
// Linux entry. Report each unsigned 128-bit term before advancing.
// Exit zero at the first overflow or one on a clock or output error.
    .global _start
    .type   _start, %function
_start:
    literal title
    timestamp begin_time
    mov     x19, xzr
    mov     x20, xzr                // Current F(0) in x21:x20
    mov     x21, xzr
    mov     x22, #1                 // Previous F(-1) in x23:x22
    mov     x23, xzr
.Lterm:
    number  x19
    literal separator
    number  x20, x21
    literal newline
    add     x19, x19, #1
    mov     x0, x20
    mov     x1, x21
    mov     x20, x22
    mov     x21, x23
    mov     x22, x0
    mov     x23, x1
    adds    x20, x20, x22
    adcs    x21, x21, x23
    b.cc    .Lterm                  // Discard the first wrapped sum
    timestamp end_time
report:
    literal count
    number  x19
    literal elapsed
    duration
    literal suffix
    mov     w0, wzr
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
