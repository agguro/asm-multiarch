# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint8.s
# Author: Aguas Guerreiro Roberto (agguro)
# Description:  Convert 8 bits of packed decimal digits to unsigned binary.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bcd2bin_uint8
# Input:        Low 8 bits of rdi, each nibble in 0..9.
# Output:       rax = unsigned integer. No validation or error return.
# Clobbers:     rdx, rflags. No memory or stack use.
    .global bcd2bin_uint8
    .type   bcd2bin_uint8, @function
bcd2bin_uint8:
    .cfi_startproc
    movzbl  %dil, %eax
    movl    %eax, %edx
    andl    $15, %eax
    shrl    $4, %edx
    leal    (%rdx,%rdx,4), %edx         # Five tens, doubled below
    leal    (%rax,%rdx,2), %eax
    ret
    .cfi_endproc
    .size   bcd2bin_uint8, .-bcd2bin_uint8

    .section .note.GNU-stack,"",@progbits
