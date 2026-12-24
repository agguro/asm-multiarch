# =============================================================================
# Project:      asm-linux-maintenance
# File:         strlen.s
# Author:       Agner Fog
# Date:         2008-07-06
# Description:
#   GNU as port of strlen32.asm and strlenSSE2.asm. Both algorithms mask
#   the bytes before the input in the initial aligned block, then scan
#   whole blocks. Select the ISA at assembly time, not by runtime dispatch.
# Architecture: i386 | Linux cdecl | AT&T Syntax | optional SSE2
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# =============================================================================

    .section .text
    .code32

# Function:     strlen (also _strlen for historical callers)
# Input:        4(%esp) = pointer to NUL-terminated ordinary memory.
# Output:       eax = length in bytes, excluding terminator; no error return.
# Clobbers:     ecx, edx, arithmetic flags; SSE2 also xmm0 and xmm1.
#   Full aligned blocks containing the start and end must be readable.
#   No writes to the input. The caller removes the argument.
    .global strlen, _strlen
    .type   strlen, @function
    .type   _strlen, @function
strlen:
_strlen:
    .cfi_startproc
    movl    4(%esp), %eax
    movl    %eax, %ecx
    .if     USE_SSE2
    pxor    %xmm0, %xmm0
    andl    $15, %ecx
    andl    $-16, %eax
    movdqa  (%eax), %xmm1
    pcmpeqb %xmm0, %xmm1
    pmovmskb %xmm1, %edx
    shrl    %cl, %edx               # Remove prefix hits without changing
    shll    %cl, %edx               # the index of the first real zero
    bsfl    %edx, %edx
    jnz     .Lvector_hit

.Lvector:
    addl    $16, %eax
    movdqa  (%eax), %xmm1
    pcmpeqb %xmm0, %xmm1
    pmovmskb %xmm1, %edx
    bsfl    %edx, %edx
    jz      .Lvector

.Lvector_hit:
    addl    %edx, %eax
    .else
    pushl   %ebx
    .cfi_adjust_cfa_offset 4
    .cfi_offset %ebx, -8
    andl    $3, %ecx
    jz      .Lload
    andl    $-4, %eax
    movl    (%eax), %ebx
    shll    $3, %ecx                # Convert prefix bytes to bits
    movl    $-1, %edx
    shll    %cl, %edx
    notl    %edx
    orl     %edx, %ebx              # Force bytes before the start to nonzero
    jmp     .Ldetect

.Lnext:
    addl    $4, %eax
.Lload:
    movl    (%eax), %ebx
.Ldetect:
    # First high bit of (x - ones) & ~x & highs marks the first NUL.
    leal    -0x01010101(%ebx), %ecx
    notl    %ebx
    andl    %ebx, %ecx
    andl    $0x80808080, %ecx
    jz      .Lnext
    bsfl    %ecx, %ecx
    shrl    $3, %ecx
    addl    %ecx, %eax
    popl    %ebx
    .cfi_adjust_cfa_offset -4
    .cfi_restore %ebx
    .endif

    subl    4(%esp), %eax
    ret
    .cfi_endproc
    .size   strlen, .-strlen
    .size   _strlen, .-_strlen
    .section .note.GNU-stack, "", @progbits
