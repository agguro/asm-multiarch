# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Stream unsigned words into leading-zero and circle routines.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

# Each 8-byte input produces two 8-byte words. Exit one on truncation
# or I/O failure. s0 preserves the original unsigned argument.
    .global _start
    .type   _start, @function
_start:
    addi    sp, sp, -16
.Lread:
    li      a0, STDIN
    mv      a1, sp
    li      a2, 8
    call    read_exact
    bnez    a0, .Lend
    ld      s0, 0(sp)
    mv      a0, s0
    call    nlz_bisect
    sd      a0, 0(sp)
    mv      a0, s0
    call    rotateLeft
    sd      a0, 8(sp)
    li      a0, STDOUT
    mv      a1, sp
    li      a2, 16
    call    write_span
    bgez    a0, .Lread
.Lend:
    li      t0, 1
    bne     a0, t0, .Lfail
    li      t0, 8
    sub     a0, t0, a2
    snez    a0, a0
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
