// =============================================================================
// Project:      asm-linux-maintenance
// File:         hex_legacy.s
// Description:  Archive uppercase hexadecimal by per-digit carry adjustment.
// Architecture: AArch64 | Armv8-A Linux AAPCS64, optional ASIMD
// =============================================================================

    .section .text
    .p2align 2
// Read low input bits from x0, returning fixed-width ASCII in x0
// or x1:x0 for qwords. Preserve scratch registers except where marked.
// For A–F subtract nine and select the 0x40 prefix instead of 0x30.
    .macro  digit reg
    add     w3, \reg, #6
    lsr     w3, w3, #4
    sub     \reg, \reg, w3
    sub     \reg, \reg, w3, lsl #3
    add     w3, w3, #3
    orr     \reg, \reg, w3, lsl #4
    .endm
    .global nibblebin2hexascii
    .type   nibblebin2hexascii, %function
nibblebin2hexascii:
    str     x3, [sp, #-16]!
    and     w0, w0, #15
    digit   w0
    ldr     x3, [sp], #16
    ret
    .size   nibblebin2hexascii, .-nibblebin2hexascii

    .global bytebin2hexascii
    .type   bytebin2hexascii, %function
bytebin2hexascii:
    stp     x2, x3, [sp, #-16]!
    ubfx    w2, w0, #4, #4
    and     w0, w0, #15
    digit   w2
    digit   w0
    orr     w0, w0, w2, lsl #8
    ldp     x2, x3, [sp], #16
    ret
    .size   bytebin2hexascii, .-bytebin2hexascii

// Spread four or eight nibbles to byte boundaries. Each byte can
// then be adjusted independently because its interim sum is <= 21.
    .macro  spread reg, wide
    .if     \wide
    orr     \reg, \reg, \reg, lsl #16
    and     \reg, \reg, #0x0000ffff0000ffff
    .endif
    orr     \reg, \reg, \reg, lsl #8
    and     \reg, \reg, #0x00ff00ff00ff00ff
    orr     \reg, \reg, \reg, lsl #4
    and     \reg, \reg, #0x0f0f0f0f0f0f0f0f
    .endm
    .macro  adjust reg
    mov     x2, #0x0606060606060606
    add     x3, \reg, x2
    and     x3, x3, #0x1010101010101010
    sub     \reg, \reg, x3, lsr #1
    sub     \reg, \reg, x3, lsr #4
    mov     x2, #0x3030303030303030
    add     x3, x3, x2
    orr     \reg, \reg, x3
    .endm

    .macro  scalar name, bits
    .global \name
    .type   \name, %function
\name:
    stp     x2, x3, [sp, #-16]!
    .if     \bits == 64
    lsr     x1, x0, #32
    spread  x1, 1
    adjust  x1
    .endif
    .if     \bits == 16
    uxth    w0, w0
    spread  x0, 0
    .else
    mov     w0, w0
    spread  x0, 1
    .endif
    adjust  x0
    .if     \bits == 16
    mov     w0, w0
    .endif
    ldp     x2, x3, [sp], #16
    ret
    .size   \name, .-\name
    .endm
    scalar  wordbin2hexascii, 16
    scalar  dwordbin2hexascii, 32
    scalar  qwordbin2hexascii_scalar, 64

// Require HWCAP_ASIMD. The chaos demo variants allow v0–v2 to
// change. Display order puts the leading digit at the lowest address
// when storing x0 then x1 on a little-endian machine.
    .macro  vector name, volatile, display
    .global \name
    .type   \name, %function
\name:
    .if     !\volatile
    stp     q0, q1, [sp, #-48]!
    str     q2, [sp, #32]
    .endif
    lsr     x1, x0, #32
    mov     w0, w0
    spread  x0, 1
    spread  x1, 1
    fmov    d0, x0
    ins     v0.d[1], x1
    movi    v1.16b, #6
    add     v1.16b, v0.16b, v1.16b
    ushr    v1.16b, v1.16b, #4
    sub     v0.16b, v0.16b, v1.16b
    shl     v2.16b, v1.16b, #3
    sub     v0.16b, v0.16b, v2.16b
    movi    v2.16b, #3
    add     v1.16b, v1.16b, v2.16b
    shl     v1.16b, v1.16b, #4
    orr     v0.16b, v0.16b, v1.16b
    .if     \display
    rev64   v0.16b, v0.16b
    ext     v0.16b, v0.16b, v0.16b, #8
    .endif
    fmov    x0, d0
    umov    x1, v0.d[1]
    .if     !\volatile
    ldr     q2, [sp, #32]
    ldp     q0, q1, [sp], #48
    .endif
    ret
    .size   \name, .-\name
    .endm
    .ifdef  chaos_display
    .ifdef  chaos_volatile
    vector  qwordbin2hexascii, 1, 1
    .else
    vector  qwordbin2hexascii, 0, 1
    .endif
    .else
    vector  qwordbin2hexascii, 0, 0
    vector  qwordbin2hexascii_volatile, 1, 0
    vector  qwordbin2hexascii_display, 1, 1
    .endif

    .section .note.GNU-stack,"",%progbits
