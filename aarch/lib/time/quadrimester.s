// =============================================================================
// Project:      asm-linux-maintenance
// File:         quadrimester.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Identify the four-month period of a calendar month.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text

// x0 month 1–12 to group 1–3. No other clobbers.
    .p2align 2
    .global quadrimester
    .type   quadrimester, %function
quadrimester:
    .cfi_startproc
    sub     w0, w0, #1              // Zero-based blocks begin at 0, 4 and 8
    lsr     w0, w0, #2
    add     w0, w0, #1
    ret
    .cfi_endproc
    .size   quadrimester, .-quadrimester

    .section .note.GNU-stack,"",%progbits
