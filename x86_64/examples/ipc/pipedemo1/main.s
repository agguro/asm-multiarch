# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pass three fixed-size messages through one anonymous pipe.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../pipe.inc"
    .equ    width, 8
    .section .rodata
messages:
    .ascii  "hello #1hello #2hello #3"
error:
    .ascii  "pipe error"
    .equ    error_len, .-error

    .section .data
line:
    .skip   width
    .byte   10

    .section .text
    .global _start
    .type   _start, @function
_start:
    open_pipe
    leaq    messages(%rip), %r12
    movl    $3, %ebx
.Lwrite:
    movl    writer(%rip), %edi
    movq    %r12, %rsi
    movl    $width, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    addq    $width, %r12
    decl    %ebx
    jnz     .Lwrite
    close_end writer                    # All 24 bytes fit before we start reading
    movl    $3, %ebx
.Lread:
    receive line, width
    jnz     .Lbad
    movl    $1, %edi
    send    line, width+1
    js      .Lbad
    decl    %ebx
    jnz     .Lread
    close_end reader
    xorl    %edi, %edi
    jmp     .Lexit
.Lpipe_error:
    movl    $2, %edi
    send    error, error_len
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
