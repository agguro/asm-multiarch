// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd_reverse.s
// Description:  Reverse double dabble with rotated or separate binary digits.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// All entries take valid packed decimal in low bits of x0 and return
// unsigned x0, preserving other integer registers. NZCV may change.
    .global nibblebcd2bin
    .type   nibblebcd2bin, %function
nibblebcd2bin:
    and     w0, w0, #15             // A single digit already has its value
    ret
    .size   nibblebcd2bin, .-nibblebcd2bin

// Separate demonstration for a shifted digit 0–12. Adding three sets
// bit 3 precisely for values at least five. Subtract two then one.
    .global nibblebcd2bin_adjust
    .type   nibblebcd2bin_adjust, %function
nibblebcd2bin_adjust:
    str     x1, [sp, #-16]!
    and     w0, w0, #15
    add     w1, w0, #3
    and     w1, w1, #8
    sub     w0, w0, w1, lsr #2
    sub     w0, w0, w1, lsr #3
    ldr     x1, [sp], #16
    ret
    .size   nibblebcd2bin_adjust, .-nibblebcd2bin_adjust

// Save the low bit at the top of a 32-bit word on each rotation.
// The adjustment mask must exclude those saved binary bits.
    .macro  rotate_decode symbol, width, rounds, bias, mask
    .global \symbol
    .type   \symbol, %function
\symbol:
    stp     x1, x2, [sp, #-32]!
    stp     x3, x4, [sp, #16]
    ubfx    w0, w0, #0, #\width
    mov     w1, #\rounds
    mov     w2, #\bias
    mov     w3, #\mask
    ror     w0, w0, #1
.Lrotate\@:
    add     w4, w0, w2
    and     w4, w4, w3
    sub     w0, w0, w4, lsr #2
    sub     w0, w0, w4, lsr #3
    ror     w0, w0, #1
    subs    w1, w1, #1
    b.ne    .Lrotate\@
    ror     w0, w0, #(31-\rounds)
    ldp     x3, x4, [sp, #16]
    ldp     x1, x2, [sp], #32
    ret
    .size   \symbol, .-\symbol
    .endm
    rotate_decode bytebcd2bin, 8, 4, 0x33, 0x88
    rotate_decode wordbcd2bin, 16, 10, 0x3333, 0x8888

// Eight digits occupy the high word after the first shift. Accumulate
// decoded bits below that word. The last three bits need no correction.
    .global dwordbcd2bin
    .type   dwordbcd2bin, %function
dwordbcd2bin:
    stp     x1, x2, [sp, #-32]!
    stp     x3, x4, [sp, #16]
    ubfiz   x0, x0, #31, #32
    mov     x1, #24
    mov     w2, #0x33333333
    mov     w3, #0x88888888
.Lword:
    add     x4, x0, x2, lsl #32
    and     x4, x4, x3, lsl #32
    sub     x0, x0, x4, lsr #2
    sub     x0, x0, x4, lsr #3
    lsr     x0, x0, #1
    subs    x1, x1, #1
    b.ne    .Lword
    lsr     x0, x0, #7
    ldp     x3, x4, [sp, #16]
    ldp     x1, x2, [sp], #32
    ret
    .size   dwordbcd2bin, .-dwordbcd2bin

// Sixteen digits. EXTR transfers each low bit to the second register
// without depending on the incoming carry flag.
    .global qwordbcd2bin
    .type   qwordbcd2bin, %function
qwordbcd2bin:
    stp     x1, x2, [sp, #-32]!
    stp     x3, x4, [sp, #16]
    mov     x1, #51
    mov     x2, #0x3333333333333333
    mov     x3, #0
.Ldouble:
    extr    x3, x0, x3, #1
    lsr     x0, x0, #1
    add     x4, x0, x2
    and     x4, x4, #0x8888888888888888
    sub     x0, x0, x4, lsr #2
    sub     x0, x0, x4, lsr #3
    subs    x1, x1, #1
    b.ne    .Ldouble
    extr    x0, x0, x3, #3
    lsr     x0, x0, #10             // Align all 54 recovered bits
    ldp     x3, x4, [sp, #16]
    ldp     x1, x2, [sp], #32
    ret
    .size   qwordbcd2bin, .-qwordbcd2bin

    .section .note.GNU-stack,"",%progbits
