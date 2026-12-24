// =============================================================================
// Project:      asm-linux-maintenance
// File:         tolower.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using separate byte cursors.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Preserve integer registers. Clobber NZCV.
    .global tolower
    .type   tolower, %function
tolower:
    .equ    FILTER, 2
    .equ    WIDTH, 1
    .equ    LEGACY, 1
    .include "macros/ascii_case.inc"
    .size   tolower, .-tolower

    .section .note.GNU-stack,"",%progbits
