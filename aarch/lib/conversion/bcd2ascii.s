// =============================================================================
// Project:      asm-linux-maintenance
// File:         bcd2ascii.s
// Author:       Aguas Guerreiro Roberto (agguro)
// Description:  Expand valid packed decimal nibbles to fixed-width ASCII.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Scalar routines take valid packed digits in the low bits of x0.
// Return units in the low byte, with leading zeros and no terminator.
// The four-bit historical and newer names implement the same operation.
    .global bcd2ascii_uint4
    .global nibblebcd2ascii
    .type   bcd2ascii_uint4, %function
    .type   nibblebcd2ascii, %function
bcd2ascii_uint4:
nibblebcd2ascii:
    and     w0, w0, #15
    orr     w0, w0, #'0'
    ret
    .size   bcd2ascii_uint4, .-bcd2ascii_uint4
    .size   nibblebcd2ascii, .-nibblebcd2ascii

// Two digits to two bytes in x0. Clobbers x2.
    .global bcd2ascii_uint8
    .type   bcd2ascii_uint8, %function
bcd2ascii_uint8:
    and     w2, w0, #0xf0
    and     w0, w0, #15
    orr     w0, w0, w2, lsl #4
    mov     w2, #0x3030
    orr     w0, w0, w2
    ret
    .size   bcd2ascii_uint8, .-bcd2ascii_uint8

// Four digits to four bytes in x0. Rotate successive high digits to
// the low nibble. Clobbers x2 and x3.
    .global bcd2ascii_uint16
    .type   bcd2ascii_uint16, %function
bcd2ascii_uint16:
    lsl     w2, w0, #16
    mov     w0, #0
    .rept   4
    ror     w2, w2, #28
    and     w3, w2, #15
    orr     w0, w3, w0, lsl #8
    .endr
    orr     w0, w0, #0x30303030
    ret
    .size   bcd2ascii_uint16, .-bcd2ascii_uint16

// Spread a zero-extended word by halfwords, bytes, then nibbles.
// AArch64 shifted operands and logical immediates need no scratch.
    .macro  expand reg
    orr     \reg, \reg, \reg, lsl #16
    and     \reg, \reg, #0x0000ffff0000ffff
    orr     \reg, \reg, \reg, lsl #8
    and     \reg, \reg, #0x00ff00ff00ff00ff
    orr     \reg, \reg, \reg, lsl #4
    and     \reg, \reg, #0x0f0f0f0f0f0f0f0f
    orr     \reg, \reg, #0x3030303030303030
    .endm

// Eight digits to x0. Preserve all other integer registers.
    .global bcd2ascii_uint32
    .global dwordbcd2ascii
    .type   bcd2ascii_uint32, %function
    .type   dwordbcd2ascii, %function
bcd2ascii_uint32:
dwordbcd2ascii:
    mov     w0, w0
    expand  x0
    ret
    .size   bcd2ascii_uint32, .-bcd2ascii_uint32
    .size   dwordbcd2ascii, .-dwordbcd2ascii

// Sixteen digits to x1:x0, high half first in this notation.
    .global bcd2ascii_uint64
    .global qwordbcd2ascii
    .type   bcd2ascii_uint64, %function
    .type   qwordbcd2ascii, %function
bcd2ascii_uint64:
qwordbcd2ascii:
    lsr     x1, x0, #32
    mov     w0, w0
    expand  x0
    expand  x1
    ret
    .size   bcd2ascii_uint64, .-bcd2ascii_uint64
    .size   qwordbcd2ascii, .-qwordbcd2ascii

// Legacy subword rotations use a repeated halfword or byte to emulate
// wrapping in a narrower register. Preserve all scratch registers.
    .macro  rotate_low bits, distance
    .if     \bits == 16
    uxth    w2, w0
    orr     w2, w2, w2, lsl #16
    .else
    uxtb    w2, w0
    orr     w2, w2, w2, lsl #8
    .endif
    lsr     w2, w2, #\distance
    bfi     w0, w2, #0, #\bits
    .endm

// Supply two ASCII prefixes and interleave by halfword and byte rotations.
    .global bytebcd2ascii
    .type   bytebcd2ascii, %function
bytebcd2ascii:
    str     x2, [sp, #-16]!
    uxtb    w0, w0
    mov     w2, #0x3300
    orr     w0, w0, w2
    rotate_low 16, 12
    rotate_low 8, 4
    ldr     x2, [sp], #16
    ret
    .size   bytebcd2ascii, .-bytebcd2ascii

// Interleave four ASCII prefixes using the archive word rotation order.
    .global wordbcd2ascii
    .type   wordbcd2ascii, %function
wordbcd2ascii:
    str     x2, [sp, #-16]!
    movk    w0, #0x3333, lsl #16
    ror     w0, w0, #28
    rotate_low 16, 4
    ror     w0, w0, #24
    rotate_low 16, 4
    rotate_low 8, 4
    ldr     x2, [sp], #16
    ret
    .size   wordbcd2ascii, .-wordbcd2ascii

// ASIMD, q0 input (also q1 for 256 bits), x0 output of twice the input
// size. Write all high digits then all low digits in original byte order.
// No return value. Clobber v2–v7. Unaligned normal memory is supported.
    .irp    width, 128, 256
    .global bcd2ascii_uint\width
    .type   bcd2ascii_uint\width, %function
bcd2ascii_uint\width:
    movi    v6.16b, #15
    movi    v7.16b, #48
    ushr    v2.16b, v0.16b, #4
    and     v4.16b, v0.16b, v6.16b
    orr     v2.16b, v2.16b, v7.16b
    orr     v4.16b, v4.16b, v7.16b
    .if     \width == 256
    ushr    v3.16b, v1.16b, #4
    and     v5.16b, v1.16b, v6.16b
    orr     v3.16b, v3.16b, v7.16b
    orr     v5.16b, v5.16b, v7.16b
    stp     q2, q3, [x0]
    stp     q4, q5, [x0, #32]
    .else
    stp     q2, q4, [x0]
    .endif
    ret
    .size   bcd2ascii_uint\width, .-bcd2ascii_uint\width
    .endr

    .section .note.GNU-stack,"",%progbits
