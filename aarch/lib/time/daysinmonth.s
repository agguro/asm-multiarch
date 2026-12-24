// =============================================================================
// Project:      asm-linux-maintenance
// File:         daysinmonth.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Return the common-year length of a month.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text

// x0 month 1–12 to common-year days in x0. Clobbers x1, x2 and NZCV.
    .p2align 2
    .global daysinmonth
    .type   daysinmonth, %function
daysinmonth:
    .cfi_startproc
    eor     w1, w0, w0, lsr #3      // August reverses long-month parity
    and     w1, w1, #1
    orr     w1, w1, #30
    cmp     w0, #2
    cset    w2, eq
    eor     w0, w1, w2, lsl #1      // Toggle 30 to 28 only in February
    ret
    .cfi_endproc
    .size   daysinmonth, .-daysinmonth

// Same domain and result. Clobbers x1. Start with 28 or 29 days.
    .p2align 2
    .global daysinmonth_legacy
    .type   daysinmonth_legacy, %function
daysinmonth_legacy:
    .cfi_startproc
    eor     w1, w0, w0, lsr #3
    and     w1, w1, #1
    orr     w1, w1, #28
    sub     w0, w0, #2
    orr     w0, w0, #0xf0
    sub     w0, w0, #1              // Only February borrows from bit four
    and     w0, w0, #16
    orr     w0, w1, w0, lsr #3
    ret
    .cfi_endproc
    .size   daysinmonth_legacy, .-daysinmonth_legacy

    .section .note.GNU-stack,"",%progbits
