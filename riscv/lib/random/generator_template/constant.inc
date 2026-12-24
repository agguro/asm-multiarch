# =============================================================================
# Project:      asm-linux-maintenance
# File:         constant.inc
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  The tui/pseudo_random/libchaos constant hook.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# No arguments or state. Only a0 changes.
    .global _do_math
    .type   _do_math, @function
_do_math:
    li      a0, 0xdeadbeefcafebabe
    ret
    .size   _do_math, .-_do_math
