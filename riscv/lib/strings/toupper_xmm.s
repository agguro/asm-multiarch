# =============================================================================
# Project:      asm-linux-maintenance
# File:         toupper_xmm.s
# Description:  Uppercase ASCII letters using 16-byte vector blocks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Require V 1.0 and readable aligned blocks through NUL.
# Clobber a1–a7, t5, t6, v0, v8–v15, vl and vtype.
    .global toupper_xmm
    .type   toupper_xmm, @function
toupper_xmm:
    .equ    FILTER, 1
    .equ    WIDTH, 16
    .include "macros/ascii_case.inc"
    .size   toupper_xmm, .-toupper_xmm

    .section .note.GNU-stack,"",@progbits
