# =============================================================================
# Project:      asm-linux-maintenance
# File:         daysinmonth.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Return the common-year length of a month.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text

# a0 month 1–12 to common-year days in a0. Clobbers a1, a2 and t0.
    .p2align 2
    .global daysinmonth
    .type   daysinmonth, @function
daysinmonth:
    .cfi_startproc
    srli    t0, a0, 3
    xor     a1, a0, t0              # August reverses long-month parity
    andi    a1, a1, 1
    ori     a1, a1, 30
    addi    a2, a0, -2
    seqz    a2, a2
    slli    t0, a2, 1
    xor     a0, a1, t0              # Toggle 30 to 28 only in February
    ret
    .cfi_endproc
    .size   daysinmonth, .-daysinmonth

# Same domain and result. Clobbers a1 and t0. Start with 28 or 29 days.
    .p2align 2
    .global daysinmonth_legacy
    .type   daysinmonth_legacy, @function
daysinmonth_legacy:
    .cfi_startproc
    srli    t0, a0, 3
    xor     a1, a0, t0
    andi    a1, a1, 1
    ori     a1, a1, 28
    addi    a0, a0, -2
    ori     a0, a0, 0xf0
    addi    a0, a0, -1              # Only February borrows from bit four
    andi    a0, a0, 16
    srli    t0, a0, 3
    or      a0, a1, t0
    ret
    .cfi_endproc
    .size   daysinmonth_legacy, .-daysinmonth_legacy

    .section .note.GNU-stack,"",@progbits
