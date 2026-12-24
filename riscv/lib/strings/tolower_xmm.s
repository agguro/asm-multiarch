# =============================================================================
# Project:      asm-linux-maintenance
# File:         tolower_xmm.s
# Description:  Lowercase ASCII letters using 16-byte vector blocks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# a0 writable NUL-terminated bytes. Return original a0 after in-place
# conversion. Require V 1.0 and readable aligned blocks through NUL.
# Clobber a1–a7, t5, t6, v0, v8–v15, vl and vtype.
    .global tolower_xmm
    .type   tolower_xmm, @function
tolower_xmm:
    .equ    FILTER, 2
    .equ    WIDTH, 16
    .include "macros/ascii_case.inc"
    .size   tolower_xmm, .-tolower_xmm

    .section .note.GNU-stack,"",@progbits
