# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show the declared POST length, encoded form and field table.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../table.inc"
    .equ    SYS_brk, 12
    .equ    SYS_exit, 60
    .equ    max_body, 1048576

    .section .rodata
top:
    .ascii  "Content-type: text/html\n\n"
    .ascii  "<!DOCTYPE html><html><head><title>CGI : Get POST parameters</title></head>"
    .ascii  "<body><pre><h1>Get POST parameters</h1><br /><span>\n"
    .ascii  "CONTENT_LENGTH: <i><b>"
    .equ    top_len, .-top
length_end:
    .ascii  "</b></i> bytes.</span><br /><span>parameters stripped from HTTP header: <i><b>"
    .equ    length_end_len, .-length_end
raw_end:
    .ascii  "</b></i></span><br /><br />"
    .equ    raw_end_len, .-raw_end

    .section .text
    .global _start
    .type   _start, @function
_start:
    movq    (%rsp), %rax
    leaq    16(%rsp,%rax,8), %rdi
    movl    $max_body, %esi
    xorl    %edx, %edx                  # Allow CONTENT_LENGTH alone at the CLI
    call    cgi_read_post
    testl   %eax, %eax
    jnz     .Lbad
    movq    %rsi, %r12
    movq    %rdx, %r13
    movq    %r8, %r14                   # Preserve leading zeros in the length
    emit    top
    movq    %r14, %rdi
    call    strlen
    movq    %rax, %rdx
    movq    %r14, %rsi
    output
    emit    length_end
    movq    %r12, %rsi
    movq    %r13, %rdx
    xorl    %edi, %edi
    call    render
    emit    raw_end
    emit    table_start
    movq    %r12, %rsi
    movq    %r13, %rdx
    movl    $1, %edi
    call    render
    emit    table_end
    emit    bottom
    movq    %r12, %rdi
    movl    $SYS_brk, %eax
    syscall
    cmpq    %r12, %rax
    jne     .Lbad
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
