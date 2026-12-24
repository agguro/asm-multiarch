# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd_reverse.s
# Description:  Reverse double dabble with rotated or separate binary digits.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# All entries take valid packed decimal in low bits of a0 and return
# unsigned a0, preserving other integer registers.
    .global nibblebcd2bin
    .type   nibblebcd2bin, @function
nibblebcd2bin:
    andi    a0, a0, 15              # A single digit already has its value
    ret
    .size   nibblebcd2bin, .-nibblebcd2bin

# Separate demonstration for a shifted digit 0–12. Adding three sets
# bit 3 precisely for values at least five. Subtract two then one.
    .global nibblebcd2bin_adjust
    .type   nibblebcd2bin_adjust, @function
nibblebcd2bin_adjust:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    andi    a0, a0, 15
    addi    a1, a0, 3
    andi    a1, a1, 8
    srli    a1, a1, 2
    sub     a0, a0, a1
    srli    a1, a1, 1
    sub     a0, a0, a1
    ld      a1, 0(sp)
    addi    sp, sp, 16
    ret
    .size   nibblebcd2bin_adjust, .-nibblebcd2bin_adjust

# Save the low bit at the top of a 32-bit word on each rotation.
# The adjustment mask must exclude those saved binary bits.
    .macro  rotate_decode symbol, width, rounds, bias, mask
    .global \symbol
    .type   \symbol, @function
\symbol:
    addi    sp, sp, -32
    sd      a1, 0(sp)
    sd      a2, 8(sp)
    sd      a3, 16(sp)
    sd      a4, 24(sp)
    slli    a0, a0, (64-\width)
    srli    a0, a0, (64-\width)
    li      a1, \rounds
    li      a2, \bias
    li      a3, \mask
    slliw   a4, a0, (32-1)
    srliw   a0, a0, 1
    or      a0, a0, a4
.Lrotate\@:
    add     a4, a0, a2
    and     a4, a4, a3
    srli    a4, a4, 2
    sub     a0, a0, a4
    srli    a4, a4, 1
    sub     a0, a0, a4
    slliw   a4, a0, (32-1)
    srliw   a0, a0, 1
    or      a0, a0, a4
    addi    a1, a1, -1
    bne     a1, zero, .Lrotate\@
    slliw   a4, a0, (32-(31-\rounds))
    srliw   a0, a0, (31-\rounds)
    or      a0, a0, a4
    ld      a3, 16(sp)
    ld      a4, 24(sp)
    ld      a1, 0(sp)
    ld      a2, 8(sp)
    addi    sp, sp, 32
    ret
    .size   \symbol, .-\symbol
    .endm
    rotate_decode bytebcd2bin, 8, 4, 0x33, 0x88
    rotate_decode wordbcd2bin, 16, 10, 0x3333, 0x8888

# Eight digits occupy the high word after the first shift. Accumulate
# decoded bits below that word. The last three bits need no correction.
    .global dwordbcd2bin
    .type   dwordbcd2bin, @function
dwordbcd2bin:
    addi    sp, sp, -32
    sd      a1, 0(sp)
    sd      a2, 8(sp)
    sd      a3, 16(sp)
    sd      a4, 24(sp)
    slli    a0, a0, 32
    srli    a0, a0, 1
    li      a1, 24
    li      a2, 0x3333333300000000
    li      a3, 0x8888888800000000
.Lword:
    add     a4, a0, a2
    and     a4, a4, a3
    srli    a4, a4, 2
    sub     a0, a0, a4
    srli    a4, a4, 1
    sub     a0, a0, a4
    srli    a0, a0, 1
    addi    a1, a1, -1
    bne     a1, zero, .Lword
    srli    a0, a0, 7
    ld      a3, 16(sp)
    ld      a4, 24(sp)
    ld      a1, 0(sp)
    ld      a2, 8(sp)
    addi    sp, sp, 32
    ret
    .size   dwordbcd2bin, .-dwordbcd2bin

# Sixteen digits. Shift and OR transfer each low bit to the second register
# while the correction applies only to the remaining decimal digits.
    .global qwordbcd2bin
    .type   qwordbcd2bin, @function
qwordbcd2bin:
    addi    sp, sp, -32
    sd      a1, 0(sp)
    sd      a2, 8(sp)
    sd      a3, 16(sp)
    sd      a4, 24(sp)
    li      a1, 51
    li      a2, 0x3333333333333333
    li      a3, 0
.Ldouble:
    slli    a4, a0, 63
    srli    a3, a3, 1
    or      a3, a3, a4
    srli    a0, a0, 1
    add     a4, a0, a2
    li      a2, 0x8888888888888888
    and     a4, a4, a2
    li      a2, 0x3333333333333333
    srli    a4, a4, 2
    sub     a0, a0, a4
    srli    a4, a4, 1
    sub     a0, a0, a4
    addi    a1, a1, -1
    bne     a1, zero, .Ldouble
    slli    a0, a0, 61
    srli    a3, a3, 3
    or      a0, a0, a3
    srli    a0, a0, 10              # Align all 54 recovered bits
    ld      a3, 16(sp)
    ld      a4, 24(sp)
    ld      a1, 0(sp)
    ld      a2, 8(sp)
    addi    sp, sp, 32
    ret
    .size   qwordbcd2bin, .-qwordbcd2bin

    .section .note.GNU-stack,"",@progbits
