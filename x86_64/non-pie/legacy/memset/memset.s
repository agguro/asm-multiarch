# =============================================================================
# Project:      asm-linux-maintenance
# File:         memset.s
# Description:  Short fall-through fills and two overlapping SSE2 edges.
# Author:       Agner Fog, created and last modified 2008-07-16
# Architecture: i386 | Linux cdecl | AT&T Syntax
# =============================================================================
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# Original MASM example from www.agner.org/optimize/asmexamples.zip

    .section .rodata
    .balign 4
.Lsizes:
    .long   .L0, .L1, .L2, .L3, .L4, .L5, .L6, .L7
    .long   .L8, .L9, .L10, .L11, .L12, .L13, .L14, .L15, .L16

    .section .text
# Function:     _memset
# Input:        cdecl destination, int fill value, unsigned byte count.
# Output:       eax = original destination. Only the low fill byte is used.
# Clobbers:     eax, ecx, edx, xmm0 and flags.
    .global _memset
    .type   _memset, @function
_memset:
    movl    4(%esp), %edx
    movzbl  8(%esp), %eax
    movl    12(%esp), %ecx
    imull   $0x01010101, %eax, %eax
    cmpl    $16, %ecx
    ja      .Llarge
    jmp     *.Lsizes(,%ecx,4)

# Each chain writes four bytes then falls through to the next smaller fill.
.L16:
    movl    %eax, 12(%edx)
.L12:
    movl    %eax, 8(%edx)
.L8:
    movl    %eax, 4(%edx)
.L4:
    movl    %eax, (%edx)
.L0:
    movl    %edx, %eax
    ret
.L15:
    movl    %eax, 11(%edx)
.L11:
    movl    %eax, 7(%edx)
.L7:
    movl    %eax, 3(%edx)
.L3:
    movw    %ax, 1(%edx)
.L1:
    movb    %al, (%edx)
    jmp     .L0
.L14:
    movl    %eax, 10(%edx)
.L10:
    movl    %eax, 6(%edx)
.L6:
    movl    %eax, 2(%edx)
.L2:
    movw    %ax, (%edx)
    jmp     .L0
.L13:
    movl    %eax, 9(%edx)
.L9:
    movl    %eax, 5(%edx)
.L5:
    movl    %eax, 1(%edx)
    jmp     .L1

.Llarge:
    movd    %eax, %xmm0
    pshufd  $0, %xmm0, %xmm0
    movq    %xmm0, (%edx)
    movq    %xmm0, 8(%edx)
    movl    %ecx, %eax
    leal    -1(%edx,%ecx), %ecx
    andl    $-16, %ecx                  # First aligned byte of the final block
    addl    $16, %edx
    andl    $-16, %edx                  # Start of the aligned interior
    cmpl    %ecx, %edx
    jae     .Llast
    subl    %ecx, %edx
    cmpl    _CacheBypassLimit, %eax
    ja      .Llarge_store
.Lcached:
    movdqa  %xmm0, (%ecx,%edx)
    addl    $16, %edx
    jne     .Lcached
    jmp     .Llast
.Llarge_store:
    .ifdef  streaming
    movntdq %xmm0, (%ecx,%edx)
    .else
    movdqu  %xmm0, (%ecx,%edx)         # Actual instruction in the 2008 source
    .endif
    addl    $16, %edx
    jne     .Llarge_store
    .ifdef  streaming
    sfence
    .endif
.Llast:
    movl    4(%esp), %eax
    movl    12(%esp), %ecx
    movq    %xmm0, -16(%eax,%ecx)
    movq    %xmm0, -8(%eax,%ecx)
    ret
    .size   _memset, .-_memset
    .section .note.GNU-stack,"",@progbits
