# =============================================================================
# Project:      asm-linux-maintenance
# File:         quadrimester.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Identify the four-month period of a calendar month.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text

# a0 month 1–12 to group 1–3. No other clobbers.
    .p2align 2
    .global quadrimester
    .type   quadrimester, @function
quadrimester:
    .cfi_startproc
    addi    a0, a0, -1              # Zero-based blocks begin at 0, 4 and 8
    srli    a0, a0, 2
    addi    a0, a0, 1
    ret
    .cfi_endproc
    .size   quadrimester, .-quadrimester

    .section .note.GNU-stack,"",@progbits
