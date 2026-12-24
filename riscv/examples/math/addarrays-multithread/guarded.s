# =============================================================================
# Project:      asm-linux-maintenance
# File:         guarded.s
# Description:  Exercise broadcast and the pthread adapter on guarded records.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    OFFSET, 36
    .include "../arrays.inc"

    .section .text
    .p2align 2
# Receive a0 destination, a1 left, a2 right, a3 count from the probe.
# Initialize left and pass the four fields on the stack to the adapter.
    .type   kernel, @function
kernel:
    addi    sp, sp, -48
    sd      ra, 8(sp)
    sd      a0, 16(sp)
    sd      a1, 24(sp)
    sd      a2, 32(sp)
    sd      a3, 40(sp)
    mv      a0, a1
    mv      a1, a3
    li      t0, 0xc0500000
    fmv.w.x fa0, t0
    call    generate_data
    addi    a0, sp, 16
    call    avx2_thread_bridge
    bnez    a0, .Lbad
    ld      ra, 8(sp)
    addi    sp, sp, 48
    ret
    .size   kernel, .-kernel
