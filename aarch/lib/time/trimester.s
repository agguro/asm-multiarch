// =============================================================================
// Project:      asm-linux-maintenance
// File:         trimester.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Identify the three-month period of a calendar month.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text

// x0 month 1–12 to quarter 1–4. Clobbers x1.
    .p2align 2
    .global trimester
    .type   trimester, %function
trimester:
    .cfi_startproc
    add     w1, w0, #1
    lsr     w1, w1, #3
    add     w0, w0, w1, lsl #1      // Bias July onward to cross 8 and 12
    lsr     w0, w0, #2
    add     w0, w0, #1
    ret
    .cfi_endproc
    .size   trimester, .-trimester

    .section .note.GNU-stack,"",%progbits
