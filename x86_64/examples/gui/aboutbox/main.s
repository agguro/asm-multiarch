# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro] (GTK 3 subtree)
# Derived From: ZetCode GTK3 Examples
# Description:  Compare a reusable About dialog with a fresh one per click.
# Sources:      http://zetcode.com/gui/gtk2/gtkdialogs/
#               http://stackoverflow.com/questions/14121166/gdk-pixbuf-load-image-from-memory
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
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

# Function:     _start
# Input:        Initial process stack. Archive uses NULL GTK arguments.
# Output:       Exit 0 after closure or 1 on initialization failure.
# Clobbers:     Process registers and flags. No return. r12 = parent window.
    .global _start
    .type   _start, @function
_start:
    .if ARCHIVE
    xorl    %edi, %edi
    xorl    %esi, %esi
    call    gtk_init_check@PLT
    testl   %eax, %eax
    jz      .Lunavailable
    .else
    gtk_start
    .endif
    movl    $GTK_WINDOW_TOPLEVEL, %edi
    call    gtk_window_new@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    movl    $GTK_WIN_POS_CENTER, %esi
    call    gtk_window_set_position@PLT
    movq    %r12, %rdi
    movl    $220, %esi
    movl    $150, %edx
    call    gtk_window_set_default_size@PLT
    movq    %r12, %rdi
    leaq    .Ltitle(%rip), %rsi
    call    gtk_window_set_title@PLT
    movq    %r12, %rdi
    movl    $15, %esi
    call    gtk_container_set_border_width@PLT
    movq    %r12, %rdi
    movl    $GDK_BUTTON_PRESS_MASK, %esi
    call    gtk_widget_add_events@PLT
    gtk_set_logo

    .if ARCHIVE
    # The archive creates one dialog before the first click and hides
    # it between uses. Set a transient parent before mapping it.
    call    gtk_about_dialog_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movq    %r12, %rsi
    call    gtk_window_set_transient_for@PLT
    movq    %rbx, %rcx
    .else
    movl    $GTK_ORIENTATION_VERTICAL, %edi
    xorl    %esi, %esi
    call    gtk_box_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movl    $GTK_ALIGN_CENTER, %esi
    call    gtk_widget_set_halign@PLT
    movq    %rbx, %rdi
    movl    $GTK_ALIGN_CENTER, %esi
    call    gtk_widget_set_valign@PLT
    movq    %r12, %rdi
    movq    %rbx, %rsi
    call    gtk_container_add@PLT
    leaq    .Lprompt(%rip), %rdi
    call    gtk_label_new@PLT
    movq    %rbx, %rdi
    movq    %rax, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    call    gtk_box_pack_start@PLT
    xorl    %ecx, %ecx
    .endif
    movq    %r12, %rdi
    leaq    .Lpress(%rip), %rsi
    leaq    .Lshow_about(%rip), %rdx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lshow_about
# Input:        rdi = parent, rsi = event, rdx = archive dialog or NULL.
# Output:       Display the metadata, consume the event and return true.
# Clobbers:     Volatile registers and flags.
    .type   .Lshow_about, @function
.Lshow_about:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    pushq   %r14
    pushq   %r15
    movq    %rdi, %r12
    movq    %rdx, %rbx
    call    gdk_pixbuf_loader_new@PLT
    movq    %rax, %r13
    movq    %rax, %rdi
    leaq    .Lpicture(%rip), %rsi
    movl    $PICTURE_SIZE, %edx
    xorl    %ecx, %ecx
    call    gdk_pixbuf_loader_write@PLT
    movl    %eax, %r14d
    movq    %r13, %rdi
    xorl    %esi, %esi
    call    gdk_pixbuf_loader_close@PLT
    testl   %eax, %eax
    jz      .Lbad_picture
    testl   %r14d, %r14d
    jz      .Lbad_picture
    movq    %r13, %rdi
    call    gdk_pixbuf_loader_get_pixbuf@PLT
    testq   %rax, %rax
    jz      .Lbad_picture
    movq    %rax, %r15

    .if !ARCHIVE
    call    gtk_about_dialog_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movq    %r12, %rsi
    call    gtk_window_set_transient_for@PLT
    .endif
    movq    %rbx, %rdi
    leaq    .Lprogram(%rip), %rsi
    call    gtk_about_dialog_set_program_name@PLT
    movq    %rbx, %rdi
    leaq    .Lversion(%rip), %rsi
    call    gtk_about_dialog_set_version@PLT
    movq    %rbx, %rdi
    leaq    .Lcopyright(%rip), %rsi
    call    gtk_about_dialog_set_copyright@PLT
    movq    %rbx, %rdi
    leaq    .Lcomments(%rip), %rsi
    call    gtk_about_dialog_set_comments@PLT
    movq    %rbx, %rdi
    leaq    .Lwebsite(%rip), %rsi
    call    gtk_about_dialog_set_website@PLT
    movq    %rbx, %rdi
    movq    %r15, %rsi
    call    gtk_about_dialog_set_logo@PLT
    movq    %r13, %rdi                  # The dialog retains the picture
    call    g_object_unref@PLT
    movq    %r12, %rdi
    call    gtk_window_get_icon@PLT
    movq    %rbx, %rdi
    movq    %rax, %rsi
    call    gtk_window_set_icon@PLT
    movq    %rbx, %rdi
    call    gtk_dialog_run@PLT
    movq    %rbx, %rdi
    .if ARCHIVE
    call    gtk_widget_hide@PLT
    .else
    call    gtk_widget_destroy@PLT
    .endif
    movl    $1, %eax
    popq    %r15
    popq    %r14
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
.Lbad_picture:
    movq    %r13, %rdi
    call    g_object_unref@PLT
    jmp     .Lunavailable
    .size   .Lshow_about, .-.Lshow_about

    .section .note.GNU-stack,"",@progbits
