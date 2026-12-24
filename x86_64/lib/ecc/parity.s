# =============================================================================
# Project:      asm-linux-maintenance
# File:         parity.s
# Description:  XOR-fold a quadword into one parity bit.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       Hacker's Delight, section 5.2, page 98, as cited in the archive.
# =============================================================================

    .section .text

# Function:     parity64 / parity
# Input:        rdi = quadword (SysV) or rax (original parity entry).
# Output:       rax = 0 for an even population, 1 for odd.
# Clobbers:     rcx, rdx, flags.
    .global parity64
    .type   parity64, @function
parity64:
    movq    %rdi, %rax
    .global parity
    .type   parity, @function
parity:
    movl    $32, %ecx
.Lfold:
    movq    %rax, %rdx
    shrq    %cl, %rdx
    xorq    %rdx, %rax                  # Low half now represents both halves
    shrq    $1, %rcx                    # Fold by 32, 16, 8, 4, 2 and 1
    jnz     .Lfold
    andl    $1, %eax
    ret
    .size   parity, .-parity
    .size   parity64, .-parity64

    .section .note.GNU-stack,"",@progbits
