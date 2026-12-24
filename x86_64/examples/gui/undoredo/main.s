# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Change Undo and Redo sensitivity at the counter limits.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_menu.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "Undo/Redo Toolbar"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lundo:
    .asciz  "gtk-undo"
.Lundo_name:
    .asciz  "undo"
.Lredo:
    .asciz  "gtk-redo"
.Lredo_name:
    .asciz  "redo"
.Lquit:
    .asciz  "gtk-quit"
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .data
    .balign 4
.Lcount:
    .long   2
    .equ    LIMIT, 5

    .section .text

# Macro:        add_tool
# Input:        Stock ID label, optional widget name and r14 = toolbar.
# Output:       Append a button and retain its address in rbx.
# Clobbers:     Volatile registers and flags.
    .macro add_tool id, name
    leaq    \id(%rip), %rdi
    call    gtk_tool_button_new_from_stock@PLT
    movq    %rax, %rbx
    .ifnb \name
    movq    %rbx, %rdi
    leaq    \name(%rip), %rsi
    call    gtk_widget_set_name@PLT
    .endif
    movq    %r14, %rdi
    movq    %rbx, %rsi
    movl    $-1, %edx                   # Append after existing tools
    call    gtk_toolbar_insert@PLT
    .endm

# Function:     _start
# Input:        Linux initial stack, with argc followed by the argv vector.
# Output:       Exit 0 on either exit path or 1 if GTK cannot initialize.
# Clobbers:     Process registers and flags. No return. GTK owns the window
#               until destroy. Keep its pointer in callee-saved r12.
    .global _start
    .type   _start, @function
_start:
    gtk_box_window
    call    gtk_toolbar_new@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    movl    $GTK_TOOLBAR_ICONS, %esi
    call    gtk_toolbar_set_style@PLT
    movq    %r14, %rdi
    movl    $2, %esi
    call    gtk_container_set_border_width@PLT

    add_tool .Lundo, .Lundo_name
    movq    %rbx, %r15
    add_tool .Lredo, .Lredo_name

    # Each operation passes the other button as user data.
    movq    %r15, %rdi
    movq    %rbx, %rcx
    call    .Lconnect
    movq    %rbx, %rdi
    movq    %r15, %rcx
    call    .Lconnect

    call    gtk_separator_tool_item_new@PLT
    movq    %r14, %rdi
    movq    %rax, %rsi
    movl    $-1, %edx
    call    gtk_toolbar_insert@PLT
    add_tool .Lquit

    movq    %r13, %rdi
    movq    %r14, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    movl    $5, %r8d
    call    gtk_box_pack_start@PLT

    # Quit and destroy end this program's only main loop.
    movq    %rbx, %rdi
    leaq    .Lclicked(%rip), %rsi
    movq    gtk_main_quit@GOTPCREL(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lconnect
# Input:        rdi = emitting tool button, rcx = opposite tool button.
# Output:       Connect clicked to the common counter callback.
# Clobbers:     Volatile registers and flags.
    .type   .Lconnect, @function
.Lconnect:
    leaq    .Lclicked(%rip), %rsi
    leaq    .Lchange(%rip), %rdx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    jmp     g_signal_connect_data@PLT
    .size   .Lconnect, .-.Lconnect

# Function:     .Lchange
# Input:        rdi = clicked button, rsi = other button.
# Output:       Move one step and update both sensitivity flags.
# Clobbers:     Volatile registers and flags.
    .type   .Lchange, @function
.Lchange:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    movq    %rdi, %r12
    movq    %rsi, %r13
    call    gtk_widget_get_name@PLT
    movq    %rax, %rdi
    leaq    .Lundo_name(%rip), %rsi
    call    strcmp@PLT
    movl    .Lcount(%rip), %ebx
    testl   %eax, %eax
    jz      .Ldecrement

    # Redo emitted the signal. Put Undo in r12 and Redo in r13.
    xchgq   %r12, %r13
    incl    %ebx
    jmp     .Lupdate
.Ldecrement:
    decl    %ebx
.Lupdate:
    movl    %ebx, .Lcount(%rip)
    movq    %r12, %rdi
    xorl    %esi, %esi
    testl   %ebx, %ebx
    setg    %sil
    call    gtk_widget_set_sensitive@PLT
    movq    %r13, %rdi
    xorl    %esi, %esi
    cmpl    $LIMIT, %ebx
    setl    %sil
    call    gtk_widget_set_sensitive@PLT
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
    .size   .Lchange, .-.Lchange

    .section .note.GNU-stack,"",@progbits
