// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro] (GTK 3 subtree)
// Derived From: ZetCode GTK3 Examples
// Description:  Compare a reusable About dialog with a fresh one per click.
// Sources:      http://zetcode.com/gui/gtk2/gtkdialogs/
//               http://stackoverflow.com/questions/14121166/gdk-pixbuf-load-image-from-memory
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    .equ    PICTURE_SIZE, .-.Lpicture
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
// Linux process entry. Keep parent in x19. The archive passes NULL
// arguments to GTK and reuses a hidden dialog in the signal context.
// Exit zero on closure and one on initialization or decoding failure.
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
    .endif
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position
    mov     x0, x19
    mov     w1, #220
    mov     w2, #150
    bl      gtk_window_set_default_size
    mov     x0, x19
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #15
    bl      gtk_container_set_border_width
    mov     x0, x19
    mov     w1, #GDK_BUTTON_PRESS_MASK
    bl      gtk_widget_add_events
    gtk_set_logo

    .if ARCHIVE
    bl      gtk_about_dialog_new
    mov     x20, x0
    mov     x1, x19
    bl      gtk_window_set_transient_for
    mov     x3, x20
    .else
    mov     w0, #GTK_ORIENTATION_VERTICAL
    mov     w1, wzr
    bl      gtk_box_new
    mov     x20, x0
    mov     w1, #GTK_ALIGN_CENTER
    bl      gtk_widget_set_halign
    mov     x0, x20
    mov     w1, #GTK_ALIGN_CENTER
    bl      gtk_widget_set_valign
    mov     x0, x19
    mov     x1, x20
    bl      gtk_container_add
    adr     x0, .Lprompt
    bl      gtk_label_new
    mov     x1, x0
    mov     x0, x20
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, wzr
    bl      gtk_box_pack_start
    mov     x3, xzr
    .endif
    mov     x0, x19
    adr     x1, .Lpress
    adr     x2, show_about
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Button callback receives parent x0, event x1 and reusable dialog x2
// or NULL. Return true in w0 to consume the event. Volatile registers
// and NZCV change. Keep the loader alive until the dialog owns the image.
    .type   show_about, %function
show_about:
    stp     x19, x20, [sp, #-48]!
    stp     x21, x22, [sp, #16]
    stp     x23, x30, [sp, #32]
    mov     x19, x0
    mov     x20, x2
    gtk_decode .Lpicture, PICTURE_SIZE
    mov     x23, x0
    .if !ARCHIVE
    bl      gtk_about_dialog_new
    mov     x20, x0
    mov     x1, x19
    bl      gtk_window_set_transient_for
    .endif
    mov     x0, x20
    adr     x1, .Lprogram
    bl      gtk_about_dialog_set_program_name
    .irp    field, version, copyright, comments, website
    mov     x0, x20
    adr     x1, .L\field
    bl      gtk_about_dialog_set_\field
    .endr
    mov     x0, x20
    mov     x1, x23
    bl      gtk_about_dialog_set_logo
    mov     x0, x21
    bl      g_object_unref
    mov     x0, x19
    bl      gtk_window_get_icon
    mov     x1, x0
    mov     x0, x20
    bl      gtk_window_set_icon
    mov     x0, x20
    bl      gtk_dialog_run
    mov     x0, x20
    .if ARCHIVE
    bl      gtk_widget_hide
    .else
    bl      gtk_widget_destroy
    .endif
    mov     w0, #1
    ldp     x23, x30, [sp, #32]
    ldp     x21, x22, [sp, #16]
    ldp     x19, x20, [sp], #48
    ret
    .size   show_about, .-show_about
    .ltorg

    .section .note.GNU-stack,"",%progbits
