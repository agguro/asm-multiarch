# =============================================================================
# Project:      asm-linux-maintenance
# File:         trimester.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Identify the three-month period of a calendar month.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text

# a0 month 1–12 to quarter 1–4. Clobbers a1.
    .p2align 2
    .global trimester
    .type   trimester, @function
trimester:
    .cfi_startproc
    addi    a1, a0, 1
    srli    a1, a1, 3
    slli    a1, a1, 1
    add     a0, a0, a1       # Bias July onward to cross 8 and 12
    srli    a0, a0, 2
    addi    a0, a0, 1
    ret
    .cfi_endproc
    .size   trimester, .-trimester

    .section .note.GNU-stack,"",@progbits
