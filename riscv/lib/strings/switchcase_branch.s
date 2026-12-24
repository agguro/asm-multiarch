# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_branch.s
# Description:  Toggle ASCII letters using unsigned branches.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Clobber a1–a4, t0 and t6.
    .global switchcase_branch
    .type   switchcase_branch, @function
switchcase_branch:
    .equ    FILTER, 3
    .equ    WIDTH, 1
    .equ    BRANCH, 1
    .include "macros/ascii_case.inc"
    .size   switchcase_branch, .-switchcase_branch

    .section .note.GNU-stack,"",@progbits
