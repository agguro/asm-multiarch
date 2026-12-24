// =============================================================================
// Project:      asm-linux-maintenance
// File:         strlen32.s
// Author:       Agner Fog (original strlen32.asm)
// Date:         2008-07-06 (original)
// Description:  Search aligned four-byte words, masking the initial prefix.
// Architecture: AArch64 | Armv8-A little-endian Linux AAPCS64
// Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
// =============================================================================

    .section .text
    .p2align 2

// strlen32 and _strlen accept an ordinary NUL-terminated string at x0.
// The aligned words containing both endpoints must be readable. No writes.
// Return byte length in x0. Clobber x1-x5 and NZCV. No error return.
    .global strlen32, _strlen
    .type   strlen32, %function
    .type   _strlen, %function
strlen32:
_strlen:
    and     x1, x0, #-4
    and     w2, w0, #3
    lsl     w2, w2, #3
    mov     w3, #-1
    lsl     w3, w3, w2
    ldr     w4, [x1]
    orn     w4, w4, w3              // Force all preceding bytes to 0xff.
    mov     w5, #0x01010101
.Lsearch:
    sub     w2, w4, w5
    bic     w2, w2, w4
    ands    w2, w2, #0x80808080
    b.ne    .Lmatch
    ldr     w4, [x1, #4]!
    b       .Lsearch
.Lmatch:
    // Borrow into a higher byte cannot change the first match.
    rbit    w2, w2
    clz     w2, w2
    add     x1, x1, x2, lsr #3
    sub     x0, x1, x0
    ret
    .size   strlen32, .-strlen32
    .size   _strlen, .-_strlen

    .section .note.GNU-stack,"",%progbits
