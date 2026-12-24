// =============================================================================
// Project:      asm-linux-maintenance
// File:         toupper.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using separate byte cursors.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Preserve integer registers. Clobber NZCV.
    .global toupper
    .type   toupper, %function
toupper:
    .equ    FILTER, 1
    .equ    WIDTH, 1
    .equ    LEGACY, 1
    .include "macros/ascii_case.inc"
    .size   toupper, .-toupper

    .section .note.GNU-stack,"",%progbits
