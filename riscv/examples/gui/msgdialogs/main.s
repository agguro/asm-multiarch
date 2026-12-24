# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Present four message types from a table of buttons.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
# Linux initial stack supplies arguments. s1 retains the window until
# destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, @function
_start:
    gtk_start
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    mv      a0, s1
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    li      a1, WIDTH
    li      a2, HEIGHT
    call    gtk_window_set_default_size
    mv      a0, s1
    li      a1, GTK_WIN_POS_CENTER
    call    gtk_window_set_position
    li      a0, 2
    li      a1, 2
    li      a2, 1
    call    gtk_table_new
    mv      s2, a0
    li      a1, 2
    call    gtk_table_set_row_spacings
    mv      a0, s2
    li      a1, 2
    call    gtk_table_set_col_spacings

# s1 parent, s2 table, s3 current button. LP64D places the two
# padding arguments in consecutive eight-byte slots after a0..a7.
    .macro  attach_button caption, col, row, callback
    lla     a0, \caption
    call    gtk_button_new_with_label
    mv      s3, a0
    mv      a1, a0
    mv      a0, s2
    li      a2, \col
    addi    a3, a2, 1
    li      a4, \row
    addi    a5, a4, 1
    li      a6, GTK_FILL
    li      a7, GTK_FILL
    li      t0, 3
    addi    sp, sp, -16
    sd      t0, 0(sp)
    sd      t0, 8(sp)
    call    gtk_table_attach
    addi    sp, sp, 16
    mv      a0, s3
    lla     a1, .Lclicked
    lla     a2, \callback
    mv      a3, s1
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    .endm
    attach_button .Linfo, 0, 0, show_info
    attach_button .Lwarning, 1, 0, show_warning
    attach_button .Lquestion, 0, 1, show_question
    attach_button .Lerror, 1, 1, show_error
    mv      a0, s1
    mv      a1, s2
    call    gtk_container_add
    mv      a0, s1
    li      a1, 15
    call    gtk_container_set_border_width
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# All four clicked callbacks ignore button a0 and borrow parent a1.
# Discard the response and destroy the dialog. Void return, volatile
# state changes. Pass the message as data to a fixed format string.
    .macro  dialog_callback name, title, kind, buttons, message
    .type   \name, @function
\name:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    mv      a0, a1
    li      a1, GTK_DIALOG_DESTROY_WITH_PARENT
    li      a2, \kind
    li      a3, \buttons
    lla     a4, .Lformat
    lla     a5, \message
    call    gtk_message_dialog_new
    mv      s1, a0
    lla     a1, \title
    call    gtk_window_set_title
    mv      a0, s1
    call    gtk_dialog_run
    mv      a0, s1
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    tail    gtk_widget_destroy
    .size   \name, .-\name
    .endm

    dialog_callback show_info, .Linformation, GTK_MESSAGE_INFO, GTK_BUTTONS_OK, .Ldownload
    dialog_callback show_warning, .Lwarning, GTK_MESSAGE_WARNING, GTK_BUTTONS_OK, .Loperation
    dialog_callback show_question, .Lquestion, GTK_MESSAGE_QUESTION, GTK_BUTTONS_YES_NO, .Lconfirm
    dialog_callback show_error, .Lerror, GTK_MESSAGE_ERROR, GTK_BUTTONS_OK, .Lloading


    .section .note.GNU-stack,"",@progbits
