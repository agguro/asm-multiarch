// =============================================================================
// Project:      asm-linux-maintenance
// File:         u64tohex.s
// Description:  Format uppercase hexadecimal digits with a lowercase 0x prefix.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// u64tohex takes unsigned x0, writable buffer x1 and capacity x2.
// Return zero in x0, start in x1 and byte length in x2, without a NUL.
// Short buffers return 1, preserve x1 and x2 and may contain low digits.
// Clobber x0-x6 and NZCV. Leaf with no stack or alignment requirements.
    .global u64tohex
    .type   u64tohex, %function
u64tohex:
    .cfi_startproc
    add     x3, x1, x2
    mov     x4, x3
.Ldigit:
    cmp     x4, x1
    b.eq    .Lshort
    and     w5, w0, #15
    cmp     w5, #10
    add     w6, w5, #'A'-10
    add     w5, w5, #'0'
    csel    w5, w5, w6, lo
    strb    w5, [x4, #-1]!
    lsr     x0, x0, #4
    cbnz    x0, .Ldigit
    sub     x5, x4, x1
    cmp     x5, #2                  // Do not store a partial prefix
    b.lo    .Lshort
    mov     w5, #0x7830             // Little-endian "0x"
    strh    w5, [x4, #-2]!
    mov     x1, x4
    sub     x2, x3, x4
    ret
.Lshort:
    mov     x0, #1
    ret
    .cfi_endproc
    .size   u64tohex, .-u64tohex

    .section .note.GNU-stack,"",%progbits
