# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Validate the drag callback against synthetic LP64 events.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "drag.inc"
    .section .bss
    .balign 4
moves:
    .skip   4
    .section .data
    .balign 8
event:
    .word   4, 0
    .quad   0
    .word   0, 0x87654321
    .double 1.0, 2.0
    .quad   0
    .word   0, 3
    .quad   0
    .double -70.75, 45.875

    .section .text
# Linux entry, no arguments. Count verified moves in .bss. Expect no move
# for right or double presses, one for the left press. Exit 1 on mismatch.
    .global _start
    .type   _start, @function
_start:
    lla     s1, moves
    lla     s2, event
    li      a0, 10
    mv      a1, s2
    call    drag
    li      t6, 1
    bne     a0, t6, .Lfail
    lw      a2, 0(s1)
    bnez    a2, .Lfail
    li      a2, 1
    sw      a2, 52(s2)
    li      a2, 5
    sw      a2, 0(s2)
    li      a0, 10
    mv      a1, s2
    call    drag
    li      t6, 1
    bne     a0, t6, .Lfail
    lw      a2, 0(s1)
    bnez    a2, .Lfail
    li      a2, 4
    sw      a2, 0(s2)
    li      a0, 10
    mv      a1, s2
    call    drag
    li      t6, 1
    bne     a0, t6, .Lfail
    lw      a2, 0(s1)
    li      t6, 1
    bne     a2, t6, .Lfail
    mv      a0, zero
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Return a distinct window token and poison the caller's event register.
    .type   gtk_widget_get_toplevel, @function
gtk_widget_get_toplevel:
    li      t6, 10
    bne     a0, t6, .Lfail
    li      a0, 20
    mv      a1, zero
    ret
    .size   gtk_widget_get_toplevel, .-gtk_widget_get_toplevel

# Verify a0 window, a1 button, a2/a3 coordinates and a4 timestamp.
# Increment the private counter only after checking all arguments.
    .type   gtk_window_begin_move_drag, @function
gtk_window_begin_move_drag:
    li      t6, 20
    bne     a0, t6, .Lfail
    li      t6, 1
    bne     a1, t6, .Lfail
    li      t6, -70
    bne     a2, t6, .Lfail
    li      t6, 45
    bne     a3, t6, .Lfail
    li      a5, 0x87654321
    sext.w  a5, a5
    bne     a4, a5, .Lfail
    lla     a5, moves
    lw      a6, 0(a5)
    addi    a6, a6, 1
    sw      a6, 0(a5)
    ret
    .size   gtk_window_begin_move_drag, .-gtk_window_begin_move_drag

    .section .note.GNU-stack,"",@progbits
