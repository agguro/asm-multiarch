// =============================================================================
// Project:      asm-linux-maintenance
// File:         gtk_window.inc
// Author:       Roberto Aguas Guerreiro [agguro] (original GTK examples)
// Description:  Pass Linux arguments to GTK 3 and run one window.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

// At process entry, copy argc and the argv pointer into writable slots
// for GTK. Leave sp aligned at the slots. Volatile registers and NZCV
// change. gtk_run_window supplies the initialization failure exit.
    .macro  gtk_start
    ldr     w0, [sp]
    add     x1, sp, #8
    stp     x0, x1, [sp, #-16]!
    mov     x0, sp
    add     x1, sp, #8
    bl      gtk_init_check
    cbz     w0, .Lunavailable
    .endm

// x19 is the live top-level window. Connect its destroy signal, show
// the widgets and run until closure. Exit 0 or 1 on startup failure.
    .macro  gtk_run_window show=gtk_widget_show
    mov     x0, x19
    adr     x1, .Ldestroy
    adrp    x2, :got:gtk_main_quit
    ldr     x2, [x2, :got_lo12:gtk_main_quit]
    mov     x3, xzr
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    mov     x0, x19
    bl      \show
    bl      gtk_main
    mov     w0, wzr
    bl      exit
.Lunavailable:
    mov     w0, #1
    bl      exit
    .endm
