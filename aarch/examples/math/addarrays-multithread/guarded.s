// =============================================================================
// Project:      asm-linux-maintenance
// File:         guarded.s
// Description:  Exercise broadcast and the pthread adapter on guarded records.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    OFFSET, 36
    .include "../arrays.inc"

    .section .text
    .p2align 2
// Receive x0 destination, x1 left, x2 right, x3 count from the probe.
// Initialize left and pass the four fields on the stack to the adapter.
    .type   kernel, %function
kernel:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x0, x1, [sp, #16]
    stp     x2, x3, [sp, #32]
    mov     x0, x1
    mov     x1, x3
    fmov    s0, #-3.25
    bl      generate_data
    add     x0, sp, #16
    bl      avx2_thread_bridge
    cbnz    x0, .Lbad
    ldp     x29, x30, [sp], #48
    ret
    .size   kernel, .-kernel
