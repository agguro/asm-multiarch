# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Iterative Fibonacci by Agguro (2013), through 128-bit overflow.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../timed.inc"
title:
    .ifdef  short_name
    .ascii  "Fibonaccinumbers - by Agguro - 2013\n"
    .else
    .ascii  "Fibonacci numbers (iteration) - by Agguro - 2013\n"
    .endif
title_end:
separator:
    .ascii  " : "
separator_end:
newline:
    .ascii  "\n"
newline_end:
count:
    .ascii  "Number of calculations: "
count_end:
elapsed:
    .ascii  "\nExecution time : "
elapsed_end:
suffix:
    .ascii  "s\n"
suffix_end:

    .section .text
    .p2align 2
# Linux entry. Report each unsigned 128-bit term before advancing.
# Exit zero at the first overflow or one on a clock or output error.
    .global _start
    .type   _start, @function
_start:
    literal title
    timestamp begin_time
    mv      s1, zero
    mv      s2, zero                # Current F(0) in s3:s2
    mv      s3, zero
    li      s4, 1                   # Previous F(-1) in s5:s4
    mv      s5, zero
.Lterm:
    number  s1
    literal separator
    number  s2, s3
    literal newline
    addi    s1, s1, 1
    mv      a0, s2
    mv      a1, s3
    mv      s2, s4
    mv      s3, s5
    mv      s4, a0
    mv      s5, a1
    add     s2, s2, s4
    sltu    t0, s2, s4
    add     s3, s3, s5
    bltu    s3, s5, .Loverflow
    add     s3, s3, t0
    bgeu    s3, t0, .Lterm
.Loverflow:
    timestamp end_time
report:
    literal count
    number  s1
    literal elapsed
    duration
    literal suffix
    mv      a0, zero
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
