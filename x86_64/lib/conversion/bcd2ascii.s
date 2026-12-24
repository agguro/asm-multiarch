# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2ascii.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Expand valid packed decimal nibbles to fixed-width ASCII.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
    .balign 32
.Lmask:
    .fill   32, 1, 0x0f
.Lzero:
    .fill   32, 1, 0x30

    .section .text

# Function:     bcd2ascii_uint4
# Input:        Low nibble of dil, 0..9.
# Output:       Zero-extended ASCII digit in eax.
# Clobbers:     rflags. No stack or memory access.
    .global bcd2ascii_uint4
    .type   bcd2ascii_uint4, @function
bcd2ascii_uint4:
    .cfi_startproc
    movzbl  %dil, %eax
    andb    $15, %al
    orb     $'0', %al
    ret
    .cfi_endproc
    .size   bcd2ascii_uint4, .-bcd2ascii_uint4

# Function:     bcd2ascii_uint8
# Input:        Two packed BCD digits in dil.
# Output:       Zero-extended ASCII pair in eax, units in al.
# Clobbers:     edx, rflags. No stack or memory access.
    .global bcd2ascii_uint8
    .type   bcd2ascii_uint8, @function
bcd2ascii_uint8:
    .cfi_startproc
    movzbl  %dil, %eax
    movl    %eax, %edx
    andl    $0xf0, %edx
    shll    $4, %edx                    # Move tens into the next byte
    andl    $15, %eax
    orl     %edx, %eax
    orl     $0x3030, %eax
    ret
    .cfi_endproc
    .size   bcd2ascii_uint8, .-bcd2ascii_uint8

# Function:     bcd2ascii_uint16
# Input:        Four packed BCD digits in di.
# Output:       Four ASCII bytes in eax, units in al.
# Clobbers:     rflags. Four rotates restore the input, no stack access.
    .global bcd2ascii_uint16
    .type   bcd2ascii_uint16, @function
bcd2ascii_uint16:
    .cfi_startproc
    xorl    %eax, %eax
    # Rotate the highest remaining nibble down and append one byte.
    .rept   4
    rolw    $4, %di
    shll    $8, %eax
    movb    %dil, %al
    andb    $15, %al
    .endr
    orl     $0x30303030, %eax
    ret
    .cfi_endproc
    .size   bcd2ascii_uint16, .-bcd2ascii_uint16

# Expand a zero-extended dword in place. Each mask doubles the spacing
# of the next smaller group, ending with one nibble per output byte.
    .macro expand_digits reg
    movq    \reg, %r8
    shlq    $16, %r8
    orq     %r8, \reg
    movabsq $0x0000ffff0000ffff, %r9
    andq    %r9, \reg
    movq    \reg, %r8
    shlq    $8, %r8
    orq     %r8, \reg
    movabsq $0x00ff00ff00ff00ff, %r9
    andq    %r9, \reg
    movq    \reg, %r8
    shlq    $4, %r8
    orq     %r8, \reg
    movabsq $0x0f0f0f0f0f0f0f0f, %r9
    andq    %r9, \reg
    movabsq $0x3030303030303030, %r9
    orq     %r9, \reg
    .endm

# Function:     bcd2ascii_uint32
# Input:        Eight packed BCD digits in edi.
# Output:       Eight ASCII bytes in rax, units in al.
# Clobbers:     r8, r9, rflags. No stack or memory access.
    .global bcd2ascii_uint32
    .type   bcd2ascii_uint32, @function
bcd2ascii_uint32:
    .cfi_startproc
    movl    %edi, %eax
    expand_digits %rax
    ret
    .cfi_endproc
    .size   bcd2ascii_uint32, .-bcd2ascii_uint32

# Function:     bcd2ascii_uint64
# Input:        Sixteen packed BCD digits in rdi.
# Output:       Sixteen ASCII bytes in rdx:rax, units in al.
# Clobbers:     r8, r9, rflags. No stack or memory access.
    .global bcd2ascii_uint64
    .type   bcd2ascii_uint64, @function
bcd2ascii_uint64:
    .cfi_startproc
    movl    %edi, %eax
    movq    %rdi, %rdx
    shrq    $32, %rdx
    expand_digits %rax
    expand_digits %rdx
    ret
    .cfi_endproc
    .size   bcd2ascii_uint64, .-bcd2ascii_uint64

# Function:     bcd2ascii_uint128
# Input:        AVX, xmm0 = packed BCD, rdi = 32 writable bytes.
# Output:       High digits in bytes 0..15, low digits in 16..31; no NUL.
# Clobbers:     xmm1, xmm2 and their upper lanes. Unaligned stores, no stack.
    .global bcd2ascii_uint128
    .type   bcd2ascii_uint128, @function
bcd2ascii_uint128:
    .cfi_startproc
    vpand   .Lmask(%rip), %xmm0, %xmm2
    vpsrlw  $4, %xmm0, %xmm1
    vpand   .Lmask(%rip), %xmm1, %xmm1  # Drop bits crossing byte boundaries
    vpaddb  .Lzero(%rip), %xmm1, %xmm1
    vpaddb  .Lzero(%rip), %xmm2, %xmm2
    vmovdqu %xmm1, (%rdi)
    vmovdqu %xmm2, 16(%rdi)
    ret
    .cfi_endproc
    .size   bcd2ascii_uint128, .-bcd2ascii_uint128

# Function:     bcd2ascii_uint256
# Input:        AVX2, ymm0 = packed BCD, rdi = 64 writable bytes.
# Output:       High digits in bytes 0..31, low digits in 32..63; no NUL.
# Clobbers:     ymm1, ymm2 and upper vector state. Unaligned stores, no stack.
    .global bcd2ascii_uint256
    .type   bcd2ascii_uint256, @function
bcd2ascii_uint256:
    .cfi_startproc
    vpand   .Lmask(%rip), %ymm0, %ymm2
    vpsrlw  $4, %ymm0, %ymm1
    vpand   .Lmask(%rip), %ymm1, %ymm1  # Keep the original planar layout
    vpaddb  .Lzero(%rip), %ymm1, %ymm1
    vpaddb  .Lzero(%rip), %ymm2, %ymm2
    vmovdqu %ymm1, (%rdi)
    vmovdqu %ymm2, 32(%rdi)
    vzeroupper
    ret
    .cfi_endproc
    .size   bcd2ascii_uint256, .-bcd2ascii_uint256

# Function:     nibblebcd2ascii (archive alias)
# Input:        Low BCD nibble in dil.
# Output:       Zero-extended ASCII digit in eax.
# Clobbers:     flags only. Same masking and OR as bcd2ascii_uint4.
    .global nibblebcd2ascii
    .type   nibblebcd2ascii, @function
    .set    nibblebcd2ascii, bcd2ascii_uint4

# Function:     bytebcd2ascii
# Input:        Two valid packed digits in dil.
# Output:       Zero-extended pair in eax, units in al.
# Clobbers:     flags only. Leaf without memory access.
    .global bytebcd2ascii
    .type   bytebcd2ascii, @function
bytebcd2ascii:
    .cfi_startproc
    movzbl  %dil, %eax
    movb    $0x33, %ah                  # Supply both ASCII prefix nibbles
    rolw    $4, %ax
    rolb    $4, %al
    ret
    .cfi_endproc
    .size   bytebcd2ascii, .-bytebcd2ascii

# Function:     wordbcd2ascii
# Input:        Four valid packed digits in di.
# Output:       Four ASCII bytes in eax, units in al.
# Clobbers:     flags only. Leaf without memory access.
    .global wordbcd2ascii
    .type   wordbcd2ascii, @function
wordbcd2ascii:
    .cfi_startproc
    movzwl  %di, %eax
    orl     $0x33330000, %eax           # Interleave four prefixes by rotation
    roll    $4, %eax
    rorw    $4, %ax
    roll    $8, %eax
    rorw    $4, %ax
    rorb    $4, %al
    ret
    .cfi_endproc
    .size   wordbcd2ascii, .-wordbcd2ascii

# Save both scratch registers used by expand_digits for the historical ABI.
    .macro save_scratch
    pushq   %r8
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r8, -16
    pushq   %r9
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r9, -24
    .endm
    .macro restore_scratch
    popq    %r9
    .cfi_restore %r9
    .cfi_adjust_cfa_offset -8
    popq    %r8
    .cfi_restore %r8
    .cfi_adjust_cfa_offset -8
    .endm

# Function:     dwordbcd2ascii
# Input:        Eight valid packed digits in edi.
# Output:       Eight ASCII bytes in rax, units in al.
# Clobbers:     flags only. Uses sixteen stack bytes to preserve scratch.
    .global dwordbcd2ascii
    .type   dwordbcd2ascii, @function
dwordbcd2ascii:
    .cfi_startproc
    save_scratch
    movl    %edi, %eax
    expand_digits %rax
    restore_scratch
    ret
    .cfi_endproc
    .size   dwordbcd2ascii, .-dwordbcd2ascii

# Function:     qwordbcd2ascii
# Input:        Sixteen valid packed digits in rdi.
# Output:       Sixteen ASCII bytes in rdx:rax, units in al.
# Clobbers:     flags only. Uses sixteen stack bytes to preserve scratch.
    .global qwordbcd2ascii
    .type   qwordbcd2ascii, @function
qwordbcd2ascii:
    .cfi_startproc
    save_scratch
    movl    %edi, %eax
    movq    %rdi, %rdx
    shrq    $32, %rdx
    expand_digits %rax
    expand_digits %rdx
    restore_scratch
    ret
    .cfi_endproc
    .size   qwordbcd2ascii, .-qwordbcd2ascii

    .section .note.GNU-stack,"",@progbits
