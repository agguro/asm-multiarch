# =============================================================================
# Project:      asm-linux-maintenance
# File:         merge_shuffle.s
# Description:  Recurse over halves then conditionally swap with the midpoint.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Shuffle a1 writable bytes at a0. No access below two bytes. No result.
# Uses a0–a6, t0, t1, t6 and 32 bytes per nontrivial range, O(log n) depth.
# Live timing samples require user access to the time CSR.
    .global merge_shuffle
    .type   merge_shuffle, @function
merge_shuffle:
    .cfi_startproc
.Lrecurse:
    li      t6, 2
    bltu    a1, t6, .Ldone
    addi    sp, sp, -32
    sd      ra, 8(sp)
    .cfi_adjust_cfa_offset 32
    .cfi_offset ra, -24
    sd      a0, 16(sp)
    sd      a1, 24(sp)
    srli    a1, a1, 1
    call    .Lrecurse
    ld      a0, 16(sp)
    ld      a1, 24(sp)
    srli    a2, a1, 1
    add     a0, a0, a2
    sub     a1, a1, a2     # Right half takes an odd extra byte
    call    .Lrecurse
    ld      a0, 16(sp)
    ld      a1, 24(sp)
    srli    a2, a1, 1
.Lmerge:
    addi    a1, a1, -1
    .ifdef  TEST_TICK
    li      a3, TEST_TICK
    .else
    rdtime  a3
    .endif
    andi    a3, a3, 1
    beqz    a3, .Lnext
    add     t0, a0, a2
    add     t1, a0, a1
    lbu     a4, 0(t1)
    lbu     a5, 0(t0)
    sb      a4, 0(t0)
    sb      a5, 0(t1)
.Lnext:
    bnez    a1, .Lmerge
    ld      ra, 8(sp)
    addi    sp, sp, 32
    .cfi_restore ra
    .cfi_adjust_cfa_offset -32
.Ldone:
    ret
    .cfi_endproc
    .size   merge_shuffle, .-merge_shuffle

    .section .note.GNU-stack,"",@progbits
