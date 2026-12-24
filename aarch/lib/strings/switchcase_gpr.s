// =============================================================================
// Project:      asm-linux-maintenance
// File:         switchcase_gpr.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using scalar masks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Clobber x1–x4 and NZCV.
    .global switchcase_gpr
    .type   switchcase_gpr, %function
switchcase_gpr:
    .equ    FILTER, 3
    .equ    WIDTH, 1
    .include "macros/ascii_case.inc"
    .size   switchcase_gpr, .-switchcase_gpr

    .section .note.GNU-stack,"",%progbits
