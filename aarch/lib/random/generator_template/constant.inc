// =============================================================================
// Project:      asm-linux-maintenance
// File:         constant.inc
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  The tui/pseudo_random/libchaos constant hook.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// No arguments or state. Only x0 changes.
    .global _do_math
    .type   _do_math, %function
_do_math:
    ldr     x0, =0xdeadbeefcafebabe
    ret
    .size   _do_math, .-_do_math
