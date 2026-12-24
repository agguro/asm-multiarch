# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Check greeting pointer alignment, stability and complete bytes.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    PAYLOAD, 35
    .section .text
    .p2align 2
# Linux entry, no input. Emit the full fixture including padding.
# Exit 1 for an odd or changing pointer or failed output, otherwise 0.
    .global _start
    .type   _start, @function
_start:
    call    sayhello
    andi    t0, a0, 1
    bnez    t0, .Lfailed
    mv      s1, a0
    call    sayhello
    bne     a0, s1, .Lfailed
    mv      a1, a0
    li      a0, STDOUT
    li      a2, PAYLOAD
    call    write_span
    li      t6, PAYLOAD
    sub     a0, a0, t6
    snez    a0, a0
    j       .Lexit
.Lfailed:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
