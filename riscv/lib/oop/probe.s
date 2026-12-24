# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Check bit callbacks, change flag, slot identity and aligned stack.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "oop/bit.inc"
    .section .data
    bit_object sample
counts:
    .word   0, 0, 0
    .section .text
    .p2align 2
# Exercise all five methods and repeated assignment. Exit 1 for
# any callback count, value, stack or change flag disagreement.
    .global _start
    .type   _start, @function
_start:
    mv      s1, sp
    li      s2, 42
    bit_bind sample, on_changed, changed
    bit_bind sample, on_set, set_hook
    bit_bind sample, on_reset, reset_hook
    bit_call sample, bit_set
    beqz    a1, .Lbad
    beqz    a0, .Lbad
    bit_call sample, bit_set
    bnez    a1, .Lbad
    bit_call sample, bit_reset
    beqz    a1, .Lbad
    bnez    a0, .Lbad
    li      a1, 1
    bit_call sample, bit_load
    beqz    a1, .Lbad
    bit_call sample, bit_invert
    beqz    a1, .Lbad
    bit_call sample, bit_get
    bnez    a0, .Lbad
    bne     sp, s1, .Lbad
    li      t6, 42
    bne     s2, t6, .Lbad
    lla     t0, counts
    lw      a1, 0(t0)
    lw      a2, 4(t0)
    lw      a3, 8(t0)
    li      t6, 4
    bne     a1, t6, .Lbad
    li      t6, 3
    bne     a2, t6, .Lbad
    li      t6, 2
    beq     a3, t6, .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Verify a0 and destroy volatile arguments on return.
    .macro  hook name, offset
    .type   \name, @function
\name:
    lla     t0, sample
    bne     a0, t0, .Lbad
    mv      t0, sp
    andi    t5, t0, 15
    bne     t5, zero, .Lbad
    lla     t0, counts
    lw      a1, \offset(t0)
    addi    a1, a1, 1
    sw      a1, \offset(t0)
    li      a0, -1
    li      a1, -1
    ret
    .size   \name, .-\name
    .endm
    hook    changed, 0
    hook    set_hook, 4
    hook    reset_hook, 8

    .section .note.GNU-stack,"",@progbits
