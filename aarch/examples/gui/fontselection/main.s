// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Apply a font selection with or without closing the dialog.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "Font Selection Dialog"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Ltool:
    .asciz  "gtk-select-font"
.Ltext:
    .asciz  "This is the demonstration text"
.Ldialog:
    .asciz  "Select Font"
    .equ    GTK_ORIENTATION_VERTICAL, 1
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_JUSTIFY_CENTER, 2
    .equ    GTK_RESPONSE_OK, -5
    .equ    GTK_RESPONSE_APPLY, -10
.Lapply:
    .asciz  "_Apply"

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

    mov     w0, #GTK_ORIENTATION_VERTICAL
    mov     w1, wzr
    bl      gtk_box_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add
    bl      gtk_toolbar_new
    mov     x21, x0
    mov     w1, #GTK_TOOLBAR_ICONS
    bl      gtk_toolbar_set_style
    adr     x0, .Ltool
    bl      gtk_tool_button_new_from_stock
    mov     x22, x0
    mov     x1, x0
    mov     x0, x21
    mov     w2, #-1
    bl      gtk_toolbar_insert
    mov     x0, x20
    mov     x1, x21
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, #5
    bl      gtk_box_pack_start

// Expand the sample into remaining space without stretching its text.
    adr     x0, .Ltext
    bl      gtk_label_new
    mov     x23, x0
    mov     w1, #GTK_JUSTIFY_CENTER
    bl      gtk_label_set_justify
    mov     x0, x20
    mov     x1, x23
    mov     w2, #1
    mov     w3, wzr
    mov     w4, #5
    bl      gtk_box_pack_start
    mov     x0, x22
    adr     x1, .Lclicked
    adr     x2, select_value
    mov     x3, x23
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    mov     x0, x19
    mov     w1, #1
    bl      gtk_window_set_modal
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Click callback x0 button, x1 borrowed label. Apply updates in place,
// OK updates and closes. Void return, AAPCS64 volatile state changes.
    .type   select_value, %function
select_value:
    stp     x19, x20, [sp, #-32]!
    stp     x21, x30, [sp, #16]
    mov     x19, x1
    bl      gtk_widget_get_toplevel
    mov     x20, x0
    adr     x0, .Ldialog
    bl      gtk_font_selection_dialog_new
    mov     x21, x0
    mov     x1, x20
    bl      gtk_window_set_transient_for

// Some GTK builds hide or omit the legacy Apply action.
    mov     x0, x21
    mov     w1, #GTK_RESPONSE_APPLY
    bl      gtk_dialog_get_widget_for_response
    cbnz    x0, .Lshow_apply
    mov     x0, x21
    adr     x1, .Lapply
    mov     w2, #GTK_RESPONSE_APPLY
    bl      gtk_dialog_add_button
.Lshow_apply:
    bl      gtk_widget_show
.Lrun:
    mov     x0, x21
    bl      gtk_dialog_run
    mov     w20, w0
    cmp     w0, #GTK_RESPONSE_OK
    b.eq    .Lupdate
    cmp     w0, #GTK_RESPONSE_APPLY
    b.ne    .Ldismiss
.Lupdate:
    mov     x0, x21
    mov     x1, x19
    bl      apply_font
    cmp     w20, #GTK_RESPONSE_APPLY
    b.eq    .Lrun
.Ldismiss:
    mov     x0, x21
    bl      gtk_widget_destroy
    ldp     x21, x30, [sp, #16]
    ldp     x19, x20, [sp], #32
    ret
    .size   select_value, .-select_value

// Borrow dialog x0 and label x1. Update when both the selected name and
// description exist, releasing each allocation with its own API.
// Void return, AAPCS64 volatile state changes.
    .type   apply_font, %function
apply_font:
    stp     x19, x20, [sp, #-32]!
    stp     x21, x30, [sp, #16]
    mov     x19, x1
    bl      gtk_font_selection_dialog_get_font_name
    cbz     x0, .Ldone
    mov     x20, x0
    bl      pango_font_description_from_string
    mov     x21, x0
    mov     x0, x20
    bl      g_free
    cbz     x21, .Ldone
    mov     x0, x19
    mov     x1, x21
    bl      gtk_widget_modify_font
    mov     x0, x19
    bl      gtk_widget_queue_draw
    mov     x0, x21
    bl      pango_font_description_free
.Ldone:
    ldp     x21, x30, [sp, #16]
    ldp     x19, x20, [sp], #32
    ret
    .size   apply_font, .-apply_font


    .section .note.GNU-stack,"",%progbits
