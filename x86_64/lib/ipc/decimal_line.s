# =============================================================================
# Project:      asm-linux-maintenance
# File:         decimal_line.s
# Description:  Append decimal digits and LF using carry rotations.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/fork.html

# Also used in the GPL v3 pipes example dated 24 August 2014.
    .section .text

# Function:     decimal_line
# Input:        rax = unsigned 32-bit value, rsi = message, rdx = length.
# Output:       Append decimal and newline in 21 free bytes. Update rdx.
# Clobbers:     rax, rcx, rdx, rdi, r8-r11, flags.
    .global decimal_line
    .type   decimal_line, @function
decimal_line:
    leaq    (%rsi,%rdx), %rdi
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    xorl    %r10d, %r10d
    movl    $10, %r11d
.Ldivide:
    xorl    %edx, %edx
    idivq   %r11
    orb     $'0', %dl
    movl    $8, %ecx
.Lpack:
    rcrb    $1, %dl
    rcrq    $1, %r10
    rcrq    $1, %r9
    rcrq    $1, %r8
    decl    %ecx
    jnz     .Lpack
    testq   %rax, %rax
    jnz     .Ldivide
.Ldigit:
    movl    $8, %ecx
.Lunpack:
    rclq    $1, %r8
    rclq    $1, %r9
    rclq    $1, %r10
    rclb    $1, %al
    decl    %ecx
    jnz     .Lunpack
    testb   %al, %al
    jz      .Lend
    stosb
    jmp     .Ldigit
.Lend:
    movb    $10, %al
    stosb
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    ret
    .size   decimal_line, .-decimal_line

    .section .note.GNU-stack,"",@progbits
