# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro] (GTK 3 subtree)
# Derived From: ZetCode GTK3 Examples
# Description:  Compare a reusable About dialog with a fresh one per click.
# Sources:      http://zetcode.com/gui/gtk2/gtkdialogs/
#               http://stackoverflow.com/questions/14121166/gdk-pixbuf-load-image-from-memory
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    GDK_BUTTON_PRESS_MASK, 256
    .equ    GTK_ORIENTATION_VERTICAL, 1
    .equ    GTK_ALIGN_CENTER, 3

    .section .rodata
.Lpicture:
    .if ARCHIVE
    .incbin "review-picture.png"
    .else
    .incbin "picture.png"
    .endif
.Lpicture_end:
    .if ARCHIVE
.Ltitle:
    .asciz  "click on the window"
.Lprogram:
    .asciz  " this example"
.Lcopyright:
    .asciz  "(c) Agguro - 2015"
    .else
.Ltitle:
    .asciz  "About box example"
.Lprogram:
    .asciz  "About this example"
.Lcopyright:
    .asciz  "(c) agguro - 2015"
.Lprompt:
    .asciz  "click here"
    .endif
.Lversion:
    .asciz  "1.0 - demo"
.Lcomments:
    .asciz  "This is an example to create an about dialogbox"
.Lwebsite:
    .asciz  "https://github.com/agguro"
.Lpress:
    .asciz  "button-press-event"
.Ldestroy:
    .asciz  "destroy"

    .section .text

    .p2align 2
# Linux process entry. Keep parent in s1. The archive passes NULL
# arguments to GTK and reuses a hidden dialog in the signal context.
# Exit zero on closure and one on initialization or decoding failure.
    .global _start
    .type   _start, @function
_start:
    .if ARCHIVE
    mv      a0, zero
    mv      a1, zero
    call    gtk_init_check
    beqz    a0, .Lunavailable
    .else
    gtk_start
    .endif
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    li      a1, GTK_WIN_POS_CENTER
    call    gtk_window_set_position
    mv      a0, s1
    li      a1, 220
    li      a2, 150
    call    gtk_window_set_default_size
    mv      a0, s1
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    li      a1, 15
    call    gtk_container_set_border_width
    mv      a0, s1
    li      a1, GDK_BUTTON_PRESS_MASK
    call    gtk_widget_add_events
    gtk_set_logo

    .if ARCHIVE
    call    gtk_about_dialog_new
    mv      s2, a0
    mv      a1, s1
    call    gtk_window_set_transient_for
    mv      a3, s2
    .else
    li      a0, GTK_ORIENTATION_VERTICAL
    mv      a1, zero
    call    gtk_box_new
    mv      s2, a0
    li      a1, GTK_ALIGN_CENTER
    call    gtk_widget_set_halign
    mv      a0, s2
    li      a1, GTK_ALIGN_CENTER
    call    gtk_widget_set_valign
    mv      a0, s1
    mv      a1, s2
    call    gtk_container_add
    lla     a0, .Lprompt
    call    gtk_label_new
    mv      a1, a0
    mv      a0, s2
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    call    gtk_box_pack_start
    mv      a3, zero
    .endif
    mv      a0, s1
    lla     a1, .Lpress
    lla     a2, show_about
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Button callback receives parent a0, event a1 and reusable dialog a2
# or NULL. Return true in a0 to consume the event. Volatile registers
# change. Keep the loader alive until the dialog owns the image.
    .type   show_about, @function
show_about:
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      s4, 24(sp)
    sd      s5, 32(sp)
    sd      ra, 40(sp)
    mv      s1, a0
    mv      s2, a2
    gtk_decode .Lpicture, .Lpicture_end
    mv      s5, a0
    .if !ARCHIVE
    call    gtk_about_dialog_new
    mv      s2, a0
    mv      a1, s1
    call    gtk_window_set_transient_for
    .endif
    mv      a0, s2
    lla     a1, .Lprogram
    call    gtk_about_dialog_set_program_name
    .irp    field, version, copyright, comments, website
    mv      a0, s2
    lla     a1, .L\field
    call    gtk_about_dialog_set_\field
    .endr
    mv      a0, s2
    mv      a1, s5
    call    gtk_about_dialog_set_logo
    mv      a0, s3
    call    g_object_unref
    mv      a0, s1
    call    gtk_window_get_icon
    mv      a1, a0
    mv      a0, s2
    call    gtk_window_set_icon
    mv      a0, s2
    call    gtk_dialog_run
    mv      a0, s2
    .if ARCHIVE
    call    gtk_widget_hide
    .else
    call    gtk_widget_destroy
    .endif
    li      a0, 1
    ld      s5, 32(sp)
    ld      ra, 40(sp)
    ld      s3, 16(sp)
    ld      s4, 24(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 48
    ret
    .size   show_about, .-show_about

    .section .note.GNU-stack,"",@progbits
