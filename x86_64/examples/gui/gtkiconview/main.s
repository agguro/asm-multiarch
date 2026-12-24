# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Scale four embedded PNGs into a GtkIconView list model.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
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

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 after window destruction or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    gtk_start
    movl    $GTK_WINDOW_TOPLEVEL, %edi
    call    gtk_window_new@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    leaq    .Ltitle(%rip), %rsi
    call    gtk_window_set_title@PLT

    # Both requests must precede the first mapping of the window.
    movq    %r12, %rdi
    movl    $WIDTH, %esi
    movl    $HEIGHT, %edx
    call    gtk_window_set_default_size@PLT
    movq    %r12, %rdi
    movl    $GTK_WIN_POS_CENTER, %esi
    call    gtk_window_set_position@PLT

    gtk_set_logo

    # Reuse the two initialization slots for the GType vector.
    call    gdk_pixbuf_get_type@PLT
    movq    %rax, %r14
    movq    %rax, (%rsp)
    movq    $G_TYPE_STRING, 8(%rsp)
    movl    $2, %edi
    movq    %rsp, %rsi
    call    gtk_list_store_newv@PLT
    movq    %rax, %r13

    leaq    .Ldebian(%rip), %rdi
    movl    $DEBIAN_SIZE, %esi
    leaq    .Ldebian_text(%rip), %rdx
    call    .Ladd_row
    testl   %eax, %eax
    jz      .Lmodel_error
    leaq    .Lmint(%rip), %rdi
    movl    $MINT_SIZE, %esi
    leaq    .Lmint_text(%rip), %rdx
    call    .Ladd_row
    testl   %eax, %eax
    jz      .Lmodel_error
    leaq    .Lfedora(%rip), %rdi
    movl    $FEDORA_SIZE, %esi
    leaq    .Lfedora_text(%rip), %rdx
    call    .Ladd_row
    testl   %eax, %eax
    jz      .Lmodel_error
    leaq    .Larch(%rip), %rdi
    movl    $ARCH_SIZE, %esi
    leaq    .Larch_text(%rip), %rdx
    call    .Ladd_row
    testl   %eax, %eax
    jz      .Lmodel_error

    xorl    %edi, %edi
    xorl    %esi, %esi
    call    gtk_scrolled_window_new@PLT
    movq    %rax, %r15
    movq    %r13, %rdi
    call    gtk_icon_view_new_with_model@PLT
    movq    %rax, %rbx
    movq    %r13, %rdi                  # The view now owns a reference
    call    g_object_unref@PLT
    movq    %rbx, %rdi
    xorl    %esi, %esi
    call    gtk_icon_view_set_pixbuf_column@PLT
    movq    %rbx, %rdi
    movl    $1, %esi
    call    gtk_icon_view_set_text_column@PLT
    movq    %r15, %rdi
    movq    %rbx, %rsi
    call    gtk_container_add@PLT
    movq    %r12, %rdi
    movq    %r15, %rsi
    call    gtk_container_add@PLT
    gtk_run_window gtk_widget_show_all
.Lmodel_error:
    movq    %r13, %rdi
    call    g_object_unref@PLT
    jmp     .Lunavailable
    .size   _start, .-_start

# Function:     .Ladd_row
# Input:        rdi = PNG bytes, rsi = length, rdx = caption,
#               r13 = GtkListStore, r14 = runtime pixbuf GType.
# Output:       eax = 1 on insertion or 0 on decoding or scaling failure.
# Clobbers:     Volatile registers and flags.
    .type   .Ladd_row, @function
.Ladd_row:
    pushq   %rbx
    pushq   %r15
    movq    %rdx, %r15
    subq    $(ITER_SIZE+VALUE_SIZE), %rsp
    pushq   %rdi
    pushq   %rsi
    call    gdk_pixbuf_loader_new@PLT
    movq    %rax, %rbx
    popq    %rdx
    popq    %rsi
    movq    %rbx, %rdi
    xorl    %ecx, %ecx
    call    gdk_pixbuf_loader_write@PLT
    movl    %eax, (%rsp)                # Temporary until the iterator is live
    movq    %rbx, %rdi
    xorl    %esi, %esi
    call    gdk_pixbuf_loader_close@PLT
    testl   %eax, %eax
    jz      .Lbad_image
    cmpl    $0, (%rsp)
    je      .Lbad_image
    movq    %rbx, %rdi
    call    gdk_pixbuf_loader_get_pixbuf@PLT
    testq   %rax, %rax
    jz      .Lbad_image

    # The source belongs to the loader. Scaling creates an owned copy.
    movq    %rax, %rdi
    movl    $ICON_SIZE, %esi
    movl    $ICON_SIZE, %edx
    movl    $GDK_INTERP_BILINEAR, %ecx
    call    gdk_pixbuf_scale_simple@PLT
    movq    %rbx, %rdi
    movq    %rax, %rbx
    call    g_object_unref@PLT
    testq   %rbx, %rbx
    jz      .Lfailed

    movq    %r13, %rdi
    movq    %rsp, %rsi
    call    gtk_list_store_append@PLT

    # The iterator occupies the first 32 bytes. Initialize the adjacent
    # GValue to zero, then reuse it after unsetting the pixbuf value.
    leaq    ITER_SIZE(%rsp), %rdi
    movq    $0, (%rdi)
    movq    $0, 8(%rdi)
    movq    $0, 16(%rdi)
    movq    %r14, %rsi
    call    g_value_init@PLT
    movq    %rax, %rdi
    movq    %rbx, %rsi
    call    g_value_set_object@PLT
    movq    %rbx, %rdi
    call    g_object_unref@PLT
    movq    %r13, %rdi
    movq    %rsp, %rsi
    xorl    %edx, %edx
    leaq    ITER_SIZE(%rsp), %rcx
    call    gtk_list_store_set_value@PLT
    leaq    ITER_SIZE(%rsp), %rdi
    call    g_value_unset@PLT

    leaq    ITER_SIZE(%rsp), %rdi
    movl    $G_TYPE_STRING, %esi
    call    g_value_init@PLT
    movq    %rax, %rdi
    movq    %r15, %rsi
    call    g_value_set_string@PLT
    movq    %r13, %rdi
    movq    %rsp, %rsi
    movl    $1, %edx
    leaq    ITER_SIZE(%rsp), %rcx
    call    gtk_list_store_set_value@PLT
    leaq    ITER_SIZE(%rsp), %rdi
    call    g_value_unset@PLT
    movl    $1, %eax
    jmp     .Lreturn

.Lbad_image:
    movq    %rbx, %rdi
    call    g_object_unref@PLT
.Lfailed:
    xorl    %eax, %eax
.Lreturn:
    addq    $(ITER_SIZE+VALUE_SIZE), %rsp
    popq    %r15
    popq    %rbx
    ret
    .size   .Ladd_row, .-.Ladd_row

    .section .note.GNU-stack,"",@progbits
