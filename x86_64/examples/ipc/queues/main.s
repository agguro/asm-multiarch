# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Exchange bounded text messages over a System V queue.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# Source http://beej.us/guide/bgipc/output/html/multipage/mq.html

    .equ    SYS_read, 0
    .equ    SYS_exit, 60
    .equ    SYS_msgget, 68
    .equ    SYS_msgsnd, 69
    .equ    SYS_msgrcv, 70
    .equ    SYS_msgctl, 71
    .equ    IPC_RMID, 0
    .equ    IPC_CREAT_EXCL, 03000
    .equ    EINTR, 4
    .equ    EIDRM, 43
    .equ    EINVAL, 22
    .equ    capacity, 200

    .section .rodata
path:
    .asciz  "./kirk"
ready:
    .ifdef  sender
    .ascii  "Enter lines of text (max. 200 characters), ^D to quit:\n"
    .else
    .ascii  "Spock: Ready to receive messages, captain.\n"
    .endif
    .equ    ready_len, .-ready
key_error:
    .ascii  "something went wrong in function ftok()\n"
    .equ    key_len, .-key_error
queue_error:
    .ascii  "could not acquire a unique key\n"
    .equ    queue_len, .-queue_error
removed:
    .ascii  "Identifier removed\n"
    .equ    removed_len, .-removed
prefix:
    .ascii  "Spock: \""
    .equ    prefix_len, .-prefix
suffix:
    .ascii  "\"\n"
    .equ    suffix_len, .-suffix

    .section .data
    .balign 8
message:
    .quad   1                           # Positive mtype, excluded from msgsz
payload:
    .skip   capacity+1

    .macro  output label, length
    movl    $1, %edi
    leaq    \label(%rip), %rsi
    movq    \length, %rdx
    call    write_span
    testq   %rax, %rax
    js      .Lfailed
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    leaq    path(%rip), %rdi
    movl    $'B', %esi
    call    ipc_key
    testq   %rax, %rax
    js      .Lkey
    movl    %eax, %edi
    .ifdef  sender
    movl    $IPC_CREAT_EXCL+0600, %esi
    .else
    movl    $0600, %esi
    .endif
    movl    $SYS_msgget, %eax
    syscall
    testq   %rax, %rax
    js      .Lqueue
    movl    %eax, %r12d
    output  ready, $ready_len
    .ifdef  sender
    xorl    %ebx, %ebx
.Lread:
    xorl    %edi, %edi
    leaq    payload(%rip), %rsi
    addq    %rbx, %rsi
    movl    $1, %edx
    movl    $SYS_read, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lfailed
    jz      .Leof
    cmpb    $10, (%rsi)
    je      .Lsend
    incl    %ebx
    cmpl    $capacity, %ebx
    jbe     .Lread
    jmp     .Lfailed
.Lsend:
    movl    %r12d, %edi
    leaq    message(%rip), %rsi
    movl    %ebx, %edx
    xorl    %r10d, %r10d
    movl    $SYS_msgsnd, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lsend
    testq   %rax, %rax
    js      .Lfailed
    xorl    %ebx, %ebx
    jmp     .Lread
.Leof:
    testl   %ebx, %ebx
    jnz     .Lsend
    xorl    %ebx, %ebx
    jmp     .Lremove
.Lfailed:
    movl    $1, %ebx
.Lremove:
    movl    %r12d, %edi
    movl    $IPC_RMID, %esi
    xorl    %edx, %edx
    movl    $SYS_msgctl, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad
    movl    %ebx, %edi
    jmp     .Lexit
    .else
.Lreceive:
    movl    %r12d, %edi
    leaq    message(%rip), %rsi
    movl    $capacity, %edx
    xorl    %r10d, %r10d                # First available message, any type
    xorl    %r8d, %r8d
    movl    $SYS_msgrcv, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lreceive
    cmpq    $-EIDRM, %rax
    je      .Lremoved
    cmpq    $-EINVAL, %rax              # Removed between successive receives
    je      .Lremoved
    testq   %rax, %rax
    js      .Lfailed
    movq    %rax, %rbx
    output  prefix, $prefix_len
    output  payload, %rbx
    output  suffix, $suffix_len
    jmp     .Lreceive
.Lremoved:
    movl    $2, %edi
    leaq    removed(%rip), %rsi
    movl    $removed_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    xorl    %edi, %edi
    jmp     .Lexit
.Lfailed:
    jmp     .Lbad
    .endif
.Lkey:
    leaq    key_error(%rip), %rsi
    movl    $key_len, %edx
    jmp     .Lreport
.Lqueue:
    leaq    queue_error(%rip), %rsi
    movl    $queue_len, %edx
.Lreport:
    movl    $2, %edi
    call    write_span
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
