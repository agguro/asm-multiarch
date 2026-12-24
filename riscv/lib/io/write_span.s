# =============================================================================
# Project:      asm-linux-maintenance
# File:         write_span.s
# Description:  Drain a byte range across short and interrupted writes.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    EIO, 5
    .section .text
    .p2align 2

# a0 descriptor, a1 readable bytes and a2 count through SSIZE_MAX.
# Return count or negative errno in a0.
# a1 and a2 describe the remaining suffix. No syscall for zero count.
# Clobber a0-a4, a7 and t0. Linux preserves the saved fd across ecall.
    .global write_span
    .type   write_span, @function
write_span:
    mv      a3, a0
    mv      a4, a2
    beqz    a2, .Ldone
.Lretry:
    mv      a0, a3
    li      a7, SYS_WRITE
    ecall
    li      t0, -EINTR
    beq     a0, t0, .Lretry
    bltz    a0, .Lreturn
    beqz    a0, .Lshort
    add     a1, a1, a0
    sub     a2, a2, a0
    bnez    a2, .Lretry
.Ldone:
    mv      a0, a4
.Lreturn:
    ret
.Lshort:
    li      a0, -EIO
    ret
    .size   write_span, .-write_span

    .section .note.GNU-stack,"",@progbits
