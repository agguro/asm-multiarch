# =============================================================================
# Project:      asm-linux-maintenance
# File:         gtk_menu.inc
# Author:       Roberto Aguas Guerreiro [agguro] (original GTK examples)
# Description:  Create the centered box and optional menu for GTK examples.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

# Initial process stack. Caller supplies title, icon path and dimensions.
# Return window s1 and vertical box s2. Volatile state changes.
# Pair with gtk_run_window for the startup failure exit.
    .macro  gtk_box_window
    gtk_start
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    mv      a0, s1
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    li      a1, WIDTH
    li      a2, HEIGHT
    call    gtk_window_set_default_size
    mv      a0, s1
    li      a1, GTK_WIN_POS_CENTER
    call    gtk_window_set_position

# Optional file icon. Release our pixbuf reference after setting it.
    lla     a0, .Lpath
    mv      a1, zero
    call    gdk_pixbuf_new_from_file
    beqz    a0, .Llayout
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_window_set_icon
    mv      a0, s2
    call    g_object_unref
.Llayout:
    li      a0, GTK_ORIENTATION_VERTICAL
    mv      a1, zero
    call    gtk_box_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    .endm

# As above, also supply .Lmenu_label. Return empty submenu s3.
# s4 holds the parent menu item. The widget hierarchy owns both.
    .macro  gtk_menu_window constructor=gtk_menu_item_new_with_label
    gtk_box_window
    call    gtk_menu_bar_new
    mv      s3, a0
    mv      a1, a0
    mv      a0, s2
    mv      a2, zero
    mv      a3, zero
    li      a4, 3
    call    gtk_box_pack_start
    lla     a0, .Lmenu_label
    call    \constructor
    mv      s4, a0
    mv      a1, a0
    mv      a0, s3
    call    gtk_menu_shell_append
    call    gtk_menu_new
    mv      s3, a0
    mv      a1, a0
    mv      a0, s4
    call    gtk_menu_item_set_submenu
    .endm
