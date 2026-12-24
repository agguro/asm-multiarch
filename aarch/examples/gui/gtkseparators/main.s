// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Place a horizontal separator between wrapped text labels.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 200
    .equ    HEIGHT, 10
    .section .rodata
.Ltitle:
    .asciz  "GtkSeparators"
.Ldestroy:
    .asciz  "destroy"

.Lzinc:
    .ascii  "Zinc is a moderately reactive, blue gray metal that tarnishes in moist air\n"
    .ascii  "and burns in air with a bright bluish-green flame, giving off fumes of zinc oxide.\n"
    .ascii  "It reacts with acids, alkalis and other non-metals. If not completely pure, \n"
    .asciz  "zinc reacts with dilute acids to release hydrogen."
.Lcopper:
    .ascii  "Copper is an essential trace nutrient to all high plants and animals. In animals, \n"
    .ascii  "including humans, it is found primarily in the bloodstream, as a co-factor in various \n"
    .ascii  "enzymes, and in copper-based pigments. \n"
    .asciz  "However, in sufficient amounts, copper can be poisonous and even fatal to organisms."

    .equ    GTK_ORIENTATION_HORIZONTAL, 0
    .equ    GTK_ORIENTATION_VERTICAL, 1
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
    mov     w1, wzr
    bl      gtk_window_set_resizable
    mov     x0, x19
    mov     w1, #20
    bl      gtk_container_set_border_width
    mov     w0, #GTK_ORIENTATION_VERTICAL
    mov     w1, #1
    bl      gtk_box_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add

    adr     x0, .Lzinc
    bl      pack_label
    mov     w0, #GTK_ORIENTATION_HORIZONTAL
    bl      gtk_separator_new
    mov     x1, x0
    mov     x0, x20
    mov     w2, wzr
    mov     w3, #1
    mov     w4, #10                 // Pad both sides of the separator
    bl      gtk_box_pack_start
    adr     x0, .Lcopper
    bl      pack_label
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Private helper. Pack wrapped text x0 in vertical box x20.
// The box owns the label. Void return, volatile state changes.
    .type   pack_label, %function
pack_label:
    stp     x19, x30, [sp, #-16]!
    bl      gtk_label_new
    mov     x19, x0
    mov     w1, #1
    bl      gtk_label_set_line_wrap
    mov     x0, x20
    mov     x1, x19
    mov     w2, wzr
    mov     w3, #1
    mov     w4, wzr
    ldp     x19, x30, [sp], #16
    b       gtk_box_pack_start
    .size   pack_label, .-pack_label


    .section .note.GNU-stack,"",%progbits
