# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Exercise square through the dynamic loader and verify s0 and s1.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

# Read regular file words and emit the low half of each product.
# Return one for short transfers or clobbered saved registers.
    .global _start
    .type   _start, @function
_start:
    addi    sp, sp, -16
    mv      s0, sp
    li      s1, 123
.Lread:
    li      a0, STDIN
    mv      a1, sp
    li      a2, 8
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t0, 8
    bne     a0, t0, .Lerror
    ld      a0, 0(sp)
    call    square@plt
    bne     sp, s0, .Lerror
    li      t0, 123
    bne     s1, t0, .Lerror
    sd      a0, 0(sp)
    li      a0, STDOUT
    mv      a1, sp
    li      a2, 8
    call    write_span
    li      t0, 8
    beq     a0, t0, .Lread
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
