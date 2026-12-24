# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcdP.s
# Author:       Aguas Guerreiro Roberto (agguro), original byte and dword paths
# Description:  Fixed-width unsigned to packed decimal, units in the low nibble.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bin2bcdP_uint4
# Input:        Low four bits of dil.
# Output:       rax = two packed digits (00..15).
# Clobbers:     rcx, rflags. No stack or memory access.
    .global bin2bcdP_uint4
    .type   bin2bcdP_uint4, @function
bin2bcdP_uint4:
    .cfi_startproc
    movl    %edi, %eax
    andl    $15, %eax
    cmpl    $10, %eax
    leal    6(%rax), %ecx               # Bridge the six unused nibble codes
    cmovael %ecx, %eax
    ret
    .cfi_endproc
    .size   bin2bcdP_uint4, .-bin2bcdP_uint4

# Adjust each small BCD digit before shifting in the next source bit.
# Numeric forward labels are local to the next repeated instruction group.
    .macro small_step bits, digits
    .set    .Lshift, 0
    .rept   \digits
    movl    %eax, %ecx
    shrl    $.Lshift, %ecx
    andl    $15, %ecx
    cmpl    $5, %ecx
    jb      1f
    addl    $(3 << .Lshift), %eax
1:
    .set    .Lshift, .Lshift+4
    .endr
    .if     \bits == 8
    shlb    $1, %dil
    .else
    shlw    $1, %di
    .endif
    rcll    $1, %eax
    .endm

# Function:     bin2bcdP_uint8
# Input:        dil = unsigned byte.
# Output:       rax = three packed digits.
# Clobbers:     rdi, rcx, rflags. Unrolled leaf, no memory access.
    .global bin2bcdP_uint8
    .type   bin2bcdP_uint8, @function
bin2bcdP_uint8:
    .cfi_startproc
    xorl    %eax, %eax
    .rept   8
    small_step 8, 2                     # Hundreds before shifting never exceed 1
    .endr
    ret
    .cfi_endproc
    .size   bin2bcdP_uint8, .-bin2bcdP_uint8

# Function:     bin2bcdP_uint16
# Input:        di = unsigned word.
# Output:       rax = five packed digits.
# Clobbers:     rdi, rcx, rflags. Unrolled leaf, no memory access.
    .global bin2bcdP_uint16
    .type   bin2bcdP_uint16, @function
bin2bcdP_uint16:
    .cfi_startproc
    xorl    %eax, %eax
    .rept   16
    small_step 16, 4                    # Ten-thousands before shifting <= 3
    .endr
    ret
    .cfi_endproc
    .size   bin2bcdP_uint16, .-bin2bcdP_uint16

# Function:     bin2bcdP_dword
# Input:        edi = unsigned dword.
# Output:       rax = ten packed digits.
# Clobbers:     rdi, rflags. Unrolled rotate implementation, no stack access.
    .global bin2bcdP_dword
    .type   bin2bcdP_dword, @function
bin2bcdP_dword:
    .cfi_startproc
    xorl    %eax, %eax
    .rept   32
    # Visit nine digits at the low nibble, then restore orientation.
    # The billions digit cannot exceed two before the final shift.
    .rept   9
    testb   $8, %al
    jnz     1f
    testb   $4, %al
    jz      2f
    testb   $3, %al
    jz      2f
1:
    addb    $3, %al
2:
    rorq    $4, %rax
    .endr
    rolq    $36, %rax
    shll    $1, %edi
    rclq    $1, %rax
    .endr
    ret
    .cfi_endproc
    .size   bin2bcdP_dword, .-bin2bcdP_dword

# Parallel add-three: bit 3 of (digit + 3) is set exactly for 5..9.
    .macro adjust_word reg
    leaq    (\reg,%r9), %r8
    andq    %r10, %r8
    shrq    $3, %r8
    leaq    (%r8,%r8,2), %r8
    addq    %r8, \reg
    .endm

# Function:     bin2bcdP_uint64
# Input:        rdi = unsigned quadword.
# Output:       rdx:rax = twenty packed digits, high twelve nibbles zero.
# Clobbers:     rdi, rcx, r8-r10, rflags. Leaf with no stack or memory use.
    .global bin2bcdP_uint64
    .type   bin2bcdP_uint64, @function
bin2bcdP_uint64:
    .cfi_startproc
    xorl    %eax, %eax
    xorl    %edx, %edx
    movl    $64, %ecx
    movabsq $0x3333333333333333, %r9
    movabsq $0x8888888888888888, %r10
.Lbit:
    adjust_word %rax
    adjust_word %rdx
    shlq    $1, %rdi
    rclq    $1, %rax
    rclq    $1, %rdx                    # Preserve the four most significant digits
    decl    %ecx
    jnz     .Lbit
    ret
    .cfi_endproc
    .size   bin2bcdP_uint64, .-bin2bcdP_uint64

    .section .note.GNU-stack,"",@progbits
