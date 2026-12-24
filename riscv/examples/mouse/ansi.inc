# =============================================================================
# Project:      asm-linux-maintenance
# File:         ansi.inc
# Description:  Assemble fixed 80 by 24 terminal frames before writing them.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    interface, 1
    .section .rodata
hide:
    .ascii  "\033[2J\033[H\033[?25l"
    .equ    hide_len, .-hide
restore:
    .ascii  "\033[0m\033[2J\033[H\033[?25h"
    .equ    restore_len, .-restore
    .section .bss
frame:
    .skip   4096                    # At most 40 rows of 38 cells + CSI codes

    .section .text
    .macro  end_ui
    li      a0, STDOUT
    lla     a1, restore
    li      a2, restore_len
    call    write_span
    bgez    a0, 1f
    li      s10, 1
1:
    .endm
    .macro  on_key
    lla     t0, key
    lbu     t0, 0(t0)
    li      t6, 4
    beq     t0, t6, .Lquit
    .endm

# s5 advances through the frame. a0–a4, a7 and t0 are scratch.
    .macro  flush_frame
    lla     a1, frame
    sub     a2, s5, a1
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbroken
    .endm
    .macro  copy_text
1:
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    sb      a3, 0(s5)
    addi    s5, s5, 1
    addi    a2, a2, -1
    bne     a2, zero, 1b
    .endm
    .macro  append text
    lla     a1, \text
    li      a2, \text\()_len
    copy_text
    .endm

# Append unsigned a0 as decimal digits. Push the sentinel and each
# remainder into aligned stack slots, then pop in display order.
    .macro  decimal
    li      a1, 10
    li      a2, -1
    addi    sp, sp, -16
    sw      a2, 0(sp)
1:
    divu    a2, a0, a1
    remu    a3, a0, a1
    addi    a3, a3, '0'
    addi    sp, sp, -16
    sw      a3, 0(sp)
    mv      a0, a2
    bnez    a0, 1b
2:
    lw      a0, 0(sp)
    addi    sp, sp, 16
    bltz    a0, 3f
    sb      a0, 0(s5)
    addi    s5, s5, 1
    j       2b
3:
    .endm

# Row and column are registers outside a0–a4.
    .macro  cursor row, col
    li      a0, 0x5b1b
    sb      a0, 0(s5)
    srli    a0, a0, 8
    sb      a0, 1(s5)
    addi    s5, s5, 2
    mv      a0, \row
    decimal
    li      a0, 59
    sb      a0, 0(s5)
    addi    s5, s5, 1
    mv      a0, \col
    decimal
    li      a0, 72
    sb      a0, 0(s5)
    addi    s5, s5, 1
    .endm

# Draw ten rows starting at t0 (top) and t1 (left). The two
# supported widths are 30 and 38. Clobbers t2–t6 and cursor scratch.
    .macro  box width
    mv      t2, t0
    li      t3, 0
.Lrow\@:
    cursor  t2, t1
    li      t4, (\width-2)
    li      t5, '|'
    li      t6, 32
    beqz    t3, .Ledge\@
    li      a4, 9
    bne     t3, a4, .Lfirst\@
.Ledge\@:
    li      t5, '+'
    li      t6, '-'
.Lfirst\@:
    sb      t5, 0(s5)
    addi    s5, s5, 1
.Lfill\@:
    sb      t6, 0(s5)
    addi    s5, s5, 1
    addi    t4, t4, -1
    bne     t4, zero, .Lfill\@
    sb      t5, 0(s5)
    addi    s5, s5, 1
    addi    t2, t2, 1
    addi    t3, t3, 1
    li      t6, 10
    bltu    t3, t6, .Lrow\@
    .endm
