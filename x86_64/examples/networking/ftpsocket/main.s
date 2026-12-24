# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Demonstrate a fixed FTP control dialogue with a local fixture.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
connected:
    .ascii  "Connected\n"
    .equ    connected_len, .-connected
closed:
    .ascii  "Connection closed\n"
    .equ    closed_len, .-closed
failure:
    .ascii  "local dialogue failed\n"
    .equ    failure_len, .-failure

# Length-prefixed commands share the same receive and display path.
    .macro  command line
    .byte   2f-1f
1:
    .ascii  "\line\r\n"
2:
    .endm
commands:
    command "CWD fixture"
    command "USER fixture"
    command "PASS synthetic"
    command "SYST"
    command "PASV"
    command "PWD"
    command "CWD fixture"
    command "PWD"
    command "QUIT"
    .byte   0
    .section .bss
buffer:
    .skip   256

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
    leaq    commands(%rip), %r13
    movl    $1, %edi
    leaq    connected(%rip), %rsi
    movl    $connected_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail

# The greeting precedes the first command. Read exactly one bounded line
# after each command, even when the stream fragments a reply.
.Lreply:
    leaq    buffer(%rip), %r14
    xorl    %r15d, %r15d
.Lmore:
    movl    %r12d, %edi
    leaq    (%r14,%r15), %rsi
    movl    $1, %edx
    xorl    %r10d, %r10d
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    movl    $45, %eax
    syscall
    cmpq    $-4, %rax
    je      .Lmore
    cmpq    $1, %rax
    jne     .Lfail
    incl    %r15d
    cmpb    $10, -1(%r14,%r15)
    je      .Lline
    cmpl    $256, %r15d
    jb      .Lmore
    jmp     .Lfail
.Lline:
    movl    $1, %edi
    movq    %r14, %rsi
    movl    %r15d, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    movzbl  (%r13), %edx
    testl   %edx, %edx
    jz      .Ldone
    movl    %r12d, %edi
    leaq    1(%r13), %rsi
    leaq    (%rsi,%rdx), %r13
    call    send_request
    testq   %rax, %rax
    js      .Lfail
    jmp     .Lreply
.Ldone:
    movl    %r12d, %edi
    movl    $3, %eax
    syscall
    movl    $1, %edi
    leaq    closed(%rip), %rsi
    movl    $closed_len, %edx
    call    write_span
    shrq    $63, %rax
    movl    %eax, %edi
    jmp     .Lexit
.Lfail:
    movl    $2, %edi
    leaq    failure(%rip), %rsi
    movl    $failure_len, %edx
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
