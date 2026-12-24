# =============================================================================
# Project:      asm-linux-maintenance
# File:         strlen_sse2.s
# Author:       Agner Fog
# Date:         2008-07-06
# Description:
#   GNU as port of the 64-bit Linux alternative in strlenSSE2.asm.
#   Search 16 bytes at a time; ignore prefix bytes in the first block.
# Architecture: x86_64 | Linux SysV ABI | SSE2 | AT&T Syntax
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# =============================================================================

    .section .text

# Function:     strlen_sse2
# Input:        rdi = NUL-terminated bytes, arbitrary alignment.
# Output:       rax = byte length (NUL excluded), no error return.
# Clobbers:     rcx, rdx, xmm0, xmm1, rflags. No writes.
#   Reads full aligned blocks containing the first byte and terminator.
#   Requires ordinary readable memory, not MMIO. No page-straddling load.
    .global strlen_sse2
    .type   strlen_sse2, @function
strlen_sse2:
    .cfi_startproc
    movq    %rdi, %rax
    movl    %edi, %ecx
    andl    $15, %ecx
    andq    $-16, %rax
    pxor    %xmm0, %xmm0

    # Each matching byte contributes one bit. Drop false hits before rdi,
    # then restore positions so the index stays relative to the block.
    movdqa  (%rax), %xmm1
    pcmpeqb %xmm0, %xmm1
    pmovmskb %xmm1, %edx
    shrl    %cl, %edx
    shll    %cl, %edx
    bsfl    %edx, %edx
    jnz     .Lfound

.Lblock:
    addq    $16, %rax
    movdqa  (%rax), %xmm1
    pcmpeqb %xmm0, %xmm1
    pmovmskb %xmm1, %edx
    bsfl    %edx, %edx              # ZF set means no hit; ignore result
    jz      .Lblock

.Lfound:
    subq    %rdi, %rax
    addq    %rdx, %rax
    ret
    .cfi_endproc
    .size   strlen_sse2, .-strlen_sse2
    .section .note.GNU-stack, "", @progbits
