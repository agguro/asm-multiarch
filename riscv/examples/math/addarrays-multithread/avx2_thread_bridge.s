# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx2_thread_bridge.s
# Description:  Unpack a POSIX thread argument block for the addition worker.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Input: a0 points to destination, left, right and count (four 64-bit words).
# Return NULL after filling the slice. Clobbers LP64D volatile state.
    .global avx2_thread_bridge
    .type   avx2_thread_bridge, @function
avx2_thread_bridge:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    ld      a2, 16(a0)
    ld      a3, 24(a0)
    ld      a1, 8(a0)
    ld      a0, 0(a0)
    call    avx2_addarrays_float
    li      a0, 0
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   avx2_thread_bridge, .-avx2_thread_bridge

    .section .note.GNU-stack,"",@progbits
