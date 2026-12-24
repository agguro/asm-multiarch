# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcdU.s
# Author:       Aguas Guerreiro Roberto (agguro), original byte and dword paths
# Description:  Unpack decimal digits into bytes, units first.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Expand the requested low nibbles of rax into a zero-filled register.
# The byte stride is eight bits, not the sixteen used in the prototype.
    .macro unpack count
    movq    %rax, %rcx
    xorl    %eax, %eax
    .set    .Lshift, 0
    .rept   \count
    movl    %ecx, %r8d
    andl    $15, %r8d
    shlq    $.Lshift, %r8
    orq     %r8, %rax
    shrq    $4, %rcx
    .set    .Lshift, .Lshift+8
    .endr
    .endm

# Align the stack before calling a packed leaf through its PLT entry.
    .macro packed target
    subq    $8, %rsp
    .cfi_adjust_cfa_offset 8
    call    \target@PLT
    addq    $8, %rsp
    .cfi_adjust_cfa_offset -8
    .endm

# Function:     bin2bcdU_uint4
# Input:        Low four bits of dil.
# Output:       rax = two digit bytes, units in al, unused bytes zero.
# Clobbers:     SysV volatile registers and flags. Calls bin2bcdP_uint4.
    .global bin2bcdU_uint4
    .type   bin2bcdU_uint4, @function
bin2bcdU_uint4:
    .cfi_startproc
    packed  bin2bcdP_uint4
    unpack  2
    ret
    .cfi_endproc
    .size   bin2bcdU_uint4, .-bin2bcdU_uint4

# Function:     bin2bcdU_uint8 (also bin2bcd_uint8_unpacked)
# Input:        dil = unsigned byte.
# Output:       rax = three digit bytes, units in al, unused bytes zero.
# Clobbers:     SysV volatile registers and flags. Calls bin2bcdP_uint8.
    .global bin2bcdU_uint8
    .type   bin2bcdU_uint8, @function
bin2bcdU_uint8:
    .cfi_startproc
    packed  bin2bcdP_uint8
    unpack  3
    ret
    .cfi_endproc
    .size   bin2bcdU_uint8, .-bin2bcdU_uint8
    .global bin2bcd_uint8_unpacked
    .type   bin2bcd_uint8_unpacked, @function
    .set    bin2bcd_uint8_unpacked, bin2bcdU_uint8
    .size   bin2bcd_uint8_unpacked, .-bin2bcdU_uint8

# Function:     bin2bcdU_uint16
# Input:        di = unsigned word.
# Output:       rax = five digit bytes, units in al, unused bytes zero.
# Clobbers:     SysV volatile registers and flags. Calls bin2bcdP_uint16.
    .global bin2bcdU_uint16
    .type   bin2bcdU_uint16, @function
bin2bcdU_uint16:
    .cfi_startproc
    packed  bin2bcdP_uint16
    unpack  5
    ret
    .cfi_endproc
    .size   bin2bcdU_uint16, .-bin2bcdU_uint16

# Function:     bin2bcdU_uint32
# Input:        rdi = ten writable bytes; rsi = four readable little-endian bytes.
# Output:       Store ten digits, units first. Also return rdx:rax = high two
#               and low eight digit bytes, with unused bits cleared.
# Clobbers:     SysV volatile registers and flags. Calls bin2bcdP_big.
    .global bin2bcdU_uint32
    .type   bin2bcdU_uint32, @function
bin2bcdU_uint32:
    .cfi_startproc
    # Keep the destination across the nested call, away from packed scratch.
    subq    $24, %rsp
    .cfi_adjust_cfa_offset 24
    movq    %rdi, 8(%rsp)
    movl    $4, %edi
    movq    %rsp, %rdx
    call    bin2bcdP_big@PLT
    movq    (%rsp), %rax
    movq    8(%rsp), %rdi
    addq    $24, %rsp
    .cfi_adjust_cfa_offset -24
    unpack  8
    movq    %rax, (%rdi)
    movl    %ecx, %edx                  # Two most significant digits remain
    andl    $15, %edx
    andl    $240, %ecx
    shll    $4, %ecx
    orl     %ecx, %edx
    movw    %dx, 8(%rdi)
    ret
    .cfi_endproc
    .size   bin2bcdU_uint32, .-bin2bcdU_uint32

# Function:     bin2bcdU_uint64
# Input:        rdi = unsigned quadword; rsi = twenty writable bytes.
# Output:       Store twenty digit bytes, units first, without a terminator.
# Clobbers:     SysV volatile registers and flags. Calls bin2bcdP_uint64.
    .global bin2bcdU_uint64
    .type   bin2bcdU_uint64, @function
bin2bcdU_uint64:
    .cfi_startproc
    pushq   %rsi
    .cfi_adjust_cfa_offset 8
    call    bin2bcdP_uint64@PLT
    popq    %rsi
    .cfi_adjust_cfa_offset -8

    # Sixteen digits come from the low limb, four from the high limb.
    .set    .Loffset, 0
    .rept   20
    .if     .Loffset == 16
    movq    %rdx, %rax
    .endif
    movl    %eax, %ecx
    andl    $15, %ecx
    movb    %cl, .Loffset(%rsi)
    shrq    $4, %rax
    .set    .Loffset, .Loffset+1
    .endr
    ret
    .cfi_endproc
    .size   bin2bcdU_uint64, .-bin2bcdU_uint64

    .section .note.GNU-stack,"",@progbits
