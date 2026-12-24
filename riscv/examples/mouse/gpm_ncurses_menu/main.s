# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Highlight a menu on motion and report clicks on row 23.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../ansi.inc"
    .section .rodata
choices:
    .ascii  "Choice 1Choice 2Choice 3Choice 4Exit"
lengths:
    .byte   8, 8, 8, 8, 4
reverse:
    .ascii  "\033[7m"
    .equ    reverse_len, .-reverse
reset:
    .ascii  "\033[0m"
    .equ    reset_len, .-reset
selection:
    .ascii  "Choice made is : "
    .equ    selection_len, .-selection
chosen:
    .ascii  " String Chosen is \""
    .equ    chosen_len, .-chosen

    .macro  label_text
    lla     a1, choices
    slli    a3, s2, 3
    add     a1, a1, a3
    lla     a2, lengths
    add     a2, a2, s2
    lbu     a2, 0(a2)
    copy_text
    .endm

    .macro  begin_ui
    output  hide, hide_len
    li      s1, 0                   # Initially highlight Choice 1
    j       .Ldraw
    .endm

# s1 retains the highlighted choice. s2 indexes the current row.
# Unsigned comparisons also reject negative offsets from the box.
    .macro  on_event
    lhu     s2, 10(s6)
    addi    s2, s2, -10
    li      t6, 4
    bgtu    s2, t6, .Lpoll
    lhu     t0, 8(s6)
    addi    t0, t0, -27
    lla     t1, lengths
    add     t1, t1, s2
    lbu     t1, 0(t1)
    bgeu    t0, t1, .Lpoll          # Exclude the blank after each label
    lw      t0, 12(s6)
    andi    t1, t0, 1
    beqz    t1, .Lclick
    beq     s1, s2, .Lpoll
    mv      s1, s2
.Ldraw:
    lla     s5, frame
    li      t0, 7
    li      t1, 25
    box     30
    li      s2, 0
.Litem:
    addi    t0, s2, 10
    li      t1, 27
    cursor  t0, t1
    bne     s2, s1, .Lplain
    append  reverse
.Lplain:
    label_text
    append  reset
    addi    s2, s2, 1
    li      t6, 5
    bltu    s2, t6, .Litem
    flush_frame
    j       .Lpoll
.Lclick:
    andi    t5, t0, down
    beq     t5, zero, .Lpoll
    li      t6, 4
    beq     s2, t6, .Lquit
    lla     s5, frame
    li      t0, 23
    li      t1, 1
    cursor  t0, t1
    li      a1, 80
    li      a0, 32
.Lclear:
    sb      a0, 0(s5)
    addi    s5, s5, 1
    addi    a1, a1, -1
    bne     a1, zero, .Lclear
    li      t0, 23
    li      t1, 1
    cursor  t0, t1
    append  selection
    addi    a0, s2, 1
    decimal
    append  chosen
    label_text
    li      a0, 0x0a22
    sb      a0, 0(s5)
    srli    a0, a0, 8
    sb      a0, 1(s5)
    addi    s5, s5, 2
    flush_frame
    .endm
    .include "../gpm.inc"
