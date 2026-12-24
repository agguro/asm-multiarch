// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Demonstrate avx512 array addition with indexed output.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    count, 16
    .equ    OFFSET, 36
    .set    kernel, avx512_addarrays

    .section .rodata
    .balign 64
array_a:
    .float 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0, 15.0, 16.0
array_b:
    .float 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1
fmt_header:
    .asciz "AVX-512 Results:\n"
fmt_val:
    .asciz "  [%d] = %f\n"

    .include "../arrays.inc"
