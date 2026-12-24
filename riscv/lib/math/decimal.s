# =============================================================================
# Project:      asm-linux-maintenance
# File:         decimal.s
# Description:  Agguro's variable-width division by ten for timed math examples.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# decimal128 takes unsigned a1:a0 and a2 just past 39 writable bytes.
# Return the first digit in a0 and byte count in a1. No NUL. Clobber
# a0-a7, t0 and t1. Reserve four zero-extended base-2^32 limbs.
    .global decimal128
    .type   decimal128, @function
decimal128:
    .cfi_startproc
    slli    a3, a0, 32
    srli    a3, a3, 32
    srli    a4, a0, 32
    addi    sp, sp, -32
    sd      a3, 0(sp)
    sd      a4, 8(sp)
    .cfi_def_cfa_offset 32
    slli    a3, a1, 32
    srli    a3, a3, 32
    srli    a4, a1, 32
    sd      a3, 16(sp)
    sd      a4, 24(sp)
    mv      a0, a2
    li      a3, 10
.Ldigit:
    li      a4, 3
.Lskip:
    slli    t1, a4, 3
    add     t1, t1, sp
    ld      a5, 0(t1)
    bnez    a5, .Ldivide
    addi    a4, a4, -1
    bgez    a4, .Lskip
    bne     a0, a2, .Ldone
    li      a5, '0'                 # Input itself was zero
    addi    a0, a0, -1
    sb      a5, 0(a0)
    j       .Ldone
.Ldivide:
    mv      a6, zero
.Llimb:
    slli    t1, a4, 3
    add     t1, t1, sp
    ld      a5, 0(t1)
    slli    t0, a6, 32
    or      a7, a5, t0              # Bring down a limb below the remainder
    divu    t0, a7, a3
    remu    a6, a7, a3
    sd      t0, 0(t1)
    addi    a4, a4, -1
    bgez    a4, .Llimb
    addi    a6, a6, '0'
    addi    a0, a0, -1
    sb      a6, 0(a0)
    j       .Ldigit
.Ldone:
    sub     a1, a2, a0
    addi    sp, sp, 32
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   decimal128, .-decimal128

    .section .note.GNU-stack,"",@progbits
