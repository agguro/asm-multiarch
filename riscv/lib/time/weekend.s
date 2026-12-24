# =============================================================================
# Project:      asm-linux-maintenance
# File:         weekend.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Recognize Saturday and Sunday in ISO weekday numbering.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text

# a0 ISO day 1–7 to weekend Boolean. No other clobbers.
    .p2align 2
    .global is_weekend
    .type   is_weekend, @function
is_weekend:
    .cfi_startproc
    addi    a0, a0, 2               # Saturday and Sunday alone reach eight
    srli    a0, a0, 3
    ret
    .cfi_endproc
    .size   is_weekend, .-is_weekend

    .section .note.GNU-stack,"",@progbits
