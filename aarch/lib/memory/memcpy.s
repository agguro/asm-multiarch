// =============================================================================
// Project:      asm-linux-maintenance
// File:         memcpy.s
// Author:       Agner Fog (original memcpySSE2.asm)
// Date:         2008-07-09, revised 2008-08-24 (original)
// Description:  Copy disjoint spans using scalar chunks or aligned NEON merges.
// Architecture: AArch64 | Armv8-A little-endian Linux AAPCS64
// Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
// =============================================================================

    .section .data
    .balign 8
    .global _CacheBypassLimit, _NonTempMoveLimit
    .protected _CacheBypassLimit, _NonTempMoveLimit
    .type   _CacheBypassLimit, %object
    .type   _NonTempMoveLimit, %object
_CacheBypassLimit:
_NonTempMoveLimit:
    .quad   4194304
    .size   _CacheBypassLimit, 8
    .size   _NonTempMoveLimit, 8

    .section .rodata
.Lindices:
    .byte   0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15

    .section .text
    .p2align 2

// Each entry returns the original x0 destination. x1 source and x0 must
// cover x2 disjoint bytes of normal memory. No checks or error return.
// Vector entries require ASIMD and readable containing 16-byte blocks.
// Clobber x1-x12, v0-v7 and NZCV. x3 tracks the output cursor.
// Scalar _memcpy uses only general registers and accesses exact spans.
    .global _memcpy
    .type   _memcpy, %function
_memcpy:
    mov     x3, x0
    b       .Lchunks
    .size   _memcpy, .-_memcpy

    .macro  vector_copy name, strategy
    .global \name
    .type   \name, %function
\name:
    mov     w4, #\strategy
    b       .Lvector
    .size   \name, .-\name
    .endm
    vector_copy memcpy_ext, 0
    vector_copy memcpy_tbl, 1
    vector_copy memcpy_merge, 2

.Lvector:
    mov     x3, x0
    cmp     x2, #64
    b.lo    .Lchunks
.Lalign:
    tst     x3, #15
    b.eq    .Lprepare
    ldrb    w5, [x1], #1
    strb    w5, [x3], #1
    sub     x2, x2, #1
    b       .Lalign
.Lprepare:
    adrp    x5, _CacheBypassLimit
    ldr     x5, [x5, :lo12:_CacheBypassLimit]
    and     x6, x2, #-32
    and     x2, x2, #31
    cmp     x6, x5
    cset    w7, hi
    and     x8, x1, #15
    sub     x1, x1, x8
    cbz     x8, .Laligned
    cbz     w4, .Lselect
    adr     x9, .Lindices
    ldr     q5, [x9]
    dup     v6.16b, w8
    add     v5.16b, v5.16b, v6.16b
    movi    v6.16b, #16
    sub     v6.16b, v5.16b, v6.16b  // Negative indices wrap out of range.
    b       .Lunaligned
.Lselect:
    // EXT needs a constant byte offset. Each slot is three instructions.
    adr     x9, .Lslots
    add     x10, x8, x8, lsl #1
    add     x9, x9, x10, lsl #2
.Lunaligned:
    ldp     q0, q1, [x1], #32
    ldr     q2, [x1]
    cbz     w4, .Ldispatch
    cmp     w4, #1
    b.ne    .Lmerge
    tbl     v3.16b, {v0.16b, v1.16b}, v5.16b
    tbl     v4.16b, {v1.16b, v2.16b}, v5.16b
    b       .Lstore
.Lmerge:
    tbl     v3.16b, {v0.16b}, v5.16b
    tbl     v7.16b, {v1.16b}, v6.16b
    orr     v3.16b, v3.16b, v7.16b
    tbl     v4.16b, {v1.16b}, v5.16b
    tbl     v7.16b, {v2.16b}, v6.16b
    orr     v4.16b, v4.16b, v7.16b
    b       .Lstore
.Ldispatch:
    br      x9
.Lslots:
    .irp    n, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
    ext     v3.16b, v0.16b, v1.16b, #\n
    ext     v4.16b, v1.16b, v2.16b, #\n
    b       .Lstore
    .endr
.Laligned:
    ldp     q3, q4, [x1], #32
.Lstore:
    cbnz    w7, .Lstream
    stp     q3, q4, [x3]
    b       .Ladvance
.Lstream:
    stnp    q3, q4, [x3]
.Ladvance:
    add     x3, x3, #32
    subs    x6, x6, #32
    b.eq    .Ltail
    cbz     x8, .Laligned
    b       .Lunaligned
.Ltail:
    add     x1, x1, x8              // Restore the exact byte position.
.Lchunks:
    cmp     x2, #32
    b.lo    .Lsmall
    ldp     x9, x10, [x1], #16
    ldp     x11, x12, [x1], #16
    stp     x9, x10, [x3], #16
    stp     x11, x12, [x3], #16
    sub     x2, x2, #32
    b       .Lchunks
.Lsmall:
    tbz     x2, #4, .Leight
    ldp     x9, x10, [x1], #16
    stp     x9, x10, [x3], #16
.Leight:
    tbz     x2, #3, .Lfour
    ldr     x9, [x1], #8
    str     x9, [x3], #8
.Lfour:
    tbz     x2, #2, .Ltwo
    ldr     w9, [x1], #4
    str     w9, [x3], #4
.Ltwo:
    tbz     x2, #1, .Lone
    ldrh    w9, [x1], #2
    strh    w9, [x3], #2
.Lone:
    tbz     x2, #0, .Lreturn
    ldrb    w9, [x1]
    strb    w9, [x3]
.Lreturn:
    ret

    .section .note.GNU-stack,"",%progbits
