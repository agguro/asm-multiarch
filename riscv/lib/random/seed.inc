# =============================================================================
# Project:      asm-linux-maintenance
# File:         seed.inc
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Select a supplied seed or combine clock fields.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    SYS_CLOCK_GETTIME, 113
    .equ    CLOCK_REALTIME, 0
    .section .bss
    .balign 8
seed:
    .skip   8
    .section .text
    .p2align 2
# a0 nonzero selects a fixed seed. Zero requests seconds XOR nanoseconds.
# Return the installed value, zero on clock failure. Clobbers a1 and a7.
    .global init_entropy
    .type   init_entropy, @function
init_entropy:
    bnez    a0, .Lsave
    addi    sp, sp, -16
    mv      a1, sp
    li      a0, CLOCK_REALTIME
    li      a7, SYS_CLOCK_GETTIME
    ecall
    bnez    a0, .Lfallback
    ld      a0, 0(sp)
    ld      a1, 8(sp)
    xor     a0, a0, a1
    j       .Lrelease
.Lfallback:
    li      a0, 0
.Lrelease:
    addi    sp, sp, 16
.Lsave:
    lla     a1, seed
    sd      a0, 0(a1)
    ret
    .size   init_entropy, .-init_entropy
