# =============================================================================
# Project:      asm-linux-maintenance
# File:         signed_rotate.s
# Description:  Rotate a field below its sign bit while preserving higher bits.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# srol and sror take a0 value, a1 signed field width and a2 unsigned
# distance. Return a0 unchanged outside widths 2–64. Clobber a2–a7, t6.
    .global srol
    .type   srol, @function
srol:
    li      a3, 0
    j       .Lrotate
    .size   srol, .-srol

    .global sror
    .type   sror, @function
sror:
    li      a3, 1
    j       .Lrotate
    .size   sror, .-sror

# a3 selects right rotation. Reduce the distance modulo width minus one
# so large counts stay bounded and both nonzero shifts remain below 64.
    .type   .Lrotate, @function
.Lrotate:
    addi    a4, a1, -2
    li      t6, 62
    bgtu    a4, t6, .Ldone
    addi    a4, a1, -1
    remu    a2, a2, a4
    beqz    a2, .Ldone
    li      a5, -1
    sll     a5, a5, a4              # Mask for sign and all higher bits
    not     t6, a5
    and     a6, a0, t6
    and     a0, a0, a5
    sub     a7, a4, a2
    bnez    a3, .Lright
    mv      a3, a2
    mv      a2, a7
    j       .Lcombine
.Lright:
    mv      a3, a7
.Lcombine:
    sll     a7, a6, a3
    and     a7, a7, t6
    srl     a6, a6, a2
    or      a0, a0, a7
    or      a0, a0, a6
.Ldone:
    ret
    .size   .Lrotate, .-.Lrotate

    .section .note.GNU-stack,"",@progbits
