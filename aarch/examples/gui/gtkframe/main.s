// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Compare GtkFrame shadow settings in a homogeneous GtkTable.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 400
    .section .rodata
.Ltitle:
    .asciz  "GtkFrame"
.Ldestroy:
    .asciz  "destroy"

.Lin:
    .asciz  "Shadow In"
.Lout:
    .asciz  "Shadow Out"
.Letched_in:
    .asciz  "Shadow Etched In"
.Letched_out:
    .asciz  "Shadow Etched Out"

    .equ    GTK_SHADOW_OUT, 2
    .equ    GTK_SHADOW_ETCHED_IN, 3
    .equ    GTK_SHADOW_ETCHED_OUT, 4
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

// A homogeneous four by four table leaves one cell around the frames.
    mov     w0, #4
    mov     w1, #4
    mov     w2, #1
    bl      gtk_table_new
    mov     x20, x0
    mov     w1, #10
    bl      gtk_table_set_row_spacings
    mov     x0, x20
    mov     w1, #10
    bl      gtk_table_set_col_spacings
    mov     x0, x19
    mov     x1, x20
    bl      gtk_container_add

    adr     x0, .Lin
    mov     w1, #FIRST_SHADOW
    mov     w2, #1
    mov     w3, #1
    bl      frame
    adr     x0, .Lout
    mov     w1, #GTK_SHADOW_OUT
    mov     w2, #2
    mov     w3, #1
    bl      frame
    adr     x0, .Letched_in
    mov     w1, #GTK_SHADOW_ETCHED_IN
    mov     w2, #1
    mov     w3, #2
    bl      frame
    adr     x0, .Letched_out
    mov     w1, #GTK_SHADOW_ETCHED_OUT
    mov     w2, #2
    mov     w3, #2
    bl      frame
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Private helper. x0 caption, w1 shadow, w2 column, w3 row, x20 table.
// Check the actual property since themes may render styles alike.
// Attach one child or exit 1 on mismatch. Void, volatile state changes.
    .type   frame, %function
frame:
    stp     x19, x30, [sp, #-32]!
    stp     w2, w3, [sp, #16]
    str     w1, [sp, #24]
    bl      gtk_frame_new
    mov     x19, x0
    ldr     w1, [sp, #24]
    bl      gtk_frame_set_shadow_type
    mov     x0, x19
    bl      gtk_frame_get_shadow_type
    ldr     w1, [sp, #24]
    cmp     w0, w1
    b.ne    .Lunavailable
    mov     x0, x20
    mov     x1, x19
    ldp     w2, w4, [sp, #16]
    add     w3, w2, #1              // Right and bottom are exclusive
    add     w5, w4, #1
    ldp     x19, x30, [sp], #32
    b       gtk_table_attach_defaults
    .size   frame, .-frame


    .section .note.GNU-stack,"",%progbits
