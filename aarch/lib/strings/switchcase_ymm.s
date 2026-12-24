// =============================================================================
// Project:      asm-linux-maintenance
// File:         switchcase_ymm.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using 32-byte NEON blocks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Require ASIMD and readable aligned blocks through NUL.
// Clobber x1–x3, v0–v7 and NZCV.
    .global switchcase_ymm
    .type   switchcase_ymm, %function
switchcase_ymm:
    .equ    FILTER, 3
    .equ    WIDTH, 32
    .include "macros/ascii_case.inc"
    .size   switchcase_ymm, .-switchcase_ymm

    .section .note.GNU-stack,"",%progbits
