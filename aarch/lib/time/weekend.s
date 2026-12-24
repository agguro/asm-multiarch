// =============================================================================
// Project:      asm-linux-maintenance
// File:         weekend.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Recognize Saturday and Sunday in ISO weekday numbering.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text

// x0 ISO day 1–7 to weekend Boolean. No other clobbers.
    .p2align 2
    .global is_weekend
    .type   is_weekend, %function
is_weekend:
    .cfi_startproc
    add     w0, w0, #2              // Saturday and Sunday alone reach eight
    lsr     w0, w0, #3
    ret
    .cfi_endproc
    .size   is_weekend, .-is_weekend

    .section .note.GNU-stack,"",%progbits
