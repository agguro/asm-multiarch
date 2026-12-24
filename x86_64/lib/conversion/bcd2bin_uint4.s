# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint4.s
# Author: Aguas Guerreiro Roberto (agguro)
# Description:  Convert 4 bits of packed decimal digits to unsigned binary.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bcd2bin_uint4
# Input:        Low 4 bits of rdi, each nibble in 0..9.
# Output:       rax = unsigned integer. No validation or error return.
# Clobbers:     rflags. No memory or stack use.
    .global bcd2bin_uint4
    .type   bcd2bin_uint4, @function
bcd2bin_uint4:
    .cfi_startproc
    movl    %edi, %eax
    andl    $15, %eax                   # Ignore all but the units digit
    ret
    .cfi_endproc
    .size   bcd2bin_uint4, .-bcd2bin_uint4

    .section .note.GNU-stack,"",@progbits
