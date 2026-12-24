# =============================================================================
# Project:      asm-linux-maintenance
# File:         tolower.s
# Description:  Lowercase ASCII letters using separate byte cursors.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Preserve integer registers.
    .global tolower
    .type   tolower, @function
tolower:
    .equ    FILTER, 2
    .equ    WIDTH, 1
    .equ    LEGACY, 1
    .include "macros/ascii_case.inc"
    .size   tolower, .-tolower

    .section .note.GNU-stack,"",@progbits
