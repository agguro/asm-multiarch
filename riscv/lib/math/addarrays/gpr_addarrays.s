# =============================================================================
# Project:      asm-linux-maintenance
# File:         gpr_addarrays.s
# Description:  Add 64-bit integers modulo 2^64 with general registers.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Function:     gpr_addarrays
# Input:        a0 destination, a1 left, a2 right, a3 element count.
# Output:       Store sums in order. Either input can be the destination.
# Clobbers:     a0–a5.
    .global gpr_addarrays
    .type   gpr_addarrays, @function
gpr_addarrays:
    beqz    a3, .Ldone
.Lpair:
    ld      a4, 0(a1)
    addi    a1, a1, 8
    ld      a5, 0(a2)
    addi    a2, a2, 8
    add     a4, a4, a5
    sd      a4, 0(a0)
    addi    a0, a0, 8
    addi    a3, a3, -1
    bne     a3, zero, .Lpair
.Ldone:
    ret
    .size   gpr_addarrays, .-gpr_addarrays

    .section .note.GNU-stack,"",@progbits
