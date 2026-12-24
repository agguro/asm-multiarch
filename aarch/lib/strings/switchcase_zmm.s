// =============================================================================
// Project:      asm-linux-maintenance
// File:         switchcase_zmm.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using 64-byte NEON blocks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Require ASIMD and readable aligned blocks through NUL.
// Clobber x1–x3, v0–v7 and NZCV.
    .global switchcase_zmm
    .type   switchcase_zmm, %function
switchcase_zmm:
    .equ    FILTER, 3
    .equ    WIDTH, 64
    .include "macros/ascii_case.inc"
    .size   switchcase_zmm, .-switchcase_zmm

    .section .note.GNU-stack,"",%progbits
