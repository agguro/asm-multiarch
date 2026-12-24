# =============================================================================
# Project:      asm-linux-maintenance
# File:         gtk_window.inc
# Author:       Roberto Aguas Guerreiro [agguro] (original GTK examples)
# Description:  Pass Linux arguments to GTK 3 and run one window.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

# At process entry, copy argc and the argv pointer into writable slots
# for GTK. Leave sp aligned at the slots. Volatile registers
# change. gtk_run_window supplies the initialization failure exit.
    .macro  gtk_start
    lw      a0, 0(sp)
    addi    a1, sp, 8
    addi    sp, sp, -16
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    mv      a0, sp
    addi    a1, sp, 8
    call    gtk_init_check
    beqz    a0, .Lunavailable
    .endm

# s1 is the live top-level window. Connect its destroy signal, show
# the widgets and run until closure. Exit 0 or 1 on startup failure.
    .macro  gtk_run_window show=gtk_widget_show
    mv      a0, s1
    lla     a1, .Ldestroy
    la      a2, gtk_main_quit
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    mv      a0, s1
    call    \show
    call    gtk_main
    mv      a0, zero
    call    exit
.Lunavailable:
    li      a0, 1
    call    exit
    .endm
