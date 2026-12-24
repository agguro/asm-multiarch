// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Exercise both sensitivity transitions without a display.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "main.s"
    .section .bss
flags:
    .skip   2
    .section .text.probe,"ax",%progbits
    .p2align 2
// Use widget names as stand-ins for borrowed buttons. Check each count
// and both sensitivity bytes. Poison the bytes before each signal so a
// missed setter cannot accidentally reuse the previous value.
    .macro  click first, second, count, undo, redo
    adr     x0, flags
    mov     w1, #-1
    strh    w1, [x0]
    adr     x0, \first
    adr     x1, \second
    bl      change
    adr     x0, .Lcount
    ldr     w0, [x0]
    cmp     w0, #\count
    b.ne    .Lbad
    adr     x0, flags
    ldrh    w0, [x0]
    cmp     w0, #(\undo + 256 * \redo)
    b.ne    .Lbad
    .endm

// Linux entry, no input. Return zero only after reaching both limits
// and restoring the initial state.
    .global probe
    .type   probe, %function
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
    mov     w0, wzr
    bl      exit
.Lbad:
    mov     w0, #1
    bl      exit
    .size   probe, .-probe

// The synthetic widget token x0 already points at the requested name.
    .type   gtk_widget_get_name, %function
gtk_widget_get_name:
    ret
    .size   gtk_widget_get_name, .-gtk_widget_get_name

// Store w1 in the slot corresponding to the widget x0. Void return.
    .type   gtk_widget_set_sensitive, %function
gtk_widget_set_sensitive:
    adr     x2, .Lundo_name
    cmp     x0, x2
    cset    x3, ne
    adr     x2, flags
    strb    w1, [x2, x3]
    ret
    .size   gtk_widget_set_sensitive, .-gtk_widget_set_sensitive

    .section .note.GNU-stack,"",%progbits
