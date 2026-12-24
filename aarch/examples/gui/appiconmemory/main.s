// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro] (GTK 3 subtree)
// Derived From: ZetCode GTK3 Examples
// Description:  Display one embedded image as both the window icon and its
//               child. The archive uses NULL arguments and a shorter title.
// Sources:      http://zetcode.com/gui/gtk2/firstprograms/
//               http://stackoverflow.com/questions/14121166/gdk-pixbuf-load-image-from-memory
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    .if ARCHIVE
    mov     x0, xzr
    mov     x1, xzr
    bl      gtk_init_check
    cbz     w0, .Lunavailable
    .else
    gtk_start
    adr     x0, .Lclass
    bl      g_set_prgname
    .endif
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    .if !ARCHIVE
    adr     x1, .Lclass
    mov     x2, x1
    bl      gtk_window_set_wmclass
    .endif

// Borrow the icon from the window after releasing the loader.
// GtkImage takes its own reference before becoming the window child.
    gtk_set_logo
    mov     x0, x19
    bl      gtk_window_get_icon
    bl      gtk_image_new_from_pixbuf
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add
    mov     x0, x19
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #230
    mov     w2, #150
    bl      gtk_window_set_default_size
    mov     x0, x19
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
