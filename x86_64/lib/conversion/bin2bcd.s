# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcd.s
# Author:       Aguas Guerreiro Roberto (agguro), original scalar and SIMD paths
# Description:  Reciprocal decimal extraction and historical double-dabble APIs.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bin2bcd_uint4
# Input:        Low four bits of dil.
# Output:       rax = two packed digits, units first in the low nibble.
# Clobbers:     rcx, flags. Leaf; no stack or memory access.
    .global bin2bcd_uint4
    .type   bin2bcd_uint4, @function
bin2bcd_uint4:
    .cfi_startproc
    movl    %edi, %eax
    andl    $15, %eax
    leal    6(%rax), %ecx               # Bit 4 now signals a tens digit
    testb   $16, %cl
    cmovnel %ecx, %eax
    ret
    .cfi_endproc
    .size   bin2bcd_uint4, .-bin2bcd_uint4

# Function:     bin2bcd_uint8
# Input:        dil = unsigned byte.
# Output:       rax = three packed digits.
# Clobbers:     rcx, rdx, r8, r9, flags. Leaf; no memory access.
    .global bin2bcd_uint8
    .type   bin2bcd_uint8, @function
bin2bcd_uint8:
    .cfi_startproc
    movzbl  %dil, %eax
    movl    $0xcccccccd, %r8d
    xorl    %r9d, %r9d
    .irp    pos, 0, 4
    movl    %eax, %ecx
    mull    %r8d
    shrl    $3, %edx                    # floor(value / 10)
    leal    (%rdx,%rdx,4), %eax
    addl    %eax, %eax
    subl    %eax, %ecx
    shll    $\pos, %ecx
    orl     %ecx, %r9d
    movl    %edx, %eax
    .endr
    shll    $8, %eax                    # Retain the hundreds digit too
    orl     %r9d, %eax
    ret
    .cfi_endproc
    .size   bin2bcd_uint8, .-bin2bcd_uint8

# Function:     bin2bcd_uint16
# Input:        di = unsigned word.
# Output:       rax = five packed digits.
# Clobbers:     rcx, rdx, r8-r10, flags. Leaf; no memory access.
    .global bin2bcd_uint16
    .type   bin2bcd_uint16, @function
bin2bcd_uint16:
    .cfi_startproc
    movzwl  %di, %eax
    movl    $0x51eb851f, %r8d
    xorl    %r9d, %r9d
    .irp    pos, 0, 8
    movl    %eax, %ecx
    mull    %r8d
    shrl    $5, %edx                    # Reciprocal division by 100
    imull   $100, %edx, %eax
    subl    %eax, %ecx                  # Remaining pair is in 0..99
    imull   $205, %ecx, %r10d
    shrl    $11, %r10d                  # Exact division by ten for this range
    imull   $6, %r10d, %eax
    addl    %eax, %ecx                  # Pair + 6*tens packs both digits
    shll    $\pos, %ecx
    orl     %ecx, %r9d
    movl    %edx, %eax
    .endr
    shll    $16, %eax
    orl     %r9d, %eax
    ret
    .cfi_endproc
    .size   bin2bcd_uint16, .-bin2bcd_uint16

# Function:     bin2bcd_uint64
# Input:        rdi = unsigned quadword.
# Output:       rdx:rax = twenty packed digits, unused bits zero.
# Clobbers:     rcx, r8-r11, flags. Leaf; no memory access.
    .global bin2bcd_uint64
    .type   bin2bcd_uint64, @function
bin2bcd_uint64:
    .cfi_startproc
    movq    %rdi, %rax
    movabsq $0xcccccccccccccccd, %r8
    xorl    %r9d, %r9d
    xorl    %r10d, %r10d
    movl    $20, %ecx
.Lextract:
    movq    %rax, %r11
    mulq    %r8
    shrq    $3, %rdx
    leaq    (%rdx,%rdx,4), %rax
    addq    %rax, %rax
    subq    %rax, %r11
    # Feed digits into the top of an 80-bit shift register.
    shrdq   $4, %r10, %r9
    shrq    $4, %r10
    shlq    $12, %r11
    orq     %r11, %r10
    movq    %rdx, %rax
    decl    %ecx
    jnz     .Lextract
    movq    %r9, %rax
    movq    %r10, %rdx
    ret
    .cfi_endproc
    .size   bin2bcd_uint64, .-bin2bcd_uint64

# Shift one source bit from the byte, not the top of a zero-extended qword.
    .macro byte_step
    movl    %eax, %edx
    andl    $15, %edx
    cmpl    $5, %edx
    jb      1f
    addl    $3, %eax
1:
    movl    %eax, %edx
    andl    $240, %edx
    cmpl    $80, %edx
    jb      2f
    addl    $48, %eax
2:
    shlb    $1, %dil
    rcll    $1, %eax
    .endm

# Function:     bin2bcd_uint4.packed
# Input:        dil = unsigned byte, as in the original eight-step loop.
# Output:       rax = three packed digits. Historical name retained.
# Clobbers:     rcx, rdx, rdi, flags. Leaf; no stack or memory access.
    .global bin2bcd_uint4.packed
    .type   bin2bcd_uint4.packed, @function
bin2bcd_uint4.packed:
    .cfi_startproc
    xorl    %eax, %eax
    movl    $8, %ecx
.Lpacked:
    byte_step
    decl    %ecx
    jnz     .Lpacked
    ret
    .cfi_endproc
    .size   bin2bcd_uint4.packed, .-bin2bcd_uint4.packed

# Function:     bin2bcd_uint8.unpacked
# Input:        dil = unsigned byte.
# Output:       rax = three digit bytes, units in al.
# Clobbers:     rcx, rdx, rdi, flags. Leaf; no stack or memory access.
    .global bin2bcd_uint8.unpacked
    .type   bin2bcd_uint8.unpacked, @function
bin2bcd_uint8.unpacked:
    .cfi_startproc
    xorl    %eax, %eax
    movl    $8, %ecx
.Lunpacked:
    byte_step
    decl    %ecx
    jnz     .Lunpacked
    movl    %eax, %edx
    movl    %eax, %ecx
    andl    $15, %eax
    andl    $240, %edx
    andl    $0xf00, %ecx
    shll    $4, %edx
    shll    $8, %ecx
    orl     %edx, %eax
    orl     %ecx, %eax
    ret
    .cfi_endproc
    .size   bin2bcd_uint8.unpacked, .-bin2bcd_uint8.unpacked

# Function:     bin2bcd_uint8_packed
# Input:        dil = unsigned byte.
# Output:       rax = three packed digits, fully unrolled variant.
# Clobbers:     rdx, rdi, flags. Leaf; no memory access.
    .global bin2bcd_uint8_packed
    .type   bin2bcd_uint8_packed, @function
bin2bcd_uint8_packed:
    .cfi_startproc
    xorl    %eax, %eax
    .rept   8
    byte_step
    .endr
    ret
    .cfi_endproc
    .size   bin2bcd_uint8_packed, .-bin2bcd_uint8_packed

    .section .note.GNU-stack,"",@progbits
