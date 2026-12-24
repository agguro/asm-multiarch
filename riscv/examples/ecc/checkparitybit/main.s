# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Two positions for a transmitted parity bit.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"

    .section .rodata
    .ifdef  high_bit
prefix:
    .ascii  "The parity bit is "
prefix_end:
negative:
    .ascii  "not "
negative_end:
    .section .data
answer:
    .ascii  "0.\n"
answer_end:
    .else
first:
    .ascii  "checking 01101110...\n"
first_end:
second:
    .ascii  "checking 01101111...\n"
second_end:
even_text:
    .ascii  "for parity variant EVEN: result: "
even_text_end:
odd_text:
    .ascii  "for parity variant ODD: result: "
odd_text_end:
right:
    .ascii  "data seems ok.\n"
right_end:
wrong:
    .ascii  "data is definitely wrong.\n"
wrong_end:
    .endif

    .macro  output name
    li      a0, STDOUT
    lla     a1, \name
    lla     a2, \name\()_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lerror
    .endm

    .macro  check value, variant, label
    output  \label
    li      a0, \value
    li      a1, \variant
    call    checkparitybit
    beqz    a0, 1f
    output  right
    j       2f
1:
    output  wrong
2:
    .endm

    .section .text
    .p2align 2
# Linux entry, no arguments. A mismatch is part of the demonstration.
# Only an output failure gives a nonzero process status.
    .global _start
    .type   _start, @function
_start:
    .ifdef  high_bit
    output  prefix
    li      a0, 0xe000000000000000
    .ifdef  odd
    li      a1, 1
    .else
    mv      a1, zero
    .endif
    call    checkparity63
    addi    a1, a1, '0'
    lla     a2, answer
    sb      a1, 0(a2)
    bnez    a0, .Lanswer
    output  negative
.Lanswer:
    output  answer
    .else
    output  first
    check   0x6e, 0, even_text
    check   0x6e, 1, odd_text
    output  second
    check   0x6f, 0, even_text
    check   0x6f, 1, odd_text
    .endif
    mv      a0, zero
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
