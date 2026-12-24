# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Pass a stream of 64-bit inputs through the local conversion.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

# Process entry. Read whole words from a regular file. Return the result
# words on stdout. Exit 0 at EOF or 1 for I/O and alignment errors.
    .global _start
    .type   _start, @function
_start:
    addi    sp, sp, -16
    mv      s1, sp
.Lread:
    li      a0, STDIN
    mv      a1, sp
    li      a2, 8
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 8
    bne     a0, t6, .Lerror
    ld      a0, 0(sp)
    call    convert_word
    bne     sp, s1, .Lerror
    sd      a0, 0(sp)
    li      a0, STDOUT
    mv      a1, sp
    li      a2, 8
    call    write_span
    li      t6, 8
    beq     a0, t6, .Lread
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
