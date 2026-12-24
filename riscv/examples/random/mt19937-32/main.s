# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Agguro (2013), historical 32-bit Mersenne Twister demonstration.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Source:       http://www.math.sci.hiroshima-u.ac.jp/~m-mat/MT/emt.html
# =============================================================================

    .equ    state_size, 624
    .equ    displacement, 397
    .equ    multiplier, 0x6c078965
    .equ    matrix, 0x9908b0df
    .equ    mask_b, 0x9d2c5680
    .equ    mask_c, 0xefc60000
    .include "../mt_report.inc"

# Expand a0 into 624 dwords, reset index and twist once. These
# single-instance routines may change a0–a7, t0–t4 and t6.
    .type   Initialize, @function
Initialize:
    lla     a1, index
    sw      zero, 0(a1)
    lla     a1, state
    sw      a0, 0(a1)
    li      a2, 1
    li      a3, multiplier
.Lseed:
    srliw   t0, a0, 30
    xor     a0, a0, t0
    mulw    a0, a0, a3
    addw    a0, a0, a2
    slli    t2, a2, 2
    add     t2, t2, a1
    sw      a0, 0(t2)
    addi    a2, a2, 1
    li      t6, state_size
    bltu    a2, t6, .Lseed
    j       GenerateNumbers
    .size   Initialize, .-Initialize

# Twist in place. Wrapped indices read the newly updated words.
# Keep the historical 31-bit state mask after mixing.
    .type   GenerateNumbers, @function
GenerateNumbers:
    lla     a1, state
    li      a2, 0
    li      a3, state_size
    li      a4, matrix
.Ltwist:
    slli    t2, a2, 2
    add     t2, t2, a1
    lwu     a5, 0(t2)
    addi    a6, a2, 1
    remu    a6, a6, a3
    slli    t2, a6, 2
    add     t2, t2, a1
    lwu     a6, 0(t2)
    li      t3, 0x7fffffff
    and     a6, a6, t3
    li      t4, 0x80000000
    and     a5, a5, t4
    or      a5, a5, a6
    addi    a6, a2, displacement
    remu    a6, a6, a3
    slli    t2, a6, 2
    add     t2, t2, a1
    lwu     a0, 0(t2)
    andi    t0, a5, 1
    beqz    t0, .Leven
    xor     a0, a0, a4
.Leven:
    srli    t0, a5, 1
    xor     a0, a0, t0
    li      t3, 0x7fffffff
    and     a0, a0, t3
    slli    t2, a2, 2
    add     t2, t2, a1
    sw      a0, 0(t2)
    addi    a2, a2, 1
    bltu    a2, a3, .Ltwist
    ret
    .size   GenerateNumbers, .-GenerateNumbers

# Return the next tempered 31-bit result in a0. Index zero triggers
# a twist even on the first extraction immediately after Initialize.
    .type   ExtractNumber, @function
ExtractNumber:
    lla     t0, index
    lw      t1, 0(t0)
    bnez    t1, .Lread
    addi    sp, sp, -16
    sd      ra, 0(sp)
    call    GenerateNumbers
    lla     t0, index
    ld      ra, 0(sp)
    addi    sp, sp, 16
.Lread:
    lla     a1, state
    slli    t2, t1, 2
    add     t2, t2, a1
    lwu     a0, 0(t2)
    addi    t1, t1, 1
    li      t6, state_size
    remu    t1, t1, t6
    sw      t1, 0(t0)
    srli    t0, a0, 11
    xor     a0, a0, t0
    li      a2, mask_b
    slli    t0, a0, 7
    and     a2, a2, t0
    xor     a0, a0, a2
    li      a2, mask_c
    slli    t0, a0, 15
    and     a2, a2, t0
    xor     a0, a0, a2
    srli    t0, a0, 18
    xor     a0, a0, t0
    li      t3, 0x7fffffff
    and     a0, a0, t3
    ret
    .size   ExtractNumber, .-ExtractNumber

    .include "../mt_decimal.inc"
