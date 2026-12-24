# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       agguro
# Date:         17 April 2021
# Description:  Probe stdin with TCGETS. For terminals, walk envp looking for
#               the historical TERM=linux prefix. Otherwise show a GTK window.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# agguro (c), 17 april 2021
# =============================================================================

    .equ    SYS_IOCTL, 29
    .equ    TCGETS, 0x5401
    .include "linux.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0

    .section .bss
    .balign 4
.Ltermios:
    .skip   36                      # RISC-V 64 kernel termios, including c_cc

    .section .rodata
.Lprefix:
    .ascii  "TERM=linux"
.Lprefix_end:
.Lconsole:
    .ascii  "isatty from a 'real' terminal\n"
.Lconsole_end:
.Ldesktop:
    .ascii  "isatty from a terminal session on X-server\n"
.Ldesktop_end:
.Ltitle:
    .asciz  "isatty from GUI"
.Ldestroy:
    .asciz  "destroy"

    .section .text
    .p2align 2
# Linux entry. Probe stdin and classify only environment entries.
# Return 1 on write or initialization failure, 0 after successful output
# or a normal GTK close. Keep the stack aligned for every LP64D call.
    .global _start
    .type   _start, @function
_start:
.Lprobe:
    li      a0, STDIN
    li      a1, TCGETS
    lla     a2, .Ltermios
    li      a7, SYS_IOCTL
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lprobe
    bltz    a0, .Lgui
    ld      t0, 0(sp)
    addi    t1, sp, 16
    slli    t0, t0, 3
    add     t1, t1, t0       # Skip argc, argv and the null sentinel
.Lscan:
    ld      t2, 0(t1)
    addi    t1, t1, 8
    beqz    t2, .Lother
    lla     t3, .Lprefix
    lla     t4, .Lprefix_end
    sub     t4, t4, t3
.Lcompare:
    lbu     t5, 0(t2)
    addi    t2, t2, 1
    lbu     t6, 0(t3)
    addi    t3, t3, 1
    bne     t5, t6, .Lscan          # A short entry stops at its first NUL
    addi    t4, t4, -1
    bne     t4, zero, .Lcompare
    lla     a1, .Lconsole
    lla     a2, .Lconsole_end
    sub     a2, a2, a1
    j       .Lprint
.Lother:
    lla     a1, .Ldesktop
    lla     a2, .Ldesktop_end
    sub     a2, a2, a1
.Lprint:
    li      a0, STDOUT
    call    write_span
    srli    a0, a0, 63
    call    exit

.Lgui:
    li      a0, 0
    li      a1, 0
    call    gtk_init_check
    beqz    a0, .Lunavailable
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    lla     a1, .Ldestroy
    la      a2, gtk_main_quit
    li      a3, 0
    li      a4, 0
    li      a5, 0
    call    g_signal_connect_data
    mv      a0, s1
    call    gtk_widget_show
    call    gtk_main
    li      a0, 0
    call    exit
.Lunavailable:
    li      a0, 1
    call    exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
