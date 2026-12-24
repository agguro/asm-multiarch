// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Demonstrate scalar array addition with indexed output.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    count, 4
    .equ    OFFSET, 36
    .set    kernel, scalar_addarrays
    .equ    counted, 1

    .section .rodata
    .balign 64
array_a:
    .float 1.5, 2.5, 3.5, 4.5
array_b:
    .float 10.0, 20.0, 30.0, 40.0
fmt_header:
    .asciz "Scalar Addition Results:\n"
fmt_val:
    .asciz "  Element [%d]: %.2f + %.2f = %.2f\n"
msg_done:
    .asciz "Processing complete.\n"

    .include "../arrays.inc"
