// =============================================================================
// Project:      asm-linux-maintenance
// File:         tolower_gpr.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using scalar masks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Clobber x1–x4 and NZCV.
    .global tolower_gpr
    .type   tolower_gpr, %function
tolower_gpr:
    .equ    FILTER, 2
    .equ    WIDTH, 1
    .include "macros/ascii_case.inc"
    .size   tolower_gpr, .-tolower_gpr

    .section .note.GNU-stack,"",%progbits
