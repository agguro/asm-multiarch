# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Derived From: ZetCode GTK3 Examples
# Description:  Load an icon from a file and keep the window usable on failure.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "window with application icon"
.Lclass:
    .asciz  "applicationicon"
.Ldefault:
    .asciz  "../gtk3/resources/pictures/logo.png"
.Lwarning:
    .asciz  "%s not found or failed to load as icon.\n"
.Ldestroy:
    .asciz  "destroy"

    .section .text

    .p2align 2
# Linux initial stack supplies arguments. s1 retains the window until
# destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, @function
_start:
    gtk_start
# GTK may remove options and replace argv. Take the first remaining path.
    lla     s2, .Ldefault
    lw      a0, 0(sp)
    li      t6, 2
    blt     a0, t6, .Lready
    ld      a0, 8(sp)
    ld      s2, 8(a0)
.Lready:
    lla     a0, .Lclass
    call    g_set_prgname
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    lla     a1, .Lclass
    mv      a2, a1
    call    gtk_window_set_wmclass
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

# Reuse the argc slot for GError*. Free the error before printing the
# warning and keep the window usable even when the file is invalid.
    mv      a0, s1
    mv      a1, s2
    sd      zero, 0(sp)
    mv      a2, sp
    call    gtk_window_set_icon_from_file
    bnez    a0, .Lshow
    mv      a0, sp
    call    g_clear_error
    lla     a0, .Lwarning
    mv      a1, s2
    call    printf
.Lshow:
    gtk_run_window
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
