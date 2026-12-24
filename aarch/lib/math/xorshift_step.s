// =============================================================================
// Project:      asm-linux-maintenance
// File:         xorshift_step.s
// Description:  Apply the UUID formatting demo’s three shifts to one sample.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Unsigned x0 to updated x0. Zero stays zero. No other clobbers.
// Every shift uses the newly updated state and discards bits beyond 64.
    .global xorshift_step
    .type   xorshift_step, %function
xorshift_step:
    eor     x0, x0, x0, lsl #13
    eor     x0, x0, x0, lsr #17
    eor     x0, x0, x0, lsl #5
    ret
    .size   xorshift_step, .-xorshift_step

    .section .note.GNU-stack,"",%progbits
