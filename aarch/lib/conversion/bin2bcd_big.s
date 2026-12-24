// =============================================================================
// Project:      asm-linux-maintenance
// File:         bin2bcd_big.s
// Description:  Convert little-endian bytes by multiword double dabble.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// bin2bcdP_big takes byte count x0, source x1 and disjoint output x2.
// Reserve 8 * ceil(155 * count / 1024) writable bytes. Return the low
// packed limb in x0 or zero without access for counts outside 1..2^32-1.
// Clobbers x3–x12 and NZCV. No alignment requirement on normal memory.
    .global bin2bcdP_big
    .type   bin2bcdP_big, %function
bin2bcdP_big:
    cbz     x0, .Ldone
    lsr     x3, x0, #32
    cbnz    x3, .Linvalid
    mov     x3, #155
    mov     x4, #1023
    madd    x3, x0, x3, x4
    lsr     x3, x3, #10             // 16 decimal digits per limb
    add     x3, x2, x3, lsl #3
    mov     x4, x2
.Lclear:
    str     xzr, [x4], #8
    cmp     x4, x3
    b.lo    .Lclear
    mov     x5, #0x3333333333333333
.Lbyte:
    sub     x0, x0, #1
    ldrb    w6, [x1, x0]            // Start with the highest source byte
    mov     w7, #8
.Lbit:
    ubfx    x8, x6, #7, #1
    lsl     w6, w6, #1
    mov     x4, x2
.Llimb:
    ldr     x9, [x4]
    // Adding three sets each digit's high bit exactly for digits 5–9.
    // Spread those bits to correction values without inter-digit carry.
    add     x10, x9, x5
    and     x10, x10, #0x8888888888888888
    add     x9, x9, x10, lsr #2
    add     x9, x9, x10, lsr #3
    orr     x11, x8, x9, lsl #1
    lsr     x8, x9, #63             // Propagate to the next higher limb
    str     x11, [x4], #8
    cmp     x4, x3
    b.lo    .Llimb
    subs    w7, w7, #1
    b.ne    .Lbit
    cbnz    x0, .Lbyte
    ldr     x0, [x2]
.Ldone:
    ret
.Linvalid:
    mov     x0, #0
    ret
    .size   bin2bcdP_big, .-bin2bcdP_big

    .section .note.GNU-stack,"",%progbits
