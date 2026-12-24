# =============================================================================
# Project:      asm-linux-maintenance
# File:         sudoku.s
# Description:  Validate Sudoku clues and backtrack over blanks in row order.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    SIDE, 9
    .equ    CELLS, SIDE*SIDE
    .section .text
    .p2align 2

# solve_sudoku receives 81 aligned writable uint32 cells at a0. Zero
# marks a blank. Return one in a0 with the first solution or zero with
# the original board restored. Clobber volatile registers. Each frame
# retains board s0, current index s1 and proposed digit s2.
    .global solve_sudoku
    .type   solve_sudoku, @function
solve_sudoku:
    addi    sp, sp, -32
    sd      ra, 24(sp)
    sd      s0, 16(sp)
    sd      s1, 8(sp)
    sd      s2, 0(sp)
    mv      s0, a0
    li      s1, 0
.Lvalidate:
    slli    t0, s1, 2
    add     t0, s0, t0
    lwu     s2, 0(t0)
    beqz    s2, .Lnext_clue
    li      t1, SIDE
    bgtu    s2, t1, .Linvalid
    sw      zero, 0(t0)             # Exclude this clue from its own test.
    call    .Lallowed
    slli    t0, s1, 2
    add     t0, s0, t0
    sw      s2, 0(t0)
    beqz    a0, .Linvalid
.Lnext_clue:
    addi    s1, s1, 1
    li      t0, CELLS
    bltu    s1, t0, .Lvalidate
    li      s1, 0
    call    .Lsearch
    j       .Lrestore
.Linvalid:
    li      a0, 0
.Lrestore:
    ld      s2, 0(sp)
    ld      s1, 8(sp)
    ld      s0, 16(sp)
    ld      ra, 24(sp)
    addi    sp, sp, 32
    ret
    .size   solve_sudoku, .-solve_sudoku

# Private recursion. Scan from s1 and save the parent state only if
# another blank exists. Returns a0 Boolean. Preserve s0-s2.
    .type   .Lsearch, @function
.Lsearch:
    mv      t0, s1
    li      t1, CELLS
.Lscan:
    beq     t0, t1, .Lsolved
    slli    t2, t0, 2
    add     t2, s0, t2
    lw      t3, 0(t2)
    beqz    t3, .Lblank
    addi    t0, t0, 1
    j       .Lscan
.Lsolved:
    li      a0, 1
    ret
.Lblank:
    addi    sp, sp, -32
    sd      ra, 24(sp)
    sd      s0, 16(sp)
    sd      s1, 8(sp)
    sd      s2, 0(sp)
    mv      s1, t0
    li      s2, 1
.Ltry:
    call    .Lallowed
    beqz    a0, .Lnext_digit
    slli    t0, s1, 2
    add     t0, s0, t0
    sw      s2, 0(t0)
    call    .Lsearch
    bnez    a0, .Lrestore
    slli    t0, s1, 2
    add     t0, s0, t0
    sw      zero, 0(t0)             # Undo the guess before trying another.
.Lnext_digit:
    addi    s2, s2, 1
    li      t0, SIDE
    bleu    s2, t0, .Ltry
    j       .Linvalid
    .size   .Lsearch, .-.Lsearch

# Private leaf. s1 is blank. Return one in a0 if s2 is absent from
# the row, column and box. Use a1-a5 and t0-t6 as byte indices.
    .type   .Lallowed, @function
.Lallowed:
    li      t0, SIDE
    divu    t1, s1, t0
    remu    t2, s1, t0
    li      t3, SIDE*4
    mul     t4, t1, t3
    add     a1, s0, t4
    slli    t4, t2, 2
    add     a2, s0, t4
    li      t5, 3
    remu    t6, t1, t5
    mul     t6, t6, t3
    sub     a3, a1, t6              # Start of the box's top row
    remu    t6, t2, t5
    sub     t2, t2, t6
    slli    t2, t2, 2
    add     a3, a3, t2
    li      a4, 0
    li      a0, 0
.Lunit:
    lw      a5, 0(a1)
    beq     a5, s2, .Lresult
    lw      a5, 0(a2)
    beq     a5, s2, .Lresult
    lw      a5, 0(a3)
    beq     a5, s2, .Lresult
    addi    a1, a1, 4
    addi    a2, a2, SIDE*4
    addi    a3, a3, 4
    addi    a4, a4, 1
    remu    t6, a4, t5
    bnez    t6, .Lcontinue
    addi    a3, a3, 24              # Skip six cells after a box row.
.Lcontinue:
    bltu    a4, t0, .Lunit
    li      a0, 1
.Lresult:
    ret
    .size   .Lallowed, .-.Lallowed

    .section .note.GNU-stack,"",@progbits
