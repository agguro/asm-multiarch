# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Exercise both sensitivity transitions without a display.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "main.s"
    .section .bss
    .balign 2
flags:
    .skip   2
    .section .text.probe,"ax",@progbits
    .p2align 2
# Use widget names as stand-ins for borrowed buttons. Check each count
# and both sensitivity bytes. Poison the bytes before each signal so a
# missed setter cannot accidentally reuse the previous value.
    .macro  click first, second, count, undo, redo
    lla     a0, flags
    li      a1, -1
    sh      a1, 0(a0)
    lla     a0, \first
    lla     a1, \second
    call    change
    lla     a0, .Lcount
    lw      a0, 0(a0)
    li      t6, \count
    bne     a0, t6, .Lbad
    lla     a0, flags
    lhu     a0, 0(a0)
    li      t6, (\undo + 256 * \redo)
    bne     a0, t6, .Lbad
    .endm

# Linux entry, no input. Return zero only after reaching both limits
# and restoring the initial state.
    .global probe
    .type   probe, @function
probe:
    click   .Lundo_name, .Lredo_name, 1, 1, 1
    click   .Lundo_name, .Lredo_name, 0, 0, 1
    .irp    n, 1, 2, 3, 4
    click   .Lredo_name, .Lundo_name, \n, 1, 1
    .endr
    click   .Lredo_name, .Lundo_name, 5, 1, 0
    .irp    n, 4, 3, 2
    click   .Lundo_name, .Lredo_name, \n, 1, 1
    .endr
    mv      a0, zero
    call    exit
.Lbad:
    li      a0, 1
    call    exit
    .size   probe, .-probe

# The synthetic widget token a0 already points at the requested name.
    .type   gtk_widget_get_name, @function
gtk_widget_get_name:
    ret
    .size   gtk_widget_get_name, .-gtk_widget_get_name

# Store a1 in the slot corresponding to the widget a0. Void return.
    .type   gtk_widget_set_sensitive, @function
gtk_widget_set_sensitive:
    lla     a2, .Lundo_name
    xor     a3, a0, a2
    snez    a3, a3
    lla     a2, flags
    add     a2, a2, a3
    sb      a1, 0(a2)
    ret
    .size   gtk_widget_set_sensitive, .-gtk_widget_set_sensitive

    .section .note.GNU-stack,"",@progbits
