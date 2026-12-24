// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Anchor a button row with nested GtkAlignment widgets.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 300
    .equ    HEIGHT, 250
    .section .rodata
.Ltitle:
    .asciz  "GtkAlignment"
.Ldestroy:
    .asciz  "destroy"

.Lok:
    .asciz  "OK"
.Lclose:
    .asciz  "Close"
    .balign 4
.Lone:
    .float  1.0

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
    mov     x0, x19
    mov     w1, #10
    bl      gtk_container_set_border_width
    mov     w0, #1                  // Vertical box
    mov     w1, wzr
    bl      gtk_box_new
    mov     x20, x0
    mov     w0, wzr                 // Horizontal row
    mov     w1, #5
    bl      gtk_box_new
    mov     x21, x0

// AAPCS64 passes four gfloat arguments in s0..s3. Bottom-align the
// outer child and stretch only its width. Right-align the inner row.
    fmov    s0, wzr
    ldr     s1, .Lone
    fmov    s2, s1
    fmov    s3, wzr
    bl      gtk_alignment_new
    mov     x22, x0
    ldr     s0, .Lone
    fmov    s1, wzr
    fmov    s2, wzr
    fmov    s3, wzr
    bl      gtk_alignment_new
    mov     x23, x0
    adr     x0, .Lok
    bl      pack_button
    adr     x0, .Lclose
    bl      pack_button
    mov     x0, x23
    mov     x1, x21
    bl      gtk_container_add
    mov     x0, x22
    mov     x1, x23
    bl      gtk_container_add
    mov     x0, x20
    mov     x1, x22
    mov     w2, #1
    mov     w3, #1
    mov     w4, wzr
    bl      gtk_box_pack_start
    mov     x0, x19
    mov     x1, x20
    bl      gtk_container_add
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Private helper. x0 label, x21 borrowed row. Append one non-expanding
// button owned by the row. Void return, volatile registers and NZCV.
    .type   pack_button, %function
pack_button:
    stp     x19, x30, [sp, #-16]!
    bl      gtk_button_new_with_label
    mov     x19, x0
    mov     w1, #70
    mov     w2, #30
    bl      gtk_widget_set_size_request
    mov     x0, x21
    mov     x1, x19
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, wzr
    ldp     x19, x30, [sp], #16
    b       gtk_box_pack_start
    .size   pack_button, .-pack_button


    .section .note.GNU-stack,"",%progbits
