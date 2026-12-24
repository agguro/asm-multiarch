// =============================================================================
// Project:      asm-linux-maintenance
// File:         strlen.s
// Description:  Count bytes with aligned word loads and subtraction masks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 little endian
// =============================================================================

    .section .text
    .p2align 2

// strlen takes a readable NUL-terminated string at x0, any alignment.
// Return its byte length excluding NUL in x0. Clobber x1-x4 and NZCV.
// Reads through the final aligned word in ordinary memory. No writes.
    .global strlen
    .type   strlen, %function
strlen:
    mov     x1, x0
.Lalign:
    tst     x1, #7
    b.eq    .Lmasks
    ldrb    w2, [x1]
    cbz     w2, .Ldone
    add     x1, x1, #1
    b       .Lalign

.Lmasks:
    mov     x2, #0x0101010101010101
.Lword:
    ldr     x3, [x1]
    sub     x4, x3, x2
    bic     x4, x4, x3
    ands    x4, x4, #0x8080808080808080
    b.ne    .Lhit
    add     x1, x1, #8
    b       .Lword

.Lhit:
    // Borrow into a later 0x01 can set an extra bit. Only use the first.
    rbit    x4, x4
    clz     x4, x4
    add     x1, x1, x4, lsr #3
.Ldone:
    sub     x0, x1, x0
    ret
    .size   strlen, .-strlen

    .section .note.GNU-stack,"",%progbits
