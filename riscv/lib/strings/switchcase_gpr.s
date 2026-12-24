# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_gpr.s
# Description:  Toggle ASCII letters using scalar masks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Clobber a1–a4, t0 and t6.
    .global switchcase_gpr
    .type   switchcase_gpr, @function
switchcase_gpr:
    .equ    FILTER, 3
    .equ    WIDTH, 1
    .include "macros/ascii_case.inc"
    .size   switchcase_gpr, .-switchcase_gpr

    .section .note.GNU-stack,"",@progbits
