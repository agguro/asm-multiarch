# =============================================================================
# Project:      asm-linux-maintenance
# File:         hamming.s
# Author:       Agguro, 2012 (original example)
# Description:  Encode four bits with Hamming checks and overall even parity.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Source:       http://users.cis.fiu.edu/~downeyt/cop3402/hamming.html
# =============================================================================

    .section .text
    .p2align 2
# hamming84 takes the low nibble of a0. Return the zero-extended code
# in a0, seven-bit code in bits 7..1 and overall parity in bit zero.
# Clobbers a1 through a7, t0 and t6. Positions count from one at the left.
    .global hamming84
    .type   hamming84, @function
hamming84:
    slli    a0, a0, 60              # Feed data bits from the top
    li      a1, 1
    mv      a2, zero
.Lreserve:
    slli    a2, a2, 1               # Reserve position p for its check
    addi    a3, a1, -1
    beq     a3, zero, .Lnext
.Ldata:
    srli    t0, a0, 63
    slli    a0, a0, 1
    slli    a2, a2, 1
    or      a2, a2, t0              # Append the next payload bit
    addi    a3, a3, -1
    bne     a3, zero, .Ldata
.Lnext:
    slli    a1, a1, 1
    li      t6, 8
    bltu    a1, t6, .Lreserve

# For each p, collect p bits and skip p bits starting at position p.
# Keep the original placeholder word in a2 and fill the result in a0.
    mv      a0, a2
    li      a1, 1
    li      a7, 7
.Lposition:
    mv      a3, a1
    mv      a4, zero
.Lcollect:
    mv      a5, a1
.Lbit:
    sub     a6, a7, a3
    srl     a6, a2, a6
    xor     a4, a4, a6              # Low bit accumulates group parity
    addi    a3, a3, 1
    addi    a5, a5, -1
    bne     a5, zero, .Lbit
    add     a3, a3, a1
    li      t6, 7
    bleu    a3, t6, .Lcollect
    andi    a4, a4, 1
    sub     a6, a7, a1
    sll     a4, a4, a6
    or      a0, a0, a4
    slli    a1, a1, 1
    li      t6, 8
    bltu    a1, t6, .Lposition

# Extend the seven-bit result with its parity so the full byte is even.
    srli    t0, a0, 4
    xor     a1, a0, t0
    srli    t0, a1, 2
    xor     a1, a1, t0
    srli    t0, a1, 1
    xor     a1, a1, t0
    andi    a1, a1, 1
    slli    t0, a0, 1
    or      a0, a1, t0
    ret
    .size   hamming84, .-hamming84

    .section .note.GNU-stack,"",@progbits
