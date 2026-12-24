// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Demonstrate avx2 array addition with indexed output.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    count, 8
    .equ    OFFSET, 36
    .set    kernel, avx2_addarrays
    .equ    dwords, 1

    .section .rodata
    .balign 64
array_a:
    .long 100, 200, 300, 400, 500, 600, 700, 800
array_b:
    .long 1, 2, 3, 4, 5, 6, 7, 8
fmt_header:
    .asciz "AVX2 Integer Results:\n"
fmt_val:
    .asciz "  [%d] = %d\n"
msg_done:
    .asciz "Done.\n"

    .include "../arrays.inc"
