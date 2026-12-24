// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Demonstrate avx array addition with indexed output.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    count, 8
    .equ    OFFSET, 36
    .set    kernel, avx_addarrays

    .section .rodata
    .balign 64
array_a:
    .float 1.1, 2.2, 3.3, 4.4, 5.5, 6.6, 7.7, 8.8
array_b:
    .float 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0
fmt_header:
    .asciz "AVX Results:\n"
fmt_val:
    .asciz "  [%d] = %f\n"
msg_done:
    .asciz "Done.\n"

    .include "../arrays.inc"
