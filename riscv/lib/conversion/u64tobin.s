# =============================================================================
# Project:      asm-linux-maintenance
# File:         u64tobin.s
# Description:  Write all 64 bits and a NUL, selecting a suffix for display.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# u64tobin takes unsigned a0, 65 writable bytes at a1 and mode a2.
# Return suffix pointer a0 and width a2. Modes are -1 for a width scan, zero
# for trimming during conversion, or a fixed width 1 through 64.
# Invalid mode returns NULL and zero without stores. Clobbers a0,
# a2-a7 and t6. Leaf with no stack or alignment requirements.
    .global u64tobin
    .type   u64tobin, @function
u64tobin:
    .cfi_startproc
    li      t6, -1
    bne     a2, t6, .Lvalidate
    mv      a3, a0
    li      a2, 0
.Lwidth:
    addi    a2, a2, 1               # At least one bit even for zero
    srli    a3, a3, 1
    bnez    a3, .Lwidth
.Lvalidate:
    li      t6, 64
    bgtu    a2, t6, .Linvalid
    mv      a3, a1
    li      a4, 64
    mv      a5, zero
    li      a6, '0'
.Lbit:
    srli    a7, a0, 63
    slli    a0, a0, 1
    add     a7, a7, a6
    sb      a7, 0(a3)
    addi    a3, a3, 1
    bnez    a5, .Lnext
    beq     a7, a6, .Lnext
    mv      a5, a4                  # Remaining width at the first one
.Lnext:
    addi    a4, a4, -1
    bne     a4, zero, .Lbit
    sb      zero, 0(a3)
    bnez    a2, .Lsuffix
    seqz    a2, a5
    add     a2, a2, a5
.Lsuffix:
    sub     a0, a3, a2
    ret
.Linvalid:
    mv      a0, zero
    mv      a2, zero
    ret
    .cfi_endproc
    .size   u64tobin, .-u64tobin

    .section .note.GNU-stack,"",@progbits
