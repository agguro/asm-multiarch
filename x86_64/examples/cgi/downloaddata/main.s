# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Return the linked text section as the CGI attachment data.bin.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60

    .section .rodata
header:
    .ascii  "Content-type: application/octet-stream\n"
    .ascii  "Content-Disposition: attachment; filename=\"data.bin\"\n\n"
    .equ    header_len, .-header

    .section .text
    .global _start
    .type   _start, @function
_start:
    leaq    header(%rip), %rsi
    movl    $header_len, %edx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfailed

    # Text starts here at _start and includes the linked output helper.
    # The default GNU ld script places _etext just past the code.
    leaq    _start(%rip), %rsi
    leaq    _etext(%rip), %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfailed
    xorl    %edi, %edi
    jmp     .Lexit
.Lfailed:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
