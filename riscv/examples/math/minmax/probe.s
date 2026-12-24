# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Exercise the same scan object with synthetic lists.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
# Alternate entry. Read up to 32 bytes from a regular file. Report both
# signed results as 32-bit integers. Exit 1 on an I/O failure.
    .global probe
    .type   probe, @function
probe:
    addi    sp, sp, -32
    li      a0, STDIN
    mv      a1, sp
    li      a2, 32
    li      a7, SYS_READ
    ecall
    bltz    a0, .Lbad
    mv      a1, a0
    mv      a0, sp
    call    scan
    sw      a0, 0(sp)
    sw      a1, 4(sp)
    li      a0, STDOUT
    mv      a1, sp
    li      a2, 8
    li      a7, SYS_WRITE
    ecall
    li      t6, 8
    sub     a0, a0, t6
    snez    a0, a0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   probe, .-probe

    .section .note.GNU-stack,"",@progbits
