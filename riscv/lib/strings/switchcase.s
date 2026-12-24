# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase.s
# Description:  Toggle ASCII letters using separate byte cursors.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Preserve integer registers.
    .global switchcase
    .type   switchcase, @function
switchcase:
    .equ    FILTER, 3
    .equ    WIDTH, 1
    .equ    LEGACY, 1
    .include "macros/ascii_case.inc"
    .size   switchcase, .-switchcase

    .section .note.GNU-stack,"",@progbits
