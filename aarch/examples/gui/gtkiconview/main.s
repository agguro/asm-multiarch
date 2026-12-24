// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Scale four embedded PNGs into a GtkIconView list model.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 600
    .equ    HEIGHT, 400
    .section .rodata
.Ltitle:
    .asciz  "Linux Distributions Grid"
.Ldestroy:
    .asciz  "destroy"

.Ldebian:
    .incbin "debian.png"
    .equ    DEBIAN_SIZE, .-.Ldebian
.Ldebian_text:
    .asciz  "Linux Debian 13"
.Lmint:
    .incbin "mint.png"
    .equ    MINT_SIZE, .-.Lmint
.Lmint_text:
    .asciz  "Linux Mint LMDE"
.Lfedora:
    .incbin "fedora.png"
    .equ    FEDORA_SIZE, .-.Lfedora
.Lfedora_text:
    .asciz  "Fedora"
.Larch:
    .incbin "arch.png"
    .equ    ARCH_SIZE, .-.Larch
.Larch_text:
    .asciz  "Arch Linux"

    .equ    G_TYPE_STRING, 64
    .equ    GDK_INTERP_BILINEAR, 2
    .equ    ICON_SIZE, 48
    .equ    ITER_SIZE, 32
    .equ    VALUE_SIZE, 24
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

// GTK no longer needs the two argument slots. Reuse them for GTypes.
    bl      gdk_pixbuf_get_type
    mov     x21, x0
    mov     x1, #G_TYPE_STRING
    stp     x0, x1, [sp]
    mov     w0, #2
    mov     x1, sp
    bl      gtk_list_store_newv
    mov     x20, x0
    .macro  image_row name, length
    adr     x0, .L\name
    ldr     x1, =\length
    adr     x2, .L\name\()_text
    bl      add_row
    cbz     w0, .Lmodel_error
    .endm
    image_row debian, DEBIAN_SIZE
    image_row mint, MINT_SIZE
    image_row fedora, FEDORA_SIZE
    image_row arch, ARCH_SIZE

    mov     x0, xzr
    mov     x1, xzr
    bl      gtk_scrolled_window_new
    mov     x22, x0
    mov     x0, x20
    bl      gtk_icon_view_new_with_model
    mov     x23, x0
    mov     x0, x20
    bl      g_object_unref           // The view retains the store
    mov     x0, x23
    mov     w1, wzr
    bl      gtk_icon_view_set_pixbuf_column
    mov     x0, x23
    mov     w1, #1
    bl      gtk_icon_view_set_text_column
    mov     x0, x22
    mov     x1, x23
    bl      gtk_container_add
    mov     x0, x19
    mov     x1, x22
    bl      gtk_container_add
    gtk_run_window gtk_widget_show_all
.Lmodel_error:
    mov     x0, x20
    bl      g_object_unref
    b       .Lunavailable
    .size   _start, .-_start
    .ltorg

// Private helper. Borrow PNG x0, length x1, caption x2, list store x20
// and pixbuf GType x21. Return w0 = 1 on insertion or 0 on image error.
// Clobber volatile state. Stack holds a 32-byte iterator and 24-byte
// GValue rounded up to 64 bytes, plus 32 bytes of saved registers.
    .type   add_row, %function
add_row:
    stp     x19, x22, [sp, #-32]!
    stp     x23, x30, [sp, #16]
    sub     sp, sp, #64
    mov     x22, x2
    stp     x0, x1, [sp]            // Iterator storage is not live yet
    bl      gdk_pixbuf_loader_new
    mov     x19, x0
    ldp     x1, x2, [sp]
    mov     x3, xzr
    bl      gdk_pixbuf_loader_write
    mov     w23, w0
    mov     x0, x19
    mov     x1, xzr
    bl      gdk_pixbuf_loader_close
    cbz     w0, .Ldecode_failed
    cbz     w23, .Ldecode_failed
    mov     x0, x19
    bl      gdk_pixbuf_loader_get_pixbuf
    cbz     x0, .Ldecode_failed
    mov     w1, #ICON_SIZE
    mov     w2, #ICON_SIZE
    mov     w3, #GDK_INTERP_BILINEAR
    bl      gdk_pixbuf_scale_simple
    mov     x23, x0
    mov     x0, x19
    bl      g_object_unref
    cbz     x23, .Lfailed

    mov     x0, x20
    mov     x1, sp
    bl      gtk_list_store_append
    add     x19, sp, #ITER_SIZE
    stp     xzr, xzr, [x19]
    str     xzr, [x19, #VALUE_SIZE-8]
    mov     x0, x19
    mov     x1, x21
    bl      g_value_init
    mov     x1, x23
    bl      g_value_set_object
    mov     x0, x23
    bl      g_object_unref           // GValue now owns a reference
    mov     x0, x20
    mov     x1, sp
    mov     w2, wzr
    mov     x3, x19
    bl      gtk_list_store_set_value
    mov     x0, x19
    bl      g_value_unset

// Reinitialize the same GValue for the caption after storing the image.
    mov     x0, x19
    mov     x1, #G_TYPE_STRING
    bl      g_value_init
    mov     x1, x22
    bl      g_value_set_string
    mov     x0, x20
    mov     x1, sp
    mov     w2, #1
    mov     x3, x19
    bl      gtk_list_store_set_value
    mov     x0, x19
    bl      g_value_unset
    mov     w0, #1
    b       .Lreturn
.Ldecode_failed:
    mov     x0, x19
    bl      g_object_unref
.Lfailed:
    mov     w0, wzr
.Lreturn:
    add     sp, sp, #64
    ldp     x23, x30, [sp, #16]
    ldp     x19, x22, [sp], #32
    ret
    .size   add_row, .-add_row


    .section .note.GNU-stack,"",%progbits
