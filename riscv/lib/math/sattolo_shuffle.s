# =============================================================================
# Project:      asm-linux-maintenance
# File:         sattolo_shuffle.s
# Description:  Produce a single cycle using strictly earlier positions.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Shuffle a1 writable bytes at a0 in place. No access for lengths
# below two. No return value. Clobbers a2–a7, t0 and t6.
# Requires user access to the time CSR unless a test sample is supplied.
    .global sattolo_shuffle
    .type   sattolo_shuffle, @function
sattolo_shuffle:
    li      t6, 2
    bltu    a1, t6, .Ldone
    addi    a2, a1, -1
.Lstep:
    .ifdef  TEST_TICK
    li      a3, TEST_TICK
    .else
    rdtime  a3
    .endif
    srliw   a3, a3, 3               # Retain the original low-word sampling
    mv      a4, a2                  # j < i forces one cycle
    remu    a5, a3, a4
    add     t0, a0, a2
    add     a5, a0, a5
    lbu     a6, 0(t0)
    lbu     a7, 0(a5)
    sb      a7, 0(t0)
    sb      a6, 0(a5)
    addi    a2, a2, -1
    bne     a2, zero, .Lstep
.Ldone:
    ret
    .size   sattolo_shuffle, .-sattolo_shuffle

    .section .note.GNU-stack,"",@progbits
