# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2hexascii.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Convert scalar integer fields to uppercase ASCII hexadecimal.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bin2hexascii_uint4
# Input:        Low four bits of dil.
# Output:       Zero-extended uppercase digit in eax.
# Clobbers:     rcx, flags. Leaf without memory access.
    .global bin2hexascii_uint4
    .type   bin2hexascii_uint4, @function
bin2hexascii_uint4:
    .cfi_startproc
    movl    %edi, %eax
    andl    $15, %eax
    cmpl    $10, %eax
    setae   %cl
    movzbl  %cl, %ecx
    imull   $7, %ecx, %ecx              # Skip punctuation between 9 and A
    leal    '0'(%rax,%rcx), %eax
    ret
    .cfi_endproc
    .size   bin2hexascii_uint4, .-bin2hexascii_uint4

# Function:     bin2hexascii_uint16
# Input:        di = unsigned word.
# Output:       eax = four ASCII digits in store order, first digit in al.
# Clobbers:     rcx, flags. Leaf without memory access.
    .global bin2hexascii_uint16
    .type   bin2hexascii_uint16, @function
bin2hexascii_uint16:
    .cfi_startproc
    movzwl  %di, %eax
    movl    %eax, %ecx
    shll    $8, %ecx
    orl     %ecx, %eax
    andl    $0x00ff00ff, %eax
    movl    %eax, %ecx
    shll    $4, %ecx
    orl     %ecx, %eax
    andl    $0x0f0f0f0f, %eax
    leal    0x06060606(%rax), %ecx      # Bit 4 marks each nibble >= 10
    andl    $0x10101010, %ecx
    shrl    $4, %ecx
    imull   $7, %ecx, %ecx
    leal    0x30303030(%rax,%rcx), %eax
    bswapl  %eax
    ret
    .cfi_endproc
    .size   bin2hexascii_uint16, .-bin2hexascii_uint16

# Expand four bytes to eight separate nibbles in parallel. Isolate the
# copied halves before the next shift so neighboring digits cannot mix.
    .macro hex_dword
    movq    %rax, %rcx
    shlq    $16, %rcx
    orq     %rcx, %rax
    movabsq $0x0000ffff0000ffff, %r8
    andq    %r8, %rax
    movq    %rax, %rcx
    shlq    $8, %rcx
    orq     %rcx, %rax
    movabsq $0x00ff00ff00ff00ff, %r8
    andq    %r8, %rax
    movq    %rax, %rcx
    shlq    $4, %rcx
    orq     %rcx, %rax
    movabsq $0x0f0f0f0f0f0f0f0f, %r8
    andq    %r8, %rax

    movabsq $0x0606060606060606, %rcx
    addq    %rax, %rcx
    movabsq $0x1010101010101010, %r8
    andq    %r8, %rcx
    shrq    $4, %rcx
    imulq   $7, %rcx, %rcx
    movabsq $0x3030303030303030, %r8
    addq    %r8, %rax
    addq    %rcx, %rax
    bswapq  %rax
    .endm

# Function:     bin2hexascii_uint32
# Input:        edi = unsigned dword.
# Output:       rax = eight ASCII digits in store order.
# Clobbers:     rcx, r8, flags. Leaf without memory access.
    .global bin2hexascii_uint32
    .type   bin2hexascii_uint32, @function
bin2hexascii_uint32:
    .cfi_startproc
    movl    %edi, %eax
    hex_dword
    ret
    .cfi_endproc
    .size   bin2hexascii_uint32, .-bin2hexascii_uint32

# Function:     bin2hexascii_uint64
# Input:        rdi = unsigned quadword.
# Output:       Store rax then rdx to obtain sixteen uppercase ASCII digits.
# Clobbers:     rcx, r8, flags. Leaf without memory access.
    .global bin2hexascii_uint64
    .type   bin2hexascii_uint64, @function
bin2hexascii_uint64:
    .cfi_startproc
    movl    %edi, %eax
    hex_dword
    movq    %rax, %rdx                  # Second span is the low half
    movq    %rdi, %rax
    shrq    $32, %rax
    hex_dword
    ret
    .cfi_endproc
    .size   bin2hexascii_uint64, .-bin2hexascii_uint64

    .section .note.GNU-stack,"",@progbits
