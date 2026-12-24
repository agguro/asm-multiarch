# =============================================================================
# Project:      asm-linux-maintenance
# File:         stream_client.inc
# Description:  Single-request IPv4 loopback client with streaming stdout.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Lconnected:
    .ascii  "Connected\n"
    .equ    connected_len, .-.Lconnected
.Lclosed:
    .ascii  "\nConnection closed\n"
    .equ    closed_len, .-.Lclosed
.Lerror:
    .ascii  "local stream failed\n"
    .equ    error_len, .-.Lerror
    .ifndef heap_buffer
    .section .bss
.Lbuffer:
    .skip   chunk_size
    .endif

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jne     .Lfail
    movq    16(%rsp), %rdi
    call    local_connect
    testq   %rax, %rax
    js      .Lfail
    movq    %rax, %r12
    .ifdef  heap_buffer
    movl    %r12d, %edi
    movl    $1, %esi                    # SOL_SOCKET
    movl    $20, %edx                   # SO_RCVTIMEO
    leaq    timeout(%rip), %r10
    movl    $16, %r8d                   # Size of timeval, not its end pointer
    movl    $54, %eax
    syscall
    testq   %rax, %rax
    js      .Lfail
    xorl    %edi, %edi
    movl    $12, %eax
    syscall
    movq    %rax, %r15
    leaq    chunk_size(%rax), %rdi
    movl    $12, %eax
    syscall
    cmpq    %rdi, %rax
    jne     .Lfail
    .else
    leaq    .Lbuffer(%rip), %r15
    .endif
    .ifndef quiet
    movl    $1, %edi
    leaq    .Lconnected(%rip), %rsi
    movl    $connected_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    .endif
    movl    %r12d, %edi
    leaq    request(%rip), %rsi
    movl    $request_len, %edx
    call    send_request
    testq   %rax, %rax
    js      .Lfail
.Lnext:
    movl    %r12d, %edi
    movq    %r15, %rsi
    movl    $chunk_size, %edx
    xorl    %r10d, %r10d
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    movl    $45, %eax                   # recvfrom on the connected stream
    syscall
    cmpq    $-4, %rax
    je      .Lnext
    testq   %rax, %rax
    js      .Lfail
    jz      .Ldone
    movq    %rax, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    jmp     .Lnext
.Ldone:
    movl    %r12d, %edi
    movl    $3, %eax
    syscall
    .ifdef  heap_buffer
    movq    %r15, %rdi
    movl    $12, %eax
    syscall
    .endif
    .ifndef quiet
    movl    $1, %edi
    leaq    .Lclosed(%rip), %rsi
    movl    $closed_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    .endif
    xorl    %edi, %edi
    jmp     .Lexit
.Lfail:
    movl    $2, %edi
    leaq    .Lerror(%rip), %rsi
    movl    $error_len, %edx
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
