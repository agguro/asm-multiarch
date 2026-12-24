# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Extract two leading bits and 42 groups of three bits.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    DIGITS, 43
    .section .rodata
heading:
    .ascii  "conversion to octal of 0x0123456789ABCDEF0123456789ABCDEF...\n"
    .equ    heading_size, .-heading

    .section .text

# Function:     Bits128ToOctal
# Input:        Private ABI, rdx:rax = unsigned value, rdi = 43 writable bytes.
# Output:       Fixed-width ASCII at rdi, most significant digit first, no NUL.
# Clobbers:     None. Restore general registers and arithmetic flags.
    .global Bits128ToOctal
    .type   Bits128ToOctal, @function
Bits128ToOctal:
    pushq   %rax
    pushq   %rcx
    pushq   %rdx
    pushq   %rdi
    pushq   %r8
    pushfq
    cld
    movq    %rax, %r8
    movl    $DIGITS, %ecx
.Ldigit:
    xorl    %eax, %eax
    cmpl    $DIGITS, %ecx
    je      .Lpair                      # 128 = 2 + 42 * 3
    clc
    rclq    $1, %r8
    rclq    $1, %rdx
    rclb    $1, %al
.Lpair:
    .rept   2
    rclq    $1, %r8
    rclq    $1, %rdx
    rclb    $1, %al
    .endr
    addb    $'0', %al
    stosb
    loop    .Ldigit
    popfq
    popq    %r8
    popq    %rdi
    popq    %rdx
    popq    %rcx
    popq    %rax
    ret
    .size   Bits128ToOctal, .-Bits128ToOctal

    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToOctal
    .include "macros/show_u128.inc"
