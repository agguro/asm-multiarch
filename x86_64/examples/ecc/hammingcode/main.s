# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show the original nibble and both Hamming codewords.
# Author:       Agguro, 2012
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    data_nibble, 0b1011
    .equ    SYS_exit, 60

    .section .data
line:
    .ascii  "Hammingcode demo by Agguro - 2012\nDatabits       : "
data_bits:
    .zero   4
    .ascii  "\nHamming(7,4)   : "
short_code:
    .zero   7
    .ascii  "\nhamming(8,4)   : "
extended:
    .zero   8
    .byte   10
    .equ    line_len, .-line

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $data_nibble, %edi
    call    hamming84
    movl    %eax, %ebx
    movl    $data_nibble<<4, %eax
    leaq    data_bits(%rip), %rdi
    movl    $4, %ecx
    call    write_bits
    movl    %ebx, %eax
    leaq    short_code(%rip), %rdi
    movl    $7, %ecx
    call    write_bits
    movl    %ebx, %eax
    leaq    extended(%rip), %rdi
    movl    $8, %ecx
    call    write_bits
    leaq    line(%rip), %rsi
    movl    $line_len, %edx
    movl    $1, %edi
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     write_bits
# Input:        al = left-aligned bits, rcx = count 1..8, rdi = zeroed bytes.
# Output:       ASCII digits in the destination, advance rdi past them.
# Clobbers:     al, rcx, flags.
    .type   write_bits, @function
write_bits:
    clc
.Lbit:
    rclb    $1, %al
    adcb    $'0', (%rdi)
    incq    %rdi
    loop    .Lbit
    ret
    .size   write_bits, .-write_bits

    .section .note.GNU-stack,"",@progbits
