// =============================================================================
// Project:      asm-linux-maintenance
// File:         rotate.s
// Description:  Preserve the significant-bit demonstration's debugger symbol.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2

// Rotatenbitsleft takes an unsigned value in x0. Return x0 with its
// leading one moved to bit zero, or zero for zero. Tail-call the shared
// Josephus implementation. Volatile registers and NZCV may change.
    .global Rotatenbitsleft
    .type   Rotatenbitsleft, %function
Rotatenbitsleft:
    b       rotateLeft
    .size   Rotatenbitsleft, .-Rotatenbitsleft
    .global convert_word
    .set    convert_word, Rotatenbitsleft

    .section .note.GNU-stack,"",%progbits
