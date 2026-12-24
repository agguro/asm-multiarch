// =============================================================================
// Project:      asm-linux-maintenance
// File:         mt_decimal.inc
// Description:  Two backward decimal formatters for the timed MT demos.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

// Private routine takes unsigned x0. Return x1 first digit and x2
// byte count in the shared scratch span. Clobbers x0–x5 and NZCV.
    .type   ConvertToDecimal, %function
ConvertToDecimal:
    adr     x2, digits_end
    mov     x1, x2
    mov     x3, #10
    .ifdef  manual
    cbnz    x0, .Lmanual
    mov     w4, #'0'
    strb    w4, [x1, #-1]!
    b       .Lspan
.Lmanual:
    udiv    x4, x0, x3
    msub    x5, x4, x3, x0
    add     w5, w5, #'0'
    sub     x1, x1, #1
    strb    w5, [x1]
    mov     x0, x4
    cbnz    x0, .Lmanual
    .else
    // Pre-indexed store supplies the backward pointer update.
.Lbackwards:
    udiv    x4, x0, x3
    msub    x5, x4, x3, x0
    orr     w5, w5, #48
    strb    w5, [x1, #-1]!
    mov     x0, x4
    cbnz    x0, .Lbackwards
    .endif
.Lspan:
    sub     x2, x2, x1
    ret
    .size   ConvertToDecimal, .-ConvertToDecimal

    .section .note.GNU-stack,"",%progbits
