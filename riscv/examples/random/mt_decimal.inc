# =============================================================================
# Project:      asm-linux-maintenance
# File:         mt_decimal.inc
# Description:  Two backward decimal formatters for the timed MT demos.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

# Private routine takes unsigned a0. Return a1 first digit and a2
# byte count in the shared scratch span. Clobbers a0–a5.
    .type   ConvertToDecimal, @function
ConvertToDecimal:
    lla     a2, digits_end
    mv      a1, a2
    li      a3, 10
    .ifdef  manual
    bnez    a0, .Lmanual
    li      a4, '0'
    sb      a4, -1(a1)
    addi    a1, a1, -1
    j       .Lspan
.Lmanual:
    divu    a4, a0, a3
    remu    a5, a0, a3
    addi    a5, a5, '0'
    addi    a1, a1, -1
    sb      a5, 0(a1)
    mv      a0, a4
    bnez    a0, .Lmanual
    .else
# Store below the pointer before stepping back one byte.
.Lbackwards:
    divu    a4, a0, a3
    remu    a5, a0, a3
    ori     a5, a5, 48
    sb      a5, -1(a1)
    addi    a1, a1, -1
    mv      a0, a4
    bnez    a0, .Lbackwards
    .endif
.Lspan:
    sub     a2, a2, a1
    ret
    .size   ConvertToDecimal, .-ConvertToDecimal

    .section .note.GNU-stack,"",@progbits
