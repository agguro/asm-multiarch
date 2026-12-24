# =============================================================================
# Project:      asm-linux-maintenance
# File:         scalar_addarrays.s
# Description:  Add binary32 elements directly with scalar FADD.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Function:     scalar_addarrays
# Input:        a0 destination, a1 left, a2 right, a3 element count.
# Output:       Store sums in order. Either input can be the destination.
# Clobbers:     a0–a3, ft0, ft1, fflags.
    .global scalar_addarrays
    .type   scalar_addarrays, @function
scalar_addarrays:
    beqz    a3, .Ldone
.Lpair:
    flw     ft0, 0(a1)
    flw     ft1, 0(a2)
    fadd.s  ft0, ft0, ft1
    fsw     ft0, 0(a0)
    addi    a1, a1, 4
    addi    a2, a2, 4
    addi    a0, a0, 4
    addi    a3, a3, -1
    bne     a3, zero, .Lpair
.Ldone:
    ret
    .size   scalar_addarrays, .-scalar_addarrays

    .section .note.GNU-stack,"",@progbits
