// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Derived From: ZetCode GTK3 Examples
// Description:  Load an icon from a file and keep the window usable on failure.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    gtk_start
// GTK may remove options and replace argv. Take the first remaining path.
    adr     x20, .Ldefault
    ldr     w0, [sp]
    cmp     w0, #2
    b.lt    .Lready
    ldr     x0, [sp, #8]
    ldr     x20, [x0, #8]
.Lready:
    adr     x0, .Lclass
    bl      g_set_prgname
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    adr     x1, .Lclass
    mov     x2, x1
    bl      gtk_window_set_wmclass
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

// Reuse the argc slot for GError*. Free the error before printing the
// warning and keep the window usable even when the file is invalid.
    mov     x0, x19
    mov     x1, x20
    str     xzr, [sp]
    mov     x2, sp
    bl      gtk_window_set_icon_from_file
    cbnz    w0, .Lshow
    mov     x0, sp
    bl      g_clear_error
    adr     x0, .Lwarning
    mov     x1, x20
    bl      printf
.Lshow:
    gtk_run_window
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
