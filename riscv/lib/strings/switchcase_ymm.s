# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_ymm.s
# Description:  Toggle ASCII letters using 32-byte vector blocks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Require V 1.0 and readable aligned blocks through NUL.
# Clobber a1–a7, t5, t6, v0, v8–v15, vl and vtype.
    .global switchcase_ymm
    .type   switchcase_ymm, @function
switchcase_ymm:
    .equ    FILTER, 3
    .equ    WIDTH, 32
    .include "macros/ascii_case.inc"
    .size   switchcase_ymm, .-switchcase_ymm

    .section .note.GNU-stack,"",@progbits
