# =============================================================================
# Project:      asm-linux-maintenance
# File:         ipv4.s
# Description:  Bounded dotted decimal scan and three-rotation byte reversal.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Pass a terminated string in a0. Return a zero-extended address,
# first group high, or signed -1. Clobbers a1–a7, t0 and t6.
    .global ipv4_parse, IP2Hex
    .type   ipv4_parse, @function
    .type   IP2Hex, @function
ipv4_parse:
IP2Hex:
    li      a1, 0
.Lscan:
    add     t0, a0, a1
    lbu     a2, 0(t0)
    beqz    a2, .Llength
    addi    a1, a1, 1
    li      t6, 16
    bltu    a1, t6, .Lscan
    j       .Lerror
.Llength:
    li      t6, 7
    bltu    a1, t6, .Lerror
    add     a1, a0, a1              # Bound delimiter scans by the NUL
    li      a2, 4
    li      a3, 0
.Lgroup:
    mv      a4, a0
.Lfind:
    lbu     a5, 0(a4)
    beqz    a5, .Lsize
    li      t6, '.'
    beq     a5, t6, .Lsize
    addi    a4, a4, 1
    j       .Lfind
.Lsize:
    sub     a5, a4, a0
    addi    a5, a5, -1
    li      t6, 2
    bgtu    a5, t6, .Lerror
    li      a6, 0
.Ldigit:
    lbu     a7, 0(a0)
    addi    a0, a0, 1
    addi    a7, a7, -'0'
    li      t6, 9
    bgtu    a7, t6, .Lerror
    slli    t0, a6, 2
    add     a6, a6, t0
    slli    a6, a6, 1
    add     a6, a6, a7
    bltu    a0, a4, .Ldigit
    li      t6, 255
    bgtu    a6, t6, .Lerror
    slli    t0, a3, 8
    or      a3, a6, t0
    addi    a2, a2, -1
    beq     a0, a1, .Llast
    beqz    a2, .Lerror
    addi    a0, a0, 1               # Skip the dot without modifying it
    j       .Lgroup
.Llast:
    bnez    a2, .Lerror
    mv      a0, a3
    ret
.Lerror:
    li      a0, -1
    ret
    .size   IP2Hex, .-IP2Hex
    .size   ipv4_parse, .-ipv4_parse

# Reverse a0 in place. Rotate each low half by eight around the
# central halfword swap. a1 is scratch.
    .global ipv4_reverse, htond, ntohd
    .type   ipv4_reverse, @function
    .type   htond, @function
    .type   ntohd, @function
ipv4_reverse:
htond:
ntohd:
    .macro  swap_low_bytes
    srli    a1, a0, 8
    xor     a1, a0, a1
    andi    a1, a1, 255
    xor     a0, a0, a1
    slli    a1, a1, 8
    xor     a0, a0, a1
    .endm
    swap_low_bytes
    srliw   a1, a0, 16
    slli    a0, a0, 48
    srli    a0, a0, 32
    or      a0, a0, a1
    swap_low_bytes
    ret
    .size   ipv4_reverse, .-ipv4_reverse
    .size   htond, .-htond
    .size   ntohd, .-ntohd

    .section .note.GNU-stack,"",@progbits
