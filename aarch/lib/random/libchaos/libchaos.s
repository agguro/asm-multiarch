// =============================================================================
// Project:      asm-linux-maintenance
// File:         libchaos.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Return a fixed 64-bit pattern to test provider interfaces.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Ignore the supplied seed in x0. This test double owns no state.
    .global init_entropy
    .type   init_entropy, %function
init_entropy:
    ret
    .size   init_entropy, .-init_entropy

// No arguments. Reading w0 yields CAFEBABE, x0 the entire sentinel.
// No other register or flag changes.
    .global get_random_number
    .type   get_random_number, %function
get_random_number:
    ldr     x0, =0xdeadbeefcafebabe
    ret
    .size   get_random_number, .-get_random_number

    .section .note.GNU-stack,"",%progbits
