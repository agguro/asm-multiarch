# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Read QUERY_STRING from the CGI environment and display fields.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../table.inc"
    .equ    SYS_exit, 60

    .section .rodata
key:
    .ascii  "QUERY_STRING="
    .equ    key_len, .-key
top:
    .ascii  "Content-type: text/html\n\n"
    .ascii  "<!DOCTYPE html><html><head><title>CGI : Get URL parameters</title></head>"
    .ascii  "<body><pre><h1>Get URL parameters</h1>"
    .equ    top_len, .-top
empty:
    .ascii  "<b>no url parameters</b>"
    .equ    empty_len, .-empty

    .section .text
    .global _start
    .type   _start, @function
_start:
    emit    top
    movq    (%rsp), %rax
    leaq    16(%rsp,%rax,8), %rdi
    leaq    key(%rip), %rsi
    movl    $key_len, %edx
    call    cgi_lookup
    testq   %rax, %rax
    jz      .Lbottom                    # Missing key differs from an empty value
    movq    %rax, %r12
    movq    %rax, %rsi
.Lcount:
    lodsb
    testb   %al, %al
    jnz     .Lcount
    leaq    -1(%rsi), %r13
    subq    %r12, %r13
    jz      .Lempty
    emit    table_start
    movq    %r12, %rsi
    movq    %r13, %rdx
    movl    $1, %edi
    call    render
    emit    table_end
    jmp     .Lbottom
.Lempty:
    emit    empty
.Lbottom:
    emit    bottom
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
