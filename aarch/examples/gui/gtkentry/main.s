// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Reflect entry edits in a live GTK 3 preview label.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 400
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "GtkEntry"
.Ldestroy:
    .asciz  "destroy"

.Lname:
    .asciz  "Name: "
.Lok:
    .asciz  "OK"
.Lpreview:
    .asciz  "(Your text will appear here)"
.Lchanged:
    .asciz  "changed"

    .equ    HORIZONTAL, 0
    .equ    VERTICAL, 1
    .section .text

    .p2align 2
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    gtk_start
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    mov     x0, x19
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #WIDTH
    mov     w2, #HEIGHT
    bl      gtk_window_set_default_size
    mov     x0, x19
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position
    gtk_set_logo
    mov     x0, x19
    mov     w1, #15
    bl      gtk_container_set_border_width
    mov     w0, #VERTICAL
    mov     w1, #15
    bl      gtk_box_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add
    mov     w0, #HORIZONTAL
    mov     w1, #8
    bl      gtk_box_new
    mov     x21, x0
    adr     x0, .Lname
    bl      gtk_label_new
    mov     x1, x0
    mov     x0, x21
    bl      pack

// Only the entry expands to fill the row.
    bl      gtk_entry_new
    mov     x22, x0
    mov     x1, x0
    mov     x0, x21
    mov     w2, #1
    mov     w3, #1
    mov     w4, wzr
    bl      gtk_box_pack_start
    adr     x0, .Lok
    bl      gtk_button_new_with_label
    mov     x1, x0
    mov     x0, x21
    bl      pack
    mov     x0, x20
    mov     x1, x21
    bl      pack

    adr     x0, .Lpreview
    bl      gtk_label_new
    mov     x23, x0
    mov     x1, x0
    mov     x0, x20
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, #10
    bl      gtk_box_pack_start
    mov     x0, x22
    adr     x1, .Lchanged
    adr     x2, on_entry_changed
    mov     x3, x23
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Pack child x1 into box x0 at natural size. Void, volatile state changes.
    .type   pack, %function
pack:
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, wzr
    b       gtk_box_pack_start
    .size   pack, .-pack

// x0 entry, x1 preview. Copy the borrowed text before the next change.
// Void return, AAPCS64 volatile state changes.
    .type   on_entry_changed, %function
on_entry_changed:
    stp     x1, x30, [sp, #-16]!
    bl      gtk_entry_get_text
    mov     x1, x0
    ldp     x0, x30, [sp], #16
    b       gtk_label_set_text
    .size   on_entry_changed, .-on_entry_changed


    .section .note.GNU-stack,"",%progbits
