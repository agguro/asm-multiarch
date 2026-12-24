# =============================================================================
# Project:      asm-linux-maintenance
# File:         gpm.inc
# Description:  Poll stdin and a local GPM event stream using raw syscalls.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .ifdef  legacy
    .equ    record_size, 26
    .equ    down, 2
    .equ    up, 4
    .else
    .equ    record_size, 28
    .equ    down, 4
    .equ    up, 8
    .endif
    .section .rodata
fixture:
    .short  1
    .asciz  "./gpm.sock"
    .equ    fixture_len, .-fixture
console:
    .short  1
    .asciz  "/dev/gpmctl"
    .equ    console_len, .-console
option:
    .asciz  "--console"
error:
    .ascii  "Cannot connect to mouse server\n"
    .equ    error_len, .-error
    .section .data
    .balign 8
registration:
    .short  65535, 0, 0, 65535          # Event, default and modifier masks
    .long   0, 0                        # PID and automatic console selection
pollfds:
    .long   0
    .short  1, 0
    .long   0
    .short  1, 0
    .section .bss
event:
    .skip   record_size
key:
    .skip   1

    .section .text
    .macro  output label, count
    movl    $1, %edi
    leaq    \label(%rip), %rsi
    movl    $\count, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbroken
    .endm

# Handlers may use rbx and r12..r14. Keep r15 for the pending byte count.
    .global _start
    .type   _start, @function
_start:
    leaq    fixture(%rip), %r12
    movl    $fixture_len, %r13d
    cmpq    $1, (%rsp)
    je      .Lsocket
    cmpq    $2, (%rsp)
    jne     .Lconnect_error
    movq    16(%rsp), %rsi
    leaq    option(%rip), %rdi
    movl    $10, %ecx
    repe cmpsb
    jne     .Lconnect_error
    leaq    console(%rip), %r12
    movl    $console_len, %r13d
.Lsocket:
    movl    $41, %eax
    movl    $1, %edi
    movl    $1, %esi
    xorl    %edx, %edx
    syscall
    testq   %rax, %rax
    js      .Lconnect_error
    movl    %eax, pollfds+8(%rip)
    movl    %eax, %edi
    movq    %r12, %rsi
    movl    %r13d, %edx
    movl    $42, %eax
    syscall
    testq   %rax, %rax
    js      .Lconnect_error
    movl    $39, %eax
    syscall
    movl    %eax, registration+8(%rip)
    movl    pollfds+8(%rip), %edi
    leaq    registration(%rip), %rsi
    movl    $16, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lconnect_error
    xorl    %r15d, %r15d
    .ifdef  interface
    begin_ui
    .endif
.Lpoll:
    movl    $7, %eax
    leaq    pollfds(%rip), %rdi
    movl    $2, %esi
    movl    $-1, %edx
    syscall
    cmpq    $-4, %rax
    je      .Lpoll
    testq   %rax, %rax
    js      .Lbroken
    cmpw    $0, pollfds+6(%rip)
    je      .Lmouse
    xorl    %eax, %eax
    xorl    %edi, %edi
    leaq    key(%rip), %rsi
    movl    $1, %edx
    syscall
    testq   %rax, %rax
    js      .Lbroken
    jz      .Lquit
    on_key
.Lmouse:
    cmpw    $0, pollfds+14(%rip)
    je      .Lpoll
    movl    pollfds+8(%rip), %edi
    leaq    event(%rip), %rsi
    addq    %r15, %rsi
    movl    $record_size, %edx
    subl    %r15d, %edx
    xorl    %eax, %eax
    syscall
    cmpq    $-4, %rax
    je      .Lpoll
    testq   %rax, %rax
    js      .Lbroken
    jz      .Leof
    addq    %rax, %r15
    cmpq    $record_size, %r15
    jb      .Lpoll
    xorl    %r15d, %r15d
    on_event
    jmp     .Lpoll
.Leof:
    testq   %r15, %r15
    jne     .Lbroken
.Lquit:
    xorl    %ebx, %ebx
    jmp     .Lclose
.Lbroken:
    movl    $1, %ebx
.Lclose:
    .ifdef  interface
    end_ui
    .endif
    movl    pollfds+8(%rip), %edi
    movl    $3, %eax
    syscall
    movl    %ebx, %edi
    jmp     .Lexit
.Lconnect_error:
    movl    $2, %edi
    leaq    error(%rip), %rsi
    movl    $error_len, %edx
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
