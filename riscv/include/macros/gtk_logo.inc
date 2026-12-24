# =============================================================================
# Project:      asm-linux-maintenance
# File:         gtk_logo.inc
# Author:       Roberto Aguas Guerreiro [agguro] (original GTK examples)
# Description:  Load a memory image and retain it through the destination.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
.Llogo:
    .incbin "logo.png"
.Llogo_end:

# Decode the embedded bytes from data up to end (exclusive). Leave its loader
# in s3 and borrowed pixbuf in a0. Clobber s4 and LP64D volatile
# state. On failure release the loader and take the startup error exit.
    .macro  gtk_decode data, end
    call    gdk_pixbuf_loader_new
    mv      s3, a0
    lla     a1, \data
    lla     a2, \end
    sub     a2, a2, a1
    mv      a3, zero
    call    gdk_pixbuf_loader_write
    mv      s4, a0
    mv      a0, s3
    mv      a1, zero
    call    gdk_pixbuf_loader_close
    beqz    a0, .Lbad_image\@
    beqz    s4, .Lbad_image\@
    mv      a0, s3
    call    gdk_pixbuf_loader_get_pixbuf
    bnez    a0, .Lready\@
.Lbad_image\@:
    mv      a0, s3
    call    g_object_unref
    j       .Lunavailable
.Lready\@:
    .endm

# Set the icon on s1 and release the loader after the window takes
# its own reference. Clobbers s3, s4 and LP64D volatile state.
    .macro  gtk_set_logo
    gtk_decode .Llogo, .Llogo_end
    mv      a1, a0
    mv      a0, s1
    call    gtk_window_set_icon
    mv      a0, s3
    call    g_object_unref
    .endm
