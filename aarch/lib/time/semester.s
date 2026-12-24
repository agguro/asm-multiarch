// =============================================================================
// Project:      asm-linux-maintenance
// File:         semester.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Identify the six-month period of a calendar month.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text

// x0 month 1–12 to half 1–2. No other clobbers.
    .p2align 2
    .global semester
    .type   semester, %function
semester:
    .cfi_startproc
    add     w0, w0, #1              // July is the first month reaching eight
    lsr     w0, w0, #3
    add     w0, w0, #1
    ret
    .cfi_endproc
    .size   semester, .-semester

    .section .note.GNU-stack,"",%progbits
