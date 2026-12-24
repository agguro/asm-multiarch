# =============================================================================
# Project:      asm-linux-maintenance
# File:         u64toa.s
# Description:  Format decimal digits backwards using reciprocal multiplication.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# u64toa takes unsigned a0, writable buffer a1 and capacity a2.
# Return a0 = 0, a1 = first digit and a2 = length without a terminator.
# On overflow return 1, leaving any low digits at the end of the buffer.
# Clobbers a0-a7 and t0. Leaf with no stack or alignment requirements.
    .global u64toa
    .type   u64toa, @function
u64toa:
    .cfi_startproc
    add     a3, a1, a2
    mv      a4, a3
    li      a5, 0xcccccccccccccccd              # Ceiling of 2^67 / 10
    li      a6, 10
.Ldigit:
    beq     a4, a1, .Lshort
    mulhu   a7, a0, a5
    srli    a7, a7, 3               # Exact quotient for all unsigned inputs
    mul     t0, a7, a6
    sub     t0, a0, t0
    addi    t0, t0, '0'
    addi    a4, a4, -1
    sb      t0, 0(a4)
    mv      a0, a7
    bnez    a0, .Ldigit
    mv      a1, a4
    sub     a2, a3, a4
    ret
.Lshort:
    li      a0, 1
    ret
    .cfi_endproc
    .size   u64toa, .-u64toa

    .section .note.GNU-stack,"",@progbits
