// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Send a sample desktop notification through libnotify.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// Historical source https://stackoverflow.com/questions/20317417/nasm-notify-send/64191219#64191219

    .section .rodata
app:
    .asciz  "Sample Notification"
body:
    .asciz  "Just a test"

    .section .text
    .p2align 2
// Linux entry. Retain the exit status in w19 and live object in x20.
// Release only resources acquired before a failing call.
    .global _start
    .type   _start, %function
_start:
    mov     w19, #1
    adr     x0, app
    bl      notify_init
    cbz     w0, .Lexit
    adr     x0, app
    adr     x1, body
    mov     x2, xzr                 // No icon
    bl      notify_notification_new
    cbz     x0, .Lcleanup
    mov     x20, x0
    mov     x1, xzr                 // Only the success flag is needed
    bl      notify_notification_show
    cmp     w0, #0
    cset    w19, eq
    mov     x0, x20
    bl      g_object_unref
.Lcleanup:
    bl      notify_uninit
.Lexit:
    mov     w0, w19
    bl      exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
