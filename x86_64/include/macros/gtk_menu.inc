# =============================================================================
# Project:      asm-linux-maintenance
# File:         gtk_menu.inc
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Build a centered window with a box for menus or tools.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

# Macro:        gtk_box_window
# Input:        Initial process stack. Caller defines .Ltitle, .Lpath,
#               WIDTH, HEIGHT and GTK window and box constants.
# Output:       r12 = window, r13 = vertical box. Use with gtk_run_window.
# Clobbers:     Volatile registers and flags.
    .macro gtk_box_window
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
    movl    $GTK_ORIENTATION_VERTICAL, %edi
    xorl    %esi, %esi
    call    gtk_box_new@PLT
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT
    .endm

# Macro:        gtk_menu_window
# Input:        Initial process stack. Caller defines .Ltitle, .Lmenu_label,
#               .Lpath, WIDTH, HEIGHT and GTK window and box constants.
# Output:       r12 = window, r13 = box, r14 = empty submenu. Pair with
#               gtk_run_window to supply the initialization failure path.
# Clobbers:     rbx, volatile registers and flags.
    .macro gtk_menu_window constructor=gtk_menu_item_new_with_label
    gtk_box_window
    # Place the menu at the top with three pixels of padding.
    call    gtk_menu_bar_new@PLT
    movq    %rax, %r14
    movq    %r13, %rdi
    movq    %rax, %rsi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    movl    $3, %r8d
    call    gtk_box_pack_start@PLT
    leaq    .Lmenu_label(%rip), %rdi
    call    \constructor@PLT
    movq    %rax, %rbx
    movq    %r14, %rdi
    movq    %rax, %rsi
    call    gtk_menu_shell_append@PLT
    call    gtk_menu_new@PLT
    movq    %rax, %r14
    movq    %rbx, %rdi
    movq    %rax, %rsi
    call    gtk_menu_item_set_submenu@PLT
    .endm
