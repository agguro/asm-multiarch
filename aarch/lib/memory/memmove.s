// =============================================================================
// Project:      asm-linux-maintenance
// File:         memmove.s
// Author:       Agner Fog (original memmoveSSE2.asm)
// Date:         2008-07-09 (original)
// Description:  Move overlapping spans using scalar chunks or aligned NEON merges.
// Architecture: AArch64 | Armv8-A little-endian Linux AAPCS64
// Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
// =============================================================================

    .section .rodata
.Lindices:
    .byte   0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15

    .section .text
    .p2align 2

// Move x2 bytes from x1 to x0, returning the original x0. Overlap is
// permitted. Require normal memory, with readable containing blocks for
// ASIMD variants. No error return. Clobber x1-x12, v0-v7 and NZCV.
// If destination is below source the unsigned difference wraps. Only
// a start inside the source requires descending addresses.
    .macro  move_entry name, forward, strategy
    .global \name
    .type   \name, %function
\name:
    sub     x3, x0, x1
    cbz     x3, .Lreturn
    cmp     x3, x2
    b.hs    \forward
    add     x3, x0, x2
    add     x1, x1, x2
    .if     \strategy == 3
    b       .Lchunks
    .else
    mov     w4, #\strategy
    b       .Lvector
    .endif
    .size   \name, .-\name
    .endm
    move_entry _memmove, _memcpy, 3
    move_entry memmove_ext, memcpy_ext, 0
    move_entry memmove_tbl, memcpy_tbl, 1
    move_entry memmove_merge, memcpy_merge, 2

.Lvector:
    cmp     x2, #64
    b.lo    .Lchunks
.Lalign:
    tst     x3, #15
    b.eq    .Lprepare
    ldrb    w5, [x1, #-1]!
    strb    w5, [x3, #-1]!
    sub     x2, x2, #1
    b       .Lalign
.Lprepare:
    adrp    x5, _NonTempMoveLimit
    ldr     x5, [x5, :lo12:_NonTempMoveLimit]
    and     x6, x2, #-32
    and     x2, x2, #31
    cmp     x6, x5
    cset    w7, hi
    and     x8, x1, #15
    sub     x1, x1, x8
    cbz     x8, .Laligned
    ldr     q2, [x1]                // Carry the high block before any stores.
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
    ldp     q0, q1, [x1, #-32]!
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
    ldp     q3, q4, [x1, #-32]!
.Lstore:
    mov     v2.16b, v0.16b          // Next high block survives overlap.
    sub     x3, x3, #32
    cbnz    w7, .Lstream
    stp     q3, q4, [x3]
    b       .Ladvance
.Lstream:
    stnp    q3, q4, [x3]
.Ladvance:
    subs    x6, x6, #32
    b.eq    .Ltail
    cbz     x8, .Laligned
    b       .Lunaligned
.Ltail:
    add     x1, x1, x8              // Restore the exact byte position.
.Lchunks:
    cmp     x2, #32
    b.lo    .Lsmall
    ldp     x9, x10, [x1, #-16]!
    ldp     x11, x12, [x1, #-16]!
    stp     x9, x10, [x3, #-16]!
    stp     x11, x12, [x3, #-16]!
    sub     x2, x2, #32
    b       .Lchunks
.Lsmall:
    tbz     x2, #4, .Leight
    ldp     x9, x10, [x1, #-16]!
    stp     x9, x10, [x3, #-16]!
.Leight:
    tbz     x2, #3, .Lfour
    ldr     x9, [x1, #-8]!
    str     x9, [x3, #-8]!
.Lfour:
    tbz     x2, #2, .Ltwo
    ldr     w9, [x1, #-4]!
    str     w9, [x3, #-4]!
.Ltwo:
    tbz     x2, #1, .Lone
    ldrh    w9, [x1, #-2]!
    strh    w9, [x3, #-2]!
.Lone:
    tbz     x2, #0, .Lreturn
    ldrb    w9, [x1, #-1]
    strb    w9, [x3, #-1]
.Lreturn:
    ret

    .section .note.GNU-stack,"",%progbits
