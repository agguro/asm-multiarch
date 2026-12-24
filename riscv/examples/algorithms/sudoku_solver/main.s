# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show the original puzzle and first solution on stdout.
# Memory Layout:
#   Each board has ten 38-byte rules and nine 38-byte rows plus a newline.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SIDE, 9
    .equ    WIDTH, 4*SIDE+1
    .equ    BOARD_BYTES, (2*SIDE+1)*(WIDTH+1)+1
    .section .rodata
title:
    .ascii  "********************************\n"
    .ascii  "        Sudoku Solver\n"
    .ascii  "********************************\n\n"
title_end:
failure:
    .ascii  "No solution exists for the given Sudoku\n\n"
failure_end:

    .section .data
    .balign 4
    .type   grid, @object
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
    .type   board, @object
board:
    .skip   BOARD_BYTES
    .size   board, .-board

    .section .text
    .p2align 2

# No inputs. Exit zero for solved, one for unsolved and two on write
# error. Display the input before attempting to modify the grid.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDOUT
    lla     a1, title
    lla     a2, title_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lerror
    call    .Ldisplay
    bltz    a0, .Lerror
    lla     a0, grid
    call    solve_sudoku
    beqz    a0, .Lunsolved
    call    .Ldisplay
    bltz    a0, .Lerror
    li      a0, 0
    j       .Lexit
.Lunsolved:
    li      a0, STDOUT
    lla     a1, failure
    lla     a2, failure_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lerror
    li      a0, 1
    j       .Lexit
.Lerror:
    li      a0, 2
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Render the private grid into board. No inputs. Return count or negative
# errno in a0 via write_span. Changes volatile registers and board.
    .type   .Ldisplay, @function
.Ldisplay:
    lla     a1, board
    mv      a2, a1
    lla     a3, grid
    li      a4, SIDE
    li      a5, ' '
    li      a6, '|'
    li      a7, 10
.Lrule:
    li      t0, WIDTH
    li      t1, '-'
.Ldash:
    sb      t1, 0(a2)
    addi    a2, a2, 1
    addi    t0, t0, -1
    bnez    t0, .Ldash
    sb      a7, 0(a2)
    addi    a2, a2, 1
    beqz    a4, .Lfinish
    li      t0, SIDE
    sb      a6, 0(a2)
    addi    a2, a2, 1
.Lcell:
    lw      t1, 0(a3)
    addi    a3, a3, 4
    mv      t2, a5                  # Blanks appear as spaces.
    beqz    t1, .Lemit
    addi    t2, t1, '0'
.Lemit:
    sb      a5, 0(a2)
    sb      t2, 1(a2)
    sb      a5, 2(a2)
    sb      a6, 3(a2)
    addi    a2, a2, 4
    addi    t0, t0, -1
    bnez    t0, .Lcell
    sb      a7, 0(a2)
    addi    a2, a2, 1
    addi    a4, a4, -1
    j       .Lrule
.Lfinish:
    sb      a7, 0(a2)
    li      a0, STDOUT
    li      a2, BOARD_BYTES
    tail    write_span
    .size   .Ldisplay, .-.Ldisplay

    .section .note.GNU-stack,"",@progbits
