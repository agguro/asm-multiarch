// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Convert a linear index into GtkTable attachment coordinates
//               for a four-by-four calculator keypad layout.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    SIDE, 4
    .section .rodata
.Ltitle:
    .asciz  "GtkTable"
.Ldestroy:
    .asciz  "destroy"
.Llang:
    .asciz  "LANG"
.Llocale:
    .asciz  "C"
.Lvalues:
    .ascii  "789/456*123-0.=+"
    .equ    BUTTONS, .-.Lvalues
    .section .bss
.Lcaption:
    .skip   2                           // One character and a permanent NUL

    .section .text

    .p2align 2
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    adr     x0, .Llang
    adr     x1, .Llocale
    mov     w2, #1                  // Overwrite LANG in this process only
    bl      setenv
    cbnz    w0, .Lunavailable
    gtk_start
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #250
    mov     w2, #180
    bl      gtk_window_set_default_size
    mov     x0, x19
    mov     w1, #5
    bl      gtk_container_set_border_width

    mov     w0, #SIDE
    mov     w1, #SIDE
    mov     w2, #1
    bl      gtk_table_new
    mov     x20, x0
    mov     w1, #2
    bl      gtk_table_set_row_spacings
    mov     x0, x20
    mov     w1, #2
    bl      gtk_table_set_col_spacings

// GTK copies each caption. Divide the linear index by the row width
// for the top edge and recover the remainder for the left edge.
    adr     x21, .Lvalues
    mov     w22, wzr
.Lbutton:
    ldrb    w1, [x21, x22]
    adr     x0, .Lcaption
    strb    w1, [x0]
    bl      gtk_button_new_with_label
    mov     x1, x0
    mov     x0, x20
    mov     w3, #SIDE
    udiv    w4, w22, w3
    msub    w2, w4, w3, w22
    add     w3, w2, #1
    add     w5, w4, #1
    bl      gtk_table_attach_defaults
    add     w22, w22, #1
    cmp     w22, #BUTTONS
    b.lo    .Lbutton
    mov     x0, x19
    mov     x1, x20
    bl      gtk_container_add
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
