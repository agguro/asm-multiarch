# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Change window CSS when the pointer crosses a button.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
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
.Lcss_end:
    .equ    GTK_STATE_FLAG_PRELIGHT, 2
    .equ    GTK_STYLE_PROVIDER_PRIORITY_USER, 800
    .balign 8
.Lred:
    .double 1.0, 0.0, 0.0, 1.0      # GdkRGBA with opaque alpha

    .section .bss
    .balign 8
.Lscreen:
    .skip   8
.Lprovider:
    .skip   8

    .section .text

    .p2align 2
# Linux initial stack supplies arguments. s1 retains the window until
# destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, @function
_start:
    gtk_start
    call    gtk_css_provider_new
    lla     a1, .Lprovider
    sd      a0, 0(a1)
    call    gdk_display_get_default
    call    gdk_display_get_default_screen
    lla     a1, .Lscreen
    sd      a0, 0(a1)
    lla     a0, .Lprovider
    ld      a0, 0(a0)
    lla     a1, .Lcss
    lla     a2, .Lcss_end
    sub     a2, a2, a1
    mv      a3, zero
    call    gtk_css_provider_load_from_data
    beqz    a0, .Lunavailable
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
    call    gtk_fixed_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    lla     a0, .Lbutton
    call    gtk_button_new_with_label
    mv      s3, a0
    li      a1, 80
    li      a2, 35
    call    gtk_widget_set_size_request
    mv      a0, s2
    mv      a1, s3
    li      a2, 50
    li      a3, 50
    call    gtk_fixed_put

    .irp    crossing, enter, leave
    mv      a0, s3
    lla     a1, .L\crossing\()_signal
    lla     a2, .L\crossing
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    .endr
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# The borrowed screen and process-lifetime provider occupy adjacent slots.
# On entry a0 is the button. Ignore event and context. Return false so
# GTK can handle the crossing too. LP64D volatile state changes.
    .type   .Lenter, @function
.Lenter:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    li      a1, GTK_STATE_FLAG_PRELIGHT
    lla     a2, .Lred
    call    gtk_widget_override_color
    lla     a2, .Lscreen
    ld      a0, 0(a2)
    ld      a1, 8(a2)
    li      a2, GTK_STYLE_PROVIDER_PRIORITY_USER
    call    gtk_style_context_add_provider_for_screen
    mv      a0, zero
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   .Lenter, .-.Lenter

# Remove the provider on exit. Ignore all callback arguments and
# propagate the event by returning false. Volatile state changes.
    .type   .Lleave, @function
.Lleave:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    lla     a2, .Lscreen
    ld      a0, 0(a2)
    ld      a1, 8(a2)
    call    gtk_style_context_remove_provider_for_screen
    mv      a0, zero
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   .Lleave, .-.Lleave


    .section .note.GNU-stack,"",@progbits
