// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show the original puzzle and first solution on stdout.
// Memory Layout:
//   Each board has ten 38-byte rules and nine 38-byte rows plus a newline.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SIDE, 9
    .equ    WIDTH, 4*SIDE+1
    .equ    BOARD_BYTES, (2*SIDE+1)*(WIDTH+1)+1
    .section .rodata
title:
    .ascii  "********************************\n"
    .ascii  "        Sudoku Solver\n"
    .ascii  "********************************\n\n"
    .equ    TITLE_LEN, .-title
failure:
    .ascii  "No solution exists for the given Sudoku\n\n"
    .equ    FAILURE_LEN, .-failure

    .section .data
    .balign 4
    .type   grid, %object
grid:
    .long   0, 9, 0, 0, 0, 0, 8, 5, 3
    .long   0, 0, 0, 8, 0, 0, 0, 0, 4
    .long   0, 0, 8, 2, 0, 3, 0, 6, 9
    .long   5, 7, 4, 0, 0, 2, 0, 0, 0
    .long   0, 0, 0, 0, 0, 0, 0, 0, 0
    .long   0, 0, 0, 9, 0, 0, 6, 4, 7
    .long   9, 4, 0, 1, 0, 8, 5, 0, 0
    .long   7, 0, 0, 0, 0, 6, 0, 0, 0
    .long   6, 8, 2, 0, 0, 0, 0, 9, 0
    .size   grid, .-grid

    .section .bss
    .type   board, %object
board:
    .skip   BOARD_BYTES
    .size   board, .-board

    .section .text
    .p2align 2

// Process entry without arguments. Exit 0 solved, 1 unsolved, 2 on
// returned output errors. Linux supplies an aligned initial stack.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #STDOUT
    adr     x1, title
    mov     x2, #TITLE_LEN
    bl      write_span
    tbnz    x0, #63, .Lerror
    bl      .Ldisplay
    tbnz    x0, #63, .Lerror
    adr     x0, grid
    bl      solve_sudoku
    cbz     w0, .Lunsolved
    bl      .Ldisplay
    tbnz    x0, #63, .Lerror
    mov     x0, #0
    b       .Lexit
.Lunsolved:
    mov     x0, #STDOUT
    adr     x1, failure
    mov     x2, #FAILURE_LEN
    bl      write_span
    tbnz    x0, #63, .Lerror
    mov     x0, #1
    b       .Lexit
.Lerror:
    mov     x0, #2
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Render grid into the private board buffer and tail-call write_span.
// No arguments. Return byte count or negative errno in x0. Clobber
// volatile registers and flags. Zero cells appear as spaces.
    .type   .Ldisplay, %function
.Ldisplay:
    adr     x1, board
    mov     x2, x1
    adr     x3, grid
    mov     w4, #SIDE
    mov     w5, #' '
    mov     w6, #'|'
    mov     w7, #10
.Lrule:
    mov     w8, #WIDTH
    mov     w9, #'-'
.Ldash:
    strb    w9, [x2], #1
    subs    w8, w8, #1
    b.ne    .Ldash
    strb    w7, [x2], #1
    cbz     w4, .Lfinish
    mov     w8, #SIDE
    strb    w6, [x2], #1
.Lcell:
    ldr     w9, [x3], #4
    cmp     w9, #0
    add     w9, w9, #'0'
    csel    w9, w5, w9, eq
    strb    w5, [x2], #1
    strb    w9, [x2], #1
    strb    w5, [x2], #1
    strb    w6, [x2], #1
    subs    w8, w8, #1
    b.ne    .Lcell
    strb    w7, [x2], #1
    sub     w4, w4, #1
    b       .Lrule
.Lfinish:
    strb    w7, [x2]
    mov     x0, #STDOUT
    mov     x2, #BOARD_BYTES
    b       write_span
    .size   .Ldisplay, .-.Ldisplay

    .section .note.GNU-stack,"",%progbits
