# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show the original nibble and both Hamming codewords.
# Author:       Agguro, 2012
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    data_nibble, 0b1011
    .include "linux.inc"

    .section .data
line:
    .ascii  "Hammingcode demo by Agguro - 2012\nDatabits       : "
data_bits:
    .zero   4
    .ascii  "\nHamming(7,4)   : "
short_code:
    .zero   7
    .ascii  "\nhamming(8,4)   : "
extended:
    .zero   8
    .byte   10
line_end:

    .section .text
    .p2align 2
# Linux entry, no arguments. Retain the encoded byte in s1 while
# formatting both code lengths. Exit 1 on output failure, otherwise 0.
    .global _start
    .type   _start, @function
_start:
    li      a0, data_nibble
    call    hamming84
    mv      s1, a0
    li      a0, (data_nibble << 4)
    lla     a1, data_bits
    li      a2, 4
    call    write_bits
    mv      a0, s1
    lla     a1, short_code
    li      a2, 7
    call    write_bits
    mv      a0, s1
    lla     a1, extended
    li      a2, 8
    call    write_bits
    li      a0, STDOUT
    lla     a1, line
    lla     a2, line_end
    sub     a2, a2, a1
    call    write_span
    srli    a0, a0, 63
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Write a2 digits (1..8) from bit seven of a0 downwards at a1.
# Return a1 past the last digit. Clobber a0, a2 through a4.
    .type   write_bits, @function
write_bits:
    slli    a0, a0, 56
    li      a3, '0'
.Ldigit:
    srli    a4, a0, 63
    slli    a0, a0, 1
    add     a4, a3, a4
    sb      a4, 0(a1)
    addi    a1, a1, 1
    addi    a2, a2, -1
    bne     a2, zero, .Ldigit
    ret
    .size   write_bits, .-write_bits

    .section .note.GNU-stack,"",@progbits
