# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Change window CSS when the pointer crosses a button.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "enter signal"
.Ldestroy:
    .asciz  "destroy"

.Lbutton:
    .asciz  "Button"
.Lenter_signal:
    .asciz  "enter-notify-event"
.Lleave_signal:
    .asciz  "leave-notify-event"
.Lcss:
    .ascii  "window {background-color: red;}"
    .equ    CSS_SIZE, .-.Lcss
    .equ    GTK_STATE_FLAG_PRELIGHT, 2
    .equ    GTK_STYLE_PROVIDER_PRIORITY_USER, 800
    .balign 8
.Lred:
    .double 1.0, 0.0, 0.0, 1.0          # GdkRGBA with opaque alpha

    .section .bss
    .balign 8
.Lscreen:
    .skip   8
.Lprovider:
    .skip   8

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
    call    gtk_css_provider_new@PLT
    movq    %rax, .Lprovider(%rip)
    call    gdk_display_get_default@PLT
    movq    %rax, %rdi
    call    gdk_display_get_default_screen@PLT
    movq    %rax, .Lscreen(%rip)
    movq    .Lprovider(%rip), %rdi
    leaq    .Lcss(%rip), %rsi
    movl    $CSS_SIZE, %edx
    xorl    %ecx, %ecx
    call    gtk_css_provider_load_from_data@PLT
    testl   %eax, %eax
    jz      .Lunavailable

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

    call    gtk_fixed_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT

    leaq    .Lbutton(%rip), %rdi
    call    gtk_button_new_with_label@PLT
    movq    %rax, %r14
    movq    %rax, %rdi
    movl    $80, %esi
    movl    $35, %edx
    call    gtk_widget_set_size_request@PLT
    movq    %r13, %rdi
    movq    %r14, %rsi
    movl    $50, %edx
    movl    $50, %ecx
    call    gtk_fixed_put@PLT

    movq    %r14, %rdi
    leaq    .Lenter_signal(%rip), %rsi
    leaq    .Lenter(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    movq    %r14, %rdi
    leaq    .Lleave_signal(%rip), %rsi
    leaq    .Lleave(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Function:     .Lenter
# Input:        rdi = button. Crossing event and user data unused.
# Output:       Apply red prelight text and a screen provider. Return false
#               so GTK still performs its default crossing behavior.
# Clobbers:     Volatile registers and flags.
    .type   .Lenter, @function
.Lenter:
    subq    $8, %rsp
    movl    $GTK_STATE_FLAG_PRELIGHT, %esi
    leaq    .Lred(%rip), %rdx
    call    gtk_widget_override_color@PLT
    movq    .Lscreen(%rip), %rdi
    movq    .Lprovider(%rip), %rsi
    movl    $GTK_STYLE_PROVIDER_PRIORITY_USER, %edx
    call    gtk_style_context_add_provider_for_screen@PLT
    xorl    %eax, %eax
    addq    $8, %rsp
    ret
    .size   .Lenter, .-.Lenter

# Function:     .Lleave
# Input:        Button, event and user data unused.
# Output:       Remove the provider and return false for normal propagation.
# Clobbers:     Volatile registers and flags.
    .type   .Lleave, @function
.Lleave:
    subq    $8, %rsp
    movq    .Lscreen(%rip), %rdi
    movq    .Lprovider(%rip), %rsi
    call    gtk_style_context_remove_provider_for_screen@PLT
    xorl    %eax, %eax
    addq    $8, %rsp
    ret
    .size   .Lleave, .-.Lleave

    .section .note.GNU-stack,"",@progbits
