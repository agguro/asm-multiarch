# =============================================================================
# Project:      asm-linux-maintenance
# File:         josephus.s
# Description:  Rotate the leading one of a nonempty bit word to position zero.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       Numberphile, https://www.youtube.com/watch?v=uCsD3ZGzMgE
# =============================================================================

    .section .text

# Function:     rotateLeft
# Input:        rdi = unsigned group size; remove every second position.
# Output:       rax = one-based Josephus survivor, zero for an empty group.
# Clobbers:     SysV volatile registers and flags. Calls nlz_bisect.
    .global rotateLeft
    .type   rotateLeft, @function
rotateLeft:
    .cfi_startproc
    pushq   %rdi                         # Retain n and align the nested call
    .cfi_adjust_cfa_offset 8
    call    nlz_bisect@PLT
    movl    %eax, %ecx
    popq    %rax
    .cfi_adjust_cfa_offset -8
    testq   %rax, %rax
    jz      .Ldone
    rolq    %cl, %rax                    # Normalize the highest one into bit 63
    clc                                  # Count zero would leave carry unchanged
    rclq    $1, %rax
    incl    %ecx                         # INC does not modify CF
    pushfq
    .cfi_adjust_cfa_offset 8
    rorq    %cl, %rax                    # Return lower bits to original positions
    popfq
    .cfi_adjust_cfa_offset -8
    rclq    $1, %rax                     # Reinsert the saved leading one
.Ldone:
    ret
    .cfi_endproc
    .size   rotateLeft, .-rotateLeft

    .section .note.GNU-stack,"",@progbits
