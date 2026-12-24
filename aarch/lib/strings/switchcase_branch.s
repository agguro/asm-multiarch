// =============================================================================
// Project:      asm-linux-maintenance
// File:         switchcase_branch.s
// Description:  ,Uppercase,Lowercase,Toggle ASCII letters using unsigned branches.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// x0 writable NUL-terminated bytes. Return original x0 after in-place
// conversion. Clobber x1–x4 and NZCV.
    .global switchcase_branch
    .type   switchcase_branch, %function
switchcase_branch:
    .equ    FILTER, 3
    .equ    WIDTH, 1
    .equ    BRANCH, 1
    .include "macros/ascii_case.inc"
    .size   switchcase_branch, .-switchcase_branch

    .section .note.GNU-stack,"",%progbits
