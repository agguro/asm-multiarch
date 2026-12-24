# =============================================================================
# Project:      asm-linux-maintenance
# File:         semester.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Identify the six-month period of a calendar month.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text

# a0 month 1–12 to half 1–2. No other clobbers.
    .p2align 2
    .global semester
    .type   semester, @function
semester:
    .cfi_startproc
    addi    a0, a0, 1               # July is the first month reaching eight
    srli    a0, a0, 3
    addi    a0, a0, 1
    ret
    .cfi_endproc
    .size   semester, .-semester

    .section .note.GNU-stack,"",@progbits
