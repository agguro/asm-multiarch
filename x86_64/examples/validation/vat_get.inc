# =============================================================================
# Project:      asm-linux-maintenance
# File:         vat_get.inc
# Description:  Stage a loopback GET response through a pipe and program break.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .data
request:
    .ascii  "GET /check/"
country:
    .ascii  "XX/"
number:
    .ascii  "0000000000/XX/0000000000 HTTP/1.1\r\n"
    .ascii  "Host: localhost\r\nAccept: application/json\r\n"
    .ascii  "Accept-Language: en-US,en;q=0.5\r\nConnection: close\r\n\r\n"
    .equ    request_len, .-request
    .section .rodata
failure:
    .ascii  "local request failed\n"
    .equ    failure_len, .-failure
    .section .bss
    .balign 8
pipefds:
    .skip   8
chunk:
    .skip   100

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jne     .Lfailure
    prepare
    leaq    pipefds(%rip), %rdi
    movl    $22, %eax                   # pipe
    syscall
    testq   %rax, %rax
    js      .Lfailure
    movq    16(%rsp), %rdi
    call    local_connect
    testq   %rax, %rax
    js      .Lfailure
    movq    %rax, %r12
    movl    %eax, %edi
    leaq    request(%rip), %rsi
    movl    $request_len, %edx
    call    send_request
    testq   %rax, %rax
    js      .Lfailure

    xorl    %edi, %edi
    movl    $12, %eax                   # Reserve a bounded, lazily backed span.
    syscall
    movq    %rax, %r13
    leaq    1048576(%rax), %rdi
    movl    $12, %eax
    syscall
    cmpq    %rax, %rdi
    jne     .Lfailure
    xorl    %r14d, %r14d
.Lreceive:
    movl    %r12d, %edi
    leaq    chunk(%rip), %rsi
    movl    $100, %edx
    xorl    %r10d, %r10d
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    movl    $45, %eax                   # recvfrom
    syscall
    cmpq    $-4, %rax
    je      .Lreceive
    testq   %rax, %rax
    js      .Lfailure
    jz      .Lcomplete
    movq    %rax, %r15
    addq    %rax, %r14
    cmpq    $1048576, %r14
    ja      .Lfailure

# Drain every chunk immediately. A single-threaded writer cannot wait for
# space in a full pipe if its reader runs only after the network closes.
    movq    %rax, %rdx
    movl    pipefds+4(%rip), %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfailure
    movl    pipefds(%rip), %edi
    leaq    chunk(%rip), %rsi
    movq    %r15, %rdx
    call    read_exact
    testq   %rax, %rax
    jne     .Lfailure
    leaq    (%r13,%r14), %rdi
    subq    %r15, %rdi
    leaq    chunk(%rip), %rsi
    movq    %r15, %rcx
    rep movsb
    jmp     .Lreceive
.Lcomplete:
    movl    %r12d, %edi
    movl    $3, %eax
    syscall
    emit
    movq    %r13, %rdi
    movl    $12, %eax
    syscall
    xorl    %edi, %edi
    jmp     .Lexit
.Lfailure:
    movl    $2, %edi
    leaq    failure(%rip), %rsi
    movl    $failure_len, %edx
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax                   # Exit also releases both pipe ends.
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
