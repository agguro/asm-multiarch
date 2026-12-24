# =============================================================================
# Project:      asm-linux-maintenance
# File:         xorshift_step.s
# Description:  Apply the UUID formatting demo’s three shifts to one sample.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Unsigned a0 to updated a0. Zero stays zero. Clobbers t0.
# Every shift uses the newly updated state and discards bits beyond 64.
    .global xorshift_step
    .type   xorshift_step, @function
xorshift_step:
    slli    t0, a0, 13
    xor     a0, a0, t0
    srli    t0, a0, 17
    xor     a0, a0, t0
    slli    t0, a0, 5
    xor     a0, a0, t0
    ret
    .size   xorshift_step, .-xorshift_step

    .section .note.GNU-stack,"",@progbits
