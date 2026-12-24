# =============================================================================
# Project:      asm-linux-maintenance
# File:         toupper_gpr.s
# Description:  Uppercase ASCII letters using scalar masks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Clobber a1–a4, t0 and t6.
    .global toupper_gpr
    .type   toupper_gpr, @function
toupper_gpr:
    .equ    FILTER, 1
    .equ    WIDTH, 1
    .include "macros/ascii_case.inc"
    .size   toupper_gpr, .-toupper_gpr

    .section .note.GNU-stack,"",@progbits
