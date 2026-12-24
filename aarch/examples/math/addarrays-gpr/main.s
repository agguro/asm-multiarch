// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Demonstrate gpr array addition with indexed output.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    count, 5
    .equ    OFFSET, 40
    .set    kernel, gpr_addarrays
    .equ    counted, 1
    .equ    quadwords, 1

    .section .rodata
    .balign 64
array_a:
    .quad 10, 20, 30, 40, 50
array_b:
    .quad 1, 2, 3, 4, 5
fmt_header:
    .asciz "GPR Integer Addition Results:\n"
fmt_val:
    .asciz "  Element [%d]: %ld + %ld = %ld\n"
msg_done:
    .asciz "GPR Processing complete.\n"

    .include "../arrays.inc"
