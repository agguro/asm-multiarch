# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Check unaligned reads, guard bytes and partial-register return.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
# Linux entry, no arguments. Return 1 on any mismatch, else 0.
# s1 tracks the expected code unit and s2 the unaligned address.
    .global _start
    .type   _start, @function
_start:
    addi    sp, sp, -16
    li      a0, 0xa5
    sb      a0, 0(sp)
    li      a0, 0x5a
    sb      a0, 3(sp)
    mv      s1, zero
    addi    s2, sp, 1
.Lunit:
    sb      s1, 0(s2)
    srli    a0, s1, 8
    sb      a0, 1(s2)
    mv      a0, s2
    call    getunicode
    bne     a0, s1, .Lfailed
    lbu     a1, 0(s2)
    lbu     a2, 1(s2)
    slli    a2, a2, 8
    or      a1, a1, a2
    bne     a1, s1, .Lfailed
    lbu     a1, 0(sp)
    li      t6, 0xa5
    bne     a1, t6, .Lfailed
    lbu     a1, 3(sp)
    li      t6, 0x5a
    bne     a1, t6, .Lfailed
    addi    s1, s1, 1
    li      t6, 65536
    bltu    s1, t6, .Lunit
    li      a0, 0x0123456789abcdef
    call    setunicode
    li      a1, 0x0123456789ab0047
    xor     a0, a0, a1
    snez    a0, a0
    j       .Lexit
.Lfailed:
    li      a0, 1
.Lexit:
    addi    sp, sp, 16
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
