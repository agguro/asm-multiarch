# =============================================================================
# Project:      asm-linux-maintenance
# File:         nlz.s
# Description:  Count leading zeros by propagating the highest set bit.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     nlz
# Input:        rdi = quadword. Requires POPCNT.
# Output:       rax = leading zero count in 0..64, including 64 for zero.
# Clobbers:     rdx, flags. Leaf; no stack or memory access.
    .global nlz
    .type   nlz, @function
nlz:
    .cfi_startproc
    movq    %rdi, %rax
    # Double the filled run at each stage. Zero stays zero, so its
    # complement naturally contributes all 64 bits without a special case.
    .irp    distance, 1, 2, 4, 8, 16, 32
    movq    %rax, %rdx
    shrq    $\distance, %rdx
    orq     %rdx, %rax
    .endr
    notq    %rax
    popcntq %rax, %rax
    ret
    .cfi_endproc
    .size   nlz, .-nlz

    .section .note.GNU-stack,"",@progbits
