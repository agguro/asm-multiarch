# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Scale four embedded PNGs into a GtkIconView list model.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
.Ldebian_end:
.Ldebian_text:
    .asciz  "Linux Debian 13"
.Lmint:
    .incbin "mint.png"
.Lmint_end:
.Lmint_text:
    .asciz  "Linux Mint LMDE"
.Lfedora:
    .incbin "fedora.png"
.Lfedora_end:
.Lfedora_text:
    .asciz  "Fedora"
.Larch:
    .incbin "arch.png"
.Larch_end:
.Larch_text:
    .asciz  "Arch Linux"

    .equ    G_TYPE_STRING, 64
    .equ    GDK_INTERP_BILINEAR, 2
    .equ    ICON_SIZE, 48
    .equ    ITER_SIZE, 32
    .equ    VALUE_SIZE, 24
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
    gtk_set_logo

# GTK no longer needs the two argument slots. Reuse them for GTypes.
    call    gdk_pixbuf_get_type
    mv      s3, a0
    li      a1, G_TYPE_STRING
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    li      a0, 2
    mv      a1, sp
    call    gtk_list_store_newv
    mv      s2, a0
    .macro  image_row name
    lla     a0, .L\name
    lla     a1, .L\name\()_end
    sub     a1, a1, a0
    lla     a2, .L\name\()_text
    call    add_row
    beqz    a0, .Lmodel_error
    .endm
    image_row debian
    image_row mint
    image_row fedora
    image_row arch

    mv      a0, zero
    mv      a1, zero
    call    gtk_scrolled_window_new
    mv      s4, a0
    mv      a0, s2
    call    gtk_icon_view_new_with_model
    mv      s5, a0
    mv      a0, s2
    call    g_object_unref          # The view retains the store
    mv      a0, s5
    mv      a1, zero
    call    gtk_icon_view_set_pixbuf_column
    mv      a0, s5
    li      a1, 1
    call    gtk_icon_view_set_text_column
    mv      a0, s4
    mv      a1, s5
    call    gtk_container_add
    mv      a0, s1
    mv      a1, s4
    call    gtk_container_add
    gtk_run_window gtk_widget_show_all
.Lmodel_error:
    mv      a0, s2
    call    g_object_unref
    j       .Lunavailable
    .size   _start, .-_start

# Private helper. Borrow PNG a0, length a1, caption a2, list store s2
# and pixbuf GType s3. Return a0 = 1 on insertion or 0 on image error.
# Clobber volatile state. Stack holds a 32-byte iterator and 24-byte
# GValue rounded up to 64 bytes, plus 32 bytes of saved registers.
    .type   add_row, @function
add_row:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      s4, 8(sp)
    sd      s5, 16(sp)
    sd      ra, 24(sp)
    addi    sp, sp, -64
    mv      s4, a2
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    call    gdk_pixbuf_loader_new
    mv      s1, a0
    ld      a1, 0(sp)
    ld      a2, 8(sp)
    mv      a3, zero
    call    gdk_pixbuf_loader_write
    mv      s5, a0
    mv      a0, s1
    mv      a1, zero
    call    gdk_pixbuf_loader_close
    beqz    a0, .Ldecode_failed
    beqz    s5, .Ldecode_failed
    mv      a0, s1
    call    gdk_pixbuf_loader_get_pixbuf
    beqz    a0, .Ldecode_failed
    li      a1, ICON_SIZE
    li      a2, ICON_SIZE
    li      a3, GDK_INTERP_BILINEAR
    call    gdk_pixbuf_scale_simple
    mv      s5, a0
    mv      a0, s1
    call    g_object_unref
    beqz    s5, .Lfailed

    mv      a0, s2
    mv      a1, sp
    call    gtk_list_store_append
    addi    s1, sp, ITER_SIZE
    sd      zero, 0(s1)
    sd      zero, 8(s1)
    sd      zero, VALUE_SIZE-8(s1)
    mv      a0, s1
    mv      a1, s3
    call    g_value_init
    mv      a1, s5
    call    g_value_set_object
    mv      a0, s5
    call    g_object_unref          # GValue now owns a reference
    mv      a0, s2
    mv      a1, sp
    mv      a2, zero
    mv      a3, s1
    call    gtk_list_store_set_value
    mv      a0, s1
    call    g_value_unset

# Reinitialize the same GValue for the caption after storing the image.
    mv      a0, s1
    li      a1, G_TYPE_STRING
    call    g_value_init
    mv      a1, s4
    call    g_value_set_string
    mv      a0, s2
    mv      a1, sp
    li      a2, 1
    mv      a3, s1
    call    gtk_list_store_set_value
    mv      a0, s1
    call    g_value_unset
    li      a0, 1
    j       .Lreturn
.Ldecode_failed:
    mv      a0, s1
    call    g_object_unref
.Lfailed:
    mv      a0, zero
.Lreturn:
    addi    sp, sp, 64
    ld      s5, 16(sp)
    ld      ra, 24(sp)
    ld      s1, 0(sp)
    ld      s4, 8(sp)
    addi    sp, sp, 32
    ret
    .size   add_row, .-add_row


    .section .note.GNU-stack,"",@progbits
