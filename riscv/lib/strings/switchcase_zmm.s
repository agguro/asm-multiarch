# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_zmm.s
# Description:  Toggle ASCII letters using 64-byte vector blocks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Require V 1.0 and readable aligned blocks through NUL.
# Clobber a1–a7, t5, t6, v0, v8–v15, vl and vtype.
    .global switchcase_zmm
    .type   switchcase_zmm, @function
switchcase_zmm:
    .equ    FILTER, 3
    .equ    WIDTH, 64
    .include "macros/ascii_case.inc"
    .size   switchcase_zmm, .-switchcase_zmm

    .section .note.GNU-stack,"",@progbits
