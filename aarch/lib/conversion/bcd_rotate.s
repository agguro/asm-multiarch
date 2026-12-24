// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd_rotate.s
// Description:  Archive rotations seeded with the high three source bits.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Read unsigned low bits of x0. Packed results use x0 or x1:x0 for
// qwords. Preserve integer scratch registers. NZCV may change.
// A temporary sum marks digits >= 5. Add one plus two for each mark.
    .macro  correct reg
    add     x2, \reg, x3
    and     x2, x2, x4
    add     \reg, \reg, x2, lsr #3
    add     \reg, \reg, x2, lsr #2
    .endm

    .macro  packed name, bits
    .global \name\()bin2bcd.packed
    .type   \name\()bin2bcd.packed, %function
\name\()bin2bcd.packed:
.Lpack\name:
    stp     x2, x3, [sp, #-32]!
    stp     x4, x5, [sp, #16]
    mov     x3, #0x3333333333333333
    mov     x4, #0x8888888888888888
    mov     w5, #(\bits-3)
    .if     \bits <= 16
    // Keep pending bits in the high field, outside the marker mask.
    and     x0, x0, #((1 << \bits)-1)
    ror     x0, x0, #(\bits-3)
    and     x4, x4, #((1 << \bits)-1)
.Lrotate\@:
    correct x0
    ror     x0, x0, #63
    subs    w5, w5, #1
    b.ne    .Lrotate\@
    .else
    // Larger widths need separate space for the pending source bits.
    stp     x6, x7, [sp, #-16]!
    lsl     x6, x0, #(67-\bits)
    ubfx    x0, x0, #(\bits-3), #3
    .if     \bits == 64
    mov     x1, #0                  // Independent of caller's high word
    .endif
.Lcarry\@:
    correct x0
    .if     \bits == 64
    correct x1
    adds    x6, x6, x6
    adcs    x0, x0, x0
    adc     x1, x1, x1
    .else
    adds    x6, x6, x6
    adc     x0, x0, x0
    .endif
    subs    w5, w5, #1
    b.ne    .Lcarry\@
    ldp     x6, x7, [sp], #16
    .endif
    ldp     x4, x5, [sp, #16]
    ldp     x2, x3, [sp], #32
    ret
    .size   \name\()bin2bcd.packed, .-\name\()bin2bcd.packed
    .endm

// Double spacing successively for groups of four, two and one digit.
    .macro  spread reg
    orr     \reg, \reg, \reg, lsl #16
    and     \reg, \reg, #0x0000ffff0000ffff
    orr     \reg, \reg, \reg, lsl #8
    and     \reg, \reg, #0x00ff00ff00ff00ff
    orr     \reg, \reg, \reg, lsl #4
    and     \reg, \reg, #0x0f0f0f0f0f0f0f0f
    .endm

// Unpacked results use x0 through word, x1:x0 for dword, and the
// indirect AAPCS64 return address x8 for the 20-byte qword result.
    .macro  family name, bits
    packed  \name, \bits
    .global \name\()bin2bcd.unpacked
    .type   \name\()bin2bcd.unpacked, %function
\name\()bin2bcd.unpacked:
    stp     x2, x30, [sp, #-16]!
    bl      .Lpack\name
    .if     \bits == 64
    mov     x2, x1
    spread  x2
    .endif
    .if     \bits >= 32
    lsr     x1, x0, #32
    spread  x1
    mov     w0, w0
    .endif
    .if     \bits <= 8
    lsl     w2, w0, #8
    bfi     w2, w0, #0, #4
    lsr     w0, w0, #4
    bfi     w2, w0, #8, #8
    and     w0, w2, #0x0f0f0f0f
    .else
    spread  x0
    .endif
    .if     \bits == 64
    stp     x0, x1, [x8]
    str     w2, [x8, #16]
    .endif
    ldp     x2, x30, [sp], #16
    ret
    .size   \name\()bin2bcd.unpacked, .-\name\()bin2bcd.unpacked
    .endm
    family  nibble, 4
    family  byte, 8
    family  word, 16
    family  dword, 32
    family  qword, 64

    .section .note.GNU-stack,"",%progbits
