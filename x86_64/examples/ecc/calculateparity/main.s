# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print all 64 bits and their parity using rotate through carry.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60

    .section .data
line:
    .zero   64
    .ascii  " has parity "
result:
    .ascii  "even.\n"
    .equ    line_len, .-line

    .section .text
    .global _start
    .type   _start, @function
_start:
    movabsq $0x0123456789abcdef, %rax
    .ifdef  odd
    btcq    $63, %rax
    .endif
    movq    %rax, %rdx
    leaq    line(%rip), %rdi
    movl    $64, %ecx
    clc
.Lbit:
    rclq    $1, %rdx
    adcb    $'0', (%rdi)                # Zero-initialized byte plus outgoing bit
    incq    %rdi
    loop    .Lbit
    call    parity
    movl    $line_len, %edx
    testl   %eax, %eax
    jz      .Lwrite
    movl    $0x2e64646f, result(%rip)   # Replace even. with odd.
    movb    $10, result+4(%rip)
    decl    %edx
.Lwrite:
    leaq    line(%rip), %rsi
    movl    $1, %edi
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
