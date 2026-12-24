# =============================================================================
# Project:      asm-linux-maintenance
# File:         xorshift_step.s
# Description:  Apply the archive UUID demo's three XOR shifts to a quadword.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     xorshift_step
# Input:        rdi = unsigned state, including the fixed point zero.
# Output:       rax = updated state. No seeding or persistent storage.
# Clobbers:     rax, rdx, flags. Leaf with no stack or memory access.
    .global xorshift_step
    .type   xorshift_step, @function
xorshift_step:
    .cfi_startproc
    movq    %rdi, %rax
    shlq    $13, %rax
    xorq    %rdi, %rax
    movq    %rax, %rdx
    shrq    $17, %rdx                    # Logical shift of the updated state
    xorq    %rdx, %rax
    movq    %rax, %rdx
    shlq    $5, %rdx
    xorq    %rdx, %rax
    ret
    .cfi_endproc
    .size   xorshift_step, . - xorshift_step

    .section .note.GNU-stack,"",@progbits
