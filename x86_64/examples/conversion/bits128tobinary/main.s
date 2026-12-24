# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Shift both halves of an unsigned 128-bit integer through carry
#               to show every bit, including leading zeros.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    DIGITS, 128
    .section .rodata
heading:
    .ascii  "conversion to binary of 0x0123456789ABCDEF0123456789ABCDEF...\n"
    .equ    heading_size, .-heading

    .section .text

# Function:     Bits128ToBinary
# Input:        Private ABI, rdx:rax = unsigned value, rdi = 128 writable bytes.
# Output:       Fixed-width ASCII at rdi, most significant bit first, no NUL.
# Clobbers:     None. Restore general registers and arithmetic flags.
    .global Bits128ToBinary
    .type   Bits128ToBinary, @function
Bits128ToBinary:
    pushq   %rax
    pushq   %rdx
    pushq   %rcx
    pushq   %rdi
    pushq   %r8
    pushfq
    cld
    movl    $DIGITS, %ecx
    movq    %rax, %r8
.Lbit:
    xorl    %eax, %eax                  # Clear carry and the digit accumulator
    rclq    $1, %r8
    rclq    $1, %rdx
    rclq    $1, %rax
    addb    $'0', %al
    stosb
    loop    .Lbit
    popfq
    popq    %r8
    popq    %rdi
    popq    %rcx
    popq    %rdx
    popq    %rax
    ret
    .size   Bits128ToBinary, .-Bits128ToBinary

    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToBinary
    .include "macros/show_u128.inc"
