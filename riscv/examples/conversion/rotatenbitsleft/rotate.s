# =============================================================================
# Project:      asm-linux-maintenance
# File:         rotate.s
# Description:  Preserve the significant-bit demonstration's debugger symbol.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# Rotatenbitsleft takes an unsigned value in a0. Return a0 with its
# leading one moved to bit zero, or zero for zero. Tail-call the shared
# Josephus implementation. Volatile registers may change.
    .global Rotatenbitsleft
    .type   Rotatenbitsleft, @function
Rotatenbitsleft:
    j       rotateLeft
    .size   Rotatenbitsleft, .-Rotatenbitsleft
    .global convert_word
    .set    convert_word, Rotatenbitsleft

    .section .note.GNU-stack,"",@progbits
