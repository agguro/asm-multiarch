# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Send a sample desktop notification through libnotify.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# Historical source https://stackoverflow.com/questions/20317417/nasm-notify-send/64191219#64191219

    .section .rodata
app:
    .asciz  "Sample Notification"
body:
    .asciz  "Just a test"

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $1, %ebx
    leaq    app(%rip), %rdi
    call    notify_init@PLT
    testl   %eax, %eax
    jz      .Lexit
    leaq    app(%rip), %rdi
    leaq    body(%rip), %rsi
    xorl    %edx, %edx                  # No icon
    call    notify_notification_new@PLT
    testq   %rax, %rax
    jz      .Lcleanup
    movq    %rax, %r12
    movq    %rax, %rdi
    xorl    %esi, %esi                  # Only the success flag is needed
    call    notify_notification_show@PLT
    testl   %eax, %eax
    setz    %bl
    movq    %r12, %rdi
    call    g_object_unref@PLT
.Lcleanup:
    call    notify_uninit@PLT
.Lexit:
    movl    %ebx, %edi
    call    exit@PLT
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
