# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint32.s
# Author: Aguas Guerreiro Roberto (agguro)
# Description:  Convert 32 bits of packed decimal digits to unsigned binary.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bcd2bin_uint32
# Input:        Low 32 bits of rdi, each nibble in 0..9.
# Output:       rax = unsigned integer. No validation or error return.
# Clobbers:     rcx, rdi (upper half), rflags. No memory or stack use.
    .global bcd2bin_uint32
    .type   bcd2bin_uint32, @function
bcd2bin_uint32:
    .cfi_startproc
    # Rotate each most significant digit down in turn. Two LEAs compute
    # accumulator * 10 + digit, with no division or data-dependent branch.
    xorl    %eax, %eax
    .rept   8
    roll    $4, %edi
    movl    %edi, %ecx
    andl    $15, %ecx
    leal    (%rax,%rax,4), %eax
    leal    (%rcx,%rax,2), %eax
    .endr
    ret
    .cfi_endproc
    .size   bcd2bin_uint32, .-bcd2bin_uint32

    .section .note.GNU-stack,"",@progbits
