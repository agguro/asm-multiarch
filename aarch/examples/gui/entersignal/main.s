// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Change window CSS when the pointer crosses a button.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    .double 1.0, 0.0, 0.0, 1.0          // GdkRGBA with opaque alpha

    .section .bss
    .balign 8
.Lscreen:
    .skip   8
.Lprovider:
    .skip   8

    .section .text

    .p2align 2
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    gtk_start
    bl      gtk_css_provider_new
    adr     x1, .Lprovider
    str     x0, [x1]
    bl      gdk_display_get_default
    bl      gdk_display_get_default_screen
    adr     x1, .Lscreen
    str     x0, [x1]
    adr     x0, .Lprovider
    ldr     x0, [x0]
    adr     x1, .Lcss
    mov     x2, #CSS_SIZE
    mov     x3, xzr
    bl      gtk_css_provider_load_from_data
    cbz     w0, .Lunavailable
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
    bl      gtk_fixed_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add
    adr     x0, .Lbutton
    bl      gtk_button_new_with_label
    mov     x21, x0
    mov     w1, #80
    mov     w2, #35
    bl      gtk_widget_set_size_request
    mov     x0, x20
    mov     x1, x21
    mov     w2, #50
    mov     w3, #50
    bl      gtk_fixed_put

    .irp    crossing, enter, leave
    mov     x0, x21
    adr     x1, .L\crossing\()_signal
    adr     x2, .L\crossing
    mov     x3, xzr
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    .endr
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// The borrowed screen and process-lifetime provider occupy adjacent slots.
// On entry x0 is the button. Ignore event and context. Return false so
// GTK can handle the crossing too. AAPCS64 volatile state changes.
    .type   .Lenter, %function
.Lenter:
    stp     x29, x30, [sp, #-16]!
    mov     w1, #GTK_STATE_FLAG_PRELIGHT
    adr     x2, .Lred
    bl      gtk_widget_override_color
    adr     x2, .Lscreen
    ldp     x0, x1, [x2]
    mov     w2, #GTK_STYLE_PROVIDER_PRIORITY_USER
    bl      gtk_style_context_add_provider_for_screen
    mov     w0, wzr
    ldp     x29, x30, [sp], #16
    ret
    .size   .Lenter, .-.Lenter

// Remove the provider on exit. Ignore all callback arguments and
// propagate the event by returning false. Volatile state changes.
    .type   .Lleave, %function
.Lleave:
    stp     x29, x30, [sp, #-16]!
    adr     x2, .Lscreen
    ldp     x0, x1, [x2]
    bl      gtk_style_context_remove_provider_for_screen
    mov     w0, wzr
    ldp     x29, x30, [sp], #16
    ret
    .size   .Lleave, .-.Lleave


    .section .note.GNU-stack,"",%progbits
