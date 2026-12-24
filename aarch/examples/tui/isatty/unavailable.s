// =============================================================================
// Project:      asm-linux-maintenance
// File:         unavailable.s
// Description:  Fail GTK initialization for the private terminal tests.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Require NULL argc and argv pointers. Return FALSE to simulate no display.
    .global gtk_init_check
    .type   gtk_init_check, %function
gtk_init_check:
    cbnz    x0, .Lunexpected
    cbnz    x1, .Lunexpected
    ret
    .size   gtk_init_check, .-gtk_init_check

// No window or event calls should follow failed initialization.
.Lunexpected:
    mov     w0, #2
    b       exit

    .irp    name, gtk_main, gtk_main_quit, gtk_window_new, gtk_window_set_title, gtk_widget_show, g_signal_connect_data
    .global \name
    .type   \name, %function
    .set    \name, .Lunexpected
    .endr

    .section .note.GNU-stack,"",%progbits
