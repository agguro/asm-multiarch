// =============================================================================
// Project:      asm-linux-maintenance
// File:         gtk_logo.inc
// Author:       Roberto Aguas Guerreiro [agguro] (original GTK examples)
// Description:  Load a memory image and retain it through the destination.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
.Llogo:
    .incbin "logo.png"
    .equ    LOGO_SIZE, .-.Llogo

// Decode the embedded image at data of length bytes. Leave its loader
// in x21 and borrowed pixbuf in x0. Clobber x22 and AAPCS64 volatile
// state. On failure release the loader and take the startup error exit.
    .macro  gtk_decode data, length
    bl      gdk_pixbuf_loader_new
    mov     x21, x0
    adr     x1, \data
    ldr     x2, =\length
    mov     x3, xzr
    bl      gdk_pixbuf_loader_write
    mov     w22, w0
    mov     x0, x21
    mov     x1, xzr
    bl      gdk_pixbuf_loader_close
    cbz     w0, .Lbad_image\@
    cbz     w22, .Lbad_image\@
    mov     x0, x21
    bl      gdk_pixbuf_loader_get_pixbuf
    cbnz    x0, .Lready\@
.Lbad_image\@:
    mov     x0, x21
    bl      g_object_unref
    b       .Lunavailable
.Lready\@:
    .endm

// Set the icon on x19 and release the loader after the window takes
// its own reference. Clobbers x21, x22 and AAPCS64 volatile state.
    .macro  gtk_set_logo
    gtk_decode .Llogo, LOGO_SIZE
    mov     x1, x0
    mov     x0, x19
    bl      gtk_window_set_icon
    mov     x0, x21
    bl      g_object_unref
    .endm
