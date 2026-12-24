# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro] (GTK 3 subtree)
# Derived From: ZetCode GTK3 Examples
# Description:  Display one embedded image as both the window icon and its
#               child. The archive uses NULL arguments and a shorter title.
# Sources:      http://zetcode.com/gui/gtk2/firstprograms/
#               http://stackoverflow.com/questions/14121166/gdk-pixbuf-load-image-from-memory
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .section .rodata
.Ltitle:
    .if ARCHIVE
    .asciz  "agguro"
    .else
    .asciz  "window with application icon"
.Lclass:
    .asciz  "appiconmemory"
    .endif
.Ldestroy:
    .asciz  "destroy"

    .section .text

    .p2align 2
# Linux initial stack supplies arguments. s1 retains the window until
# destruction. Exit zero on close or one on initialization failure.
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
    lla     a0, .Lclass
    call    g_set_prgname
    .endif
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    .if !ARCHIVE
    lla     a1, .Lclass
    mv      a2, a1
    call    gtk_window_set_wmclass
    .endif

# Borrow the icon from the window after releasing the loader.
# GtkImage takes its own reference before becoming the window child.
    gtk_set_logo
    mv      a0, s1
    call    gtk_window_get_icon
    call    gtk_image_new_from_pixbuf
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    mv      a0, s1
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    li      a1, 230
    li      a2, 150
    call    gtk_window_set_default_size
    mv      a0, s1
    li      a1, GTK_WIN_POS_CENTER
    call    gtk_window_set_position
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
