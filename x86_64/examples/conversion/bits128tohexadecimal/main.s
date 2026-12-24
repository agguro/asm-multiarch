# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Collect four bits per uppercase hexadecimal character.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    DIGITS, 32
    .section .rodata
heading:
    .ascii  "conversion to hexadecimal of "
    .rept   2
    .ascii  "0000000100100011010001010110011110001001101010111100110111101111"
    .endr
    .byte   10
    .equ    heading_size, .-heading

    .section .text

# Function:     Bits128ToHexadecimal
# Input:        Private ABI, rdx:rax = unsigned value, rdi = 32 writable bytes.
# Output:       Fixed-width ASCII at rdi, most significant digit first, no NUL.
# Clobbers:     None. Restore general registers and arithmetic flags.
    .global Bits128ToHexadecimal
    .type   Bits128ToHexadecimal, @function
Bits128ToHexadecimal:
    pushq   %rax
    pushq   %rbx
    pushq   %rcx
    pushq   %rdx
    pushq   %rdi
    pushfq
    cld
    movq    %rax, %rbx
    movl    $DIGITS, %ecx
.Ldigit:
    pushq   %rcx                        # Inner loop counts bits per digit
    movl    $4, %ecx
    xorl    %eax, %eax                  # Empty accumulator, clear carry
.Lbit:
    rclq    $1, %rbx
    rclq    $1, %rdx
    rclq    $1, %rax
    loop    .Lbit
    orb     $'0', %al
    cmpb    $'9', %al
    jbe     .Lstore
    addb    $('A'-'9'-1), %al           # Skip punctuation between 9 and A
.Lstore:
    stosb
    popq    %rcx
    loop    .Ldigit
    popfq
    popq    %rdi
    popq    %rdx
    popq    %rcx
    popq    %rbx
    popq    %rax
    ret
    .size   Bits128ToHexadecimal, .-Bits128ToHexadecimal

    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToHexadecimal
    .include "macros/show_u128.inc"
