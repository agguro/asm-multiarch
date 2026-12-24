# Source: nasm-archive/examples/interprocess-communication/notify/notify.asm
# description: This example comes from stackoverflow (https://stackoverflow.com/questions/20317417/nasm-notify-send/64191219#64191219).  Because the original code couldn't be build with the use of gcc, it's slightly modified to build
.intel_syntax noprefix
.code64
.extern notify_init
.extern notify_notification_new
.extern notify_notification_show
.extern notify_uninit
.extern exit

.section .data
__base.data:
name:
    .ascii "Sample Notification"
    .byte 0
title:
    .ascii "Just a test"
    .byte 0
.global _start

.section .text
__base.text:
_start:
    mov rdi, OFFSET FLAT:name
    call notify_init
    mov rdx, 0
    mov rsi, OFFSET FLAT:title
    mov rdi, OFFSET FLAT:name
    call notify_notification_new
    mov rsi, 0
    mov rdi, rax
    call notify_notification_show
    call notify_uninit
    call exit
