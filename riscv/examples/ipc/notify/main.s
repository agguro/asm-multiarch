# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Send a sample desktop notification through libnotify.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# Historical source https://stackoverflow.com/questions/20317417/nasm-notify-send/64191219#64191219

    .section .rodata
app:
    .asciz  "Sample Notification"
body:
    .asciz  "Just a test"

    .section .text
    .p2align 2
# Linux entry. Retain the exit status in s1 and live object in s2.
# Release only resources acquired before a failing call.
    .global _start
    .type   _start, @function
_start:
    li      s1, 1
    lla     a0, app
    call    notify_init
    beqz    a0, .Lexit
    lla     a0, app
    lla     a1, body
    mv      a2, zero                # No icon
    call    notify_notification_new
    beqz    a0, .Lcleanup
    mv      s2, a0
    mv      a1, zero                # Only the success flag is needed
    call    notify_notification_show
    seqz    s1, a0
    mv      a0, s2
    call    g_object_unref
.Lcleanup:
    call    notify_uninit
.Lexit:
    mv      a0, s1
    call    exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
