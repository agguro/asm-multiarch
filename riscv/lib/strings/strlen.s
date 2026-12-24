# =============================================================================
# Project:      asm-linux-maintenance
# File:         strlen.s
# Description:  Peel to eight-byte alignment before a parallel zero-byte test.
# Architecture: RISC-V 64 | Linux RV64GC LP64D little endian
# =============================================================================

    .section .text
    .p2align 2

# strlen accepts a NUL-terminated string in a0 and returns its byte
# length excluding NUL in a0. The final aligned word must be readable.
# No writes or error return. Clobber t0-t5.
    .global strlen
    .type   strlen, @function
strlen:
    mv      t0, a0
.Lpeel:
    andi    t1, t0, 7
    beqz    t1, .Lmasks
    lbu     t1, 0(t0)
    beqz    t1, .Ldone
    addi    t0, t0, 1
    j       .Lpeel
.Lmasks:
    li      t2, 0x0101010101010101
    slli    t3, t2, 7
.Lscan:
    ld      t1, 0(t0)
    sub     t4, t1, t2
    not     t5, t1
    and     t4, t4, t5
    and     t4, t4, t3
    bnez    t4, .Llocate
    addi    t0, t0, 8
    j       .Lscan
.Llocate:
    # Only the lowest match is reliable after borrow propagation.
    andi    t1, t4, 128
    bnez    t1, .Ldone
    srli    t4, t4, 8
    addi    t0, t0, 1
    j       .Llocate
.Ldone:
    sub     a0, t0, a0
    ret
    .size   strlen, .-strlen

    .section .note.GNU-stack,"",@progbits
