# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Convert four 32-bit limbs to decimal by long division.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    DIGITS, 39
    .section .rodata
heading:
    .ascii  "conversion to decimal of 0x0123456789ABCDEF0123456789ABCDEF...\n"
    .equ    heading_size, .-heading

    .section .text

# Function:     Bits128ToDecimal
# Input:        Private ABI, rdx:rax = unsigned value, rdi = 39 writable bytes.
# Output:       Fixed-width ASCII at rdi, most significant digit first, no NUL.
# Clobbers:     None. Restore general registers and arithmetic flags.
    .global Bits128ToDecimal
    .type   Bits128ToDecimal, @function
Bits128ToDecimal:
    pushq   %rax
    pushq   %rbx
    pushq   %rcx
    pushq   %rdx
    pushq   %rdi
    pushq   %r8
    pushq   %r9
    pushq   %r10
    pushq   %r11
    pushfq
    # Split the two quadwords into r11:r10:r9:r8, high limb first.
    # After 32 rotations each extracted upper half fits in a low dword.
    xorl    %r9d, %r9d
    xorl    %r11d, %r11d
    movl    $32, %ecx
.Lsplit:
    rclq    $1, %rax
    rclq    $1, %r9
    rclq    $1, %rdx
    rclq    $1, %r11
    loop    .Lsplit
    shrq    $32, %rax
    movq    %rax, %r8
    shrq    $32, %rdx
    movq    %rdx, %r10

    std                                 # Remainders arrive units first
    addq    $DIGITS-1, %rdi
    movl    $DIGITS, %ecx
    movl    $10, %ebx
.Ldigit:
    # Each partial dividend is remainder * 2^32 + limb. The remainder
    # never exceeds nine, so signed quadword division is safe throughout.
    xorl    %edx, %edx
    .irp    limb, r11, r10, r9, r8
    shlq    $32, %rdx
    movq    %\limb, %rax
    orq     %rdx, %rax
    xorl    %edx, %edx
    idivq   %rbx
    movq    %rax, %\limb
    .endr
    movb    %dl, %al
    orb     $'0', %al
    stosb
    loop    .Ldigit
    popfq
    popq    %r11
    popq    %r10
    popq    %r9
    popq    %r8
    popq    %rdi
    popq    %rdx
    popq    %rcx
    popq    %rbx
    popq    %rax
    ret
    .size   Bits128ToDecimal, .-Bits128ToDecimal

    .global format_u128
    .hidden format_u128
    .set    format_u128, Bits128ToDecimal
    .include "macros/show_u128.inc"
