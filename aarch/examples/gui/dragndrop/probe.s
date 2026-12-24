// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Validate the drag callback against synthetic LP64 events.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
// Linux entry, no arguments. Count verified moves in .bss. Expect no move
// for right or double presses, one for the left press. Exit 1 on mismatch.
    .global _start
    .type   _start, %function
_start:
    adr     x19, moves
    adr     x20, event
    mov     x0, #10
    mov     x1, x20
    bl      drag
    cmp     w0, #1
    b.ne    .Lfail
    ldr     w2, [x19]
    cbnz    w2, .Lfail
    mov     w2, #1
    str     w2, [x20, #52]
    mov     w2, #5
    str     w2, [x20]
    mov     x0, #10
    mov     x1, x20
    bl      drag
    cmp     w0, #1
    b.ne    .Lfail
    ldr     w2, [x19]
    cbnz    w2, .Lfail
    mov     w2, #4
    str     w2, [x20]
    mov     x0, #10
    mov     x1, x20
    bl      drag
    cmp     w0, #1
    b.ne    .Lfail
    ldr     w2, [x19]
    cmp     w2, #1
    b.ne    .Lfail
    mov     x0, xzr
    b       .Lexit
.Lfail:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Return a distinct window token and poison the caller's event register.
    .type   gtk_widget_get_toplevel, %function
gtk_widget_get_toplevel:
    cmp     x0, #10
    b.ne    .Lfail
    mov     x0, #20
    mov     x1, xzr
    ret
    .size   gtk_widget_get_toplevel, .-gtk_widget_get_toplevel

// Verify x0 window, w1 button, w2/w3 coordinates and w4 timestamp.
// Increment the private counter only after checking all arguments.
    .type   gtk_window_begin_move_drag, %function
gtk_window_begin_move_drag:
    cmp     x0, #20
    b.ne    .Lfail
    cmp     w1, #1
    b.ne    .Lfail
    cmn     w2, #70
    b.ne    .Lfail
    cmp     w3, #45
    b.ne    .Lfail
    ldr     w5, =0x87654321
    cmp     w4, w5
    b.ne    .Lfail
    adr     x5, moves
    ldr     w6, [x5]
    add     w6, w6, #1
    str     w6, [x5]
    ret
    .size   gtk_window_begin_move_drag, .-gtk_window_begin_move_drag

    .section .note.GNU-stack,"",%progbits
