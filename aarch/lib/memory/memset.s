// =============================================================================
// Project:      asm-linux-maintenance
// File:         memset.s
// Author:       Agner Fog (original memsetSSE2.asm)
// Date:         2008-07-16 (original)
// Description:  Broadcast a byte over overlapping edges and aligned interiors.
// Architecture: AArch64 | Armv8-A little-endian Linux AAPCS64
// Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
// =============================================================================

    .section .text
    .p2align 2

// Fill x2 writable bytes of ordinary memory at x0 with the low byte of
// w1. Return x0 unchanged. Clobber x2-x7, NZCV and (ASIMD only) v0.
// No error return. Scalar _memset never executes vector instructions.
    .global _memset
    .type   _memset, %function
_memset:
    mov     x3, x0
    cmp     x2, #16
    b.ls    .Lsmall
    and     x4, x1, #255
    mov     x5, #0x0101010101010101
    mul     x4, x4, x5
.Lpairs:
    stp     x4, x4, [x3], #16
    sub     x2, x2, #16
    cmp     x2, #16
    b.hi    .Lpairs
.Lsmall:
    // Each instruction fills one byte. Skip 16-count slots, including
    // all stores for the zero-length case.
    adr     x4, .Ldone
    sub     x4, x4, x2, lsl #2
    br      x4
    .rept   16
    strb    w1, [x3], #1
    .endr
.Ldone:
    ret
    .size   _memset, .-_memset

// ASIMD entries share the scalar short path. Only memset_stream uses
// the cache threshold to select non-temporal paired stores.
    .global memset_neon, memset_stream
    .type   memset_neon, %function
    .type   memset_stream, %function
memset_neon:
    mov     x6, #-1
    b       .Ledges
    .size   memset_neon, .-memset_neon
memset_stream:
    adrp    x6, _CacheBypassLimit
    ldr     x6, [x6, :lo12:_CacheBypassLimit]
.Ledges:
    mov     x3, x0
    cmp     x2, #16
    b.ls    .Lsmall
    dup     v0.16b, w1
    add     x4, x0, x2
    str     q0, [x0]
    str     q0, [x4, #-16]
    add     x3, x0, #16
    and     x3, x3, #-16
    and     x4, x4, #-16
    cmp     x2, x6
    b.ls    .Lcached
.Lstream:
    add     x5, x3, #32
    cmp     x5, x4
    b.hi    .Lcached
    stnp    q0, q0, [x3]
    mov     x3, x5
    b       .Lstream
.Lcached:
    cmp     x3, x4
    b.hs    .Lreturn
    str     q0, [x3], #16
    b       .Lcached
.Lreturn:
    ret
    .size   memset_stream, .-memset_stream

    .section .note.GNU-stack,"",%progbits
