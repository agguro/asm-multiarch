# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Return the CGI process working directory via getcwd.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "linux/cwd.inc"
    .equ    SYS_exit, 60

    .section .rodata
header:
    .ascii  "Content-type: text/html\n\n"
    .equ    header_len, .-header
memory:
    .ascii  "[cgiroot error] out of memory error\n"
    .equ    memory_len, .-memory
path:
    .ascii  "[cgiroot error] getcwd failed\n"
    .equ    path_len, .-path
error:
    .ascii  "Error 500: Internal Server Error\n"
    .equ    error_len, .-error

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $1, %r14d
    movl    $1, %edi
    leaq    header(%rip), %rsi
    movl    $header_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lexit
    cwd_acquire 16, .Lmemory, .Lpath
    movq    %rax, %rdx                  # Preserve the archive's trailing NUL
    movq    %r12, %rsi
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lrelease
    xorl    %r14d, %r14d
    jmp     .Lrelease
.Lmemory:
    leaq    memory(%rip), %rsi
    movl    $memory_len, %edx
    jmp     .Lreport
.Lpath:
    leaq    path(%rip), %rsi
    movl    $path_len, %edx
.Lreport:
    movl    $2, %edi                    # Keep diagnostics off the response
    call    write_span
    movl    $1, %edi
    leaq    error(%rip), %rsi
    movl    $error_len, %edx
    call    write_span
.Lrelease:
    cwd_release
.Lexit:
    movl    %r14d, %edi
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
