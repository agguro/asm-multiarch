# =============================================================================
# Project:      asm-linux-maintenance
# File:         shiftedmonth.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Renumber months with March as month one.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text

# a0 month 1–12 to March 1 through February 12. Clobbers a1.
    .p2align 2
    .global shiftedmonth
    .type   shiftedmonth, @function
shiftedmonth:
    .cfi_startproc
    .global easter_shifted_month
    .type   easter_shifted_month, @function
easter_shifted_month:
    addi    a0, a0, -3
    srai    a1, a0, 63              # Borrow mask wraps January and February
    andi    a1, a1, 4
    not     a1, a1
    and     a0, a0, a1              # Low nibbles 14 and 15 become 10 and 11
    andi    a0, a0, 15
    addi    a0, a0, 1
    ret
    .size   easter_shifted_month, .-easter_shifted_month
    .cfi_endproc
    .size   shiftedmonth, .-shiftedmonth

    .section .note.GNU-stack,"",@progbits
