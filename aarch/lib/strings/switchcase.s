// =============================================================================
// Project:      asm-linux-maintenance
// File:         switchcase.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using separate byte cursors.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Preserve integer registers. Clobber NZCV.
    .global switchcase
    .type   switchcase, %function
switchcase:
    .equ    FILTER, 3
    .equ    WIDTH, 1
    .equ    LEGACY, 1
    .include "macros/ascii_case.inc"
    .size   switchcase, .-switchcase

    .section .note.GNU-stack,"",%progbits
