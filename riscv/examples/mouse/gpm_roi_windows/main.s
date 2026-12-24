# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Route motion and button events to four terminal regions.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../ansi.inc"
    .section .rodata
grid:
    .byte   1, 1, 12, 1, 1, 40, 12, 40  # Top and left, column-major order
entered:
    .ascii  "Entered              "
leaving:
    .ascii  "Leaving              "
pressed:
    .ascii  "Mouse button down    "
released:
    .ascii  "Mouse button up      "
left:
    .ascii  "Left Button clicked  "
middle:
    .ascii  "Middle Button clicked"
right:
    .ascii  "Right Button clicked "
blank:
    .fill   21, 1, 32

# s3 holds the grid base. s1 is the current region offset and s2
# the candidate offset. Eight denotes a point outside every region.
    .macro  origin index
    add     t2, s3, \index
    lbu     t0, 0(t2)
    lbu     t1, 1(t2)
    .endm
    .macro  position row
    origin  s1
    addi    t0, t0, \row
    addi    t1, t1, 1
    cursor  t0, t1
    .endm
    .macro  message text
    lla     a1, \text
    li      a2, 21
    copy_text
    .endm

    .macro  begin_ui
    lla     s3, grid
    lla     s5, frame
    append  hide
    li      s1, 0
.Ldraw:
    origin  s1
    box     38
    addi    s1, s1, 2
    li      t6, 8
    bltu    s1, t6, .Ldraw
    flush_frame
    .endm

# Unsigned offsets include borders and reject negative coordinates.
# On a transition, update the previous region before the new one.
    .macro  on_event
    lla     s5, frame
    li      s2, 0
.Lfind:
    origin  s2
    lhu     a0, 8(s6)
    sub     a0, a0, t1
    li      t6, 38
    bgeu    a0, t6, .Lnext
    lhu     a0, 10(s6)
    sub     a0, a0, t0
    li      t6, 10
    bltu    a0, t6, .Lfound
.Lnext:
    addi    s2, s2, 2
    li      t6, 8
    bltu    s2, t6, .Lfind
.Lfound:
    beq     s2, s1, .Laction
    li      t6, 8
    beq     s1, t6, .Lenter
    position 1
    message leaving
.Lenter:
    mv      s1, s2
    li      t6, 8
    beq     s1, t6, .Lflush
    position 1
    message entered
.Laction:
    li      t6, 8
    beq     s1, t6, .Lflush
    lw      t3, 12(s6)
    andi    t5, t3, down
    beq     t5, zero, .Lrelease
    position 8
    message pressed
    j       .Lbuttons
.Lrelease:
    andi    t5, t3, up
    beq     t5, zero, .Lflush
    position 8
    message released
.Lbuttons:
    position 5
    lbu     t0, 0(s6)
    andi    t1, t0, (1<<2)
    beqz    t1, .Lmiddle
    message left
    j       .Lflush
.Lmiddle:
    andi    t1, t0, (1<<1)
    beqz    t1, .Lright
    message middle
    j       .Lflush
.Lright:
    andi    t1, t0, (1<<0)
    beqz    t1, .Lclear
    message right
    j       .Lflush
.Lclear:
    message blank
.Lflush:
    flush_frame
    .endm
    .include "../gpm.inc"
