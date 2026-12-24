# =============================================================================
# Project:      asm-linux-maintenance
# File:         read_exact.s
# Description:  Accumulate short reads in a caller-owned record.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

# a0 descriptor, a1 writable bytes and a2 count through SSIZE_MAX.
# Return zero on completion, one on early EOF or negative errno in a0.
# a1 and a2 describe the remaining suffix. No syscall for zero count.
# Clobber a0-a4, a7 and t0. Linux preserves the saved fd across ecall.
    .global read_exact
    .type   read_exact, @function
read_exact:
    mv      a3, a0
    beqz    a2, .Ldone
.Lretry:
    mv      a0, a3
    li      a7, SYS_READ
    ecall
    li      t0, -EINTR
    beq     a0, t0, .Lretry
    bltz    a0, .Lreturn
    beqz    a0, .Lshort
    add     a1, a1, a0
    sub     a2, a2, a0
    bnez    a2, .Lretry
.Ldone:
    mv      a0, zero
.Lreturn:
    ret
.Lshort:
    li      a0, 1
    ret
    .size   read_exact, .-read_exact

    .section .note.GNU-stack,"",@progbits
