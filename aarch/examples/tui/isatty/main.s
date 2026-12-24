// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       agguro
// Date:         17 April 2021
// Description:  Probe stdin with TCGETS. For terminals, walk envp looking for
//               the historical TERM=linux prefix. Otherwise show a GTK window.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// agguro (c), 17 april 2021
// =============================================================================

    .equ    SYS_IOCTL, 29
    .equ    TCGETS, 0x5401
    .include "linux.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0

    .section .bss
    .balign 4
.Ltermios:
    .skip   36                          // AArch64 kernel termios, including c_cc

    .section .rodata
.Lprefix:
    .ascii  "TERM=linux"
    .equ    PREFIX_LEN, .-.Lprefix
.Lconsole:
    .ascii  "isatty from a 'real' terminal\n"
    .equ    CONSOLE_LEN, .-.Lconsole
.Ldesktop:
    .ascii  "isatty from a terminal session on X-server\n"
    .equ    DESKTOP_LEN, .-.Ldesktop
.Ltitle:
    .asciz  "isatty from GUI"
.Ldestroy:
    .asciz  "destroy"

    .section .text
    .p2align 2
// Linux entry. Probe stdin and classify only environment entries.
// Return 1 on write or initialization failure, 0 after successful output
// or a normal GTK close. Keep the stack aligned for every AAPCS64 call.
    .global _start
    .type   _start, %function
_start:
.Lprobe:
    mov     w0, #STDIN
    mov     w1, #TCGETS
    adr     x2, .Ltermios
    mov     x8, #SYS_IOCTL
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lprobe
    tbnz    x0, #63, .Lgui
    ldr     x9, [sp]
    add     x10, sp, #16
    add     x10, x10, x9, lsl #3    // Skip argc, argv and the null sentinel
.Lscan:
    ldr     x11, [x10], #8
    cbz     x11, .Lother
    adr     x12, .Lprefix
    mov     w13, #PREFIX_LEN
.Lcompare:
    ldrb    w14, [x11], #1
    ldrb    w15, [x12], #1
    cmp     w14, w15
    b.ne    .Lscan                  // A short entry stops at its first NUL
    subs    w13, w13, #1
    b.ne    .Lcompare
    adr     x1, .Lconsole
    mov     x2, #CONSOLE_LEN
    b       .Lprint
.Lother:
    adr     x1, .Ldesktop
    mov     x2, #DESKTOP_LEN
.Lprint:
    mov     w0, #STDOUT
    bl      write_span
    lsr     x0, x0, #63
    bl      exit

.Lgui:
    mov     x0, #0
    mov     x1, #0
    bl      gtk_init_check
    cbz     w0, .Lunavailable
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    adr     x1, .Ldestroy
    adrp    x2, :got:gtk_main_quit
    ldr     x2, [x2, :got_lo12:gtk_main_quit]
    mov     x3, #0
    mov     x4, #0
    mov     w5, #0
    bl      g_signal_connect_data
    mov     x0, x19
    bl      gtk_widget_show
    bl      gtk_main
    mov     w0, #0
    bl      exit
.Lunavailable:
    mov     w0, #1
    bl      exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
