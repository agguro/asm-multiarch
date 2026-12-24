# =============================================================================
# Project:      asm-linux-maintenance
# File:         hamming.s
# Description:  Encode four bits with Hamming checks and overall even parity.
# Author:       Agguro, 2012
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       http://users.cis.fiu.edu/~downeyt/cop3402/hamming.html
# =============================================================================

    .section .text

# Function:     hamming84
# Input:        dil = data in the low nibble. Ignore the high nibble.
# Output:       eax = extended code. Bits 7..1 hold the seven-bit code.
# Clobbers:     rcx, rdx, r8, r9, flags.
    .global hamming84
    .type   hamming84, @function
hamming84:
    movzbl  %dil, %eax
    shlb    $4, %al
    movl    $1, %ecx
.Lgroup:
    clc                                 # Reserve a zero check bit in AH
    rclb    $1, %ah
    movl    %ecx, %r8d
.Lbit:
    decl    %r8d
    jz      .Lnext
    shlw    $1, %ax                     # Move the next data bit into AH
    jmp     .Lbit
.Lnext:
    shll    $1, %ecx
    cmpl    $4, %ecx
    jbe     .Lgroup
    shrw    $7, %ax                     # AL now contains 00d0ddd0
    movl    %eax, %r9d
    movl    %eax, %edx
    movl    $1, %ecx
.Lposition:
    movl    %r9d, %eax
    decl    %ecx
    shlb    %cl, %al                    # Align positions 1, 2 or 4 at the top
    incl    %ecx
.Lcollect:
    shlw    %cl, %ax                    # Collect a group in AH
    shlb    %cl, %al                    # Skip a group of the same size
    jnz     .Lcollect
    testb   %ah, %ah                    # TEST clears carry for even parity
    jpe     .Linsert
    stc
.Linsert:
    rclb    $1, %dh                     # Append parity to the result
    shlb    $1, %dl                     # Drop the old placeholder
    decl    %ecx
    shlw    %cl, %dx                    # Append the following data bits
    incl    %ecx
    shll    $1, %ecx
    cmpl    $4, %ecx
    jbe     .Lposition
    movb    %dh, %al
    testb   %al, %al
    jpe     .Lextend
    stc
.Lextend:
    rclb    $1, %al                     # Overall even parity at bit zero
    movzbl  %al, %eax
    ret
    .size   hamming84, .-hamming84

    .section .note.GNU-stack,"",@progbits
