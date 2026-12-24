# =============================================================================
# Project:      asm-linux-maintenance
# File:         bit.s
# Description:  Single bit with indirect methods and three optional callbacks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "oop/bit.inc"
    .section .text
    .p2align 2
# Each method receives its own slot address in a0. BITGet changes
# only a0 and returns the current value without sending an event.
    .global BITGet
    .type   BITGet, @function
BITGet:
    lbu     a0, -bit_get(a0)
    ret
    .size   BITGet, .-BITGet

# Mutators return the new value in a0 and a change flag in a1.
# BITLoad expects zero or one in a1. Volatile registers may change.
    .global BITSet
    .type   BITSet, @function
BITSet:
    addi    a0, a0, -bit_set
    li      a1, 1
    j       .Lupdate
    .size   BITSet, .-BITSet

    .global BITReset
    .type   BITReset, @function
BITReset:
    addi    a0, a0, -bit_reset
    li      a1, 0
    j       .Lupdate
    .size   BITReset, .-BITReset

    .global BITLoad
    .type   BITLoad, @function
BITLoad:
    addi    a0, a0, -bit_load
    j       .Lupdate
    .size   BITLoad, .-BITLoad

    .global BITInvert
    .type   BITInvert, @function
BITInvert:
    addi    a0, a0, -bit_invert
    lbu     a1, 0(a0)
    xori    a1, a1, 1
    j       .Lupdate
    .size   BITInvert, .-BITInvert

# Save the instance and predicate across callbacks. A repeated load
# still sends its state event. Null slots skip the corresponding call.
    .type   .Lupdate, @function
.Lupdate:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      ra, 16(sp)
    mv      s1, a0
    lbu     a2, 0(a0)
    xor     s2, a1, a2
    beq     a1, a2, .Lnotify
    sb      a1, 0(a0)
    ld      t0, on_changed(a0)
    beqz    t0, .Lnotify
    jalr    t0
.Lnotify:
    mv      a0, s1
    lbu     a2, 0(a0)
    ld      t0, on_set(a0)
    bnez    a2, .Ldispatch
    ld      t0, on_reset(a0)
.Ldispatch:
    beqz    t0, .Lreturn
    jalr    t0
.Lreturn:
    lbu     a0, 0(s1)
    mv      a1, s2
    ld      ra, 16(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 32
    ret
    .size   .Lupdate, .-.Lupdate

    .section .note.GNU-stack,"",@progbits
