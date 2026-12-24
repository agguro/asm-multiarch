# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Share a signed counter between two GTK 3 button callbacks.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "increase - decrease"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lplus:
    .asciz  "+"
.Lminus:
    .asciz  "-"
.Lformat:
    .asciz  "%ld"
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .bss
    .balign 8
.Lcount:
    .skip   8

    .section .text

# Inline setup. r13 holds the fixed container and r14 the shared label.
    .macro button caption, y, callback
    leaq    \caption(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %rax, %r15
    movq    %rax, %rdi
    movl    $80, %esi
    movl    $35, %edx
    call    gtk_widget_set_size_request@PLT
    movq    %r13, %rdi
    movq    %r15, %rsi
    movl    $50, %edx
    movl    $\y, %ecx
    call    gtk_fixed_put@PLT
    movq    %r15, %rdi
    leaq    .Lclicked(%rip), %rsi
    leaq    \callback(%rip), %rdx
    movq    %r14, %rcx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    .endm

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

    # The file is optional. Give GTK a reference before releasing ours.
    leaq    .Lpath(%rip), %rdi
    xorl    %esi, %esi
    call    gdk_pixbuf_new_from_file@PLT
    testq   %rax, %rax
    jz      .Llayout
    movq    %rax, %r13
    movq    %rax, %rsi
    movq    %r12, %rdi
    call    gtk_window_set_icon@PLT
    movq    %r13, %rdi
    call    g_object_unref@PLT

.Llayout:
    call    gtk_fixed_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT
    xorl    %edi, %edi
    call    gtk_label_new@PLT
    movq    %rax, %r14
    movq    %rax, %rsi
    call    .Lrefresh
    movq    %r13, %rdi
    movq    %r14, %rsi
    movl    $190, %edx
    movl    $58, %ecx
    call    gtk_fixed_put@PLT
    button  .Lplus, 20, Increase
    button  .Lminus, 80, Decrease
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Functions:    Increase and Decrease
# Input:        Clicked button in rdi, borrowed label in rsi.
# Output:       Change the shared count modulo 2^64 and update the label.
# Clobbers:     SysV volatile registers and flags. Void return.
    .type   Increase, @function
Increase:
    incq    .Lcount(%rip)
    jmp     .Lrefresh
    .size   Increase, .-Increase

    .type   Decrease, @function
Decrease:
    decq    .Lcount(%rip)
    jmp     .Lrefresh
    .size   Decrease, .-Decrease

# Function:     .Lrefresh
# Input:        rsi = borrowed GtkLabel.
# Output:       Copy the complete signed decimal count to the label.
# Clobbers:     SysV volatile registers and flags. Void return.
    .type   .Lrefresh, @function
.Lrefresh:
    pushq   %rbx
    movq    %rsi, %rbx
    subq    $32, %rsp                   # Up to 19 digits, sign and NUL
    movq    %rsp, %rdi
    movl    $32, %esi
    leaq    .Lformat(%rip), %rdx
    movq    .Lcount(%rip), %rcx
    xorl    %eax, %eax                  # No vector arguments to snprintf
    call    snprintf@PLT
    testl   %eax, %eax
    js      .Lreturn
    movq    %rbx, %rdi
    movq    %rsp, %rsi
    call    gtk_label_set_text@PLT
.Lreturn:
    addq    $32, %rsp
    popq    %rbx
    ret
    .size   .Lrefresh, .-.Lrefresh

    .section .note.GNU-stack,"",@progbits
