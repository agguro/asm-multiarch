// =============================================================================
// Project:      asm-linux-maintenance
// File:         switchcase_xmm.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using 16-byte NEON blocks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Require ASIMD and readable aligned blocks through NUL.
// Clobber x1–x3, v0–v7 and NZCV.
    .global switchcase_xmm
    .type   switchcase_xmm, %function
switchcase_xmm:
    .equ    FILTER, 3
    .equ    WIDTH, 16
    .include "macros/ascii_case.inc"
    .size   switchcase_xmm, .-switchcase_xmm

    .section .note.GNU-stack,"",%progbits
