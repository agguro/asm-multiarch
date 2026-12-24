// =============================================================================
// Project:      asm-linux-maintenance
// File:         avx2_thread_bridge.s
// Description:  Unpack a POSIX thread argument block for the addition worker.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Input: x0 points to destination, left, right and count (four 64-bit words).
// Return NULL after filling the slice. Clobbers AAPCS64 volatile state.
    .global avx2_thread_bridge
    .type   avx2_thread_bridge, %function
avx2_thread_bridge:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    ldp     x2, x3, [x0, #16]
    ldp     x0, x1, [x0]
    bl      avx2_addarrays_float
    mov     x0, #0
    ldp     x29, x30, [sp], #16
    ret
    .size   avx2_thread_bridge, .-avx2_thread_bridge

    .section .note.GNU-stack,"",%progbits
