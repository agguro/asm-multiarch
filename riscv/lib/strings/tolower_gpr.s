# =============================================================================
# Project:      asm-linux-maintenance
# File:         tolower_gpr.s
# Description:  Lowercase ASCII letters using scalar masks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Clobber a1–a4, t0 and t6.
    .global tolower_gpr
    .type   tolower_gpr, @function
tolower_gpr:
    .equ    FILTER, 2
    .equ    WIDTH, 1
    .include "macros/ascii_case.inc"
    .size   tolower_gpr, .-tolower_gpr

    .section .note.GNU-stack,"",@progbits
