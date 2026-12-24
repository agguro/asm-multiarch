// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Present four message types from a table of buttons.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 220
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "Message dialogs"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Linfo:
    .asciz  "Info"
.Linformation:
    .asciz  "Information"
.Lwarning:
    .asciz  "Warning"
.Lquestion:
    .asciz  "Question"
.Lerror:
    .asciz  "Error"
.Ldownload:
    .asciz  "Download completed"
.Loperation:
    .asciz  "Unallowed operation"
.Lconfirm:
    .asciz  "Are you sure to quit?"
.Lloading:
    .asciz  "Error loading file"
.Lformat:
    .asciz  "%s"

    .equ    GTK_FILL, 4
    .equ    GTK_DIALOG_DESTROY_WITH_PARENT, 2
    .equ    GTK_BUTTONS_OK, 1
    .equ    GTK_BUTTONS_YES_NO, 4
    .equ    GTK_MESSAGE_INFO, 0
    .equ    GTK_MESSAGE_WARNING, 1
    .equ    GTK_MESSAGE_QUESTION, 2
    .equ    GTK_MESSAGE_ERROR, 3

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
    mov     w0, #2
    mov     w1, #2
    mov     w2, #1
    bl      gtk_table_new
    mov     x20, x0
    mov     w1, #2
    bl      gtk_table_set_row_spacings
    mov     x0, x20
    mov     w1, #2
    bl      gtk_table_set_col_spacings

// x19 parent, x20 table, x21 current button. AAPCS64 places the two
// padding arguments in consecutive eight-byte slots after x0..x7.
    .macro  attach_button caption, col, row, callback
    adr     x0, \caption
    bl      gtk_button_new_with_label
    mov     x21, x0
    mov     x1, x0
    mov     x0, x20
    mov     w2, #\col
    add     w3, w2, #1
    mov     w4, #\row
    add     w5, w4, #1
    mov     w6, #GTK_FILL
    mov     w7, #GTK_FILL
    mov     x8, #3
    stp     x8, x8, [sp, #-16]!
    bl      gtk_table_attach
    add     sp, sp, #16
    mov     x0, x21
    adr     x1, .Lclicked
    adr     x2, \callback
    mov     x3, x19
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    .endm
    attach_button .Linfo, 0, 0, show_info
    attach_button .Lwarning, 1, 0, show_warning
    attach_button .Lquestion, 0, 1, show_question
    attach_button .Lerror, 1, 1, show_error
    mov     x0, x19
    mov     x1, x20
    bl      gtk_container_add
    mov     x0, x19
    mov     w1, #15
    bl      gtk_container_set_border_width
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// All four clicked callbacks ignore button x0 and borrow parent x1.
// Discard the response and destroy the dialog. Void return, volatile
// state changes. Pass the message as data to a fixed format string.
    .macro  dialog_callback name, title, kind, buttons, message
    .type   \name, %function
\name:
    stp     x19, x30, [sp, #-16]!
    mov     x0, x1
    mov     w1, #GTK_DIALOG_DESTROY_WITH_PARENT
    mov     w2, #\kind
    mov     w3, #\buttons
    adr     x4, .Lformat
    adr     x5, \message
    bl      gtk_message_dialog_new
    mov     x19, x0
    adr     x1, \title
    bl      gtk_window_set_title
    mov     x0, x19
    bl      gtk_dialog_run
    mov     x0, x19
    ldp     x19, x30, [sp], #16
    b       gtk_widget_destroy
    .size   \name, .-\name
    .endm

    dialog_callback show_info, .Linformation, GTK_MESSAGE_INFO, GTK_BUTTONS_OK, .Ldownload
    dialog_callback show_warning, .Lwarning, GTK_MESSAGE_WARNING, GTK_BUTTONS_OK, .Loperation
    dialog_callback show_question, .Lquestion, GTK_MESSAGE_QUESTION, GTK_BUTTONS_YES_NO, .Lconfirm
    dialog_callback show_error, .Lerror, GTK_MESSAGE_ERROR, GTK_BUTTONS_OK, .Lloading


    .section .note.GNU-stack,"",%progbits
