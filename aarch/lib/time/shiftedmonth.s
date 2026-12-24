// =============================================================================
// Project:      asm-linux-maintenance
// File:         shiftedmonth.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Renumber months with March as month one.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text

// x0 month 1–12 to March 1 through February 12. Clobbers x1.
    .p2align 2
    .global shiftedmonth
    .type   shiftedmonth, %function
shiftedmonth:
    .cfi_startproc
    .global easter_shifted_month
    .type   easter_shifted_month, %function
easter_shifted_month:
    sub     w0, w0, #3
    asr     w1, w0, #31             // Borrow mask wraps January and February
    and     w1, w1, #4
    bic     w0, w0, w1              // Low nibbles 14 and 15 become 10 and 11
    and     w0, w0, #15
    add     w0, w0, #1
    ret
    .size   easter_shifted_month, .-easter_shifted_month
    .cfi_endproc
    .size   shiftedmonth, .-shiftedmonth

    .section .note.GNU-stack,"",%progbits
