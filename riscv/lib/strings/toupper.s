# =============================================================================
# Project:      asm-linux-maintenance
# File:         toupper.s
# Description:  Uppercase ASCII letters using separate byte cursors.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Preserve integer registers.
    .global toupper
    .type   toupper, @function
toupper:
    .equ    FILTER, 1
    .equ    WIDTH, 1
    .equ    LEGACY, 1
    .include "macros/ascii_case.inc"
    .size   toupper, .-toupper

    .section .note.GNU-stack,"",@progbits
