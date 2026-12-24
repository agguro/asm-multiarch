// =============================================================================
// Project:      asm-linux-maintenance
// File:         gtk_menu.inc
// Author:       Roberto Aguas Guerreiro [agguro] (original GTK examples)
// Description:  Create the centered box and optional menu for GTK examples.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

// Initial process stack. Caller supplies title, icon path and dimensions.
// Return window x19 and vertical box x20. Volatile state changes.
// Pair with gtk_run_window for the startup failure exit.
    .macro  gtk_box_window
    gtk_start
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    mov     x0, x19
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #WIDTH
    mov     w2, #HEIGHT
    bl      gtk_window_set_default_size
    mov     x0, x19
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position

// Optional file icon. Release our pixbuf reference after setting it.
    adr     x0, .Lpath
    mov     x1, xzr
    bl      gdk_pixbuf_new_from_file
    cbz     x0, .Llayout
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_window_set_icon
    mov     x0, x20
    bl      g_object_unref
.Llayout:
    mov     w0, #GTK_ORIENTATION_VERTICAL
    mov     w1, wzr
    bl      gtk_box_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add
    .endm

// As above, also supply .Lmenu_label. Return empty submenu x21.
// x22 holds the parent menu item. The widget hierarchy owns both.
    .macro  gtk_menu_window constructor=gtk_menu_item_new_with_label
    gtk_box_window
    bl      gtk_menu_bar_new
    mov     x21, x0
    mov     x1, x0
    mov     x0, x20
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, #3
    bl      gtk_box_pack_start
    adr     x0, .Lmenu_label
    bl      \constructor
    mov     x22, x0
    mov     x1, x0
    mov     x0, x21
    bl      gtk_menu_shell_append
    bl      gtk_menu_new
    mov     x21, x0
    mov     x1, x0
    mov     x0, x22
    bl      gtk_menu_item_set_submenu
    .endm
