# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Place a horizontal separator between wrapped text labels.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 200
    .equ    HEIGHT, 10
    .section .rodata
.Ltitle:
    .asciz  "GtkSeparators"
.Ldestroy:
    .asciz  "destroy"

.Lzinc:
    .ascii  "Zinc is a moderately reactive, blue gray metal that tarnishes in moist air\n"
    .ascii  "and burns in air with a bright bluish-green flame, giving off fumes of zinc oxide.\n"
    .ascii  "It reacts with acids, alkalis and other non-metals. If not completely pure, \n"
    .asciz  "zinc reacts with dilute acids to release hydrogen."
.Lcopper:
    .ascii  "Copper is an essential trace nutrient to all high plants and animals. In animals, \n"
    .ascii  "including humans, it is found primarily in the bloodstream, as a co-factor in various \n"
    .ascii  "enzymes, and in copper-based pigments. \n"
    .asciz  "However, in sufficient amounts, copper can be poisonous and even fatal to organisms."

    .equ    GTK_ORIENTATION_HORIZONTAL, 0
    .equ    GTK_ORIENTATION_VERTICAL, 1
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

    movq    %r12, %rdi
    xorl    %esi, %esi
    call    gtk_window_set_resizable@PLT
    movq    %r12, %rdi
    movl    $20, %esi
    call    gtk_container_set_border_width@PLT

    movl    $GTK_ORIENTATION_VERTICAL, %edi
    movl    $1, %esi                    # One pixel between neighboring children
    call    gtk_box_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT

    leaq    .Lzinc(%rip), %rdi
    call    .Lpack_label
    movl    $GTK_ORIENTATION_HORIZONTAL, %edi
    call    gtk_separator_new@PLT
    movq    %r13, %rdi
    movq    %rax, %rsi
    xorl    %edx, %edx                  # No expansion
    movl    $1, %ecx                    # Fill the allocation
    movl    $10, %r8d                   # Padding above and below the rule
    call    gtk_box_pack_start@PLT
    leaq    .Lcopper(%rip), %rdi
    call    .Lpack_label
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lpack_label
# Input:        rdi = NUL-terminated text, r13 = vertical box.
# Output:       Append a wrapped label without extra padding.
# Clobbers:     Volatile registers and flags.
    .type   .Lpack_label, @function
.Lpack_label:
    pushq   %rbx                        # Align nested calls and save the handle
    call    gtk_label_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    movl    $1, %esi
    call    gtk_label_set_line_wrap@PLT
    movq    %r13, %rdi
    movq    %rbx, %rsi
    xorl    %edx, %edx
    movl    $1, %ecx
    xorl    %r8d, %r8d
    popq    %rbx
    jmp     gtk_box_pack_start@PLT
    .size   .Lpack_label, .-.Lpack_label

    .section .note.GNU-stack,"",@progbits
