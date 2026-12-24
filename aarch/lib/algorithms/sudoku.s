// =============================================================================
// Project:      asm-linux-maintenance
// File:         sudoku.s
// Description:  Validate clues, then fill blanks recursively in row order.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    SIDE, 9
    .equ    CELLS, SIDE*SIDE
    .equ    BOX, 3
    .section .text
    .p2align 2

// solve_sudoku takes exclusive writable access to 81 aligned uint32 cells
// at x0. Zero denotes a blank. Return w0=1 for the first solution or 0
// for invalid or impossible input, restoring all cells on failure.
// Clobbers AAPCS64 volatile registers and NZCV. No external calls.
    .global solve_sudoku
    .type   solve_sudoku, %function
solve_sudoku:
    .cfi_startproc
    stp     x29, x30, [sp, #-16]!
    .cfi_def_cfa_offset 16
    .cfi_offset x29, -16
    .cfi_offset x30, -8
    mov     x29, sp
    mov     x1, xzr
.Lvalidate:
    ldr     w2, [x0, x1, lsl #2]
    cbz     w2, .Lnext
    cmp     w2, #SIDE
    b.hi    .Linvalid
    str     wzr, [x0, x1, lsl #2]  // Exclude the clue from its own scan
    bl      .Lallowed
    str     w2, [x0, x1, lsl #2]
    cbz     w3, .Linvalid
.Lnext:
    add     x1, x1, #1
    cmp     x1, #CELLS
    b.lo    .Lvalidate
    mov     x1, xzr
    bl      .Lsearch
    mov     w0, w3
    b       .Lreturn
.Linvalid:
    mov     w0, wzr
.Lreturn:
    ldp     x29, x30, [sp], #16
    .cfi_restore x29
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   solve_sudoku, .-solve_sudoku

// Private search from x1 in grid x0. Preserve x0. Return success in w3,
// clobber x1-x12 and NZCV. Each active blank needs one 32-byte frame.
    .type   .Lsearch, %function
.Lsearch:
    .cfi_startproc
.Lfind:
    cmp     x1, #CELLS
    b.eq    .Lsolved
    ldr     w2, [x0, x1, lsl #2]
    cbz     w2, .Lblank
    add     x1, x1, #1
    b       .Lfind
.Lsolved:
    mov     w3, #1
    ret
.Lblank:
    stp     x29, x30, [sp, #-32]!
    .cfi_def_cfa_offset 32
    .cfi_offset x29, -32
    .cfi_offset x30, -24
    mov     x29, sp
.Ltry:
    add     w2, w2, #1
    bl      .Lallowed
    cbz     w3, .Ladvance
    str     w2, [x0, x1, lsl #2]
    stp     x1, x2, [sp, #16]
    add     x1, x1, #1
    bl      .Lsearch
    cbnz    w3, .Lunwind
    ldp     x1, x2, [sp, #16]
    str     wzr, [x0, x1, lsl #2]  // Deeper calls restored their own blanks
.Ladvance:
    cmp     w2, #SIDE
    b.lo    .Ltry
.Lunwind:
    ldp     x29, x30, [sp], #32
    .cfi_restore x29
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   .Lsearch, .-.Lsearch

// Private predicate for digit w2 at blank x1 in grid x0. Preserve x0-x2,
// return w3=1 if allowed. Clobber x4-x12 and NZCV. No writes.
    .type   .Lallowed, %function
.Lallowed:
    mov     w3, wzr
    mov     x4, #SIDE
    mov     x5, #BOX
    udiv    x6, x1, x4              // Row
    msub    x7, x6, x4, x1          // Column
    mul     x8, x6, x4              // Row start
    udiv    x9, x6, x5
    udiv    x10, x7, x5
    madd    x9, x9, x4, x10
    mul     x9, x9, x5              // Box origin = 27*box_row + 3*box_col
    mov     x10, xzr
.Lscan:
    ldr     w11, [x0, x8, lsl #2]
    cmp     w11, w2
    b.eq    .Lchecked
    ldr     w11, [x0, x7, lsl #2]
    cmp     w11, w2
    b.eq    .Lchecked
    udiv    x11, x10, x5
    msub    x12, x11, x5, x10
    madd    x12, x11, x4, x12
    add     x12, x12, x9
    ldr     w11, [x0, x12, lsl #2]
    cmp     w11, w2
    b.eq    .Lchecked
    add     x8, x8, #1
    add     x7, x7, #SIDE
    add     x10, x10, #1
    cmp     x10, #SIDE
    b.lo    .Lscan
    mov     w3, #1
.Lchecked:
    ret
    .size   .Lallowed, .-.Lallowed

    .section .note.GNU-stack,"",%progbits
