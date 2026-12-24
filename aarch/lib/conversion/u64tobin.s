// =============================================================================
// Project:      asm-linux-maintenance
// File:         u64tobin.s
// Description:  Write all 64 bits and a NUL, selecting a suffix for display.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// u64tobin takes unsigned x0, 65 writable bytes at x1 and mode x2.
// Return suffix pointer x0 and width x2. Modes are -1 for CLZ, zero
// for trimming during conversion, or a fixed width 1 through 64.
// Invalid mode returns NULL and zero without stores. Clobbers x0,
// x2-x8 and NZCV. Leaf with no stack or alignment requirements.
    .global u64tobin
    .type   u64tobin, %function
u64tobin:
    .cfi_startproc
    cmn     x2, #1
    b.ne    .Lvalidate
    clz     x3, x0
    mov     x2, #64
    subs    x2, x2, x3
    cinc    x2, x2, eq              // Zero still has one displayed bit
.Lvalidate:
    cmp     x2, #64
    b.hi    .Linvalid
    mov     x3, x1
    mov     x4, #64
    mov     x5, xzr
    mov     w6, #'0'
.Lbit:
    adds    x0, x0, x0              // Carry receives the old high bit
    adc     w7, w6, wzr
    strb    w7, [x3], #1
    cbnz    x5, .Lnext
    csel    x5, x4, xzr, cs         // Remaining width at the first one
.Lnext:
    subs    x4, x4, #1
    b.ne    .Lbit
    strb    wzr, [x3]
    cbnz    x2, .Lsuffix
    cmp     x5, #0
    cinc    x2, x5, eq
.Lsuffix:
    sub     x0, x3, x2
    ret
.Linvalid:
    mov     x0, xzr
    mov     x2, xzr
    ret
    .cfi_endproc
    .size   u64tobin, .-u64tobin

    .section .note.GNU-stack,"",%progbits
